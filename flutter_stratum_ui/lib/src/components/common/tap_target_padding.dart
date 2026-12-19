import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Pads the child's layout footprint to [minSize] and redirects a hit
/// outside it, but inside the padded box, to its center.
///
/// Ported from the SDK's `_InputPadding` (`material/button.dart`): only the
/// hit area and the reserved space grow, never the painted child.
class TapTargetPadding extends SingleChildRenderObjectWidget {
  const new({super.key, required this.minSize, super.child});

  final Size minSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderTapTargetPadding(minSize);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderTapTargetPadding renderObject,
  ) {
    renderObject.minimumSize = minSize;
  }
}

/// The part of [box] that paints, in [box]'s space: the child of a
/// [RenderTapTargetPadding] that spans all of [box], else all of [box].
///
/// Walks down single children that fill [box] in place, so a padding around
/// only part of [box] leaves the whole box.
Rect drawnRectOf(RenderBox box) {
  RenderObject node = box;
  while (node is RenderObjectWithChildMixin<RenderBox>) {
    final child = node.child;
    if (child == null || !child.hasSize) break;
    if (node is RenderTapTargetPadding) {
      return (child.parentData! as BoxParentData).offset & child.size;
    }
    if (child.size != box.size || !_paintsInPlace(node, child)) break;
    node = child;
  }
  return Offset.zero & box.size;
}

bool _paintsInPlace(RenderObject parent, RenderObject child) {
  final transform = Matrix4.identity();
  parent.applyPaintTransform(child, transform);
  return transform.isIdentity();
}

/// Lays [child] out at `constraints.constrain(max(child, minimumSize))`,
/// centers it, and falls a hit outside it through to its center.
class RenderTapTargetPadding extends RenderShiftedBox {
  new(this._minimumSize, [RenderBox? child]) : super(child);

  Size get minimumSize => _minimumSize;
  Size _minimumSize;
  set minimumSize(Size value) {
    if (_minimumSize == value) return;
    _minimumSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final child = this.child;
    if (child == null) return 0;
    return max(child.getMinIntrinsicWidth(height), minimumSize.width);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final child = this.child;
    if (child == null) return 0;
    return max(child.getMinIntrinsicHeight(width), minimumSize.height);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final child = this.child;
    if (child == null) return 0;
    return max(child.getMaxIntrinsicWidth(height), minimumSize.width);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final child = this.child;
    if (child == null) return 0;
    return max(child.getMaxIntrinsicHeight(width), minimumSize.height);
  }

  Size _computeSize({
    required BoxConstraints constraints,
    required ChildLayouter layoutChild,
  }) {
    final child = this.child;
    if (child == null) return Size.zero;
    final childSize = layoutChild(child, constraints);
    final width = max(childSize.width, minimumSize.width);
    final height = max(childSize.height, minimumSize.height);
    return constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _computeSize(
    constraints: constraints,
    layoutChild: ChildLayoutHelper.dryLayoutChild,
  );

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final result = child.getDryBaseline(constraints, baseline);
    if (result == null) return null;
    final childSize = child.getDryLayout(constraints);
    return result +
        Alignment.center
            .alongOffset(getDryLayout(constraints) - childSize as Offset)
            .dy;
  }

  @override
  void performLayout() {
    size = _computeSize(
      constraints: constraints,
      layoutChild: ChildLayoutHelper.layoutChild,
    );
    final child = this.child;
    if (child == null) return;
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final child = this.child;
    if (child == null) return false;
    final center = child.size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(center),
      position: center,
      hitTest: (result, position) => child.hitTest(result, position: center),
    );
  }
}
