import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble, kIsWeb;
import 'package:flutter/gestures.dart'
    show
        PointerDeviceKind,
        PointerEvent,
        PointerScrollEvent,
        PointerSignalEvent;
import 'package:flutter/rendering.dart'
    show BoxHitTestEntry, BoxHitTestResult, RenderProxyBox;
import 'package:flutter/services.dart'
    show HardwareKeyboard, LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/utility/zoom_gestures.dart';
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

  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;

  double _easeFrom = 1;
  double _easeTo = 1;
  Offset? _easeFocal;

  double _pinchStart = 1;
  Offset _pinchFocal = Offset.zero;

  /// The scale shown now.
  double get scale => transformation.value.getMaxScaleOnAxis();

  /// Whether a zoom in step still changes the scale.
  bool get canZoomIn => _pending < maxScale - _tolerance;

  /// Whether a zoom out step still changes the scale.
  bool get canZoomOut => _pending > minScale + _tolerance;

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

/// Takes the part of a horizontal drag that a zoomed item cannot pan at a
/// bound, as the drag of the pager beside it.
abstract interface class MediaViewerHandOff {
  /// Whether the pager sits off its page, so the whole drag moves it back.
  bool get isDisplaced;

  /// Moves the pager by [dx], the drag's horizontal distance on the screen,
  /// and returns the part of [dx] it did not use, as the pager never crosses
  /// its page back to the far side or its first and last page.
  double drag(double dx);

  /// Settles the pager, as the drag ends at [velocityX] logical px per second.
  Future<void> release(double velocityX);
}

/// Draws [child] zoomable by double tap, pinch, drag, and wheel, within 1× to
/// 4×, and stretches a pinch past a limit with resistance.
///
/// The wheel zooms about the pointer with Ctrl or Cmd held, else pans a
/// zoomed item; a part outside this widget scrolls on its own.
///
/// A horizontal drag that the item's bound stops goes on to the controller's
/// [MediaViewerZoomController.handOff]. With no controller, [child] stays at
/// 1× and takes no zoom gesture, in the same widgets as a zoomable one.
class MediaViewerZoom extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.child,
    this.onDoubleTap,
  });

  /// The transform this widget shows; null holds [child] at 1×.
  final MediaViewerZoomController? controller;

  /// The item to zoom; it fills the viewport.
  final Widget child;

  /// Runs when a double tap on the item toggles its zoom.
  final VoidCallback? onDoubleTap;

  @override
  State<MediaViewerZoom> createState() => _MediaViewerZoomState();
}

class _MediaViewerZoomState extends State<MediaViewerZoom> {
  final GlobalKey _doubleTapKey = GlobalKey();

  /// The 1× transform shown while no controller is set.
  final _idle = HeldTransformationController();

  double _panX = 0;
  bool _isHandingOff = false;

  /// The controller; read only where [_isActive] holds.
  MediaViewerZoomController get _zoom => widget.controller!;

  bool get _isActive => widget.controller != null;

  HeldTransformationController get _transformation =>
      widget.controller?.transformation ?? _idle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _useMotion();
  }

  @override
  void didUpdateWidget(MediaViewerZoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    _isHandingOff = false;
    _useMotion();
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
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
          child: Listener(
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

  void _onDoubleTap(Offset focal) {
    if (!_isActive) return;
    _zoom.toggleAt(focal);
    widget.onDoubleTap?.call();
    _zoom.transformation.isViewerMuted = true;
  }

  void _onStart(ScaleStartDetails details) {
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
    if (!_isActive) return;
    if (_zoom.transformation.held || _zoom.transformation.isViewerMuted) return;
    _passToPager(details);
    _zoom.updatePinch(details.scale, details.localFocalPoint);
  }

  void _onEnd(ScaleEndDetails details) {
    if (!_isActive) return;
    if (_isHandingOff) {
      _isHandingOff = false;
      final pager = _zoom.handOff;
      if (pager != null) {
        unawaited(pager.release(details.velocity.pixelsPerSecond.dx));
      }
    }
    if (_zoom.transformation.held) return;
    _zoom.endPinch();
  }

  /// Splits a one-finger horizontal drag between the item and the pager: the
  /// item pans first, the rest goes to the pager, and while the pager sits off
  /// its page it takes the drag first, so only what it cannot use pans the
  /// item.
  ///
  /// The item's horizontal place is set here at every update, since
  /// `InteractiveViewer` keeps its own anchor under the finger and so would
  /// move the item again by what the pager took.
  void _passToPager(ScaleUpdateDetails details) {
    final pager = _zoom.handOff;
    if (pager == null || details.pointerCount != 1 || details.scale != 1) {
      return;
    }
    if (!_zoom.isZoomed && !_isHandingOff) return;
    final dx = details.focalPointDelta.dx;
    if (pager.isDisplaced) {
      _panTo(_panX + pager.drag(dx));
    } else {
      _panTo(_panX + dx);
      final rest = dx - (_panNow - _panX);
      if (rest.abs() > _handOffTolerance) pager.drag(rest);
    }
    _isHandingOff = true;
    _panX = _panNow;
  }

  double get _panNow => _zoom.transformation.value.getTranslation().x;

  /// Sets the item's horizontal place to [x], within its bounds.
  void _panTo(double x) => _zoom.panBy(Offset(x - _panNow, 0));

  void _onSignal(PointerSignalEvent event) {
    if (!_isActive || event is! PointerScrollEvent) return;
    if (event.kind == PointerDeviceKind.trackpad) return;
    final isZoomKeyDown =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    if (isZoomKeyDown) {
      _zoom.zoomByWheel(event.scrollDelta.dy, event.localPosition);
    } else {
      _zoom.panBy(-event.scrollDelta);
    }
  }
}

/// How far a drag may differ from the pan before the rest goes to the pager.
const double _handOffTolerance = 1e-3;

/// Binds the zoom and pan keys to [controller].
///
/// Ctrl or Cmd with plus, minus, or 0 zoom in, zoom out, or reset, unless
/// [isWeb], where they stay the browser's page zoom. The arrow keys pan only
/// above 1×; at 1× the key bubbles to the pager.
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

/// Pans only a zoomed item, so a disabled one lets the key bubble.
class _PanAction extends Action<_PanIntent> {
  new(this.controller);

  final MediaViewerZoomController controller;

  @override
  bool isEnabled(_PanIntent intent) => controller.isZoomed;

  @override
  Object? invoke(_PanIntent intent) {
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
  const new({required this.controller, required super.child});

  final HeldTransformationController controller;

  @override
  _RenderWheelGuard createRenderObject(BuildContext context) =>
      _RenderWheelGuard(controller);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWheelGuard renderObject,
  ) {
    renderObject.controller = controller;
  }
}

/// One of the guard's two hit-test entries: the [first] runs before every
/// entry of its subtree, the other after them.
final class _GuardEntry extends BoxHitTestEntry {
  new(super.target, super.localPosition, {required this.first});

  final bool first;
}

class _RenderWheelGuard extends RenderProxyBox {
  new(this.controller);

  HeldTransformationController controller;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    result.add(_GuardEntry(this, position, first: true));
    final hit = hitTestChildren(result, position: position);
    result.add(_GuardEntry(this, position, first: false));
    return hit;
  }

  /// A trackpad scroll pans in `InteractiveViewer`, so only a mouse wheel
  /// scroll holds.
  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (entry is! _GuardEntry) return;
    if (event is! PointerScrollEvent) return;
    if (event.kind == PointerDeviceKind.trackpad) return;
    controller.held = entry.first;
  }
}
