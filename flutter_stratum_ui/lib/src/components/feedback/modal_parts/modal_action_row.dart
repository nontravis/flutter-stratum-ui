import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        PaintingContext,
        RenderBoxContainerDefaultsMixin;
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A tolerance for the fit check, so a row that fills the width to the last
/// fraction of a pixel stays one row.
const double _kFitSlack = 0.01;

/// How the buttons of a modal sit: in one row at its start, end, or center,
/// sharing its width, or stacked at full width.
enum ModalActionsFlow { start, end, center, fill, stack }

/// The primary, secondary, and tertiary buttons of a modal.
///
/// A button that sets no style or size takes its slot's: filled brand,
/// outline, and ghost, all large. A row whose buttons do not fit stacks them
/// at full width, the primary one first.
class ModalActionRow extends StatelessWidget {
  const new _({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.flow,
    required this.primaryLast,
    required this.gap,
    required this.stackGap,
  });

  /// The row of the passed buttons, or null when none is passed.
  static ModalActionRow? maybe({
    StratumButton? primary,
    StratumButton? secondary,
    StratumButton? tertiary,
    required ModalActionsFlow flow,
    required bool primaryLast,
    required double gap,
    required double stackGap,
  }) {
    if (primary == null && secondary == null && tertiary == null) return null;
    return ModalActionRow._(
      primary: primary,
      secondary: secondary,
      tertiary: tertiary,
      flow: flow,
      primaryLast: primaryLast,
      gap: gap,
      stackGap: stackGap,
    );
  }

  final StratumButton? primary;
  final StratumButton? secondary;
  final StratumButton? tertiary;
  final ModalActionsFlow flow;

  /// Whether one row draws tertiary, secondary, primary from its start.
  final bool primaryLast;

  /// The space between the buttons of one row.
  final double gap;

  /// The space between stacked buttons.
  final double stackGap;

  @override
  Widget build(BuildContext context) {
    final slots = [
      _slot(primary, StratumButtonStyle.filledBrand),
      _slot(secondary, StratumButtonStyle.outline),
      _slot(tertiary, StratumButtonStyle.ghost),
    ].nonNulls.toList();
    return _ActionLayout(
      flow: flow,
      primaryLast: primaryLast,
      gap: gap,
      stackGap: stackGap,
      textDirection: Directionality.of(context),
      // In drawn order, so focus and semantics meet them as they read.
      children: primaryLast ? slots.reversed.toList() : slots,
    );
  }

  Widget? _slot(StratumButton? button, StratumButtonStyle style) {
    if (button == null) return null;
    return FeedbackSlotScope(
      // Keeps a button's state when a neighbour comes or goes.
      key: ValueKey(style),
      buttonStyle: style,
      buttonSize: WidgetSize.large,
      child: button,
    );
  }
}

class _ActionLayout extends MultiChildRenderObjectWidget {
  const new({
    required this.flow,
    required this.primaryLast,
    required this.gap,
    required this.stackGap,
    required this.textDirection,
    required super.children,
  });

  final ModalActionsFlow flow;
  final bool primaryLast;
  final double gap;
  final double stackGap;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderActions(
    flow: flow,
    primaryLast: primaryLast,
    gap: gap,
    stackGap: stackGap,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderActions renderObject) {
    renderObject
      ..flow = flow
      ..primaryLast = primaryLast
      ..gap = gap
      ..stackGap = stackGap
      ..textDirection = textDirection;
  }
}

/// How a [_RenderActions] sizes and places its children for one constraint.
class _Fit {
  const new({
    required this.size,
    required this.constraints,
    required this.offsets,
  });

  final Size size;

  /// Per child, the constraints it is laid out with.
  final List<BoxConstraints> constraints;

  /// Per child, its distance from the start edge and the top.
  final List<Offset> offsets;
}

/// The parent data of each child of a [_RenderActions].
class _ActionParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [ModalActionRow].
class _RenderActions extends RenderBox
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
    required ModalActionsFlow flow,
    required bool primaryLast,
    required double gap,
    required double stackGap,
    required TextDirection textDirection,
  }) : _flow = flow,
       _primaryLast = primaryLast,
       _gap = gap,
       _stackGap = stackGap,
       _textDirection = textDirection;

  ModalActionsFlow _flow;
  set flow(ModalActionsFlow value) {
    if (_flow == value) return;
    _flow = value;
    markNeedsLayout();
  }

  bool _primaryLast;
  set primaryLast(bool value) {
    if (_primaryLast == value) return;
    _primaryLast = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _stackGap;
  set stackGap(double value) {
    if (_stackGap == value) return;
    _stackGap = value;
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
      child.parentData = _ActionParentData();
    }
  }

  List<RenderBox> get _buttons => getChildrenAsList();

  double _sumOf(Iterable<double> widths) =>
      widths.reduce((a, b) => a + b) + _gap * (widths.length - 1);

  /// The least width that keeps the buttons of [widths] in one row.
  double _rowWidthOf(List<double> widths) => _flow == ModalActionsFlow.fill
      ? _sumOf(List.filled(widths.length, widths.reduce(math.max)))
      : _sumOf(widths);

  _Fit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final buttons = _buttons;
    final natural = [
      for (final button in buttons) button.getDryLayout(const BoxConstraints()),
    ];
    final widths = [for (final size in natural) size.width];
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : constraints.constrainWidth(
            _flow == ModalActionsFlow.stack
                ? widths.reduce(math.max)
                : _rowWidthOf(widths),
          );
    final stacked =
        _flow == ModalActionsFlow.stack ||
        _rowWidthOf(widths) > width + _kFitSlack;
    return stacked
        ? _stacked(constraints, width, measure)
        : _row(constraints, width, widths, measure);
  }

  /// One button per line, each as wide as the row, the primary one first.
  _Fit _stacked(
    BoxConstraints constraints,
    double width,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final buttons = _buttons;
    final childConstraints = BoxConstraints.tightFor(width: width);
    final offsets = List.filled(buttons.length, Offset.zero);
    var bottom = -_stackGap;
    for (var line = 0; line < buttons.length; line++) {
      final index = _primaryLast ? buttons.length - 1 - line : line;
      final top = bottom + _stackGap;
      offsets[index] = Offset(0, top);
      bottom = top + measure(buttons[index], childConstraints).height;
    }
    return _Fit(
      size: constraints.constrain(Size(width, bottom)),
      constraints: List.filled(buttons.length, childConstraints),
      offsets: offsets,
    );
  }

  /// The buttons side by side, their tops level.
  _Fit _row(
    BoxConstraints constraints,
    double width,
    List<double> widths,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final buttons = _buttons;
    final share = (width - _gap * (buttons.length - 1)) / buttons.length;
    final childConstraints = _flow == ModalActionsFlow.fill
        ? BoxConstraints.tightFor(width: share)
        : const BoxConstraints();
    final sizes = [
      for (final button in buttons) measure(button, childConstraints),
    ];
    final free = width - _sumOf([for (final size in sizes) size.width]);
    var start = switch (_flow) {
      ModalActionsFlow.end => free,
      ModalActionsFlow.center => free / 2,
      ModalActionsFlow.start ||
      ModalActionsFlow.fill ||
      ModalActionsFlow.stack => 0.0,
    };
    final offsets = <Offset>[];
    for (final size in sizes) {
      offsets.add(Offset(start, 0));
      start += size.width + _gap;
    }
    final height = sizes.map((size) => size.height).reduce(math.max);
    return _Fit(
      size: constraints.constrain(Size(width, height)),
      constraints: List.filled(buttons.length, childConstraints),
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
    for (final (index, child) in _buttons.indexed) {
      final offset = fit.offsets[index];
      final dx = switch (_textDirection) {
        TextDirection.ltr => offset.dx,
        TextDirection.rtl => size.width - offset.dx - child.size.width,
      };
      (child.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
        dx,
        offset.dy,
      );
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

  /// The widest button, which a stack needs.
  @override
  double computeMinIntrinsicWidth(double height) => _buttons
      .map((button) => button.getMinIntrinsicWidth(height))
      .reduce(math.max);

  @override
  double computeMaxIntrinsicWidth(double height) {
    final widths = [
      for (final button in _buttons) button.getMaxIntrinsicWidth(height),
    ];
    return _flow == ModalActionsFlow.stack
        ? widths.reduce(math.max)
        : _rowWidthOf(widths);
  }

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
    for (final (index, child) in _buttons.indexed) {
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
