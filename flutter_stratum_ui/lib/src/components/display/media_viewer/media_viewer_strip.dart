import 'dart:async' show Timer, scheduleMicrotask, unawaited;
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show ValueListenable, clampDouble;
import 'package:flutter/gestures.dart'
    show
        Drag,
        GestureBinding,
        HorizontalDragGestureRecognizer,
        PointerDeviceKind,
        PointerEvent,
        PointerScrollEvent,
        PointerSignalEvent,
        kTouchSlop;
import 'package:flutter/rendering.dart' show RenderImage;
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart'
    show ScrollViewBox;
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_file.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_geometry.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_pictures.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_swipe.dart'
    show MediaViewerSwipeArea;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The size of the icon in a thumbnail whose picture loads, in logical px.
const double _loadingIconSize = 20;

/// Draws the bottom row of thumbnails with the current one at the middle,
/// where a tap picks an item, a drag or fling scrubs through the items, and
/// the pager's position widens the current thumbnail.
///
/// It scrolls to both sides of the screen. The room a notch takes there scrolls
/// with the thumbnails, so at rest they lie between the side insets.
class MediaViewerStrip extends StatefulWidget {
  const new({
    super.key,
    required this.items,
    required this.index,
    required this.pager,
    required this.pictures,
    this.positionLabelBuilder,
    required this.onPicked,
    required this.onScrubbed,
    required this.onScrubbingChanged,
  });

  /// The items to show; one thumbnail each.
  final List<MediaViewerItem> items;

  /// The zero-based place of the current item.
  final ValueListenable<int> index;

  /// The pager whose position the strip draws.
  final MediaViewerPagerController pager;

  /// The pictures of the file items with no cover.
  final MediaViewerStripPictures pictures;

  /// Called with the place of the thumbnail the EndUser taps.
  final ValueChanged<int> onPicked;

  /// Called with the place of the thumbnail under the middle each time a drag
  /// or fling of the strip moves it under another.
  final ValueChanged<int> onScrubbed;

  /// Called with true when a drag, fling, or wheel burst starts scrubbing
  /// the strip, and with false once the strip rests on a thumbnail.
  final ValueChanged<bool> onScrubbingChanged;

  /// Words the position of an item; null reads the built-in phrase.
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;

  @override
  State<MediaViewerStrip> createState() => _MediaViewerStripState();
}

/// What moves the strip's position now.
enum _Drive {
  /// The pager's position, each frame.
  pager,

  /// The strip's own tween, after the pager jumped.
  tween,

  /// The EndUser's drag of the strip and the settle after it.
  scroll,
}

class _MediaViewerStripState extends State<MediaViewerStrip>
    with TickerProviderStateMixin {
  /// The fractional item the strip draws as current.
  late final _position = ValueNotifier<double>(
    _pagerPage ?? widget.index.value.toDouble(),
  );
  late final _tween = AnimationController(vsync: this)
    ..addListener(_onTween)
    ..addStatusListener(_onTweenStatus);

  /// Eases a picture's aspect from its first guess once it loads.
  late final _growth = AnimationController(vsync: this, value: 1);

  /// From 0 while the EndUser drags or flings the strip, so every thumbnail
  /// draws at one width, to 1 once it rests, so the current one widens.
  late final _spread = AnimationController(vsync: this, value: 1);
  late final Listenable _layout = Listenable.merge([
    _position,
    _growth,
    _spread,
  ]);

  /// Made at the first layout, so the strip opens on the current thumbnail
  /// and builds no thumbnail of the head first.
  ScrollController? _scroll;

  /// The room of the strip between the side insets.
  double? _width;
  EdgeInsets _sides = EdgeInsets.zero;
  _Drive _drive = _Drive.pager;
  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;
  late SpringDescription _spring;
  double _height = 0;
  double _verticalInset = 0;
  double _minCell = 0;
  double _tweenFrom = 0;
  double _tweenTo = 0;

  /// The thumbnail the released drag settles on, once its physics chose it.
  int? _pick;

  /// Whether a finger or pointer drags the strip now.
  bool _isDragging = false;

  /// Whether the last mouse press stands on a thumbnail.
  bool _isOnThumbnail = false;

  /// Stops a settle while the mouse is down, and the drag that then scrolls.
  ScrollHoldController? _mouseHold;
  Drag? _mouseDrag;

  /// Whether a wheel burst scrolls the strip now; the strip rests when its
  /// idle gap passes.
  bool _isWheeling = false;
  Timer? _wheelTimer;

  /// Whether the last call of [MediaViewerStrip.onScrubbingChanged] said
  /// true.
  bool _isScrubbing = false;
  final Map<_ItemKey, _AspectEase> _aspects = {};
  final Map<_ItemKey, double> _reported = {};
  final Map<int, Widget> _thumbnails = {};
  final Set<_ItemKey> _failed = {};

  /// The key of each item, which its thumbnail and all it has learned of its
  /// picture follow when a removal moves the item.
  late List<_ItemKey> _keys;
  late Map<_ItemKey, int> _places;

  int get _count => widget.items.length;

  double? get _pagerPage => widget.pager.hasClients ? widget.pager.page : null;

  MediaViewerStripGeometry get _geometry {
    final progress = _curve.transform(_growth.value);
    return MediaViewerStripGeometry(
      count: _count,
      aspectOf: (index) =>
          _aspects[_keys[index]]?.at(progress) ?? stripUnknownAspect,
      height: _height,
      minCell: _minCell,
      spread: _curve.transform(_spread.value),
    );
  }

  @override
  void initState() {
    super.initState();
    _keyItems();
    widget.pager.addListener(_onPager);
  }

  void _keyItems() {
    final counts = Map<MediaViewerItem, int>.identity();
    _keys = [
      for (final item in widget.items)
        _ItemKey(item, counts.update(item, (n) => n + 1, ifAbsent: () => 0)),
    ];
    _places = {for (final (place, key) in _keys.indexed) key: place};
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = StratumTheme.of(context);
    final animation = theme.animation;
    final insets = MediaQuery.viewPaddingOf(context);
    _sides = EdgeInsets.only(left: insets.left, right: insets.right);
    _duration = context.reducesMotion
        ? Duration.zero
        : durationOf(animation.normal);
    _curve = curveOf(animation.normal);
    _spring = animation.pageSnap;
    if (_height != theme.space.xl6) _thumbnails.clear();
    _height = theme.space.xl6;
    _verticalInset = theme.space.xs3;
    _minCell = math.max(stripMinTarget, TapTargetSize.currentMinimum.width);
  }

  @override
  void didUpdateWidget(MediaViewerStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pager != widget.pager) {
      oldWidget.pager.removeListener(_onPager);
      widget.pager.addListener(_onPager);
    }
    if (oldWidget.items != widget.items) {
      _keyItems();
      _failed.removeWhere((key) => !_places.containsKey(key));
      _aspects.removeWhere((key, _) => !_places.containsKey(key));
      _position.value = clampDouble(_position.value, 0, _count - 1);
    }
    if (oldWidget.items != widget.items ||
        oldWidget.index != widget.index ||
        oldWidget.positionLabelBuilder != widget.positionLabelBuilder) {
      _thumbnails.clear();
    }
  }

  @override
  void dispose() {
    widget.pager.removeListener(_onPager);
    _scroll
      ?..removeListener(_onScroll)
      ..dispose();
    _wheelTimer?.cancel();
    _tween.dispose();
    _growth.dispose();
    _spread.dispose();
    _position.dispose();
    super.dispose();
  }

  void _onPager() {
    switch (_drive) {
      case _Drive.pager:
        final page = _pagerPage;
        if (page == null) return;
        if ((page - _position.value).abs() > 1) {
          _startTween(page);
        } else {
          _setPosition(page);
        }
      case _Drive.tween || _Drive.scroll:
    }
  }

  /// Draws [value] as the current place and centers it, unless the EndUser's
  /// scroll leads.
  void _setPosition(double value) {
    final next = clampDouble(value, 0, (_count - 1).toDouble());
    if (next == _position.value) return;
    _position.value = next;
    if (_drive != _Drive.scroll) _centerOn(next);
  }

  /// Moves the scroll offset to center the thumbnail at [position].
  void _centerOn(double position) {
    final scroll = _scroll;
    final width = _width;
    if (scroll == null || width == null || !scroll.hasClients) return;
    final target = _geometry.offsetAt(position, width);
    if (target != scroll.position.pixels) scroll.jumpTo(target);
  }

  /// Eases the position to [target] after the pager jumped to it.
  void _startTween(double target) {
    if (_duration == Duration.zero) {
      _setPosition(target);
      return;
    }
    _tweenFrom = _position.value;
    _tweenTo = target;
    _drive = _Drive.tween;
    _tween
      ..duration = _duration
      ..forward(from: 0);
  }

  void _onTween() => _setPosition(
    lerpDouble(_tweenFrom, _tweenTo, _curve.transform(_tween.value))!,
  );

  void _onTweenStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _drive != _Drive.tween) return;
    _drive = _Drive.pager;
    _setPosition(_pagerPage ?? _tweenTo);
  }

  /// Draws the position under the middle and makes its item the current one.
  void _onScroll() {
    final scroll = _scroll;
    if (_drive != _Drive.scroll || scroll == null || !scroll.hasClients) return;
    final metrics = scroll.position;
    final position = _geometry.positionAt(metrics.pixels, _roomOf(metrics));
    _position.value = position;
    _scrub(position.round());
  }

  /// The width [metrics] scrolls in, less the side insets.
  double _roomOf(ScrollMetrics metrics) =>
      metrics.viewportDimension - _sides.horizontal;

  void _scrub(int index) {
    if (index != widget.index.value) widget.onScrubbed(index);
  }

  void _setScrubbing({required bool value}) {
    if (_isScrubbing == value) return;
    _isScrubbing = value;
    widget.onScrubbingChanged(value);
  }

  /// Starts a scrub of the strip, by a drag or a wheel burst.
  void _beginScrub() {
    _tween.stop();
    _pick = null;
    _drive = _Drive.scroll;
    _spreadTo(0);
    _setScrubbing(value: true);
  }

  /// Notes a wheel event about to move the strip, and ends the burst when
  /// its idle gap passes, by a timer of the gap the pager's wheel counts by,
  /// since no later event comes to show the burst ended.
  void _onWheelScroll() {
    _isDragging = false;
    _pick = null;
    if (_drive != _Drive.scroll) _beginScrub();
    _isWheeling = true;
    _wheelTimer?.cancel();
    _wheelTimer = Timer(mediaViewerWheelBurstGap, _endWheel);
  }

  /// Lets the strip settle on the thumbnail nearest the middle.
  void _endWheel() {
    _isWheeling = false;
    final scroll = _scroll;
    if (_drive != _Drive.scroll || scroll == null || !scroll.hasClients) return;
    if (scroll.position case final _StripScrollPosition position) {
      position.goBallistic(0);
    }
  }

  /// Moves the thumbnails' spread to [target], by the theme's normal motion.
  void _spreadTo(double target) {
    if (_duration == Duration.zero) {
      _spread.value = target;
    } else {
      _spread.animateTo(target, duration: _duration);
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    switch (notification) {
      case ScrollStartNotification(dragDetails: _?):
        _wheelTimer?.cancel();
        _isWheeling = false;
        _isDragging = true;
        _beginScrub();
      case ScrollUpdateNotification(dragDetails: _?):
        _pick = null;
      case ScrollUpdateNotification():
        _isDragging = false;
      case ScrollEndNotification():
        _isDragging = false;
        if (_drive == _Drive.scroll && !_isWheeling) _finishScroll();
      default:
    }
    return false;
  }

  /// Rests the strip on the thumbnail the released drag settled on and
  /// widens it; a settle held mid-way by a touch rests on nothing, and its
  /// release settles on the thumbnail then nearest the middle.
  void _finishScroll() {
    if (_drive != _Drive.scroll) return;
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) {
      _drive = _Drive.pager;
      _spreadTo(1);
      _setScrubbing(value: false);
      return;
    }
    final metrics = scroll.position;
    final geometry = _geometry;
    final pick =
        _pick ?? geometry.positionAt(metrics.pixels, _roomOf(metrics)).round();
    final target = geometry.offsetAt(pick.toDouble(), _roomOf(metrics));
    _pick = null;
    if ((metrics.pixels - target).abs() > _restTolerance) return;
    _scrub(pick);
    _drive = _Drive.pager;
    _spreadTo(1);
    _setScrubbing(value: false);
    _setPosition(_pagerPage ?? pick.toDouble());
  }

  /// The offset a drag released at [velocity] settles on: the one that
  /// centers the thumbnail nearest the middle where the drag would rest.
  /// The pick is made once per release, so a settle that restarts as the
  /// strip's width changes keeps its target, and a release already on it
  /// rests at once, since no settle follows to end. Null leaves the scroll
  /// to its own physics.
  double? _settleTarget(ScrollMetrics metrics, double velocity) {
    if (_drive != _Drive.scroll || _isWheeling) return null;
    final geometry = _geometry;
    final viewport = _roomOf(metrics);
    final nearest = _pick ??= geometry
        .positionAt(metrics.pixels + velocity * _flingProjection, viewport)
        .round();
    final target = geometry.offsetAt(nearest.toDouble(), viewport);
    if ((metrics.pixels - target).abs() <= _restTolerance) {
      scheduleMicrotask(_finishScroll);
    }
    return target;
  }

  /// Notes the aspect of a thumbnail's picture, once its size is known.
  void _noteAspect(_ItemKey key, double aspect) {
    if (_reported.isEmpty) {
      WidgetsBinding.instance.scheduleFrameCallback((_) => _applyAspects());
    }
    _reported[key] = aspect;
  }

  /// Takes the first aspect reported for each thumbnail since the last frame,
  /// and none after it, so a later decode at another size never moves it; a
  /// thumbnail near the current place eases to its aspect, any other takes it
  /// at once.
  void _applyAspects() {
    final reported = Map<_ItemKey, double>.of(_reported);
    _reported.clear();
    if (!mounted) return;
    final progress = _curve.transform(_growth.value);
    var isChanged = false;
    var isEasing = false;
    for (final MapEntry(:key, value: aspect) in reported.entries) {
      final place = _places[key];
      if (place == null || _aspects.containsKey(key)) continue;
      isChanged = true;
      if ((_position.value - place).abs() < 1 && _duration != Duration.zero) {
        if (!isEasing) {
          _aspects.updateAll(
            (_, ease) => _AspectEase(ease.at(progress), ease.to),
          );
        }
        isEasing = true;
        _aspects[key] = _AspectEase(stripUnknownAspect, aspect);
      } else {
        _aspects[key] = _AspectEase(aspect, aspect);
      }
    }
    if (isEasing) {
      _growth
        ..duration = _duration
        ..forward(from: 0);
    } else if (isChanged) {
      setState(() {});
    }
  }

  /// Notes a thumbnail whose picture failed and draws it again, outside any
  /// build or paint.
  void _markFailed(_ItemKey key) {
    if (!_failed.add(key)) return;
    WidgetsBinding.instance.scheduleFrameCallback((_) {
      if (!mounted) return;
      setState(() => _thumbnails.remove(_places[key]));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.bottomCenter,
      child: SizedBox(
        height: _height + 2 * _verticalInset,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth - _sides.horizontal;
            _scroll ??= _StripScrollController(
              initialScrollOffset: _geometry.offsetAt(_position.value, width),
              onWheel: _onWheelScroll,
            )..addListener(_onScroll);
            if (_width != null && _width != width) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!_isDragging) _centerOn(_position.value);
              });
            }
            _width = width;
            return NotificationListener<ScrollNotification>(
              onNotification: _onScrollNotification,
              child: ListenableBuilder(
                listenable: _layout,
                builder: (context, _) => _list(width),
              ),
            );
          },
        ),
      ),
    );
  }

  /// The list at the current position, with room at each end for every
  /// thumbnail to reach the middle.
  Widget _list(double width) {
    final geometry = _geometry;
    final position = _position.value;
    return Listener(
      onPointerPanZoomStart: (event) =>
          MediaViewerSwipeArea.of(context)?.leaveLightFlick(event.pointer),
      onPointerSignal: _onWheel,
      child: _mouseDragged(
        child: ScrollViewBox(
          focusable: false,
          axis: Axis.horizontal,
          // A bar would cover the thumbnails, which a mouse drags.
          showScrollbar: false,
          controller: _scroll,
          builder: (context, controller, _) => CustomScrollView(
            scrollDirection: Axis.horizontal,
            controller: controller,
            physics: _StripPhysics(
              targetOf: _settleTarget,
              springOf: () => _spring,
              isInstant: () => _duration == Duration.zero,
            ),
            semanticChildCount: _count,
            slivers: [
              SliverPadding(
                padding: EdgeInsetsDirectional.only(
                  start: geometry.leadingRoomAt(width),
                  end: geometry.trailingRoomAt(width),
                ).add(_sides),
                sliver: MediaViewerStripSliver(
                  geometry: geometry,
                  position: position,
                  delegate: SliverChildBuilderDelegate(
                    _thumbnail,
                    childCount: _count,
                    findChildIndexCallback: (key) => _places[key],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lets a mouse drag [child], as the theme's scroll behavior lets none, and
  /// leaves a press on a thumbnail the slack of a click, as a scroll view's own
  /// drag does not.
  Widget _mouseDragged({required Widget child}) => RawGestureDetector(
    excludeFromSemantics: true,
    gestures: {
      _MouseDragRecognizer:
          GestureRecognizerFactoryWithHandlers<_MouseDragRecognizer>(
            () => _MouseDragRecognizer(
              canDrag: _canDrag,
              isOnThumbnail: () => _isOnThumbnail,
            ),
            (recognizer) => recognizer
              ..velocityTrackerBuilder = ScrollConfiguration.of(context)
                  .velocityTrackerBuilder(context)
              ..onDown = (_) {
                _mouseHold = _scroll?.position.hold(() => _mouseHold = null);
              }
              ..onStart = (details) {
                _mouseDrag = _scroll?.position.drag(
                  details,
                  () => _mouseDrag = null,
                );
              }
              ..onUpdate = ((details) => _mouseDrag?.update(details))
              ..onEnd = ((details) => _mouseDrag?.end(details))
              ..onCancel = () {
                _mouseHold?.cancel();
                _mouseDrag?.cancel();
              },
          ),
    },
    child: ClickWatch(
      onPress: ({required isOnControl}) => _isOnThumbnail = isOnControl,
      child: child,
    ),
  );

  /// Whether the thumbnails overflow the strip.
  bool _canDrag() {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) return false;
    final position = scroll.position;
    return position.physics.shouldAcceptUserOffset(position);
  }

  /// Takes every wheel event over a strip that overflows, so a burst that
  /// reaches the strip's end never pages: a wheel that moves mostly up or
  /// down scrolls it, as a horizontal list does for a mouse. A strip whose
  /// thumbnails all fit leaves the wheel to the viewer, and one at its end in a
  /// page that scrolls leaves it to the page.
  void _onWheel(PointerSignalEvent event) {
    final scroll = _scroll;
    if (event is! PointerScrollEvent || scroll == null || !scroll.hasClients) {
      return;
    }
    final position = scroll.position;
    if (_geometry.fits(_roomOf(position))) return;
    final delta = event.scrollDelta;
    final along = delta.dy.abs() > delta.dx.abs() ? delta.dy : 0.0;
    final isAtEnd =
        along < 0 && position.extentBefore == 0 ||
        along > 0 && position.extentAfter == 0;
    final standsAlone = MediaViewerSwipeArea.of(context)?.standsAlone ?? true;
    if (isAtEnd && !standsAlone) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      event.respond(allowPlatformDefault: false);
      position.pointerScroll(along);
    });
  }

  Widget _thumbnail(BuildContext context, int index) =>
      _thumbnails[index] ??= _keyedThumbnail(_keys[index], index);

  Widget _keyedThumbnail(_ItemKey key, int index) => _StripThumbnail(
    key: key,
    item: widget.items[index],
    index: index,
    count: _count,
    current: widget.index,
    height: _height,
    pictures: widget.pictures,
    widthOf: () => _geometry.widthAt(index, _position.value),
    isFailed: _failed.contains(key),
    positionLabelBuilder: widget.positionLabelBuilder,
    onPicked: () => widget.onPicked(index),
    onFailed: () => _markFailed(key),
    onAspect: (aspect) => _noteAspect(key, aspect),
  );
}

/// The drag of a mouse along the strip, while [canDrag] says so.
class _MouseDragRecognizer extends HorizontalDragGestureRecognizer {
  new({required this.canDrag, required this.isOnThumbnail})
    : super(supportedDevices: const {PointerDeviceKind.mouse});

  final ValueGetter<bool> canDrag;
  final ValueGetter<bool> isOnThumbnail;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      canDrag() && super.isPointerAllowed(event);

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) => isOnThumbnail()
      ? globalDistanceMoved.abs() > kTouchSlop
      : super.hasSufficientGlobalDistanceToAccept(
          pointerDeviceKind,
          deviceTouchSlop,
        );
}

/// Names an item by its identity, and by which one it is when the app lists
/// it more than once.
@immutable
class _ItemKey extends LocalKey {
  const new(this.item, this.occurrence);

  final MediaViewerItem item;
  final int occurrence;

  @override
  bool operator ==(Object other) =>
      other is _ItemKey &&
      identical(other.item, item) &&
      other.occurrence == occurrence;

  @override
  int get hashCode => Object.hash(identityHashCode(item), occurrence);
}

/// A scroll controller whose positions tell [onWheel] before a mouse wheel or
/// trackpad scroll moves them.
class _StripScrollController extends ScrollController {
  new({super.initialScrollOffset, required this.onWheel});

  final VoidCallback onWheel;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _StripScrollPosition(
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
    onWheel: onWheel,
  );
}

class _StripScrollPosition extends ScrollPositionWithSingleContext {
  new({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
    required this.onWheel,
  });

  final VoidCallback onWheel;

  @override
  void pointerScroll(double delta) {
    final target = clampDouble(
      pixels + delta,
      minScrollExtent,
      maxScrollExtent,
    );
    if (target != pixels) onWheel();
    super.pointerScroll(delta);
  }
}

/// The aspect a thumbnail eases between while its picture's size is new.
class _AspectEase {
  const new(this.from, this.to);

  final double from;
  final double to;

  double at(double progress) => lerpDouble(from, to, progress)!;
}

/// Scroll physics that settle a released drag on the spring, centered on the
/// thumbnail [targetOf] names; a null target leaves the scroll to its parent.
class _StripPhysics extends ScrollPhysics {
  const new({
    required this.targetOf,
    required this.springOf,
    required this.isInstant,
    super.parent,
  });

  final double? Function(ScrollMetrics metrics, double velocity) targetOf;
  final SpringDescription Function() springOf;
  final bool Function() isInstant;

  @override
  SpringDescription get spring => springOf();

  @override
  _StripPhysics applyTo(ScrollPhysics? ancestor) => _StripPhysics(
    targetOf: targetOf,
    springOf: springOf,
    isInstant: isInstant,
    parent: buildParent(ancestor),
  );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final target = position.outOfRange ? null : targetOf(position, velocity);
    if (target == null) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    if ((target - position.pixels).abs() < tolerance.distance &&
        velocity.abs() < tolerance.velocity) {
      return null;
    }
    if (isInstant()) return _JumpSimulation(target);
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity * (target - position.pixels) < 0 ? 0 : velocity,
      tolerance: tolerance,
    );
  }
}

/// A settle that stands on its end from the first frame.
class _JumpSimulation extends Simulation {
  new(this.end);

  final double end;

  @override
  double x(double time) => end;

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => true;
}

/// One thumbnail of the strip; it rebuilds only when it becomes or stops
/// being the current one, and its width comes from the strip's layout.
class _StripThumbnail extends StatefulWidget {
  const new({
    super.key,
    required this.item,
    required this.index,
    required this.count,
    required this.current,
    required this.height,
    required this.pictures,
    required this.widthOf,
    required this.isFailed,
    required this.positionLabelBuilder,
    required this.onPicked,
    required this.onFailed,
    required this.onAspect,
  });

  final MediaViewerItem item;
  final int index;
  final int count;
  final ValueListenable<int> current;

  /// The height of the picture.
  final double height;
  final MediaViewerStripPictures pictures;

  /// The width of the picture at the strip's position.
  final double Function() widthOf;
  final bool isFailed;
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;
  final VoidCallback onPicked;
  final VoidCallback onFailed;
  final ValueChanged<double> onAspect;

  @override
  State<_StripThumbnail> createState() => _StripThumbnailState();
}

class _StripThumbnailState extends State<_StripThumbnail> {
  late bool _isCurrent = _isCurrentNow;

  /// The preview that could not be decoded, whose place the loading look takes
  /// with no second try.
  ImageProvider? _failedPreview;

  /// Whether the picture draws before the route has opened, for good once it
  /// does, though the image cache drops it.
  bool _drawsEarly = false;

  bool get _isCurrentNow => widget.current.value == widget.index;

  @override
  void initState() {
    super.initState();
    widget.current.addListener(_onCurrent);
  }

  @override
  void didUpdateWidget(_StripThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.current.removeListener(_onCurrent);
    widget.current.addListener(_onCurrent);
    _isCurrent = _isCurrentNow;
  }

  @override
  void dispose() {
    widget.current.removeListener(_onCurrent);
    super.dispose();
  }

  void _onCurrent() {
    if (_isCurrentNow == _isCurrent) return;
    setState(() => _isCurrent = _isCurrentNow);
  }

  Size get _widestSize => stripPictureBox(widget.height);

  /// The preview at the widest thumbnail's size, whatever its width now.
  ImageProvider _previewOf(ImageProvider preview) => GuardedImage.around(
    mediaViewerGuardedImage(context, preview),
    resize: (inner) => ResizeImage.resizeIfNeeded(
      (_widestSize.width * MediaQuery.devicePixelRatioOf(context)).ceil(),
      null,
      inner,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final item = widget.item;
    final picture = item.picture;
    final position = widget.index + 1;
    final preview = item.preview;
    final radius = BorderRadius.circular(theme.radius.xs2);
    final name =
        item.semanticLabel ??
        widget.positionLabelBuilder?.call(position, widget.count, item) ??
        switch ((item.isFile, item.isVideo)) {
          (true, _) => labels.mediaFilePhrase(position, widget.count),
          (_, true) => labels.mediaVideoPhrase(position, widget.count),
          _ => labels.mediaImagePhrase(position, widget.count),
        };
    // The picture loads once the route has opened, so the open's frames
    // fetch and decode nothing beyond the page in view.
    final crop = ClipRRect(
      borderRadius: radius,
      child: widget.isFailed
          ? _failedLook()
          : picture == null
          ? MediaViewerStripFile(
              item: item,
              pictures: widget.pictures,
              height: widget.height,
              preview: preview == null ? null : _previewOf(preview),
              onAspect: widget.onAspect,
            )
          : ValueListenableBuilder<bool>(
              valueListenable: MediaViewerRoute.isOpenedOf(context),
              builder: (context, isOpened, _) =>
                  !isOpened && !_drawsBeforeOpened(picture)
                  ? _standIn()
                  : CoverPicture(
                      image: mediaViewerGuardedImage(context, picture),
                      decodeBox: _widestSize,
                      fit: BoxFit.cover,
                      fadeDuration: loadingFillDuration(
                        context,
                        theme.animation,
                      ),
                      fadeCurve: curveOf(theme.animation.normal),
                      placeholderBuilder: (_) => _standIn(),
                      pictureBuilder: (_, loaded) => _AspectProbe(
                        onAspect: widget.onAspect,
                        child: loaded,
                      ),
                      errorBuilder: (_, _, _) {
                        widget.onFailed();
                        return _failedLook();
                      },
                    ),
            ),
    );
    // The place's width follows the strip's layout, so the builder runs again
    // when it changes; the picture sits centered in the place while its tap
    // target grows to the least width and then to the platform's minimum.
    return LayoutBuilder(
      builder: (context, _) => Center(
        child: StratumInkWell(
          borderRadius: radius,
          semantics: SemanticsProperties(label: name, selected: _isCurrent),
          onTap: widget.onPicked,
          child: TapTargetPadding(
            minSize: const Size(stripMinTarget, 0),
            child: SizedBox(
              width: widget.widthOf(),
              height: widget.height,
              child: crop,
            ),
          ),
        ),
      ),
    );
  }

  bool _drawsBeforeOpened(ImageProvider picture) =>
      _drawsEarly = _drawsEarly || _isDecoded(picture);

  /// Whether the thumbnail's decode of [picture] is still in the image cache,
  /// as when the viewer opens again, so it shows with no load.
  bool _isDecoded(ImageProvider picture) {
    var isDecoded = false;
    final decode = GuardedImage.around(
      mediaViewerGuardedImage(context, picture),
      resize: (inner) => CoverResizeImage(
        inner,
        box: _widestSize,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
    final cache = PaintingBinding.instance.imageCache;
    unawaited(
      // A provider may throw instead of giving a failed future.
      Future.sync(
        () => decode.obtainKey(createLocalImageConfiguration(context)),
      ).then(
        (key) => isDecoded = cache.statusForKey(key).keepAlive,
        // The load after the open reports a key that cannot be made.
        onError: (Object _) => false,
      ),
    );
    return isDecoded;
  }

  /// What shows until the picture does: the item's preview once it has
  /// loaded, else the loading look.
  Widget _standIn() {
    final preview = widget.item.preview;
    if (preview == null || preview == _failedPreview) return _loadingLook();
    return Image(
      image: _previewOf(preview),
      fit: BoxFit.cover,
      frameBuilder: (_, picture, frame, _) =>
          frame == null ? _loadingLook() : picture,
      errorBuilder: (_, _, _) {
        _failedPreview = preview;
        return _loadingLook();
      },
    );
  }

  Widget _loadingLook() {
    final color = StratumTheme.of(context).color;
    return ContainerLayout(
      style: WidgetStyle(backgroundColor: color.background.muted.gray),
      child: Center(
        child: Icon(
          _loadingIconOf(widget.item),
          size: _loadingIconSize,
          color: color.icon.defaults.secondary,
        ),
      ),
    );
  }

  Widget _failedLook() => MediaPlaceholder(
    icon: widget.item.isVideo
        ? PhosphorIconsFill.filmStrip
        : PhosphorIconsFill.image,
    showIcon: true,
  );
}

/// The icon of the kind of picture [item] waits for.
IconData _loadingIconOf(MediaViewerItem item) {
  if (item.isVideo) return PhosphorIconsFill.filmStrip;
  final file = item.isFile ? item.file : null;
  return switch (file == null ? null : mediaViewerMarkKindOf(file)) {
    StratumFileKind.video => PhosphorIconsFill.filmStrip,
    StratumFileKind.music => PhosphorIconsFill.musicNote,
    _ => PhosphorIconsFill.image,
  };
}

/// Reports the aspect of the picture drawn below it each time its decoded
/// size changes, so the strip learns it with no second load.
class _AspectProbe extends StatefulWidget {
  const new({required this.onAspect, required this.child});

  final ValueChanged<double> onAspect;
  final Widget child;

  @override
  State<_AspectProbe> createState() => _AspectProbeState();
}

class _AspectProbeState extends State<_AspectProbe> {
  Size? _reported;

  @override
  void initState() {
    super.initState();
    _report();
  }

  @override
  void didUpdateWidget(_AspectProbe oldWidget) {
    super.didUpdateWidget(oldWidget);
    _report();
  }

  void _report() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final root = context.findRenderObject();
      final picture = root == null ? null : _renderImageIn(root)?.image;
      if (picture == null) return;
      final size = Size(picture.width.toDouble(), picture.height.toDouble());
      if (size == _reported) return;
      _reported = size;
      widget.onAspect(size.width / size.height);
    });
  }

  RenderImage? _renderImageIn(RenderObject root) {
    if (root is RenderImage) return root;
    RenderImage? found;
    root.visitChildren((child) => found ??= _renderImageIn(child));
    return found;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// How far from its target a settle may rest and still count as ended.
const double _restTolerance = 1;

/// The seconds of its own speed a released drag is thought to travel on.
const double _flingProjection = 0.15;
