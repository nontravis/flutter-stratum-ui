import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        PaintingContext,
        RenderBoxContainerDefaultsMixin;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The parts of a bubble from top to bottom, as wide as the widest part.
///
/// Every part lays out once at its own width to find the widest. With
/// [stretch] set, a narrower part then lays out again at that width, as a
/// column that stretches its children does while it hugs them. That takes no
/// intrinsic size, so a part that builds from its constraints, such as a layout
/// builder in a cover, still lays out.
///
/// A part narrower than the column sits at its start edge, so the text
/// direction decides which side that is.
///
/// With [fillsLast] set, the last part is a bar as wide as its parent: it takes
/// the width of the widest other part, or its own least width when that is
/// wider, and so never widens the bubble past what it needs.
class ChatBubbleColumn extends MultiChildRenderObjectWidget {
  const new({
    super.key,
    required this.stretch,
    this.fillsLast = false,
    required super.children,
  });

  /// Whether each part grows to the width of the widest.
  final bool stretch;

  /// Whether the last part fills the bubble, at least as wide as its least
  /// intrinsic width.
  final bool fillsLast;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBubbleColumn(
    stretch: stretch,
    fillsLast: fillsLast,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderBubbleColumn)
      ..stretch = stretch
      ..fillsLast = fillsLast
      ..textDirection = Directionality.of(context);
  }
}

/// The parent data of each part of a [_RenderBubbleColumn].
class _PartParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [ChatBubbleColumn].
class _RenderBubbleColumn extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  new({
    required bool stretch,
    required bool fillsLast,
    required TextDirection textDirection,
  }) : _stretch = stretch,
       _fillsLast = fillsLast,
       _textDirection = textDirection;

  bool _stretch;
  set stretch(bool value) {
    if (_stretch == value) return;
    _stretch = value;
    markNeedsLayout();
  }

  bool _fillsLast;
  set fillsLast(bool value) {
    if (_fillsLast == value) return;
    _fillsLast = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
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
    final loose = BoxConstraints(
      maxWidth: constraints.maxWidth,
      maxHeight: constraints.maxHeight,
    );
    final parts = <RenderBox>[];
    for (var part = firstChild; part != null; part = childAfter(part)) {
      parts.add(part);
    }
    final bar = _fillsLast && parts.isNotEmpty ? parts.removeLast() : null;
    for (final part in parts) {
      part.layout(loose, parentUsesSize: true);
    }
    final widest = parts.fold<double>(
      0,
      (a, part) => math.max(a, part.size.width),
    );
    final barLeast = bar?.getMinIntrinsicWidth(double.infinity) ?? 0;
    final width = math.min(
      math.max(math.max(widest, barLeast), constraints.minWidth),
      constraints.maxWidth,
    );
    if (bar != null) {
      bar.layout(
        BoxConstraints(
          minWidth: width,
          maxWidth: width,
          maxHeight: constraints.maxHeight,
        ),
        parentUsesSize: true,
      );
      parts.add(bar);
    }
    var top = 0.0;
    for (final part in parts) {
      if (_stretch && part.size.width != width) {
        part.layout(
          BoxConstraints(
            minWidth: width,
            maxWidth: width,
            maxHeight: constraints.maxHeight,
          ),
          parentUsesSize: true,
        );
      }
      (part.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
        _textDirection == TextDirection.rtl ? width - part.size.width : 0,
        top,
      );
      top += part.size.height;
    }
    size = constraints.constrain(Size(width, top));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
