/// @docImport 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
library;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show BoxHitTestEntry, BoxHitTestResult, RenderProxyBox;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/utility/press_gate.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/zoom_gestures.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';

/// Lets the EndUser pinch to zoom a web app between [minScale] and
/// [maxScale], pan it, and see it clipped to this widget's bounds; on
/// Android, iOS, macOS, Windows, and Linux it builds [child] alone.
///
/// - A touch or stylus double tap on a spot where nothing inside [child]
///   takes a tap, a gesture detector or a control such as a slider, zooms
///   in to twice [minScale], at most [maxScale], about the tapped point, or
///   back out to [minScale] from any zoomed scale; the zoom eases over the
///   theme's default motion and jumps under reduced motion, like the limit
///   ease below. Only the innermost of nested web zooms acts.
/// - A tap handler above this widget, such as a keyboard-dismiss
///   `GestureDetector` or a page-wide `SelectionArea`, still gets each tap.
///   It never blocks the zoom on a spot where only a scroll view, or nothing,
///   lies inside [child]: a scroll view's drag takes no tap. Over a tap
///   target inside [child], such as a button, it keeps the tap and the zoom
///   stays. Under any gesture detector above this widget, such as that
///   handler, a scroll view around the zoom, or an outer web zoom, a control
///   that adds its own recognizer, such as a slider, no longer blocks the
///   zoom.
/// - A tap a child takes reaches it with no added delay, and a mouse double
///   click stays with the child. While the app is not zoomed in, so does every
///   mouse drag, and a click that slips still presses its button.
/// - In debug builds on every platform the constructor asserts that
///   [minScale] is above 0 and [maxScale] is at least [minScale].
/// - New limits that leave the zoom outside them ease it to the nearest
///   limit about the viewport's center, at once under reduced motion; the
///   center stays fixed only as far as the app's bounds allow, as a pinch
///   does.
/// - It extends no component base, as [StratumSlot] does.
class StratumWebZoom extends StatelessWidget {
  const new({
    super.key,
    this.minScale = 1.0,
    this.maxScale = 2.5,
    required this.child,
  }) : assert(
         minScale > 0,
         'StratumWebZoom: minScale must be above 0, got $minScale',
       ),
       assert(
         maxScale >= minScale,
         'StratumWebZoom: maxScale must be at least minScale, got '
         '$maxScale below $minScale',
       );

  /// Default 1.0, so the app never shows smaller than its own layout.
  final double minScale;

  /// Default 2.5, Flutter's default.
  final double maxScale;

  /// The web app, or the part of it to zoom.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    return _WebZoomViewer(minScale: minScale, maxScale: maxScale, child: child);
  }
}

/// The web branch: one pinch zoom under a guard that keeps a mouse wheel
/// scroll from changing the transform.
class _WebZoomViewer extends StatefulWidget {
  const new({
    required this.minScale,
    required this.maxScale,
    required this.child,
  });

  final double minScale;
  final double maxScale;
  final Widget child;

  @override
  State<_WebZoomViewer> createState() => _WebZoomViewerState();
}

/// How far over the minimum, or 1, the scale may sit and still count as at it,
/// so a pinch that ends a hair over the minimum still zooms out.
const _scaleTolerance = 1e-6;

class _WebZoomViewerState extends State<_WebZoomViewer>
    with SingleTickerProviderStateMixin {
  final _controller = HeldTransformationController();

  /// Eases the scale to a double tap's target or into new limits.
  late final _ease = AnimationController(vsync: this)..addListener(_onEase);

  /// Whether a double tap changed the scale and no touch, stylus, or mouse
  /// gesture has started since.
  bool _isAfterDoubleTap = false;

  /// The theme's `standard` curve, set in [_easeTo].
  final _curve = CurveTween(curve: Curves.easeInOutSine);

  /// From the scale the ease starts at to its target.
  final _scales = Tween<double>(begin: 1, end: 1);

  /// The viewport point the ease holds in place; null for its center.
  Offset? _easeFocal;

  /// The scale the ease shows now.
  late final Animation<double> _scale = _ease.drive(_curve).drive(_scales);

  /// Whether the ease runs toward a double tap's target; only a double tap
  /// eases about a tapped point.
  bool get _isDoubleTapEasing => _ease.isAnimating && _easeFocal != null;

  final GlobalKey _doubleTapKey = GlobalKey();

  @override
  void didUpdateWidget(_WebZoomViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.minScale == oldWidget.minScale &&
        widget.maxScale == oldWidget.maxScale) {
      return;
    }
    if (_isDoubleTapEasing) {
      _clampDoubleTapTarget();
    } else {
      _easeIntoLimits();
    }
  }

  @override
  void dispose() {
    _ease.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _WheelGuard(
    controller: _controller,
    child: DoubleTapListener(
      key: _doubleTapKey,
      onDoubleTap: _onDoubleTap,
      child: PressGate(
        isShut: (press) =>
            press.kind == PointerDeviceKind.mouse && _hasNothingToPan(),
        child: InteractiveViewer(
          transformationController: _controller,
          minScale: widget.minScale,
          maxScale: widget.maxScale,
          onInteractionStart: _onInteractionStart,
          onInteractionEnd: _onInteractionEnd,
          child: widget.child,
        ),
      ),
    ),
  );

  /// Whether the app shows whole, so a mouse, which only pans, stays with it: a
  /// click that slips would else be the viewer's.
  bool _hasNothingToPan() =>
      !_ease.isAnimating &&
      _controller.value.getMaxScaleOnAxis() <= 1 + _scaleTolerance;

  /// Zooms out to the minimum when the scale shown is above it, else in to
  /// twice the minimum, at most the maximum, about [focal], a point in the
  /// viewport; a target equal to the scale shown changes nothing.
  void _onDoubleTap(Offset focal) {
    _ease.stop();
    final scale = _controller.value.getMaxScaleOnAxis();
    final target = scale > widget.minScale + _scaleTolerance
        ? widget.minScale
        : min(widget.minScale * 2, widget.maxScale);
    if (target == scale) return;
    _isAfterDoubleTap = true;
    _easeTo(target, focal: focal);
  }

  /// Yields to a real gesture so it is never fought by the ease; a mouse
  /// wheel also fires this while the guard holds, so it is left alone.
  ///
  /// A pointer gesture, unlike a wheel, trackpad, or browser pinch, stops
  /// the viewer's fling just after this, so the viewer may write again.
  ///
  /// The viewer winning a touch tells the double-tap reader no recognizer
  /// wanted it; a wheel, trackpad, or browser pinch never does.
  void _onInteractionStart(ScaleStartDetails details) {
    if (!_controller.held) _ease.stop();
    if (details.kind != null) _isAfterDoubleTap = false;
    _controller.isViewerMuted = false;
    final reader = _doubleTapKey.currentContext?.findRenderObject();
    if (reader is RenderDoubleTapListener &&
        reader.kinds.contains(details.kind)) {
      reader.viewerWonPointer();
    }
  }

  /// Eases back into the limits once a real gesture ends; a mouse wheel
  /// notch also fires this while the guard holds, so it is left alone, and
  /// a notch mid-ease never restarts the ease from curve 0.
  ///
  /// After a double tap the viewer's writes until the next pointer gesture
  /// are dropped: outside a gesture it writes only the fling of the second
  /// tap, which would pull the zoom off the tapped point.
  void _onInteractionEnd(ScaleEndDetails details) {
    _controller.isViewerMuted = _isAfterDoubleTap;
    if (_controller.held || _ease.isAnimating) return;
    _easeIntoLimits();
  }

  /// Takes a scale outside the limits to the nearest one about the
  /// viewport's center. `InteractiveViewer` never re-clamps on new limits.
  void _easeIntoLimits() {
    final scale = _controller.value.getMaxScaleOnAxis();
    final limit = clampDouble(scale, widget.minScale, widget.maxScale);
    if (limit == scale) {
      _ease.stop();
      return;
    }
    _easeTo(limit);
  }

  /// Turns a running double-tap ease toward its target clamped into new
  /// limits, from the scale shown; a target already inside runs on.
  void _clampDoubleTapTarget() {
    if (_scales.end case final end?) {
      final target = clampDouble(end, widget.minScale, widget.maxScale);
      if (target != end) _easeTo(target, focal: _easeFocal);
    }
  }

  /// Takes the scale shown to [target] about [focal], else the viewport's
  /// center, over the theme's default motion level, or at once under reduced
  /// motion; it replaces an ease running.
  void _easeTo(double target, {Offset? focal}) {
    _ease.stop();
    if (context.reducesMotion) {
      _zoomTo(target, focal: focal);
      return;
    }
    final style =
        (StratumThemeApplication.maybeOf(context)?.animation ??
                StratumAnimation.packageDefault)
            .defaultStyle;
    _ease.duration = durationOf(style);
    _curve.curve = curveOf(style);
    _easeFocal = focal;
    _scales
      ..begin = _controller.value.getMaxScaleOnAxis()
      ..end = target;
    _ease.forward(from: 0);
  }

  void _onEase() => _zoomTo(_scale.value, focal: _easeFocal);

  /// Sets the scale to [scale] about [focal], a point in the viewport, else
  /// its center, so the point of the app there stays in place as far as the
  /// app's bounds allow; before the first layout it does nothing.
  ///
  /// The viewport's size is the last layout's; `BuildContext.size` throws
  /// during the build that calls [didUpdateWidget].
  void _zoomTo(double scale, {Offset? focal}) {
    final viewport = context.findRenderObject();
    if (viewport is! RenderBox || !viewport.hasSize) return;
    final size = viewport.size;
    final center = focal ?? size.center(Offset.zero);
    final matrix = _controller.value;
    final ratio = scale / matrix.getMaxScaleOnAxis();
    final translation = matrix.getTranslation();
    _controller.zoom(
      Matrix4.diagonal3Values(scale, scale, scale)..setTranslationRaw(
        _clampToBounds(
          center.dx + (translation.x - center.dx) * ratio,
          size.width,
          scale,
        ),
        _clampToBounds(
          center.dy + (translation.y - center.dy) * ratio,
          size.height,
          scale,
        ),
        0,
      ),
    );
  }

  /// The nearest point to [value] that keeps the app's content from
  /// crossing the viewport's edge on this axis, as `InteractiveViewer`'s own
  /// pinch does with its default zero boundary margin.
  double _clampToBounds(double value, double extent, double scale) {
    final bound = extent * (1 - scale);
    return bound <= 0
        ? clampDouble(value, bound, 0)
        : clampDouble(value, 0, bound);
  }
}

/// Holds the controller from just before `InteractiveViewer`'s own
/// listener sees a mouse wheel scroll until just after: `InteractiveViewer`
/// turns every such scroll into scale (`interactive_viewer.dart:932-936`),
/// and Flutter hands a pointer signal to every hit-test entry in order, so
/// no child can stop it.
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

  /// A trackpad scroll pans in `InteractiveViewer` and a browser pinch
  /// arrives as a `PointerScaleEvent`, so only a mouse wheel scroll holds.
  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (entry is! _GuardEntry) return;
    if (event is! PointerScrollEvent) return;
    if (event.kind == PointerDeviceKind.trackpad) return;
    controller.held = entry.first;
  }
}
