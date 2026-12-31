import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestEntry,
        BoxHitTestResult,
        RenderObject,
        RenderObjectWithChildMixin,
        RenderPointerListener,
        RenderProxyBox;
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Keeps a press from the gesture detector at the top of [child] while
/// [isShut] says so.
///
/// It is for a Flutter widget whose own detector claims a press and takes no
/// setting for it, as `InteractiveViewer` and `SelectionArea` do. What lies
/// inside that widget still hears the press, and so does everything above.
@internal
class PressGate extends SingleChildRenderObjectWidget {
  const new({super.key, required this.isShut, required super.child});

  /// Read at each press, after everything inside the detector heard it.
  final bool Function(PointerDownEvent press) isShut;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPressGate(isShut);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPressGate).isShut = isShut;
}

class _RenderPressGate extends RenderProxyBox {
  new(this.isShut);

  bool Function(PointerDownEvent press) isShut;

  /// The listener of the topmost gesture detector: `RawGestureDetector` builds
  /// its `Listener` with both of these callbacks.
  RenderPointerListener? get _detector {
    for (RenderObject? node = child; node != null;) {
      if (node case RenderPointerListener(
        onPointerDown: _?,
        onPointerPanZoomStart: _?,
      )) {
        return node;
      }
      node = node is RenderObjectWithChildMixin<RenderObject>
          ? node.child
          : null;
    }
    return null;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      super.hitTestChildren(
        _GatedResult(result, _detector, (press) => isShut(press)),
        position: position,
      );
}

/// Puts a [_Doorman] in the path in place of [_detector].
class _GatedResult extends BoxHitTestResult {
  new(super.result, this._detector, this._isShut) : super.wrap();

  final RenderPointerListener? _detector;
  final bool Function(PointerDownEvent press) _isShut;

  @override
  void add(HitTestEntry entry) {
    final detector = _detector;
    final isDetector = detector != null && identical(entry.target, detector);
    super.add(isDetector ? HitTestEntry(_Doorman(detector, _isShut)) : entry);
  }
}

/// Hands the detector every event but a press while the gate is shut.
class _Doorman implements HitTestTarget {
  const new(this._detector, this._isShut);

  final RenderPointerListener _detector;
  final bool Function(PointerDownEvent press) _isShut;

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    if (event is PointerDownEvent && _isShut(event)) return;
    _detector.handleEvent(
      event,
      BoxHitTestEntry(_detector, event.localPosition),
    );
  }
}
