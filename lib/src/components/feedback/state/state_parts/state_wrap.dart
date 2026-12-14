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

/// A tolerance for the fit check, so a row that fills the width to the last
/// fraction of a pixel stays one row.
const double _kFitSlack = 0.01;

/// The graphic and the content of a state section: side by side while the
/// content keeps its least width beside the graphic and the row stands no
/// taller than the stack, else the content under the graphic at the full
/// width.
///
/// It answers every intrinsic and dry layout query, so it sits in an
/// `IntrinsicHeight`. It needs a bounded width.
class StateWrap extends MultiChildRenderObjectWidget {
  // Not const: a const constructor cannot build the children list.
  new({
    super.key,
    required Widget graphic,
    required Widget content,
    required this.gap,
    required this.contentMinWidth,
    this.center = false,
    this.centerVertically = false,
    this.graphicMinWidth = 0,
  }) : super(children: [graphic, content]);

  /// The space between the graphic and the content, in a row or a column.
  final double gap;

  /// The least width the content keeps beside the graphic.
  final double contentMinWidth;

  /// Whether both slots share the row and center, instead of both sitting at
  /// the start edge and the top.
  ///
  /// A centered graphic fills its slot, so only [graphicMinWidth] counts and
  /// the graphic's own width is never measured.
  final bool center;

  /// Whether the graphic and the content center on each other vertically
  /// while they sit beside each other, instead of both sitting at the top; a
  /// [center] row always does.
  final bool centerVertically;

  /// The least width of the graphic; when not [center], its own width wins
  /// when wider.
  final double graphicMinWidth;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStateWrap(
    gap: gap,
    contentMinWidth: contentMinWidth,
    center: center,
    centerVertically: centerVertically,
    graphicMinWidth: graphicMinWidth,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderStateWrap)
      ..gap = gap
      ..contentMinWidth = contentMinWidth
      ..center = center
      ..centerVertically = centerVertically
      ..graphicMinWidth = graphicMinWidth
      ..textDirection = Directionality.of(context);
  }
}

/// How a [_RenderStateWrap] sizes and places its two children for one
/// constraint.
class _Fit {
  const new({
    required this.size,
    required this.constraints,
    required this.offsets,
    required this.isBeside,
  });

  final Size size;

  /// Whether the content sits beside the graphic, not under it.
  final bool isBeside;

  /// Per child, the constraints it was last measured with.
  final List<BoxConstraints> constraints;

  /// Per child, its distance from the start edge and the top.
  final List<Offset> offsets;
}

/// The parent data of each child of a [_RenderStateWrap].
class _SlotParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [StateWrap].
class _RenderStateWrap extends RenderBox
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
    required double contentMinWidth,
    required bool center,
    required bool centerVertically,
    required double graphicMinWidth,
    required TextDirection textDirection,
  }) : _gap = gap,
       _contentMinWidth = contentMinWidth,
       _center = center,
       _centerVertically = centerVertically,
       _graphicMinWidth = graphicMinWidth,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _contentMinWidth;
  set contentMinWidth(double value) {
    if (_contentMinWidth == value) return;
    _contentMinWidth = value;
    markNeedsLayout();
  }

  bool _center;
  set center(bool value) {
    if (_center == value) return;
    _center = value;
    markNeedsLayout();
  }

  bool _centerVertically;
  set centerVertically(bool value) {
    if (_centerVertically == value) return;
    _centerVertically = value;
    markNeedsLayout();
  }

  double _graphicMinWidth;
  set graphicMinWidth(double value) {
    if (_graphicMinWidth == value) return;
    _graphicMinWidth = value;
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
      child.parentData = _SlotParentData();
    }
  }

  RenderBox get _graphic => firstChild!;

  RenderBox get _content => lastChild!;

  /// The graphic's width: its least width when centered, else its own widest
  /// width raised to its least width.
  double _graphicWidth(double height) => _center
      ? _graphicMinWidth
      : math.max(_graphic.getMaxIntrinsicWidth(height), _graphicMinWidth);

  bool _fitsBeside(double width, double graphicWidth) =>
      graphicWidth + _gap + _contentMinWidth <= width + _kFitSlack;

  /// Whether the last layout picked the row; the next one weighs that
  /// arrangement last, so a pick that holds is the one already laid out.
  bool _lastPickedBeside = true;

  /// The arrangement for [constraints]: beside while the content keeps its
  /// least width there and the row stands no taller than the stacked column,
  /// else stacked.
  ///
  /// Both arrangements are weighed with [measure], so a layout lays the
  /// children out and a dry or intrinsic query asks only its own kind. The
  /// last layout's pick is weighed last, so a layout that keeps it lays each
  /// child out twice. An unbounded width has no stacked column to weigh, so
  /// a fit keeps the row.
  _Fit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final width = constraints.maxWidth;
    final graphicWidth = _graphicWidth(constraints.maxHeight);
    if (!_fitsBeside(width, graphicWidth)) {
      return _stacked(constraints, graphicWidth, measure);
    }
    if (!width.isFinite) return _beside(constraints, graphicWidth, measure);
    final _Fit row;
    final _Fit column;
    if (_lastPickedBeside) {
      column = _stacked(constraints, graphicWidth, measure);
      row = _beside(constraints, graphicWidth, measure);
    } else {
      row = _beside(constraints, graphicWidth, measure);
      column = _stacked(constraints, graphicWidth, measure);
    }
    return row.size.height <= column.size.height + _kFitSlack ? row : column;
  }

  /// [child]'s size at the widest of [constraints], read from its intrinsic
  /// height.
  static Size _intrinsicSize(RenderBox child, BoxConstraints constraints) =>
      Size(
        constraints.minWidth,
        child.getMaxIntrinsicHeight(constraints.maxWidth),
      );

  _Fit _beside(
    BoxConstraints constraints,
    double graphicWidth,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final width = constraints.maxWidth;
    final maxHeight = constraints.maxHeight;
    // An unbounded width has no half to share, so a centered row keeps the
    // graphic's own width, as the start-aligned row does.
    final slot = _center && width.isFinite
        ? ((width - _gap) / 2)
              .clamp(
                graphicWidth,
                math.max(graphicWidth, width - _gap - _contentMinWidth),
              )
              .toDouble()
        : graphicWidth;
    final graphicConstraints = BoxConstraints(
      minWidth: graphicWidth,
      maxWidth: slot,
      maxHeight: maxHeight,
    );
    final contentConstraints = BoxConstraints(
      minWidth: width - _gap - slot,
      maxWidth: width - _gap - slot,
      maxHeight: maxHeight,
    );
    final graphicSize = measure(_graphic, graphicConstraints);
    final contentSize = measure(_content, contentConstraints);
    final size = constraints.constrain(
      Size(width, math.max(graphicSize.height, contentSize.height)),
    );
    double top(Size part) =>
        _center || _centerVertically ? (size.height - part.height) / 2 : 0;
    final graphicStart = _center ? (slot - graphicSize.width) / 2 : 0.0;
    return _Fit(
      isBeside: true,
      size: size,
      constraints: [graphicConstraints, contentConstraints],
      offsets: [
        Offset(graphicStart, top(graphicSize)),
        Offset(slot + _gap, top(contentSize)),
      ],
    );
  }

  _Fit _stacked(
    BoxConstraints constraints,
    double graphicWidth,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final width = constraints.maxWidth;
    final maxHeight = constraints.maxHeight;
    final least = math.min(graphicWidth, width);
    final graphicConstraints = BoxConstraints(
      minWidth: least,
      maxWidth: _center ? width : least,
      maxHeight: maxHeight,
    );
    final contentConstraints = BoxConstraints.tightFor(width: width)
        .enforce(BoxConstraints(maxHeight: maxHeight));
    final graphicSize = measure(_graphic, graphicConstraints);
    final contentSize = measure(_content, contentConstraints);
    final graphicStart = _center ? (width - graphicSize.width) / 2 : 0.0;
    return _Fit(
      isBeside: false,
      size: constraints.constrain(
        Size(width, graphicSize.height + _gap + contentSize.height),
      ),
      constraints: [graphicConstraints, contentConstraints],
      offsets: [Offset(graphicStart, 0), Offset(0, graphicSize.height + _gap)],
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    });
    size = fit.size;
    _lastPickedBeside = fit.isBeside;
    for (final (index, child) in [_graphic, _content].indexed) {
      // A no-op for the arrangement measured last; lays the winner out again
      // when the pick flips.
      child.layout(fit.constraints[index], parentUsesSize: true);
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

  /// The height at [width], from each child's intrinsic height at its slot
  /// width, so a child that fixes its own height never asks its descendants.
  double _heightAt(double width) =>
      _fit(BoxConstraints(maxWidth: width), _intrinsicSize).size.height;

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(_graphicWidth(height), _content.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _graphicWidth(height) +
      _gap +
      math.max(_content.getMaxIntrinsicWidth(height), _contentMinWidth);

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
    for (final (index, child) in [_graphic, _content].indexed) {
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
