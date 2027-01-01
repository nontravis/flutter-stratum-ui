import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble, kIsWeb;
import 'package:flutter/gestures.dart'
    show
        DeviceGestureSettings,
        GestureBinding,
        PointerDeviceKind,
        PointerDownEvent,
        PointerEvent,
        PointerPanZoomStartEvent,
        PointerScrollEvent,
        PointerSignalEvent,
        kPrimaryButton,
        kTouchSlop;
import 'package:flutter/rendering.dart'
    show BoxHitTestEntry, BoxHitTestResult, RenderProxyBox;
import 'package:flutter/services.dart'
    show HardwareKeyboard, LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_gate.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/zoom_gestures.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_hand_off.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scrollbar.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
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

  /// The viewer's swipe, which takes a sideways drag at 1× and the part of one
  /// that a zoomed item's bound stops; null drops both.
  MediaViewerHandOff? handOff;

  /// The scroll of an item that scrolls, which the wheel and the Up and Down
  /// keys move before they pan; null for a picture.
  ScrollController? scroller;

  /// Whether a mouse press selects text, so its drag closes nothing.
  bool isSelecting = false;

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
  /// for. A scale nothing shows would keep every swipe from paging, so it goes.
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
    handOff?.land();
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
) => GuardedImage(picture, maxAnimatedSize: _detailBox(context));

/// Wraps [picture] to decode at up to the highest zoom's size over the
/// window, capped to a pixel budget, keeping the window's aspect ratio.
/// The decode is guarded as [mediaViewerGuardedImage] guards it.
ImageProvider mediaViewerDetailImage(
  BuildContext context,
  ImageProvider picture,
) {
  final box = _detailBox(context);
  return GuardedImage.around(
    picture is GuardedImage
        ? picture
        : mediaViewerGuardedImage(context, picture),
    resize: (inner) => ResizeImage(
      inner,
      width: box.width.toInt(),
      height: box.height.toInt(),
      policy: ResizeImagePolicy.fit,
    ),
  );
}

/// Draws [child] zoomable by double tap, pinch, drag, and wheel, within 1× to
/// 4×, and stretches a pinch past a limit with resistance.
///
/// The wheel zooms about the pointer with Ctrl or Cmd held, else pans a
/// zoomed item; at 1× it goes to the viewer's swipe above, and a part outside
/// this widget scrolls on its own.
///
/// A sideways drag at 1×, and the part of one that a zoomed item's bound
/// stops, goes on to the controller's [MediaViewerZoomController.handOff]; at
/// 1× a mostly vertical drag goes to the [MediaViewerDismiss] above. With no
/// controller, [child] stays at 1×, takes no zoom gesture, and leaves the wheel
/// to what lies above, in the same widgets as a zoomable one.
class MediaViewerZoom extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.child,
    this.handOff,
    this.scroller,
    this.onDoubleTap,
  });

  /// The transform this widget shows; null holds [child] at 1×.
  final MediaViewerZoomController? controller;

  /// The viewer's swipe while [controller] is null, as on the page a move heads
  /// to before it lands.
  final MediaViewerHandOff? handOff;

  /// The item to zoom; it fills the viewport.
  final Widget child;

  /// Runs when a double tap on the item toggles its zoom.
  final VoidCallback? onDoubleTap;

  /// The scroll of a [child] that scrolls; it takes the wheel, and the Up and
  /// Down keys, while it has room.
  final ScrollController? scroller;

  @override
  State<MediaViewerZoom> createState() => MediaViewerZoomState();
}

/// Gestures that no pan can pass, so only a pinch is left to win.
const _noPanSlop = DeviceGestureSettings(touchSlop: double.infinity);

/// The state of [MediaViewerZoom], which an item that scrolls asks about its
/// touches and its wheel.
class MediaViewerZoomState extends State<MediaViewerZoom> {
  final GlobalKey _doubleTapKey = GlobalKey();

  /// The 1× transform shown while no controller is set.
  final _idle = HeldTransformationController();

  double _panX = 0;

  /// Whether the pager takes what the zoomed item cannot pan of the drag now.
  bool _isHandingOff = false;

  /// Whether the viewer's swipe has taken the whole drag.
  bool _isTaken = false;

  /// The presses and trackpad pans on the item, by pointer.
  final Map<int, PointerEvent> _downs = {};

  /// The one pointer of the drag, a primary press or a trackpad's pan, that at
  /// 1× goes to the viewer's swipe or the dismiss drag; null for any other.
  int? _handOffPointer;

  /// Where that drag's travel counts from; null until its first move when a
  /// pinch left one finger on the item.
  Offset? _dragOrigin;

  /// Whether a pinch ended with fingers left, so the next start is a regrip.
  bool _isRegrip = false;

  /// The mouse press of the drag, while it may still be a click.
  PointerDownEvent? _click;

  /// Whether the last mouse press stands on a control of the item.
  bool _isOnControl = false;

  /// Takes the mouse drag that starts on a control, in place of the viewer's
  /// own, which would claim it before the control has its click.
  late final _controlDrag =
      ClickScaleGestureRecognizer(
          debugOwner: this,
          supportedDevices: const {PointerDeviceKind.mouse},
        )
        ..isOnControl = ((_) => true)
        ..onStart = _onStart
        ..onUpdate = _onControlUpdate
        ..onEnd = _onEnd;

  /// Whether that drag moves mostly along x; null until it has moved.
  bool? _isAlongX;

  /// Takes the drag of a zoomed item from a page around the viewer: at half the
  /// slop it wins over that page's scroll, which `InteractiveViewer`'s own
  /// recognizer loses to.
  late final _pageDrag =
      ClickScaleGestureRecognizer(
          debugOwner: this,
          supportedDevices: const {
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.invertedStylus,
            PointerDeviceKind.trackpad,
          },
        )
        ..onStart = _onStart
        ..onUpdate = _onPageDragUpdate
        ..onEnd = _onEnd;

  /// The dismiss drag that takes the drag now, else null.
  MediaViewerDismissState? _dismissing;

  /// Whether the dismiss drag was looked up for this drag, found or not.
  bool _hasLookedUpDismiss = false;

  /// The controller; read only where [_isActive] holds.
  MediaViewerZoomController get _zoom => widget.controller!;

  bool get _isActive => widget.controller != null;

  HeldTransformationController get _transformation =>
      widget.controller?.transformation ?? _idle;

  /// The swipe this widget's drags go to.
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
    _controlDrag.dispose();
    _pageDrag.dispose();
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
    // The release moves what the controls name, which no build or unmount may
    // rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) => pager?.release(0));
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
        final media = MediaQuery.of(context);
        return _WheelGuard(
          controller: _transformation,
          holdsTrackpad: widget.scroller != null,
          child: Listener(
            onPointerDown: _onPointerDown,
            onPointerUp: _onPointerEnd,
            onPointerCancel: _onPointerCancel,
            onPointerPanZoomStart: _onPanStart,
            onPointerPanZoomEnd: _onPointerEnd,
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
              child: PressGate(
                isShut: (press) =>
                    press.kind == PointerDeviceKind.mouse &&
                    _keepsClick(press.position),
                // In a page, `InteractiveViewer` would win a finger that moves
                // far at once from the page's scroll, and move nothing at 1x.
                child: MediaQuery(
                  data: _isInPage
                      ? media.copyWith(gestureSettings: _noPanSlop)
                      : media,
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
                    child: MediaQuery(
                      data: media,
                      child: ClickWatch(
                        onPress: ({required isOnControl}) =>
                            _isOnControl = isOnControl,
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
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
    if (_keepsClick(event.position)) {
      _controlDrag.addPointer(event);
    } else if (_isZoomedInPage) {
      _pageDrag
        ..gestureSettings = _halfSlop
        ..addPointer(event);
    }
  }

  /// Whether the item stands in a page; one that scrolls by itself already
  /// takes its own fingers.
  bool get _isInPage =>
      widget.scroller == null && !(_pager?.standsAlone ?? true);

  bool get _isZoomedInPage => _isActive && _zoom.isZoomed && _isInPage;

  DeviceGestureSettings get _halfSlop => DeviceGestureSettings(
    touchSlop:
        (MediaQuery.maybeGestureSettingsOf(context)?.touchSlop ?? kTouchSlop) /
        2,
  );

  /// Whether the mouse press at [position] stands on what takes a click: a
  /// control of the item, or the scrollbar over it.
  bool _keepsClick(Offset position) =>
      _isOnControl || MediaViewerScrollbar.isAt(context, position);

  void _onPanStart(PointerPanZoomStartEvent event) {
    _downs[event.pointer] = event;
    if (!_isZoomedInPage) return;
    _pageDrag
      ..gestureSettings = _halfSlop
      ..addPointerPanZoom(event);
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
    if (_isTaken) return;
    _click = clickAt(details.focalPoint, _click);
    // A press that may still be a click moves nothing at 1x.
    if (_click != null && !(_isActive && _zoom.isZoomed)) return;
    if (!_isActive) {
      _passToPager(details);
      if (!_isTaken) _passToDismiss(details);
      return;
    }
    if (_zoom.transformation.held || _zoom.transformation.isViewerMuted) return;
    _passToPager(details);
    if (_isTaken) return;
    _passToDismiss(details);
    _zoom.updatePinch(details.scale, details.localFocalPoint);
  }

  /// Pans a zoomed item down and up, as the viewer's own drag does, and leaves
  /// the rest to [_onUpdate].
  void _onControlUpdate(ScaleUpdateDetails details) {
    if (_isActive) _zoom.panBy(Offset(0, details.focalPointDelta.dy));
    _onUpdate(details);
  }

  /// Pans both ways, as `InteractiveViewer` does not see this drag.
  void _onPageDragUpdate(ScaleUpdateDetails details) {
    // One finger's sideways travel goes through the hand-off to the pager.
    if (details.pointerCount > 1) {
      _zoom.panBy(Offset(details.focalPointDelta.dx, 0));
    }
    _onControlUpdate(details);
  }

  void _onEnd(ScaleEndDetails details) {
    // The swipe hears a lone finger lift by itself; a second one ends it here.
    if (_isHandingOff || (_isTaken && details.pointerCount > 0)) {
      _pager?.release(details.velocity.pixelsPerSecond.dx);
    }
    _isHandingOff = false;
    _isTaken = false;
    _click = null;
    _endDismiss(details);
    if (!_isActive) return;
    _isRegrip = details.pointerCount > 0;
    if (_zoom.transformation.held) return;
    _zoom.endPinch();
  }

  /// Hands a one-pointer sideways drag at 1× over to the viewer's swipe, and
  /// splits one of a zoomed item: the item pans first, the rest goes to the
  /// pager, and a pager off its page takes the drag first. The item's place is
  /// set here, as `InteractiveViewer` keeps its anchor under the finger.
  ///
  /// At 1× only a primary press or a trackpad that moves mostly along x hands
  /// over. The item's own recognizer wins such a drag when its first move is
  /// long, before the swipe's hears it.
  void _passToPager(ScaleUpdateDetails details) {
    final pager = _pager;
    if (pager == null || !_isLone(details.pointerCount) || details.scale != 1) {
      return;
    }
    final keepsDrag = _isActive && _zoom.isZoomed && !pager.isLeaving;
    if (!keepsDrag && !_isHandingOff) {
      final moved = _dragTravel(details);
      if (moved == null || _dragAxis(moved) != Axis.horizontal) return;
      _isTaken = true;
      pager.take(_handOffPointer!, from: _dragOrigin);
      return;
    }
    // A trackpad pan of a zoomed item stops at its bound.
    if (details.pointerCount != 1) return;
    final dx = details.focalPointDelta.dx;
    _isHandingOff = true;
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
    final isZoomed = _isActive && _zoom.isZoomed;
    if (details.pointerCount != 1 || details.scale != 1 || isZoomed) return;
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
  /// is a primary press or a trackpad's pan. After a pinch the drag counts from
  /// the finger left, not from its first press.
  void _startPaging(ScaleStartDetails details) {
    final press = _downs.length == 1 ? _downs.values.single : null;
    final isPrimary =
        press is PointerPanZoomStartEvent ||
        (press?.buttons ?? 0) & kPrimaryButton != 0;
    _handOffPointer = _isLone(details.pointerCount) && isPrimary
        ? press?.pointer
        : null;
    _dragOrigin = _isRegrip ? null : press?.position;
    final isMouse = press?.kind == PointerDeviceKind.mouse;
    _click = null;
    if (_handOffPointer case final pointer? when isMouse) {
      _click = press is PointerDownEvent ? press : null;
      _pager?.takePress(pointer);
    }
    _isRegrip = false;
    _isAlongX = null;
    _hasLookedUpDismiss = false;
  }

  /// Whether a gesture of [pointerCount] pointers is one finger or one trackpad
  /// pan, which counts as two.
  bool _isLone(int pointerCount) =>
      pointerCount == 1 ||
      _downs.values.singleOrNull is PointerPanZoomStartEvent;

  /// How far the drag has moved from its origin; null for a drag that is no
  /// hand-off press or has not moved.
  Offset? _dragTravel(ScaleUpdateDetails details) {
    if (_handOffPointer == null) return null;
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

  /// Zooms or pans by the wheel; at 1× the wheel goes to the item's own scroll,
  /// which registers by itself, or to the viewer's swipe above.
  void _onSignal(PointerSignalEvent event) {
    if (!_isActive || event is! PointerScrollEvent) return;
    final pager = _pager;
    final isZoomKeyDown = _isZoomKeyDown;
    final isSideways = pager?.isSideways(event) ?? false;
    // A scrolling item takes the wheel itself, and that burst never pages.
    final isScrolling =
        !isZoomKeyDown &&
        _zoom.canScrollBy(event.scrollDelta.dy) &&
        (_zoom.isZoomed || !isSideways);
    if (isScrolling) {
      pager?.hold(event);
      // The scroll uses only the vertical part.
      _zoom.panBy(Offset(-event.scrollDelta.dx, 0));
      return;
    }
    final keepsWheel = _zoom.isZoomed && !(pager?.isLeaving ?? false);
    if (!isZoomKeyDown && !keepsWheel) return;
    pager?.hold(event);
    final before = _zoom.transformation.value.getTranslation();
    _zoomOrPan(event, isZoomKeyDown: isZoomKeyDown);
    // A mouse wheel that can pan no further scrolls the page around the viewer.
    final isAtBound =
        !isZoomKeyDown &&
        event.kind != PointerDeviceKind.trackpad &&
        _zoom.transformation.value.getTranslation() == before;
    if (isAtBound && !(pager?.standsAlone ?? true)) return;
    GestureBinding.instance.pointerSignalResolver.register(event, _swallow);
  }

  static bool get _isZoomKeyDown {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isControlPressed || keyboard.isMetaPressed;
  }

  /// Keeps the wheel [event] over a scrolling item from the item's own scroll,
  /// which would else hear it first, when the event zooms or pages.
  void claimWheel(PointerScrollEvent event) {
    final pager = _pager;
    if (!_isActive) {
      // A page that a run of flicks passes on its way neither scrolls by them
      // nor zooms.
      if (pager != null && (_isZoomKeyDown || pager.isSideways(event))) {
        pager.claim(event);
      }
      return;
    }
    if (_isZoomKeyDown) {
      GestureBinding.instance.pointerSignalResolver.register(event, _swallow);
    } else if (pager != null && !_zoom.isZoomed && pager.isSideways(event)) {
      pager.claim(event);
    }
  }

  /// Turns a [global] position into one on the viewport, whatever its zoom.
  Offset toViewport(Offset global) =>
      (context.findRenderObject()! as RenderBox).globalToLocal(global);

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

  /// Takes a wheel event that zooms or pans, so nothing above pages by it.
  void _swallow(PointerSignalEvent event) {
    if (event is PointerScrollEvent) event.respond(allowPlatformDefault: false);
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
