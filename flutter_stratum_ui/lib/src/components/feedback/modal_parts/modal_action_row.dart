import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        PaintingContext,
        RenderBoxContainerDefaultsMixin,
        RenderConstrainedBox,
        RenderEditable,
        RenderFlex,
        RenderPositionedBox;
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A tolerance for the fit check, so a row that fills the width to the last
/// fraction of a pixel stays one row.
const double _kFitSlack = 0.01;

/// The least width of a field beside the primary button. A field has no
/// natural width, so without one it would shrink to nothing before the row
/// stacks.
const double _kFieldMinWidth = 200;

/// How the buttons of a modal sit: in one row at its start, end, or center,
/// sharing its width, or stacked at full width.
enum ModalActionsFlow { start, end, center, fill, stack }

/// The primary, secondary, and tertiary buttons of a modal, or a field with
/// its primary button.
///
/// A button that sets no style or size takes its slot's: filled brand,
/// outline, and ghost, all large. A row whose buttons do not fit stacks them
/// at full width, the primary one first.
///
/// With a field, the row draws the field, which takes the width left, then
/// the primary button, centered on the field's box; a field that sets no size
/// is large. When the two do not fit, or the flow is stack, the button goes
/// below at full width.
class ModalActionRow extends StatelessWidget {
  const new _({
    required this.field,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.primaryFocus,
    required this.secondaryFocus,
    required this.tertiaryFocus,
    required this.flow,
    required this.primaryLast,
    required this.gap,
    required this.stackGap,
  });

  /// The row of the passed field and buttons, or null when none is passed.
  /// A [field] drops the [secondary] and [tertiary] buttons.
  static ModalActionRow? maybe({
    Widget? field,
    StratumButton? primary,
    StratumButton? secondary,
    StratumButton? tertiary,
    FocusNode? primaryFocus,
    FocusNode? secondaryFocus,
    FocusNode? tertiaryFocus,
    required ModalActionsFlow flow,
    required bool primaryLast,
    required double gap,
    required double stackGap,
  }) {
    final others = field == null ? (secondary, tertiary) : (null, null);
    if ([field, primary, others.$1, others.$2].nonNulls.isEmpty) return null;
    return ModalActionRow._(
      field: field,
      primary: primary,
      secondary: others.$1,
      tertiary: others.$2,
      primaryFocus: primaryFocus,
      secondaryFocus: secondaryFocus,
      tertiaryFocus: tertiaryFocus,
      flow: flow,
      primaryLast: primaryLast,
      gap: gap,
      stackGap: stackGap,
    );
  }

  final Widget? field;
  final StratumButton? primary;
  final StratumButton? secondary;
  final StratumButton? tertiary;

  /// The node each button takes in place of one of its own.
  final FocusNode? primaryFocus;
  final FocusNode? secondaryFocus;
  final FocusNode? tertiaryFocus;
  final ModalActionsFlow flow;

  /// Whether one row draws tertiary, secondary, primary from its start; a row
  /// with a field ignores it.
  final bool primaryLast;

  /// The space between the buttons of one row.
  final double gap;

  /// The space between stacked buttons.
  final double stackGap;

  @override
  Widget build(BuildContext context) {
    final field = this.field;
    final slots = [
      if (field != null)
        FeedbackSlotScope(
          key: const ValueKey('field'),
          fieldSize: WidgetSize.large,
          child: field,
        ),
      _slot(primary, StratumButtonStyle.filledBrand, primaryFocus),
      _slot(secondary, StratumButtonStyle.outline, secondaryFocus),
      _slot(tertiary, StratumButtonStyle.ghost, tertiaryFocus),
    ].nonNulls.toList();
    return _ActionLayout(
      flow: flow,
      hasField: field != null,
      primaryLast: primaryLast,
      gap: gap,
      stackGap: stackGap,
      textDirection: Directionality.of(context),
      // In drawn order, so focus and semantics meet them as they read.
      children: primaryLast && field == null ? slots.reversed.toList() : slots,
    );
  }

  Widget? _slot(
    StratumButton? button,
    StratumButtonStyle style,
    FocusNode? focusNode,
  ) {
    if (button == null) return null;
    return FeedbackSlotScope(
      // Keeps a button's state when a neighbour comes or goes.
      key: ValueKey(style),
      buttonStyle: style,
      buttonSize: WidgetSize.large,
      child: focusNode == null
          ? button
          : ButtonFocusNode(focusNode: focusNode, child: button),
    );
  }
}

class _ActionLayout extends MultiChildRenderObjectWidget {
  const new({
    required this.flow,
    required this.hasField,
    required this.primaryLast,
    required this.gap,
    required this.stackGap,
    required this.textDirection,
    required super.children,
  });

  final ModalActionsFlow flow;

  /// Whether the first child is a field.
  final bool hasField;
  final bool primaryLast;
  final double gap;
  final double stackGap;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderActions(
    flow: flow,
    hasField: hasField,
    primaryLast: primaryLast,
    gap: gap,
    stackGap: stackGap,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderActions renderObject) {
    renderObject
      ..flow = flow
      ..hasField = hasField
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
    required bool hasField,
    required bool primaryLast,
    required double gap,
    required double stackGap,
    required TextDirection textDirection,
  }) : _flow = flow,
       _hasField = hasField,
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

  bool _hasField;
  set hasField(bool value) {
    if (_hasField == value) return;
    _hasField = value;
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
    if (_hasField) return _fieldFit(constraints, measure);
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

  /// The field, then the primary button beside it or below it.
  _Fit _fieldFit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final [field, ...rest] = _buttons;
    final button = rest.firstOrNull;
    final buttonWidth = button?.getDryLayout(const BoxConstraints()).width;
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : constraints.constrainWidth(_fieldRowWidthOf(buttonWidth));
    if (button == null || buttonWidth == null) {
      final childConstraints = BoxConstraints.tightFor(width: width);
      final size = measure(field, childConstraints);
      return _Fit(
        size: constraints.constrain(size),
        constraints: [childConstraints],
        offsets: const [Offset.zero],
      );
    }
    final stacked =
        _flow == ModalActionsFlow.stack ||
        _fieldRowWidthOf(buttonWidth) > width + _kFitSlack;
    if (stacked) return _stacked(constraints, width, measure);

    final fieldConstraints = BoxConstraints.tightFor(
      width: width - _gap - buttonWidth,
    );
    final fieldSize = measure(field, fieldConstraints);
    final buttonSize = measure(button, const BoxConstraints());
    final box = _boxSpanOf(field, fieldConstraints, fieldSize);
    final centered = box.top + (box.height - buttonSize.height) / 2;
    // A button taller than a box with no label above it pushes the field down.
    final shift = math.max(0.0, -centered);
    final height = math.max(fieldSize.height, centered + buttonSize.height);
    return _Fit(
      size: constraints.constrain(Size(width, height + shift)),
      constraints: [fieldConstraints, const BoxConstraints()],
      offsets: [
        Offset(0, shift),
        Offset(fieldSize.width + _gap, centered + shift),
      ],
    );
  }

  /// The least width of one row of a field and a button [buttonWidth] wide,
  /// or of the field alone.
  double _fieldRowWidthOf(double? buttonWidth) => buttonWidth == null
      ? _kFieldMinWidth
      : _sumOf([_kFieldMinWidth, buttonWidth]);

  /// Where the box of [field], laid out with [constraints] at [size], sits in
  /// it: below its label and above its message, or all of it when it draws no
  /// field frame.
  ///
  /// The frame exposes no box position, and layout may not read the size of a
  /// grandchild, so the parts around the box are measured dry.
  ({double top, double height}) _boxSpanOf(
    RenderBox field,
    BoxConstraints constraints,
    Size size,
  ) {
    final frame = _columnIn(field, constraints);
    if (frame == null) return (top: 0, height: size.height);
    final (column, width) = frame;
    var top = 0.0;
    var below = 0.0;
    var foundBox = false;
    for (final part in column.getChildrenAsList()) {
      if (!foundBox && _holdsEditable(part)) {
        foundBox = true;
        continue;
      }
      final extent =
          part.getDryLayout(BoxConstraints(maxWidth: width)).height +
          column.spacing;
      if (foundBox) {
        below += extent;
      } else {
        top += extent;
      }
    }
    return (top: top, height: size.height - top - below);
  }

  /// The first column under [node], which in a field is its frame's, with the
  /// width it lays its parts out in when [node] gets [constraints].
  (RenderFlex, double)? _columnIn(
    RenderObject node,
    BoxConstraints constraints,
  ) {
    if (node is RenderFlex && node.direction == Axis.vertical) {
      return (node, constraints.maxWidth);
    }
    // What a field narrows itself with, such as a custom width.
    final inner = switch (node) {
      RenderPositionedBox() => constraints.loosen(),
      RenderConstrainedBox(:final additionalConstraints) =>
        additionalConstraints.enforce(constraints),
      _ => constraints,
    };
    (RenderFlex, double)? found;
    node.visitChildren((child) => found ??= _columnIn(child, inner));
    return found;
  }

  bool _holdsEditable(RenderObject node) {
    if (node is RenderEditable) return true;
    var holds = false;
    node.visitChildren((child) => holds = holds || _holdsEditable(child));
    return holds;
  }

  /// One child per line, each as wide as the row: the field or else the
  /// primary button first.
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
      final index = _primaryLast && !_hasField
          ? buttons.length - 1 - line
          : line;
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

  /// The widest child, which a stack needs.
  @override
  double computeMinIntrinsicWidth(double height) {
    final [first, ...rest] = _buttons;
    return [
      if (_hasField) _kFieldMinWidth else first.getMinIntrinsicWidth(height),
      for (final button in rest) button.getMinIntrinsicWidth(height),
    ].reduce(math.max);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    if (_hasField) {
      final button = _buttons.skip(1).firstOrNull;
      final buttonWidth = button?.getMaxIntrinsicWidth(height);
      return _flow == ModalActionsFlow.stack
          ? math.max(_kFieldMinWidth, buttonWidth ?? 0)
          : _fieldRowWidthOf(buttonWidth);
    }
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
