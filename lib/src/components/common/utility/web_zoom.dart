/// @docImport 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
library;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestEntry,
        BoxHitTestResult,
        RenderAbstractViewport,
        RenderCustomPaint,
        RenderObjectWithChildMixin,
        RenderPointerListener,
        RenderProxyBox;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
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
///   click stays with the child.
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

/// How far over the minimum the scale may sit and still count as at it, so
/// a pinch that ends a hair over the minimum still zooms out.
const _minScaleTolerance = 1e-6;

class _WebZoomViewerState extends State<_WebZoomViewer>
    with SingleTickerProviderStateMixin {
  final _controller = _HeldTransformationController();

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
    child: _DoubleTapListener(
      key: _doubleTapKey,
      onDoubleTap: _onDoubleTap,
      child: InteractiveViewer(
        transformationController: _controller,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        onInteractionStart: _onInteractionStart,
        onInteractionEnd: _onInteractionEnd,
        child: widget.child,
      ),
    ),
  );

  /// Zooms out to the minimum when the scale shown is above it, else in to
  /// twice the minimum, at most the maximum, about [focal], a point in the
  /// viewport; a target equal to the scale shown changes nothing.
  void _onDoubleTap(Offset focal) {
    _ease.stop();
    final scale = _controller.value.getMaxScaleOnAxis();
    final target = scale > widget.minScale + _minScaleTolerance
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
    if (!_RenderDoubleTapListener._readKinds.contains(details.kind)) return;
    final reader = _doubleTapKey.currentContext?.findRenderObject();
    if (reader is _RenderDoubleTapListener) reader.viewerWonPointer();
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

/// Ignores every new transform the viewer makes while [held] or
/// [isViewerMuted]; the web zoom's own [zoom] lands past both.
class _HeldTransformationController extends TransformationController {
  bool held = false;

  bool isViewerMuted = false;

  @override
  set value(Matrix4 newValue) {
    if (held || isViewerMuted) return;
    super.value = newValue;
  }

  /// Shows [newValue], the web zoom's own step toward a target.
  void zoom(Matrix4 newValue) => super.value = newValue;
}

/// Holds the controller from just before `InteractiveViewer`'s own
/// listener sees a mouse wheel scroll until just after: `InteractiveViewer`
/// turns every such scroll into scale (`interactive_viewer.dart:932-936`),
/// and Flutter hands a pointer signal to every hit-test entry in order, so
/// no child can stop it.
class _WheelGuard extends SingleChildRenderObjectWidget {
  const new({required this.controller, required super.child});

  final _HeldTransformationController controller;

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

  _HeldTransformationController controller;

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

/// Calls [onDoubleTap] on a touch or stylus double tap whose two taps no
/// recognizer inside the child takes, and adds no delay to a tap one takes.
///
/// - Over a spot with no gesture detector in the child but the viewer's, it
///   stays out of the arena. With no detector above this widget either, the
///   viewer's win on the down marks the tap free, so a render object of the
///   child that adds its own recognizer, such as a slider, keeps the tap.
///   With a detector above, the tap is free at once, so a tap handler there
///   still gets it and never blocks the zoom.
/// - Over a gesture detector in the child it joins the arena last, after
///   every recognizer above and below it, never winning early or holding
///   it, so it wins only a tap every recognizer gave up; a drag or scale
///   recognizer gives up an unmoved tap, and a tap recognizer above this
///   widget keeps it there. A scroll view's detector, its scrollbar off the
///   tap, counts as no detector when one sits above this widget, so the tap
///   is free at once.
/// - Over a web zoom inside the child it ignores the tap: the innermost web
///   zoom alone acts.
/// - A detector that adds no touch recognizer still counts, so over it a
///   pan starts only past the touch slop.
class _DoubleTapListener extends SingleChildRenderObjectWidget {
  const new({super.key, required this.onDoubleTap, required super.child});

  /// Gets the second tap's position, local to this widget.
  final ValueChanged<Offset> onDoubleTap;

  @override
  _RenderDoubleTapListener createRenderObject(BuildContext context) =>
      _RenderDoubleTapListener(onDoubleTap);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderDoubleTapListener renderObject,
  ) {
    renderObject.onDoubleTap = onDoubleTap;
  }
}

/// What may take a tap on a spot, as the down's hit path shows.
enum _Spot {
  /// Another web zoom lies under the spot inside the child; it reads the
  /// tap, so this one ignores it.
  innerZoom,

  /// A gesture detector inside the child may take the tap, so the tap joins
  /// the arena last to learn whether one did; with no detector above this
  /// widget, a scroll view's counts too.
  childDetector,

  /// Only detectors above this widget may take the tap, besides scroll
  /// views inside the child; they never veto, so the tap is free at once.
  ancestorDetector,

  /// Only the viewer's detector lies on the path; the tap is free once the
  /// viewer wins it, which it does only when no recognizer of the child
  /// joined the arena, a render object's own included.
  viewerOnly,
}

/// One touch or stylus tap and its arena verdict.
final class _Tap {
  new(this.pointer, this.position, this.localPosition);

  final int pointer;

  /// The down position, global.
  final Offset position;

  /// The down position, local to the listener.
  final Offset localPosition;

  /// Null for a tap that does not join, and until a joining tap joins its
  /// arena at the end of its down event.
  GestureArenaEntry? entry;

  /// Whether a detector in the child may take the tap, so the tap joins its
  /// arena to learn whether one did.
  bool isJoining = false;

  bool isUp = false;

  /// Null until the tap's verdict is known; true when no recognizer of the
  /// child took the tap.
  bool? isFree;

  bool get isFreeTap => isUp && isFree == true;
}

class _RenderDoubleTapListener extends RenderProxyBox
    implements GestureArenaMember {
  new(this.onDoubleTap);

  /// A mouse double click stays with the app.
  static const Set<PointerDeviceKind> _readKinds = {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };

  ValueChanged<Offset> onDoubleTap;

  /// The read pointers down now.
  final _down = <int>{};

  _Tap? _first;
  _Tap? _second;

  /// Runs from the first tap's up; the second tap must come down before it
  /// ends.
  Timer? _firstTimeout;

  /// The whole area takes part, so a tap on a spot no child fills counts.
  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (!_readKinds.contains(event.kind)) return;
    switch (event) {
      case PointerDownEvent():
        _onDown(event);
      case PointerMoveEvent():
        _onMove(event);
      case PointerUpEvent():
        _onUp(event);
      case PointerCancelEvent():
        _down.remove(event.pointer);
        _reset();
    }
  }

  @override
  void acceptGesture(int pointer) {
    final tap = _undecided(pointer);
    if (tap == null) return;
    tap.isFree = true;
    _fireIfDoubleTap();
  }

  /// A recognizer of the app took the tap, so neither tap of the pair can
  /// zoom.
  @override
  void rejectGesture(int pointer) {
    final tap = _undecided(pointer);
    if (tap == null) return;
    tap.isFree = false;
    _reset();
  }

  @override
  void detach() {
    _reset();
    _down.clear();
    super.detach();
  }

  /// Marks the tap left to the viewer free: the viewer wins on the down
  /// only as the arena's sole member, when no recognizer joined, one a
  /// render object of the child adds on its own included.
  void viewerWonPointer() {
    if (_first == null && _second == null) return;
    final taps = [?_second, ?_first];
    final tap = taps.where((tap) => !tap.isJoining && !tap.isUp).firstOrNull;
    tap?.isFree ??= true;
  }

  /// A second pointer down cancels the pair: a tap has no other pointer down.
  void _onDown(PointerDownEvent event) {
    final isAlone = _down.isEmpty;
    _down.add(event.pointer);
    if (!isAlone) {
      _reset();
      return;
    }
    final spot = _spotUnder(event);
    if (spot == _Spot.innerZoom) {
      _reset();
      return;
    }
    final tap = _Tap(event.pointer, event.position, event.localPosition)
      ..isJoining = spot == _Spot.childDetector
      ..isFree = spot == _Spot.ancestorDetector ? true : null;
    if (tap.isJoining) {
      GestureBinding.instance.pointerRouter.addRoute(event.pointer, _joinArena);
    }
    if (_canFollowFirst(tap)) {
      _firstTimeout?.cancel();
      _second = tap;
      return;
    }
    _reset();
    _first = tap;
  }

  /// Runs once, on the down event, from the pointer route: Flutter routes
  /// it after every hit-test entry, the app's ancestors of this widget
  /// included, and just before it closes the arena.
  void _joinArena(PointerEvent event) {
    final binding = GestureBinding.instance;
    binding.pointerRouter.removeRoute(event.pointer, _joinArena);
    final tap = _active(event.pointer);
    if (tap == null || tap.entry != null || tap.isFree != null) return;
    tap.entry = binding.gestureArena.add(event.pointer, this);
  }

  /// What may take a tap at [down], from the gesture detectors and text
  /// spans with a recognizer on its hit path, the viewer's own counted.
  ///
  /// A target that is no render object, such as a text span, belongs to the
  /// render object hit next, which added it; a scroll view's detector takes
  /// no tap, so it never makes a tap handler above this widget keep one.
  _Spot _spotUnder(PointerDownEvent down) {
    final result = HitTestResult();
    GestureBinding.instance.hitTestInView(result, down.position, down.viewId);
    var inChild = 0;
    var isScrollInChild = false;
    var isAboveTaken = false;
    var unplaced = 0;
    for (final HitTestEntry(:target) in result.path) {
      if (target is! RenderObject) {
        if (_mayJoinArena(target)) unplaced++;
        continue;
      }
      if (target is _RenderDoubleTapListener &&
          !identical(target, this) &&
          _isInSubtree(target)) {
        return _Spot.innerZoom;
      }
      final isDetector = _mayJoinArena(target);
      final spans = unplaced;
      unplaced = 0;
      if (spans == 0 && !isDetector) continue;
      if (!_isInSubtree(target)) {
        isAboveTaken = true;
      } else if (isDetector && _isScrollViewPart(target, down)) {
        isScrollInChild = true;
        inChild += spans;
      } else {
        inChild += spans + (isDetector ? 1 : 0);
      }
    }
    if (inChild > 1) return _Spot.childDetector;
    if (isAboveTaken) return _Spot.ancestorDetector;
    return isScrollInChild ? _Spot.childDetector : _Spot.viewerOnly;
  }

  /// Whether [detector] is a scroll view's own, its scrollbar off [down]: its
  /// one-child chain meets a viewport (`widgets/scrollable.dart:1030-1040`)
  /// or a scrollbar painter (`widgets/scrollbar.dart:2408-2444`) before any
  /// other detector; a scrollbar recognizer joins only where the painter's
  /// `hitTestInteractive` holds (`widgets/scrollbar.dart:2460-2528`).
  static bool _isScrollViewPart(RenderObject detector, PointerDownEvent down) {
    for (
      var node = _onlyChild(detector);
      node != null;
      node = _onlyChild(node)
    ) {
      if (node is RenderAbstractViewport) return true;
      if (node case RenderCustomPaint(
        foregroundPainter: final ScrollbarPainter painter,
      )) {
        final local = node.globalToLocal(down.position);
        return !painter.hitTestInteractive(local, down.kind);
      }
      if (_mayJoinArena(node)) return false;
    }
    return false;
  }

  static RenderObject? _onlyChild(RenderObject node) =>
      node is RenderObjectWithChildMixin<RenderObject> ? node.child : null;

  /// Whether [node] sits below this listener: in the child or the viewer.
  bool _isInSubtree(RenderObject node) {
    for (var at = node.parent; at != null; at = at.parent) {
      if (identical(at, this)) return true;
    }
    return false;
  }

  /// `RawGestureDetector` builds its `Listener` with both of these callbacks
  /// (`widgets/gesture_detector.dart:1585-1587`); a target that is no render
  /// object, no plain text span, and not the binding may add a recognizer of
  /// its own.
  static bool _mayJoinArena(HitTestTarget target) => switch (target) {
    RenderPointerListener(:final onPointerDown, :final onPointerPanZoomStart) =>
      onPointerDown != null && onPointerPanZoomStart != null,
    RenderObject() || GestureBinding() => false,
    TextSpan(:final recognizer) => recognizer != null,
    _ => true,
  };

  bool _canFollowFirst(_Tap tap) {
    final first = _first;
    return first != null &&
        first.isUp &&
        _second == null &&
        (_firstTimeout?.isActive ?? false) &&
        (tap.position - first.position).distance <= kDoubleTapSlop;
  }

  /// A move past the touch slop makes the tap a drag.
  void _onMove(PointerMoveEvent event) {
    if (_first == null && _second == null) return;
    final tap = _active(event.pointer);
    if (tap == null) return;
    if ((event.position - tap.position).distance > kTouchSlop) _reset();
  }

  void _onUp(PointerUpEvent event) {
    _down.remove(event.pointer);
    final tap = _active(event.pointer);
    if (tap == null) return;
    tap.isUp = true;
    if (tap.isFree == null && !tap.isJoining) {
      _reset();
      return;
    }
    if (identical(tap, _first)) {
      _firstTimeout = Timer(kDoubleTapTimeout, _reset);
    }
    _fireIfDoubleTap();
  }

  void _fireIfDoubleTap() {
    final first = _first;
    final second = _second;
    if (first == null || second == null) return;
    if (!first.isFreeTap || !second.isFreeTap) return;
    _reset();
    onDoubleTap(second.localPosition);
  }

  /// Forgets both taps and leaves every arena still open to it, so a child
  /// alone in it wins at once, as without this listener.
  void _reset() {
    _firstTimeout?.cancel();
    _firstTimeout = null;
    final taps = [?_first, ?_second];
    _first = null;
    _second = null;
    for (final tap in taps) {
      if (tap.isFree == null) tap.entry?.resolve(GestureDisposition.rejected);
    }
  }

  /// The tracked tap of [pointer] still down.
  _Tap? _active(int pointer) => [
    ?_second,
    ?_first,
  ].where((tap) => tap.pointer == pointer && !tap.isUp).firstOrNull;

  /// The tracked tap of [pointer] the arena has not decided yet.
  _Tap? _undecided(int pointer) => [
    ?_second,
    ?_first,
  ].where((tap) => tap.pointer == pointer && tap.isFree == null).firstOrNull;
}
