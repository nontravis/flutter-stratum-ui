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

/// The row of one inline message widget: the message, then the actions and
/// the close button at the end.
///
/// The message keeps its row while it and the whole trailing group fit the
/// width at their natural sizes. Otherwise the message takes the full width
/// and the actions and the close button move under it as one group, the
/// actions at the start and the close button at the end, so the group never
/// splits button by button. It measures the children themselves, so the tap
/// target, the text scale, and bold text count, and it answers every
/// intrinsic and dry layout query, so it sits in an `IntrinsicHeight`.
///
/// The message must lay out inside a bounded width, since it holds the
/// flexible text, and the row needs a bounded width too.
class MessageReflow extends StatelessWidget {
  const new({
    super.key,
    required this.message,
    this.actions,
    this.close,
    required this.gap,
    this.minHeight = 0,
  });

  /// The icon and the text.
  final Widget message;

  /// The buttons and the link; null draws none.
  final Widget? actions;

  /// The close button; null draws none.
  final Widget? close;

  /// The space between the message and the actions, between the actions and
  /// the close button, and, once they stack, between the message and the
  /// group under it.
  final double gap;

  /// The least height of the row; the parts center inside it.
  final double minHeight;

  @override
  Widget build(BuildContext context) => _ReflowRow(
    hasActions: actions != null,
    hasClose: close != null,
    gap: gap,
    minHeight: minHeight,
    textDirection: Directionality.of(context),
    children: [message, ?actions, ?close],
  );
}

class _ReflowRow extends MultiChildRenderObjectWidget {
  const new({
    required this.hasActions,
    required this.hasClose,
    required this.gap,
    required this.minHeight,
    required this.textDirection,
    required super.children,
  });

  final bool hasActions;
  final bool hasClose;
  final double gap;
  final double minHeight;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderReflow(
    hasActions: hasActions,
    hasClose: hasClose,
    gap: gap,
    minHeight: minHeight,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderReflow renderObject) {
    renderObject
      ..hasActions = hasActions
      ..hasClose = hasClose
      ..gap = gap
      ..minHeight = minHeight
      ..textDirection = textDirection;
  }
}

/// How a [_RenderReflow] sizes and places its children for one constraint.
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

/// The parent data of each child of a [_RenderReflow].
class _PartParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [MessageReflow].
class _RenderReflow extends RenderBox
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
    required bool hasActions,
    required bool hasClose,
    required double gap,
    required double minHeight,
    required TextDirection textDirection,
  }) : _hasActions = hasActions,
       _hasClose = hasClose,
       _gap = gap,
       _minHeight = minHeight,
       _textDirection = textDirection;

  bool _hasActions;
  set hasActions(bool value) {
    if (_hasActions == value) return;
    _hasActions = value;
    markNeedsLayout();
  }

  bool _hasClose;
  set hasClose(bool value) {
    if (_hasClose == value) return;
    _hasClose = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _minHeight;
  set minHeight(double value) {
    if (_minHeight == value) return;
    _minHeight = value;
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

  List<RenderBox> get _parts {
    final parts = <RenderBox>[];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      parts.add(child);
    }
    return parts;
  }

  _Fit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final parts = _parts;
    final message = parts.first;
    final actions = _hasActions ? parts[1] : null;
    final close = _hasClose ? parts.last : null;
    final width = constraints.maxWidth;
    final natural = BoxConstraints(maxHeight: constraints.maxHeight);
    var actionsConstraints = natural;
    var actionsSize = actions == null ? null : measure(actions, natural);
    final closeSize = close == null ? null : measure(close, natural);
    final trailing = [actionsSize, closeSize].nonNulls;
    final trailingWidth = trailing.fold(
      0.0,
      (sum, size) => sum + _gap + size.width,
    );
    final stacked =
        trailing.isNotEmpty &&
        message.getMaxIntrinsicWidth(double.infinity) + trailingWidth >
            width + _kFitSlack;
    final messageWidth = stacked ? width : math.max(0.0, width - trailingWidth);
    final messageConstraints = BoxConstraints.tightFor(width: messageWidth)
        .enforce(BoxConstraints(maxHeight: constraints.maxHeight));
    final messageSize = measure(message, messageConstraints);
    if (stacked && actions != null) {
      final room = width - (closeSize == null ? 0 : closeSize.width + _gap);
      actionsConstraints = BoxConstraints(
        maxWidth: math.max(0, room),
        maxHeight: constraints.maxHeight,
      );
      actionsSize = measure(actions, actionsConstraints);
    }
    final groupHeight = [
      actionsSize,
      closeSize,
    ].nonNulls.fold(0.0, (tallest, size) => math.max(tallest, size.height));
    final contentHeight = !stacked
        ? math.max(messageSize.height, groupHeight)
        : messageSize.height + _gap + groupHeight;
    final size = constraints.constrain(
      Size(width, math.max(contentHeight, _minHeight)),
    );
    final top = (size.height - contentHeight) / 2;
    double centered(Size part, double within, double from) =>
        from + (within - part.height) / 2;
    final messageTop = stacked ? top : centered(messageSize, size.height, 0);
    final groupTop = stacked
        ? top + messageSize.height + _gap
        : centered(Size(0, groupHeight), size.height, 0);
    final actionsStart = stacked ? 0.0 : messageWidth + _gap;
    final offsets = [
      Offset(0, messageTop),
      if (actionsSize != null)
        Offset(actionsStart, centered(actionsSize, groupHeight, groupTop)),
      if (closeSize != null)
        Offset(
          width - closeSize.width,
          centered(closeSize, groupHeight, groupTop),
        ),
    ];
    return _Fit(
      size: size,
      constraints: [
        messageConstraints,
        if (actions != null) actionsConstraints,
        if (close != null) natural,
      ],
      offsets: offsets,
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    });
    size = fit.size;
    for (final (index, child) in _parts.indexed) {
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
  double computeMinIntrinsicWidth(double height) {
    final parts = _parts;
    final trailing = parts.skip(1);
    final group = trailing.fold(
      0.0,
      (sum, child) => sum + _gap + child.getMinIntrinsicWidth(height),
    );
    return math.max(parts.first.getMinIntrinsicWidth(height), group - _gap);
  }

  @override
  double computeMaxIntrinsicWidth(double height) => _parts.indexed.fold(
    0.0,
    (sum, entry) =>
        sum +
        (entry.$1 == 0 ? 0 : _gap) +
        entry.$2.getMaxIntrinsicWidth(height),
  );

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
    for (final (index, child) in _parts.indexed) {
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
