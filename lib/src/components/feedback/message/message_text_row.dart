import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        BoxParentData,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        PaintingContext,
        RenderBoxContainerDefaultsMixin;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The title and the description of one inline message, side by side.
///
/// The title keeps its one-line width and the description fills the rest and
/// wraps inside it. When the title's one-line width, the gap, and the
/// description's longest unbreakable run do not fit the row, the title
/// stacks over the description and may wrap in the full width. It answers
/// every intrinsic and dry layout query, so it sits in an `IntrinsicHeight`.
///
/// The row must lay out inside a bounded width, since it holds the flexible
/// description.
class MessageTextRow extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    required this.description,
    required this.gap,
    required this.crossAxisAlignment,
  });

  final Widget title;
  final Widget description;

  /// The space between the title and the description.
  final double gap;

  /// How the title and the description align vertically.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) => _TextRow(
    gap: gap,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: Directionality.of(context),
    children: [title, description],
  );
}

class _TextRow extends MultiChildRenderObjectWidget {
  const new({
    required this.gap,
    required this.crossAxisAlignment,
    required this.textDirection,
    required super.children,
  });

  final double gap;
  final CrossAxisAlignment crossAxisAlignment;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTextRow(
    gap: gap,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderTextRow renderObject) {
    renderObject
      ..gap = gap
      ..crossAxisAlignment = crossAxisAlignment
      ..textDirection = textDirection;
  }
}

/// How a [_RenderTextRow] sizes and places its two children for one
/// constraint.
class _Fit {
  const new({
    required this.size,
    required this.constraints,
    required this.offsets,
  });

  final Size size;

  /// Per child, the constraints it was last measured with.
  final List<BoxConstraints> constraints;

  /// Per child, its distance from the start edge and the top.
  final List<Offset> offsets;
}

/// The parent data of each child of a [_RenderTextRow].
class _PartParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [MessageTextRow].
class _RenderTextRow extends RenderBox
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
    required double gap,
    required CrossAxisAlignment crossAxisAlignment,
    required TextDirection textDirection,
  }) : _gap = gap,
       _crossAxisAlignment = crossAxisAlignment,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  CrossAxisAlignment _crossAxisAlignment;
  set crossAxisAlignment(CrossAxisAlignment value) {
    if (_crossAxisAlignment == value) return;
    _crossAxisAlignment = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _title => firstChild!;
  RenderBox get _description => childAfter(_title)!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = _PartParentData();
    }
  }

  double _top(double within, double part) => switch (_crossAxisAlignment) {
    CrossAxisAlignment.center => (within - part) / 2,
    CrossAxisAlignment.end => within - part,
    _ => 0,
  };

  _Fit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final width = constraints.maxWidth;
    final titleWidth = _title.getMaxIntrinsicWidth(constraints.maxHeight);
    final descriptionLeast = _description.getMinIntrinsicWidth(
      constraints.maxHeight,
    );
    final stacked = titleWidth + _gap + descriptionLeast > width;
    final titleConstraints = BoxConstraints(
      maxWidth: stacked ? width : titleWidth,
      maxHeight: constraints.maxHeight,
    );
    final titleSize = measure(_title, titleConstraints);
    final descriptionConstraints = BoxConstraints.tightFor(
      width: stacked ? width : width - titleSize.width - _gap,
    ).enforce(BoxConstraints(maxHeight: constraints.maxHeight));
    final descriptionSize = measure(_description, descriptionConstraints);
    final height = stacked
        ? titleSize.height + _gap + descriptionSize.height
        : math.max(titleSize.height, descriptionSize.height);
    final size = constraints.constrain(Size(width, height));
    return _Fit(
      size: size,
      constraints: [titleConstraints, descriptionConstraints],
      offsets: stacked
          ? [Offset.zero, Offset(0, titleSize.height + _gap)]
          : [
              Offset(0, _top(size.height, titleSize.height)),
              Offset(
                titleSize.width + _gap,
                _top(size.height, descriptionSize.height),
              ),
            ],
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    });
    size = fit.size;
    for (final (index, child) in [_title, _description].indexed) {
      final offset = fit.offsets[index];
      final dx = switch (_textDirection) {
        TextDirection.ltr => offset.dx,
        TextDirection.rtl => size.width - offset.dx - child.size.width,
      };
      (child.parentData! as BoxParentData).offset = Offset(dx, offset.dy);
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _fit(
    constraints,
    (child, childConstraints) => child.getDryLayout(childConstraints),
  ).size;

  double _heightAt(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _title.getMinIntrinsicWidth(height),
    _description.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _title.getMaxIntrinsicWidth(height) +
      _gap +
      _description.getMaxIntrinsicWidth(height);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final fit = _fit(constraints, (child, c) => child.getDryLayout(c));
    double? highest;
    for (final (index, child) in [_title, _description].indexed) {
      final distance = child.getDryBaseline(fit.constraints[index], baseline);
      if (distance == null) continue;
      highest = math.min(
        highest ?? double.infinity,
        distance + fit.offsets[index].dy,
      );
    }
    return highest;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
