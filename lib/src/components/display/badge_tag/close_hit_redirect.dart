import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart'
    show RenderCloseTarget;
import 'package:flutter_stratum_ui/src/src.dart';

/// Lets a tap that lands in a close button's hit area reach the button, in
/// the chip beside the glyph and outside the chip's edge.
///
/// Not exported. A chip's hit area is larger than the button's box and than a
/// short chip, and every box above the chip rejects a point outside its own
/// size, so a plain child never gets that tap; the part outside the chip
/// also needs a parent whose size includes it. A component on a component
/// base returns this widget from the base's `wrapOutside`, above the disabled
/// wrapper: it re-targets
/// such a point to the button's center, so the point passes every inner box
/// as a point inside the chip does, and a disabled chip still refuses it.
/// The component returns it whether or not it has a close button, so a toggle
/// of `onRemove` keeps the tree shape and the states below; with no button
/// found it hit-tests as a plain box.
class CloseHitRedirect extends SingleChildRenderObjectWidget {
  const new({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCloseHitRedirect();
}

class _RenderCloseHitRedirect extends RenderProxyBox {
  RenderCloseTarget? _target;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final target = _targetBelow();
    if (target != null) {
      final transform = target.getTransformTo(this);
      final inverse = Matrix4.tryInvert(transform);
      if (inverse != null &&
          target.hitRect.contains(
            MatrixUtils.transformPoint(inverse, position),
          ) &&
          super.hitTest(
            result,
            position: MatrixUtils.transformPoint(
              transform,
              target.size.center(Offset.zero),
            ),
          )) {
        return true;
      }
    }
    return super.hitTest(result, position: position);
  }

  /// The close button's render object below, found once and kept while it
  /// stays attached.
  RenderCloseTarget? _targetBelow() {
    final known = _target;
    if (known != null && known.attached && known.hasSize) return known;
    RenderCloseTarget? found;
    void visit(RenderObject object) {
      if (found != null) return;
      if (object is RenderCloseTarget) {
        found = object;
        return;
      }
      object.visitChildren(visit);
    }

    visitChildren(visit);
    final target = found;
    return _target = target != null && target.hasSize ? target : null;
  }
}
