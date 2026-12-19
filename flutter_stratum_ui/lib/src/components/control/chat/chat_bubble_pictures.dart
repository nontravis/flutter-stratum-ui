import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        PaintingContext,
        RenderBoxContainerDefaultsMixin;
import 'package:material_ui/material_ui.dart' hide Badge;

/// A message's bubble with its picture row under it, [gap] apart, the row as
/// wide as the bubble.
///
/// The bubble hugs its content, and a bubble narrower than [leastWidth] grows
/// to it in the one pass that measures it, so the pictures keep room for their
/// tap targets and the bubble's size animation sees one size per frame. The
/// pictures build from their width and answer no intrinsic size, as the
/// message's own layout builder does.
class ChatBubblePictures extends StatelessWidget {
  const new({
    super.key,
    required this.gap,
    required this.leastWidth,
    required this.bubble,
    required this.pictures,
  });

  final double gap;

  /// The narrowest width of the bubble and the row.
  final double leastWidth;

  final Widget bubble;

  final Widget pictures;

  @override
  Widget build(BuildContext context) =>
      _Pair(gap: gap, leastWidth: leastWidth, children: [bubble, pictures]);
}

class _Pair extends MultiChildRenderObjectWidget {
  const new({
    required this.gap,
    required this.leastWidth,
    required super.children,
  });

  final double gap;
  final double leastWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBubblePictures(gap: gap, leastWidth: leastWidth);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBubblePictures renderObject,
  ) {
    renderObject
      ..gap = gap
      ..leastWidth = leastWidth;
  }
}

/// The parent data of each child of a [_RenderBubblePictures].
class _PartParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [ChatBubblePictures].
class _RenderBubblePictures extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  new({required double gap, required double leastWidth})
    : _gap = gap,
      _leastWidth = leastWidth;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _leastWidth;
  set leastWidth(double value) {
    if (_leastWidth == value) return;
    _leastWidth = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = _PartParentData();
    }
  }

  @override
  void performLayout() {
    final bubble = firstChild!;
    final pictures = lastChild!;
    final least = math.min(
      math.max(constraints.minWidth, _leastWidth),
      constraints.maxWidth,
    );
    bubble.layout(
      BoxConstraints(
        minWidth: least,
        maxWidth: constraints.maxWidth,
        maxHeight: constraints.maxHeight,
      ),
      parentUsesSize: true,
    );
    final width = bubble.size.width;
    pictures.layout(
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: constraints.maxHeight,
      ),
      parentUsesSize: true,
    );
    final top = bubble.size.height + _gap;
    (pictures.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
      0,
      top,
    );
    size = constraints.constrain(Size(width, top + pictures.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
