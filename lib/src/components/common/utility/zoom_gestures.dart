import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestEntry,
        RenderAbstractViewport,
        RenderCustomPaint,
        RenderObjectWithChildMixin,
        RenderPointerListener,
        RenderProxyBox;
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Ignores every new transform the viewer makes while [held] or
/// [isViewerMuted]; the web zoom's own [zoom] lands past both.
@internal
class HeldTransformationController extends TransformationController {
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

/// Calls [onDoubleTap] on a double tap of a pointer in [kinds] whose two taps
/// no recognizer inside the child takes, and adds no delay to a tap one takes.
///
/// The second tap must come down within `kDoubleTapTimeout` of the first
/// tap's down, as on Android, so a long first press shortens the window.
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
@internal
class DoubleTapListener extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    this.kinds = const {
      PointerDeviceKind.touch,
      PointerDeviceKind.stylus,
      PointerDeviceKind.invertedStylus,
    },
    required super.child,
    required this.onDoubleTap,
  });

  /// Gets the second tap's position, local to this widget.
  final ValueChanged<Offset> onDoubleTap;

  /// The pointer kinds that double tap; the default leaves a mouse double
  /// click with the app.
  final Set<PointerDeviceKind> kinds;

  @override
  RenderDoubleTapListener createRenderObject(BuildContext context) =>
      RenderDoubleTapListener(onDoubleTap, kinds);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderDoubleTapListener renderObject,
  ) {
    renderObject
      ..onDoubleTap = onDoubleTap
      ..kinds = kinds;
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

/// One tap of a pointer kind the listener reads, and its arena verdict.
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

@internal
class RenderDoubleTapListener extends RenderProxyBox
    implements GestureArenaMember {
  new(this.onDoubleTap, this.kinds);

  /// The pointer kinds read; a kind left out stays with the app.
  Set<PointerDeviceKind> kinds;

  ValueChanged<Offset> onDoubleTap;

  /// The read pointers down now.
  final _down = <int>{};

  _Tap? _first;
  _Tap? _second;

  /// Runs from the first tap's down; the second tap must come down before it
  /// ends, and a first press that outlasts it is no tap of a pair.
  Timer? _firstTimeout;

  /// The whole area takes part, so a tap on a spot no child fills counts.
  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (!kinds.contains(event.kind)) return;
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
    _firstTimeout = Timer(kDoubleTapTimeout, _reset);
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
      if (target is RenderDoubleTapListener &&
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
