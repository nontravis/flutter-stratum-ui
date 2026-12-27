import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';

/// How long a picture must hold still before it is read, so a fade-in is read
/// once, at its end.
const _quiet = Duration(milliseconds: 200);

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

  bool get _reads => widget.isOn && widget.picture != null;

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
    _tones.workOut(null, null);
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
  /// none.
  void _watchNextFrame() {
    if (_isFrameWatched || !_reads) return;
    _isFrameWatched = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isFrameWatched = false;
      if (!mounted || !_reads) return;
      _look();
      _watchNextFrame();
    });
  }

  void _look() {
    final picture = widget.picture!.picture;
    final signature = picture?.paintSignature();
    if (!listEquals(signature, _signature)) {
      _forget();
      _signature = signature;
      if (signature != null) _quietTimer = Timer(_quiet, _requestRead);
    }
    if (_lostAwaitedScroll) _requestRead();
    _tones.workOut(_grid, picture);
  }

  /// Drops the reading and whatever would bring one.
  void _forget() {
    _changeCount++;
    _signature = null;
    _grid = null;
    _quietTimer?.cancel();
    _stopWaiting();
  }

  // MARK: - Reading

  void _requestRead() {
    _stopWaiting();
    if (!_waitsForScroll()) MediaReadQueue.add(_startRead);
  }

  void _startRead() {
    if (!_waitsForScroll()) unawaited(_read());
  }

  Future<void> _read() async {
    final change = _changeCount;
    final grid = await widget.picture!.read();
    if (!mounted || change != _changeCount) return;
    _grid = grid;
    _tones.workOut(grid, widget.picture!.picture);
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
  const new({required super.child});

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

  /// Returns the tone of [dependent] as last worked out; strong before its
  /// first layout.
  MediaTone toneOf(Element dependent) => _spots[dependent]!.tone;

  @override
  void updateDependencies(Element dependent, Object? aspect) {
    super.updateDependencies(dependent, aspect);
    _spots.putIfAbsent(dependent, () => _left.remove(dependent) ?? _Spot());
  }

  @override
  void removeDependent(Element dependent) {
    super.removeDependent(dependent);
    final spot = _spots.remove(dependent);
    // A strong one is what a new spot starts with, and a scope that reads
    // nothing holds no other and never clears them.
    if (spot != null && spot.tone != MediaTone.strong) _left[dependent] = spot;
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
  /// rebuilds the ones whose tone changed.
  void workOut(MediaPixelGrid? grid, RenderBox? picture) {
    _left.clear();
    for (final MapEntry(key: dependent, value: spot) in _spots.entries) {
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
  MediaTone tone = MediaTone.strong;
  Rect? _box;
  MediaPixelGrid? _grid;

  /// Works the tone out again when the place or the reading is a new one, and
  /// returns whether it changed.
  bool moveTo(Rect? box, MediaPixelGrid? grid, Size? picture) {
    if (box == _box && identical(grid, _grid)) return false;
    _box = box;
    _grid = grid;
    final last = tone;
    tone = box == null || grid == null || picture == null
        ? MediaTone.strong
        : grid.toneUnder(box, picture: picture);
    return tone != last;
  }
}
