import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Lays [child] out with the parent's width and no height cap, and takes the
/// child's height within the parent's constraints.
///
/// A child that fills its height then fills nothing here: it takes the
/// height its content needs, so a bar in a bounded parent is as high as in a
/// `Column`. A tight parent below the content reports an overflow and clips
/// nothing. A tight parent taller than the content keeps the bar at its content
/// height at the top of that box.
class TopNavigationHeight extends SingleChildRenderObjectWidget {
  /// Creates a proxy that frees [child] from the parent's height cap.
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderTopNavigationHeight();
}

/// The render object of [TopNavigationHeight].
class RenderTopNavigationHeight extends RenderShiftedBox
    with DebugOverflowIndicatorMixin {
  /// Creates a render object that lays [child] out without a height cap.
  new([super.child]);

  BoxConstraints _freed(BoxConstraints constraints) =>
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(_freed(constraints)));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child?.getDryBaseline(_freed(constraints), baseline);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_freed(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    (child.parentData! as BoxParentData).offset = Offset.zero;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    context.paintChild(child, offset);
    assert(() {
      if (child.size.height > size.height) {
        paintOverflowIndicator(
          context,
          offset,
          Offset.zero & size,
          Offset.zero & child.size,
        );
      }
      return true;
    }(), 'Painting an overflow report always succeeds.');
  }
}
