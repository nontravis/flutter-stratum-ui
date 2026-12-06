import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// Sizes its child to the hit [target] while taking only the
/// glyph's [footprint] in its parent, the child centered on the glyph, so the
/// hit area reaches past the chip with nothing painted there.
class CloseTargetBox extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.footprint,
    required this.target,
    this.glyphOffset = Offset.zero,
    required super.child,
  });

  /// The side the button takes in its parent.
  final double footprint;

  /// The side of the child, the hit area.
  final double target;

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
/// `CloseHitRedirect` above the chip re-targets such a point to it.
class RenderCloseTarget extends RenderShiftedBox {
  new({
    required double footprint,
    required double target,
    required Offset glyphOffset,
  }) : _footprint = footprint,
       _target = target,
       _glyphOffset = glyphOffset,
       super(null);

  double _footprint;
  double _target;
  Offset _glyphOffset;

  set glyphOffset(Offset value) {
    if (value == _glyphOffset) return;
    _glyphOffset = value;
    markNeedsLayout();
  }

  set footprint(double value) {
    if (value == _footprint) return;
    _footprint = value;
    markNeedsLayout();
  }

  set target(double value) {
    if (value == _target) return;
    _target = value;
    markNeedsLayout();
  }

  Size get _size => Size.square(_footprint);

  @override
  double computeMinIntrinsicWidth(double height) => _footprint;

  @override
  double computeMaxIntrinsicWidth(double height) => _footprint;

  @override
  double computeMinIntrinsicHeight(double width) => _footprint;

  @override
  double computeMaxIntrinsicHeight(double width) => _footprint;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_size);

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
    size = constraints.constrain(_size);
    if (child == null) return;
    child.layout(
      BoxConstraints.tight(Size.square(_target)),
      parentUsesSize: true,
    );
    (child.parentData! as BoxParentData).offset =
        Alignment.center.alongOffset((size - child.size) as Offset) +
        _glyphOffset;
  }

  /// The hit area, the whole [target] square, in this box's coordinates; it
  /// reaches past [size] when the footprint is smaller than the target.
  Rect get hitRect {
    final offset = (child!.parentData! as BoxParentData).offset;
    return offset & child!.size;
  }
}
