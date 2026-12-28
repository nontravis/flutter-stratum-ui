import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';

/// How long a picture must hold still before a reading that a component waits
/// for unseen: longer than most animated pictures show a frame.
const _firstQuiet = Duration(milliseconds: 130);

/// How long it must hold still before a later one, so a fade is read once, at
/// its end.
const _quiet = Duration(milliseconds: 200);

/// How long a picture that changed this soon after a reading must hold still,
/// so a slow animated one is not read at each of its frames.
const _restlessQuiet = Duration(seconds: 1);

/// How long a component waits for the first reading before it turns strong.
const _firstLookLimit = Duration(milliseconds: 250);

/// Returns the tone of the spot of the picture under [context]'s own box, and
/// rebuilds [context] when it changes. Null outside a ground.
///
/// Internal: not exported.
MediaTone? mediaToneOf(BuildContext context) {
  final ground = mediaGroundOf(context);
  if (ground == null) return null;
  context.dependOnInheritedElement(ground);
  return (ground as _MediaTonesElement).toneOf(context as Element);
}

/// The ground [context] reaches; null with none.
///
/// Internal: not exported.
InheritedElement? mediaGroundOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<MediaReach>()?.ground;

/// The look of the nearest plate around [context]; null with none.
///
/// Internal: not exported.
MediaGroundLook? mediaPlateLookOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<MediaReach>()?.plateLook;

/// What a context can reach: the nearest one decides.
///
/// Internal: not exported.
class MediaReach extends InheritedWidget {
  const new({
    super.key,
    required this.ground,
    this.plateLook,
    required super.child,
  });

  /// Null means no ground, one further up included.
  final InheritedElement? ground;

  /// The look of the nearest plate, which wins over [ground]; null with none.
  final MediaGroundLook? plateLook;

  @override
  bool updateShouldNotify(MediaReach oldWidget) =>
      !identical(ground, oldWidget.ground) || plateLook != oldWidget.plateLook;
}

/// Gives each component in [child] its look on [picture].
///
/// A frame that clips and stacks its own picture places this and a
/// [MediaGroundPicture] itself. Changing [picture] or [isOn] keeps the
/// child's state.
///
/// Internal: not exported.
class MediaGroundScope extends StatefulWidget {
  const new({
    super.key,
    required this.picture,
    this.isOn = true,
    required this.child,
  });

  /// Null reads nothing and gives the strong look.
  final MediaGroundPictureLink? picture;

  /// False gives no look at all, a ground further up included.
  final bool isOn;
  final Widget child;

  @override
  State<MediaGroundScope> createState() => _MediaGroundScopeState();
}

class _MediaGroundScopeState extends State<MediaGroundScope> {
  late _MediaTonesElement _tones;
  List<Object?>? _signature;
  MediaPixelGrid? _grid;
  Timer? _quietTimer;

  /// The list whose scroll a due read waits for, and the position that
  /// scrolls.
  ScrollableState? _awaitedList;
  ScrollPosition? _awaitedScroll;

  /// Counts the changes of the picture, so a reading older than the last one
  /// is thrown away.
  int _changeCount = 0;
  bool _isFrameWatched = false;

  /// When the last reading started; null before the first one.
  Duration? _readAt;

  /// Whether the picture changed soon after its last reading.
  bool _isRestless = false;

  /// Whether the last reading brought no pixels.
  bool _isUnreadable = false;

  /// Whether a component first found in this frame was already on screen.
  bool _isTurningOn = false;

  bool get _reads => widget.isOn && widget.picture != null;

  /// The tone of a component in its first frame.
  MediaTone get _firstTone =>
      _reads && !_isTurningOn && _awaitsReading(widget.picture!.picture)
      ? MediaTone.unread
      : MediaTone.strong;

  /// Whether a reading of [picture] is there or can still come.
  bool _awaitsReading(RenderMediaGroundPicture? picture) =>
      !_isUnreadable && !(picture?.refusesReading ?? false);

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    _watchNextFrame();
  }

  @override
  void didUpdateWidget(MediaGroundScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOn == oldWidget.isOn &&
        identical(widget.picture, oldWidget.picture)) {
      return;
    }
    _forget();
    _readAt = null;
    _isRestless = false;
    _isTurningOn = widget.isOn && !oldWidget.isOn;
    _tones.workOut(null, null, awaitsReading: _reads);
    _watchNextFrame();
  }

  @override
  void dispose() {
    _forget();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => _MediaTones(
    scope: this,
    child: Builder(
      builder: (context) {
        _tones =
            context.getElementForInheritedWidgetOfExactType<_MediaTones>()!
                as _MediaTonesElement;
        return MediaReach(
          ground: widget.isOn ? _tones : null,
          child: widget.child,
        );
      },
    ),
  );

  // MARK: - Watching

  /// Looks at the picture after the next frame the app draws, and asks for
  /// one only while a component waits for its first look.
  void _watchNextFrame() {
    if (_isFrameWatched || !_reads) return;
    _isFrameWatched = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isFrameWatched = false;
      if (!mounted || !_reads) return;
      _look();
      _watchNextFrame();
      // Ends with the limit of each component.
      if (_tones.hasUnread) SchedulerBinding.instance.scheduleFrame();
    });
  }

  void _look() {
    _isTurningOn = false;
    final picture = widget.picture!.picture;
    final signature = picture?.paintSignature();
    if (!listEquals(signature, _signature)) {
      // One that comes after nothing, or after a stand-in, is a new picture.
      final isSamePicture = _signature != null && signature != null;
      _forget();
      _signature = signature;
      _isRestless = isSamePicture && (_isRestless || _wasJustRead);
      if (signature != null) _quietTimer = Timer(_quietNow, _requestRead);
    }
    if (_lostAwaitedScroll) _requestRead();
    _tones.workOut(
      _grid,
      picture,
      awaitsReading: _tones.hasUnread && _awaitsReading(picture),
    );
  }

  bool get _wasJustRead {
    final readAt = _readAt;
    return readAt != null && _now - readAt < _restlessQuiet;
  }

  Duration get _quietNow => _isRestless
      ? _restlessQuiet
      : _isReadingUrgent
      ? _firstQuiet
      : _quiet;

  bool get _isReadingUrgent => _readAt == null || _tones.hasUnread;

  Duration get _now => SchedulerBinding.instance.currentSystemFrameTimeStamp;

  /// Drops the reading and whatever would bring one.
  void _forget() {
    _changeCount++;
    _signature = null;
    _grid = null;
    _isUnreadable = false;
    _quietTimer?.cancel();
    _stopWaiting();
  }

  // MARK: - Reading

  void _requestRead() {
    _stopWaiting();
    if (_waitsForScroll()) return;
    MediaReadQueue.add(_startRead, isUrgent: () => _isReadingUrgent);
  }

  void _startRead() {
    if (!_waitsForScroll()) unawaited(_read());
  }

  Future<void> _read() async {
    final change = _changeCount;
    _readAt = _now;
    _isRestless = false;
    final grid = await widget.picture!.read();
    if (!mounted || change != _changeCount) return;
    _isUnreadable = grid == null;
    _grid = grid;
    _tones.workOut(
      grid,
      widget.picture!.picture,
      awaitsReading: !_isUnreadable,
    );
  }

  /// Whether a list around the ground scrolls, however far up; the read is then
  /// asked for again once that one stops.
  bool _waitsForScroll() {
    var list = context.findAncestorStateOfType<ScrollableState>();
    while (list != null) {
      final scroll = list.position;
      if (scroll.isScrollingNotifier.value) {
        scroll.isScrollingNotifier.addListener(_requestRead);
        _awaitedList = list;
        _awaitedScroll = scroll;
        return true;
      }
      list = list.context.findAncestorStateOfType<ScrollableState>();
    }
    return false;
  }

  /// Whether the awaited list is gone or has a new position: the old one never
  /// tells that it stopped.
  bool get _lostAwaitedScroll {
    final list = _awaitedList;
    if (list == null) return false;
    return !list.mounted || !identical(list.position, _awaitedScroll);
  }

  void _stopWaiting() {
    _awaitedScroll?.isScrollingNotifier.removeListener(_requestRead);
    _awaitedList = null;
    _awaitedScroll = null;
    MediaReadQueue.remove(_startRead);
  }
}

/// Holds the tone of each component below a scope.
class _MediaTones extends InheritedWidget {
  const new({required this.scope, required super.child});

  final _MediaGroundScopeState scope;

  @override
  InheritedElement createElement() => _MediaTonesElement(this);

  // The element tells the components whose tone changed, and no other.
  @override
  bool updateShouldNotify(_MediaTones oldWidget) => false;
}

class _MediaTonesElement extends InheritedElement {
  new(_MediaTones super.widget);

  final _spots = <Element, _Spot>{};

  /// The spots of the components that left since the last [workOut]: one that
  /// only moved in the tree depends again in the same frame.
  final _left = <Element, _Spot>{};

  /// The components to tell in the next build, the one phase that allows it.
  final _changed = <Element>{};

  _MediaGroundScopeState get _scope => (widget as _MediaTones).scope;

  /// Whether a component waits for its first look.
  bool get hasUnread => _spots.values.any((spot) => spot.isUnread);

  /// Returns the tone of [dependent] as last worked out.
  MediaTone toneOf(Element dependent) => _spots[dependent]!.tone;

  @override
  void updateDependencies(Element dependent, Object? aspect) {
    super.updateDependencies(dependent, aspect);
    _spots.putIfAbsent(
      dependent,
      () =>
          _left.remove(dependent) ??
          _Spot(_scope._firstTone, onLimit: () => _tell(dependent)),
    );
  }

  /// Rebuilds [dependent], unless it left.
  void _tell(Element dependent) {
    if (!_spots.containsKey(dependent)) return;
    _changed.add(dependent);
    markNeedsBuild();
  }

  void _dropLeft() {
    for (final spot in _left.values) {
      spot.stopWaiting();
    }
    _left.clear();
  }

  @override
  void unmount() {
    _dropLeft();
    super.unmount();
  }

  @override
  void removeDependent(Element dependent) {
    super.removeDependent(dependent);
    final spot = _spots.remove(dependent);
    // A scope that reads nothing gives one tone alone and never clears them.
    if (spot != null && _scope._reads) _left[dependent] = spot;
    _changed.remove(dependent);
  }

  @override
  Widget build() {
    for (final dependent in _changed) {
      dependent.didChangeDependencies();
    }
    _changed.clear();
    return super.build();
  }

  /// Works out the tone of each component on [picture], as [grid] read it, and
  /// rebuilds the ones whose tone changed. With no [grid], one that has no look
  /// yet keeps waiting while [awaitsReading].
  void workOut(
    MediaPixelGrid? grid,
    RenderBox? picture, {
    required bool awaitsReading,
  }) {
    _dropLeft();
    for (final MapEntry(key: dependent, value: spot) in _spots.entries) {
      if (grid == null && awaitsReading && spot.isUnread) continue;
      final box = grid == null || picture == null
          ? null
          : _boxOn(picture, dependent);
      if (spot.moveTo(box, grid, picture?.size)) _changed.add(dependent);
    }
    if (_changed.isNotEmpty) markNeedsBuild();
  }

  /// Where [dependent] lies on [picture]; null with no box there.
  Rect? _boxOn(RenderBox picture, Element dependent) {
    final render = dependent.findRenderObject();
    if (render is! RenderBox || !render.hasSize) return null;
    // Up to the shared ancestor alone: a list further up that scrolls would
    // add rounding noise to the box.
    final ancestor = _sharedAncestor(render, picture);
    if (ancestor == null) return null;
    // Not `render.getTransformTo(picture)`, which multiplies the two parts in
    // the order that is right for plain moves alone.
    final toPicture = Matrix4.tryInvert(picture.getTransformTo(ancestor));
    if (toPicture == null) return null;
    final box = MatrixUtils.transformRect(
      toPicture..multiply(render.getTransformTo(ancestor)),
      Offset.zero & render.size,
    );
    // A box squeezed to nothing has no place on the picture.
    return box.isFinite ? box : null;
  }

  /// Null when the two lie in different trees.
  RenderObject? _sharedAncestor(RenderObject a, RenderObject b) {
    RenderObject? first = a;
    RenderObject? second = b;
    while (first != null && second != null && !identical(first, second)) {
      if (first.depth >= second.depth) {
        first = first.parent;
      } else {
        second = second.parent;
      }
    }
    return second == null ? null : first;
  }
}

/// The place of one component on the picture, and the tone found there.
class _Spot {
  new(this.tone, {required VoidCallback onLimit}) {
    if (!isUnread) return;
    _limit = Timer(_firstLookLimit, () {
      tone = MediaTone.strong;
      onLimit();
    });
  }

  MediaTone tone;
  Timer? _limit;
  Rect? _box;
  MediaPixelGrid? _grid;

  bool get isUnread => tone == MediaTone.unread;

  void stopWaiting() => _limit?.cancel();

  /// Works the tone out again when the place or the reading is a new one, and
  /// returns whether it changed.
  bool moveTo(Rect? box, MediaPixelGrid? grid, Size? picture) {
    if (!isUnread && box == _box && identical(grid, _grid)) return false;
    stopWaiting();
    _box = box;
    _grid = grid;
    final last = tone;
    tone = box == null || grid == null || picture == null
        ? MediaTone.strong
        : grid.toneUnder(box, picture: picture);
    return tone != last;
  }
}
