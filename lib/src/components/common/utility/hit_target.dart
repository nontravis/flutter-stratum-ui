import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Sizes its child to the hit [target] while taking only the glyph's
/// [footprint] in its parent, the child centered on the glyph, so the hit area
/// reaches past the parent's box with nothing painted there.
///
/// Not exported. A part that nests a small tap target inside a larger one (a
/// close button, a chevron) places it here.
class CloseTargetBox extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.footprint,
    required this.target,
    this.glyphOffset = Offset.zero,
    required super.child,
  });

  /// The size the button takes in its parent.
  final Size footprint;

  /// The size of the child, the hit area.
  final Size target;

  /// How far the glyph sits from the center of the footprint.
  final Offset glyphOffset;

  @override
  RenderCloseTarget createRenderObject(BuildContext context) =>
      RenderCloseTarget(
        footprint: footprint,
        target: target,
        glyphOffset: glyphOffset,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCloseTarget renderObject,
  ) {
    renderObject
      ..footprint = footprint
      ..target = target
      ..glyphOffset = glyphOffset;
  }
}

/// The render object of [CloseTargetBox].
///
/// Its ancestors reject a point outside their own size, so a
/// [CloseHitRedirect] above the owning box re-targets such a point to it.
class RenderCloseTarget extends RenderShiftedBox {
  new({
    required Size footprint,
    required Size target,
    required Offset glyphOffset,
  }) : _footprint = footprint,
       _target = target,
       _glyphOffset = glyphOffset,
       super(null);

  Size _footprint;
  Size _target;
  Offset _glyphOffset;

  set glyphOffset(Offset value) {
    if (value == _glyphOffset) return;
    _glyphOffset = value;
    markNeedsLayout();
  }

  set footprint(Size value) {
    if (value == _footprint) return;
    _footprint = value;
    markNeedsLayout();
  }

  set target(Size value) {
    if (value == _target) return;
    _target = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _footprint.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _footprint.width;

  @override
  double computeMinIntrinsicHeight(double width) => _footprint.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _footprint.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_footprint);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => null;

  @override
  void performLayout() {
    final child = this.child;
    size = constraints.constrain(_footprint);
    if (child == null) return;
    child.layout(BoxConstraints.tight(_target), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset =
        Alignment.center.alongOffset((size - child.size) as Offset) +
        _glyphOffset;
  }

  /// The hit area, the whole target rect, in this box's coordinates; it
  /// reaches past [size] when the footprint is smaller than the target.
  Rect get hitRect {
    final offset = (child!.parentData! as BoxParentData).offset;
    return offset & child!.size;
  }
}

/// Lets a tap that lands in a close button's hit area reach the button, in
/// the box beside the glyph and outside the box's edge.
///
/// Not exported. A box's hit area is larger than the button's box and than a
/// short box, and every box above rejects a point outside its own
/// size, so a plain child never gets that tap; the part outside the box
/// also needs a parent whose size includes it. A component on a component
/// base returns this widget from the base's `wrapOutside`, above the disabled
/// wrapper: it re-targets
/// such a point to the button's center, so the point passes every inner box
/// as a point inside the box does, and a disabled box still refuses it.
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
  /// stays attached. The search stops at a nested redirect, whose own button
  /// belongs to it, such as a removable badge inside a closable tab.
  RenderCloseTarget? _targetBelow() {
    final known = _target;
    if (known != null && known.attached && known.hasSize) return known;
    RenderCloseTarget? found;
    void visit(RenderObject object) {
      if (found != null || object is _RenderCloseHitRedirect) return;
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
