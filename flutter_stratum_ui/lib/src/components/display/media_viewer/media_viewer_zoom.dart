import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble, kIsWeb;
import 'package:flutter/gestures.dart'
    show
        GestureBinding,
        PointerDeviceKind,
        PointerDownEvent,
        PointerEvent,
        PointerScrollEvent,
        PointerSignalEvent,
        kPrimaryButton;
import 'package:flutter/rendering.dart'
    show BoxHitTestEntry, BoxHitTestResult, RenderProxyBox;
import 'package:flutter/services.dart'
    show HardwareKeyboard, LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/utility/zoom_gestures.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_guarded_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Zooms and pans the viewer's current item: it owns the transform, eases it
/// on the theme's motion, and holds it between 1× and 4× at rest.
///
/// One controller serves the viewer; it drives only the item shown, and
/// [reset] returns that item to 1× when the page changes.
class MediaViewerZoomController extends ChangeNotifier {
  new({required TickerProvider vsync})
    : _ease = AnimationController(vsync: vsync) {
    _ease.addListener(_onEase);
    transformation.addListener(notifyListeners);
  }

  /// The lowest scale an item rests at.
  static const double minScale = 1;

  /// The highest scale an item rests at.
  static const double maxScale = 4;

  /// The scale a double tap zooms in to.
  static const double doubleTapScale = 3;

  /// The scale change of one zoom in or zoom out step.
  static const double step = 0.5;

  /// The distance one arrow key press pans.
  static const double panStep = 64;

  /// How far a scale past a limit follows the pinch.
  static const double _resistance = 0.35;

  /// The scale change of a wheel notch; `InteractiveViewer`'s own divisor.
  static const double _wheelDivisor = 200;

  /// How far over a limit the scale may sit and still count as at it.
  static const double _tolerance = 1e-6;

  /// The transform the viewer shows; the item's `InteractiveViewer` reads it.
  final transformation = HeldTransformationController();

  final AnimationController _ease;

  /// The viewport's size, set by the zoom widget on layout.
  Size viewport = Size.zero;

  /// Takes the horizontal drag the item's bound stops; null drops it.
  MediaViewerHandOff? handOff;

  /// The scroll of an item that scrolls, which the wheel and the Up and Down
  /// keys move before they pan; null for a picture.
  ScrollController? scroller;

  /// The room an item's own scrollbar takes at the end side.
  final sideRoom = MediaViewerItemWidth();

  /// The width of the centered column an item that scrolls draws in at 1×.
  final columnWidth = MediaViewerItemWidth();

  /// Whether a mouse press selects text, so its drag closes nothing.
  bool isSelecting = false;

  /// Pages the viewer by the wheel at 1×, through [handOff] for a trackpad.
  late final wheel = MediaViewerWheel(handOff: () => handOff);

  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;

  double _easeFrom = 1;
  double _easeTo = 1;
  Offset? _easeFocal;

  double _pinchStart = 1;
  Offset _pinchFocal = Offset.zero;

  /// The scale shown now.
  double get scale => transformation.value.getMaxScaleOnAxis();

  /// The widget that shows the transform now; null while the item in view
  /// holds at 1×, as a page with nothing to look closer at does.
  Object? _shownBy;
  bool _isDisposed = false;

  /// Lets [item] show the transform, so a zoom has something to change.
  void attach(Object item) {
    _shownBy = item;
    _tellAfterFrame();
  }

  /// Takes the transform back from [item], unless another one shows it since.
  void detach(Object item) {
    if (!identical(_shownBy, item)) return;
    _shownBy = null;
    _tellAfterFrame();
  }

  /// A listener rebuilds, which a build or an unmount under way may not ask
  /// for. A scale nothing shows would keep the pager locked, so it goes.
  void _tellAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_isDisposed) return;
    if (_shownBy == null) reset(animate: false);
    notifyListeners();
  });

  /// Whether a zoom in step still changes the scale.
  bool get canZoomIn => _shownBy != null && _pending < maxScale - _tolerance;

  /// Whether a zoom out step still changes the scale.
  bool get canZoomOut => _shownBy != null && _pending > minScale + _tolerance;

  /// Whether the item is zoomed above 1×.
  bool get isZoomed => scale > minScale + _tolerance;

  /// The scale the item rests at, or eases to.
  double get _pending => _ease.isAnimating ? _easeTo : scale;

  /// Sets how the next ease runs; a zero [duration] jumps.
  void useMotion({required Duration duration, required Curve curve}) {
    _duration = duration;
    _curve = curve;
  }

  /// Zooms in one step about the viewport's centre, at most to 4×.
  void zoomIn() => _stepBy(step);

  /// Zooms out one step about the viewport's centre, at least to 1×.
  void zoomOut() => _stepBy(-step);

  /// Returns the item to 1×; [animate] false jumps, as a page change does.
  void reset({bool animate = true}) {
    if (animate) {
      _animateTo(minScale);
      return;
    }
    _ease.stop();
    transformation.zoom(Matrix4.identity());
  }

  /// Zooms an item at 1× to 3× about [focal], and any other scale back to 1×.
  void toggleAt(Offset focal) {
    _animateTo(isZoomed ? minScale : doubleTapScale, focal: focal);
  }

  /// Zooms by [factor] about [focal], held between 1× and 4×, at once.
  void zoomBy(double factor, Offset focal) {
    _ease.stop();
    final target = clampDouble(scale * factor, minScale, maxScale);
    _zoomTo(target, focal);
  }

  /// Zooms by one wheel notch of [scrollDeltaY] about [focal].
  void zoomByWheel(double scrollDeltaY, Offset focal) {
    zoomBy(math.exp(-scrollDeltaY / _wheelDivisor), focal);
  }

  /// Moves the item by [delta] as a drag does, within its bounds.
  void panBy(Offset delta) {
    if (!isZoomed) return;
    _ease.stop();
    final matrix = transformation.value.clone();
    final translation = matrix.getTranslation();
    matrix.setTranslationRaw(
      translation.x + delta.dx,
      translation.y + delta.dy,
      0,
    );
    transformation.zoom(_bounded(matrix));
  }

  /// Whether [scroller] still has room toward [delta], positive toward its end.
  bool canScrollBy(double delta) {
    final scroller = this.scroller;
    if (scroller == null || !scroller.hasClients || delta == 0) return false;
    final position = scroller.position;
    return delta < 0
        ? position.pixels > position.minScrollExtent
        : position.pixels < position.maxScrollExtent;
  }

  /// Scrolls [scroller] by [delta], within its ends.
  void scrollBy(double delta) {
    if (!canScrollBy(delta)) return;
    final position = scroller!.position;
    position.jumpTo(
      clampDouble(
        position.pixels + delta,
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  /// Notes the scale a pinch starts from and stops a running ease.
  void startGesture() {
    _ease.stop();
    _pinchStart = scale;
  }

  /// Stretches the scale the pinch just set past a limit, with resistance.
  void updatePinch(double gestureScale, Offset focal) {
    _pinchFocal = focal;
    final raw = _pinchStart * gestureScale;
    final shown = _stretched(raw);
    if ((shown - scale).abs() > _tolerance) _zoomTo(shown, focal);
  }

  /// Eases a scale past a limit back to it about the last pinch centre.
  void endPinch() {
    if (_ease.isAnimating) return;
    final limit = clampDouble(scale, minScale, maxScale);
    if ((limit - scale).abs() > _tolerance) {
      _animateTo(limit, focal: _pinchFocal);
    }
  }

  /// Pulls the item back inside the bounds of the current viewport.
  void rebound() {
    if (viewport.isEmpty) return;
    transformation.zoom(_bounded(transformation.value));
  }

  @override
  void dispose() {
    _isDisposed = true;
    _ease.dispose();
    wheel.dispose();
    sideRoom.dispose();
    columnWidth.dispose();
    transformation
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }

  double _stretched(double raw) {
    if (raw > maxScale) return maxScale + (raw - maxScale) * _resistance;
    if (raw < minScale) return minScale - (minScale - raw) * _resistance;
    return raw;
  }

  void _stepBy(double change) {
    if (_shownBy == null) return;
    final target = clampDouble(_pending + change, minScale, maxScale);
    if ((target - _pending).abs() < _tolerance) return;
    _animateTo(target);
  }

  void _animateTo(double target, {Offset? focal}) {
    _ease.stop();
    if (_duration == Duration.zero) {
      _zoomTo(target, focal);
      return;
    }
    _easeFrom = scale;
    _easeTo = target;
    _easeFocal = focal;
    _ease.duration = _duration;
    _ease.forward(from: 0);
  }

  void _onEase() {
    final t = _curve.transform(_ease.value);
    _zoomTo(_easeFrom + (_easeTo - _easeFrom) * t, _easeFocal);
  }

  /// Sets the scale to [target] about [focal], else the viewport's centre, so
  /// the point there stays in place as far as the bounds allow.
  void _zoomTo(double target, Offset? focal) {
    if (viewport.isEmpty) return;
    final center = focal ?? viewport.center(Offset.zero);
    final matrix = transformation.value;
    final ratio = target / matrix.getMaxScaleOnAxis();
    final translation = matrix.getTranslation();
    final next = Matrix4.diagonal3Values(target, target, target)
      ..setTranslationRaw(
        center.dx + (translation.x - center.dx) * ratio,
        center.dy + (translation.y - center.dy) * ratio,
        0,
      );
    transformation.zoom(_bounded(next));
  }

  /// Keeps the item's content from crossing the viewport's edge.
  Matrix4 _bounded(Matrix4 matrix) {
    final s = matrix.getMaxScaleOnAxis();
    final translation = matrix.getTranslation();
    return matrix.clone()..setTranslationRaw(
      _clampAxis(translation.x, viewport.width, s),
      _clampAxis(translation.y, viewport.height, s),
      0,
    );
  }

  double _clampAxis(double value, double extent, double scale) {
    final bound = extent * (1 - scale);
    return bound <= 0
        ? clampDouble(value, bound, 0)
        : clampDouble(value, 0, bound);
  }
}

/// Takes, as the drag of the pager beside the item, the part of a horizontal
/// drag that a zoomed item cannot pan at a bound, and a trackpad's swipe.
abstract interface class MediaViewerHandOff {
  /// Whether the pager sits off its page, so the whole drag moves it back.
  bool get isDisplaced;

  /// Moves the pager by [dx], the drag's horizontal distance on the screen,
  /// and returns the part of [dx] it did not use, as the pager never crosses
  /// its page back to the far side, its first and last page, or the page
  /// beside it.
  double drag(double dx);

  /// Settles the pager, as the drag ends at [velocityX] logical px per second.
  ///
  /// A [commitDistance] in logical px replaces the drag rule's third of the
  /// width: the page moves once the drag has gone that far and its last move
  /// went the same way.
  Future<void> release(double velocityX, {double? commitDistance});
}

/// The most pixels a picture decodes at for the zoom, about 64 MB as RGBA.
const int _detailPixelBudget = 16 * 1000 * 1000;

/// The size, in whole device pixels, the highest zoom needs over the window,
/// capped to a pixel budget, keeping the window's aspect ratio.
Size _detailBox(BuildContext context) {
  final zoomed =
      MediaQuery.sizeOf(context) *
      MediaQuery.devicePixelRatioOf(context) *
      MediaViewerZoomController.maxScale;
  final fit = math.min(
    1.0,
    math.sqrt(_detailPixelBudget / (zoomed.width * zoomed.height)),
  );
  final box = zoomed * fit;
  return fit < 1
      ? Size(box.width.floorToDouble(), box.height.floorToDouble())
      : Size(box.width.ceilToDouble(), box.height.ceilToDouble());
}

/// Guards the decode of [picture] against a header that declares a huge
/// picture, and refuses a picture of more than one frame bigger than the
/// size the zoom range needs.
ImageProvider mediaViewerGuardedImage(
  BuildContext context,
  ImageProvider picture,
) => MediaViewerGuardedImage(picture, maxAnimatedSize: _detailBox(context));

/// Wraps [picture] to decode at up to the highest zoom's size over the
/// window, capped to a pixel budget, keeping the window's aspect ratio.
/// The decode is guarded as [mediaViewerGuardedImage] guards it.
ImageProvider mediaViewerDetailImage(
  BuildContext context,
  ImageProvider picture,
) {
  final box = _detailBox(context);
  return ResizeImage(
    picture is MediaViewerGuardedImage
        ? picture
        : mediaViewerGuardedImage(context, picture),
    width: box.width.toInt(),
    height: box.height.toInt(),
    policy: ResizeImagePolicy.fit,
  );
}

/// Draws [child] zoomable by double tap, pinch, drag, and wheel, within 1× to
/// 4×, and stretches a pinch past a limit with resistance.
///
/// The wheel zooms about the pointer with Ctrl or Cmd held, else pans a
/// zoomed item; at 1× the controller's [MediaViewerZoomController.wheel]
/// pages by it, and a part outside this widget scrolls on its own.
///
/// A horizontal drag that the item's bound stops goes on to the controller's
/// [MediaViewerZoomController.handOff]; at 1× a mostly vertical drag goes to
/// the [MediaViewerDismiss] above. With no controller, [child] stays at
/// 1× and takes no zoom gesture, in the same widgets as a zoomable one.
class MediaViewerZoom extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.child,
    this.handOff,
    this.scroller,
    this.onDoubleTap,
    this.onWheelStep,
  });

  /// The transform this widget shows; null holds [child] at 1×.
  final MediaViewerZoomController? controller;

  /// The pager a horizontal drag goes to while [controller] is null, as on
  /// the page a move heads to before it lands.
  final MediaViewerHandOff? handOff;

  /// The item to zoom; it fills the viewport.
  final Widget child;

  /// Runs when a double tap on the item toggles its zoom.
  final VoidCallback? onDoubleTap;

  /// The scroll of a [child] that scrolls; it takes the wheel, and the Up and
  /// Down keys, while it has room.
  final ScrollController? scroller;

  /// Runs when a mouse wheel burst at 1× with no Ctrl or Cmd held travels far
  /// enough to page, with 1 for the next item and -1 for the previous one in
  /// reading direction; null leaves every wheel at 1× to the scroll view
  /// above.
  final ValueChanged<int>? onWheelStep;

  @override
  State<MediaViewerZoom> createState() => MediaViewerZoomState();
}

/// The state of [MediaViewerZoom], which an item that scrolls asks about its
/// touches and its wheel.
class MediaViewerZoomState extends State<MediaViewerZoom> {
  final GlobalKey _doubleTapKey = GlobalKey();

  /// The 1× transform shown while no controller is set.
  final _idle = HeldTransformationController();

  double _panX = 0;
  bool _isHandingOff = false;
  final Map<int, PointerDownEvent> _downs = {};

  /// Whether the drag is a primary one-pointer press that at 1× goes to the
  /// pager or the dismiss drag.
  bool _isHandOffPress = false;

  /// Where that drag's travel counts from; null until its first move when a
  /// pinch left one finger on the item.
  Offset? _dragOrigin;

  /// Whether a pinch ended with fingers left, so the next start is a regrip.
  bool _isRegrip = false;

  /// Whether that drag moves mostly along x; null until it has moved.
  bool? _isAlongX;

  /// The dismiss drag that takes the drag now, else null.
  MediaViewerDismissState? _dismissing;

  /// Whether the dismiss drag was looked up for this drag, found or not.
  bool _hasLookedUpDismiss = false;

  bool _isRtl = false;

  /// The axis of the wheel burst over a scrolling item, and its last event.
  Axis _wheelAxis = Axis.vertical;
  Duration? _wheelAt;

  /// The controller; read only where [_isActive] holds.
  MediaViewerZoomController get _zoom => widget.controller!;

  bool get _isActive => widget.controller != null;

  HeldTransformationController get _transformation =>
      widget.controller?.transformation ?? _idle;

  /// The pager this widget's drags go to.
  MediaViewerHandOff? get _pager => _isActive ? _zoom.handOff : widget.handOff;

  @override
  void initState() {
    super.initState();
    widget.controller
      ?..scroller = widget.scroller
      ..attach(this);
  }

  /// Takes back the scroll [from] lent its controller, unless another item
  /// has lent one since.
  void _dropScroller(MediaViewerZoom from) {
    final controller = from.controller;
    if (controller != null && identical(controller.scroller, from.scroller)) {
      controller.scroller = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isRtl = Directionality.of(context) == TextDirection.rtl;
    _useMotion();
  }

  @override
  void didUpdateWidget(MediaViewerZoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.scroller != widget.scroller) {
      _dropScroller(oldWidget);
      widget.controller?.scroller = widget.scroller;
    }
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller?.detach(this);
    widget.controller?.attach(this);
    _endDrags(oldWidget.controller?.handOff ?? oldWidget.handOff);
    _hasLookedUpDismiss = false;
    _useMotion();
  }

  @override
  void dispose() {
    _dropScroller(widget);
    widget.controller?.detach(this);
    _endDrags(_pager);
    _idle.dispose();
    super.dispose();
  }

  /// Ends the dismiss drag and the hand-off drag to [pager], as a release
  /// that closes nothing and flings nothing, since the item leaves its page.
  void _endDrags(MediaViewerHandOff? pager) {
    _dismissing?.cancel();
    _dismissing = null;
    if (!_isHandingOff) return;
    _isHandingOff = false;
    if (pager != null) unawaited(pager.release(0));
  }

  void _useMotion() {
    final level = StratumTheme.of(context).animation.normal;
    widget.controller?.useMotion(
      duration: context.reducesMotion ? Duration.zero : durationOf(level),
      curve: curveOf(level),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _setViewport(constraints.biggest);
        return _WheelGuard(
          controller: _transformation,
          holdsTrackpad: widget.scroller != null,
          child: Listener(
            onPointerDown: _onPointerDown,
            onPointerUp: _onPointerEnd,
            onPointerCancel: _onPointerCancel,
            onPointerSignal: _onSignal,
            child: DoubleTapListener(
              key: _doubleTapKey,
              kinds: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
                PointerDeviceKind.mouse,
              },
              onDoubleTap: _onDoubleTap,
              child: InteractiveViewer(
                transformationController: _transformation,
                panEnabled: _isActive,
                scaleEnabled: _isActive,
                boundaryMargin: EdgeInsets.zero,
                minScale: MediaViewerZoomController.minScale / 2,
                maxScale: MediaViewerZoomController.maxScale * 2,
                onInteractionStart: _onStart,
                onInteractionUpdate: _onUpdate,
                onInteractionEnd: _onEnd,
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );
  }

  /// Re-bounds a zoomed item after its viewport resized; the transform may
  /// not change during layout, so it waits for the frame's end.
  void _setViewport(Size size) {
    if (!_isActive) return;
    final old = _zoom.viewport;
    _zoom.viewport = size;
    if (old.isEmpty || old == size) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _zoom.rebound();
    });
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_downs.isEmpty) _isRegrip = false;
    _downs[event.pointer] = event;
  }

  void _onPointerEnd(PointerEvent event) => _downs.remove(event.pointer);

  void _onPointerCancel(PointerEvent event) {
    _onPointerEnd(event);
    _dismissing?.cancel();
    _dismissing = null;
  }

  void _onDoubleTap(Offset focal) {
    if (!_isActive) return;
    _zoom.toggleAt(focal);
    widget.onDoubleTap?.call();
    _zoom.transformation.isViewerMuted = true;
  }

  void _onStart(ScaleStartDetails details) {
    _startPaging(details);
    if (!_isActive) return;
    _panX = _zoom.transformation.value.getTranslation().x;
    if (!_zoom.transformation.held) _zoom.startGesture();
    _zoom.transformation.isViewerMuted = false;
    final reader = _doubleTapKey.currentContext?.findRenderObject();
    if (reader is RenderDoubleTapListener &&
        reader.kinds.contains(details.kind)) {
      reader.viewerWonPointer();
    }
  }

  void _onUpdate(ScaleUpdateDetails details) {
    if (!_isActive) {
      _passToPager(details);
      return;
    }
    if (_zoom.transformation.held || _zoom.transformation.isViewerMuted) return;
    _passToPager(details);
    _passToDismiss(details);
    _zoom.updatePinch(details.scale, details.localFocalPoint);
  }

  void _onEnd(ScaleEndDetails details) {
    if (_isHandingOff) {
      _isHandingOff = false;
      final pager = _pager;
      if (pager != null) {
        unawaited(pager.release(details.velocity.pixelsPerSecond.dx));
      }
    }
    if (!_isActive) return;
    _isRegrip = details.pointerCount > 0;
    _endDismiss(details);
    if (_zoom.transformation.held) return;
    _zoom.endPinch();
  }

  /// Splits a one-pointer horizontal drag between the item and the pager: the
  /// item pans first, the rest goes to the pager, and a pager off its page
  /// takes the drag first. The item's place is set here, as `InteractiveViewer`
  /// keeps its anchor under the finger.
  ///
  /// At 1× only a primary press that moves mostly along x hands off, since the
  /// item's own recognizer wins such a drag before the pager's; the first
  /// hand-off carries the whole travel from the press, which the recognizer's
  /// slop kept from the updates. With no controller the whole drag goes to
  /// the pager.
  void _passToPager(ScaleUpdateDetails details) {
    final pager = _pager;
    if (pager == null || details.pointerCount != 1 || details.scale != 1) {
      return;
    }
    var dx = details.focalPointDelta.dx;
    final isZoomed = _isActive && _zoom.isZoomed;
    if (!isZoomed && !_isHandingOff) {
      final moved = _dragTravel(details);
      if (moved == null || _dragAxis(moved) != Axis.horizontal) return;
      dx = moved.dx;
    }
    _isHandingOff = true;
    if (!_isActive) {
      pager.drag(dx);
      return;
    }
    if (pager.isDisplaced) {
      _panTo(_panX + pager.drag(dx));
    } else {
      _panTo(_panX + dx);
      final rest = dx - (_panNow - _panX);
      if (rest.abs() > _handOffTolerance) pager.drag(rest);
    }
    _panX = _panNow;
  }

  /// Gives a one-pointer drag at 1× that moves mostly along y to the
  /// [MediaViewerDismiss] above, which closes by its own rule; the first move
  /// carries the whole travel from the press.
  void _passToDismiss(ScaleUpdateDetails details) {
    if (details.pointerCount != 1 || details.scale != 1 || _zoom.isZoomed) {
      return;
    }
    final moved = _dragTravel(details);
    if (moved == null || _dragAxis(moved) != Axis.vertical) return;
    var dy = details.focalPointDelta.dy;
    if (!_hasLookedUpDismiss) {
      _hasLookedUpDismiss = true;
      _dismissing = _grabDismiss();
      dy = moved.dy;
    }
    _dismissing?.dragBy(dy);
  }

  MediaViewerDismissState? _grabDismiss() {
    final dismiss = context.findAncestorStateOfType<MediaViewerDismissState>();
    return dismiss != null && dismiss.grab() ? dismiss : null;
  }

  /// Closes or settles the dismiss drag at the drag's end; a second finger
  /// landing ends the drag too, and that one only settles.
  void _endDismiss(ScaleEndDetails details) {
    final dismiss = _dismissing;
    _dismissing = null;
    if (details.pointerCount > 0) {
      dismiss?.cancel();
    } else {
      dismiss?.release(details.velocity.pixelsPerSecond.dy);
    }
  }

  /// Notes the press that starts a drag at 1×: the one pointer down, when it
  /// is a primary press and not a trackpad's. After a pinch the drag counts
  /// from the finger left, not from its first press.
  void _startPaging(ScaleStartDetails details) {
    final press = _downs.length == 1 ? _downs.values.single : null;
    final isPrimary = press != null && press.buttons & kPrimaryButton != 0;
    final isPointer =
        details.pointerCount == 1 && details.kind != PointerDeviceKind.trackpad;
    _isHandOffPress = isPointer && isPrimary;
    _dragOrigin = _isRegrip ? null : press?.position;
    _isRegrip = false;
    _isAlongX = null;
    _hasLookedUpDismiss = false;
  }

  /// How far the drag has moved from its origin; null for a drag that is no
  /// hand-off press or has not moved.
  Offset? _dragTravel(ScaleUpdateDetails details) {
    if (!_isHandOffPress) return null;
    final origin = _dragOrigin ??= details.focalPoint - details.focalPointDelta;
    final moved = details.focalPoint - origin;
    return moved == Offset.zero ? null : moved;
  }

  /// The axis of the drag's first [moved], held for the drag.
  Axis _dragAxis(Offset moved) {
    final isAlongX = _isAlongX ??= moved.dx.abs() > moved.dy.abs();
    return isAlongX ? Axis.horizontal : Axis.vertical;
  }

  double get _panNow => _zoom.transformation.value.getTranslation().x;

  /// Sets the item's horizontal place to [x], within its bounds.
  void _panTo(double x) => _zoom.panBy(Offset(x - _panNow, 0));

  void _onSignal(PointerSignalEvent event) {
    if (!_isActive || event is! PointerScrollEvent) return;
    final isZoomKeyDown =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    // A scrolling item takes the wheel itself, and that burst never pages.
    final isScrolling =
        !isZoomKeyDown &&
        _zoom.canScrollBy(event.scrollDelta.dy) &&
        !_isSidewaysPage(event);
    if (isScrolling) {
      _zoom.wheel.hold(event.timeStamp, event.scrollDelta);
      // The scroll uses only the vertical part.
      _zoom.panBy(Offset(-event.scrollDelta.dx, 0));
      return;
    }
    final isPaging = !isZoomKeyDown && !_zoom.isZoomed;
    if (!isPaging) {
      _zoom.wheel.hold(event.timeStamp, event.scrollDelta);
      _zoomOrPan(event, isZoomKeyDown: isZoomKeyDown);
    }
    if (widget.onWheelStep == null) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      isPaging ? _onBurstEvent : _swallow,
    );
  }

  /// Takes a wheel [event] over a scrolling item before the item's own scroll
  /// can, when the event zooms or pages.
  void claimWheel(PointerScrollEvent event) {
    if (!_isActive) return;
    final keyboard = HardwareKeyboard.instance;
    final isZoom = keyboard.isControlPressed || keyboard.isMetaPressed;
    if (!isZoom && !_isSidewaysPage(event)) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      isZoom ? _swallow : _onBurstEvent,
    );
  }

  /// Turns a [global] position into one on the viewport, whatever its zoom.
  Offset toViewport(Offset global) =>
      (context.findRenderObject()! as RenderBox).globalToLocal(global);

  /// Whether [event] belongs to a burst that began sideways at 1x, which pages
  /// whatever vertical travel it carries.
  bool _isSidewaysPage(PointerScrollEvent event) {
    final last = _wheelAt;
    _wheelAt = event.timeStamp;
    if (last == null || event.timeStamp - last > mediaViewerTrackpadLiftGap) {
      final delta = event.scrollDelta;
      _wheelAxis = delta.dx.abs() > delta.dy.abs()
          ? Axis.horizontal
          : Axis.vertical;
    }
    return _wheelAxis == Axis.horizontal && !_zoom.isZoomed;
  }

  /// Zooms about the pointer with [isZoomKeyDown], else pans; over an item
  /// that does not scroll, a trackpad scroll pans in `InteractiveViewer` on
  /// its own.
  void _zoomOrPan(PointerScrollEvent event, {required bool isZoomKeyDown}) {
    if (event.kind == PointerDeviceKind.trackpad && widget.scroller == null) {
      return;
    }
    if (isZoomKeyDown) {
      _zoom.zoomByWheel(event.scrollDelta.dy, event.localPosition);
    } else {
      _zoom.panBy(-event.scrollDelta);
    }
  }

  /// Takes a wheel event that zooms or pans so the page view never scrolls
  /// on it.
  void _swallow(PointerSignalEvent event) {
    if (event is PointerScrollEvent) event.respond(allowPlatformDefault: false);
  }

  /// Takes the wheel event so the page view never scrolls on it, and pages
  /// by it.
  void _onBurstEvent(PointerSignalEvent event) {
    final onStep = widget.onWheelStep;
    if (event is! PointerScrollEvent || onStep == null) return;
    event.respond(allowPlatformDefault: false);
    _zoom.wheel.page(event, isRtl: _isRtl, onStep: onStep);
  }
}

/// How far a drag may differ from the pan before the rest goes to the pager.
const double _handOffTolerance = 1e-3;

/// Binds the zoom and pan keys to [controller].
///
/// Ctrl or Cmd with plus, minus, or 0 zoom in, zoom out, or reset, unless
/// [isWeb], where they stay the browser's page zoom. Up and Down scroll an item
/// that scrolls; else the arrow keys pan above 1×, and at 1× bubble up.
class MediaViewerZoomKeys extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    this.isWeb = kIsWeb,
    required this.child,
  });

  /// The controller the keys drive.
  final MediaViewerZoomController controller;

  /// Whether the app runs on the web; a seam for tests.
  final bool isWeb;

  /// The viewer under the keys.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: {
        if (!isWeb) ..._zoomKeys,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): const _PanIntent(
          Offset(1, 0),
        ),
        const SingleActivator(LogicalKeyboardKey.arrowRight): const _PanIntent(
          Offset(-1, 0),
        ),
        const SingleActivator(LogicalKeyboardKey.arrowUp): const _PanIntent(
          Offset(0, 1),
        ),
        const SingleActivator(LogicalKeyboardKey.arrowDown): const _PanIntent(
          Offset(0, -1),
        ),
      },
      child: Actions(
        actions: {
          _ZoomIntent: CallbackAction<_ZoomIntent>(
            onInvoke: (intent) {
              switch (intent.kind) {
                case _ZoomKind.inward:
                  controller.zoomIn();
                case _ZoomKind.outward:
                  controller.zoomOut();
                case _ZoomKind.reset:
                  controller.reset();
              }
              return null;
            },
          ),
          _PanIntent: _PanAction(controller),
        },
        child: child,
      ),
    );
  }
}

enum _ZoomKind { inward, outward, reset }

class _ZoomIntent extends Intent {
  const new(this.kind);

  final _ZoomKind kind;
}

class _PanIntent extends Intent {
  const new(this.direction);

  /// The way the item moves, as a unit step.
  final Offset direction;
}

/// The scroll an arrow asks of a scrolling item: Up and Down, none sideways.
double _scrollOf(_PanIntent intent) =>
    -intent.direction.dy * MediaViewerZoomController.panStep;

/// Scrolls a scrolling item or pans a zoomed one, else lets the key bubble.
class _PanAction extends Action<_PanIntent> {
  new(this.controller);

  final MediaViewerZoomController controller;

  @override
  bool isEnabled(_PanIntent intent) =>
      controller.isZoomed || controller.canScrollBy(_scrollOf(intent));

  @override
  Object? invoke(_PanIntent intent) {
    final scroll = _scrollOf(intent);
    if (controller.canScrollBy(scroll)) {
      controller.scrollBy(scroll / controller.scale);
      return null;
    }
    controller.panBy(intent.direction * MediaViewerZoomController.panStep);
    return null;
  }
}

final Map<ShortcutActivator, Intent> _zoomKeys = {
  for (final (control, meta) in const [(true, false), (false, true)]) ...{
    for (final key in const [
      LogicalKeyboardKey.equal,
      LogicalKeyboardKey.add,
      LogicalKeyboardKey.numpadAdd,
    ]) ...{
      SingleActivator(key, control: control, meta: meta): const _ZoomIntent(
        _ZoomKind.inward,
      ),
      SingleActivator(key, control: control, meta: meta, shift: true):
          const _ZoomIntent(_ZoomKind.inward),
    },
    for (final key in const [
      LogicalKeyboardKey.minus,
      LogicalKeyboardKey.numpadSubtract,
    ])
      SingleActivator(key, control: control, meta: meta): const _ZoomIntent(
        _ZoomKind.outward,
      ),
    for (final key in const [
      LogicalKeyboardKey.digit0,
      LogicalKeyboardKey.numpad0,
    ])
      SingleActivator(key, control: control, meta: meta): const _ZoomIntent(
        _ZoomKind.reset,
      ),
  },
};

/// Holds the controller from just before `InteractiveViewer`'s own listener
/// sees a mouse wheel scroll until just after: `InteractiveViewer` turns every
/// such scroll into scale, and Flutter hands a pointer signal to every
/// hit-test entry in order, so no child can stop it.
class _WheelGuard extends SingleChildRenderObjectWidget {
  const new({
    required this.controller,
    required this.holdsTrackpad,
    required super.child,
  });

  final HeldTransformationController controller;

  /// Whether a trackpad scroll holds too, as over an item that scrolls by it.
  final bool holdsTrackpad;

  @override
  _RenderWheelGuard createRenderObject(BuildContext context) =>
      _RenderWheelGuard(controller, holdsTrackpad: holdsTrackpad);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWheelGuard renderObject,
  ) {
    renderObject
      ..controller = controller
      ..holdsTrackpad = holdsTrackpad;
  }
}

/// One of the guard's two hit-test entries: the [first] runs before every
/// entry of its subtree, the other after them.
final class _GuardEntry extends BoxHitTestEntry {
  new(super.target, super.localPosition, {required this.first});

  final bool first;
}

class _RenderWheelGuard extends RenderProxyBox {
  new(this.controller, {required this.holdsTrackpad});

  HeldTransformationController controller;
  bool holdsTrackpad;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    result.add(_GuardEntry(this, position, first: true));
    final hit = hitTestChildren(result, position: position);
    result.add(_GuardEntry(this, position, first: false));
    return hit;
  }

  /// A trackpad scroll pans in `InteractiveViewer`, so it holds only over an
  /// item that scrolls.
  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (entry is! _GuardEntry) return;
    if (event is! PointerScrollEvent) return;
    if (event.kind == PointerDeviceKind.trackpad && !holdsTrackpad) return;
    controller.held = entry.first;
  }
}
