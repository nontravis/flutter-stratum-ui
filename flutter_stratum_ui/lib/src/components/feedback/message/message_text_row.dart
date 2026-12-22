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

/// The title and the description of one inline message, side by side and
/// aligned to the top.
///
/// The title keeps its one-line width and the description fills the rest and
/// wraps inside it. When the title's one-line width, the gap, and the
/// description's longest unbreakable run do not fit the row, a row that
/// [canStack] puts the title over the description, wrapping in the full
/// width; any other row narrows the title down to its own longest run so the
/// description keeps its, and stacks only once the two longest runs do not
/// fit side by side. It answers every intrinsic and dry layout query, so it
/// sits in an `IntrinsicHeight`.
///
/// The row must lay out inside a bounded width, since it holds the flexible
/// description.
class MessageTextRow extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    required this.description,
    required this.gap,
    required this.canStack,
  });

  final Widget title;
  final Widget description;

  /// The space between the title and the description, beside or under it.
  final double gap;

  /// Whether the description moves under the title once they do not fit side
  /// by side.
  final bool canStack;

  @override
  Widget build(BuildContext context) => _TextRow(
    gap: gap,
    canStack: canStack,
    textDirection: Directionality.of(context),
    children: [title, description],
  );
}

class _TextRow extends MultiChildRenderObjectWidget {
  const new({
    required this.gap,
    required this.canStack,
    required this.textDirection,
    required super.children,
  });

  final double gap;
  final bool canStack;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTextRow(
    gap: gap,
    canStack: canStack,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderTextRow renderObject) {
    renderObject
      ..gap = gap
      ..canStack = canStack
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
    required bool canStack,
    required TextDirection textDirection,
  }) : _gap = gap,
       _canStack = canStack,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  bool _canStack;
  set canStack(bool value) {
    if (_canStack == value) return;
    _canStack = value;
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

  _Fit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final width = constraints.maxWidth;
    final maxHeight = constraints.maxHeight;
    final titleWidth = _title.getMaxIntrinsicWidth(maxHeight);
    final descriptionLeast = _description.getMinIntrinsicWidth(maxHeight);
    final titleLeast = math.min(
      _title.getMinIntrinsicWidth(maxHeight),
      titleWidth,
    );
    final titleBesideLeast = _canStack ? titleWidth : titleLeast;
    final stacked = titleBesideLeast + _gap + descriptionLeast > width;
    // Beside the description, the title narrows while the description lacks
    // its longest run, but never below the title's own longest run.
    final titleBeside = (width - _gap - descriptionLeast).clamp(
      titleLeast,
      titleWidth,
    );
    final titleConstraints = BoxConstraints(
      maxWidth: stacked ? width : titleBeside,
      maxHeight: maxHeight,
    );
    final titleSize = measure(_title, titleConstraints);
    final descriptionConstraints = BoxConstraints.tightFor(
      width: stacked ? width : width - titleSize.width - _gap,
    ).enforce(BoxConstraints(maxHeight: maxHeight));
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
          : [Offset.zero, Offset(titleSize.width + _gap, 0)],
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
