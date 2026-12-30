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
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions_run.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A tolerance for the fit check, so a row that fills the width to the last
/// fraction of a pixel stays one row.
const double _kFitSlack = 0.01;

/// The least width of a field beside the primary button. A field has no
/// natural width, so without one it would shrink to nothing before the row
/// stacks.
const double _kFieldMinWidth = 200;

/// The primary, secondary, and tertiary buttons of a modal, or a field with
/// its primary button.
///
/// A button that sets no style or size takes its slot's: filled brand,
/// outline, and ghost, all large. The buttons lie as [position] says for any
/// row of actions, the primary one on top of a stack or a column.
///
/// With a field, the row draws the field, which takes the width left, then
/// the primary button, centered on the field's box; a field that sets no size
/// is large. When the two do not fit, the button goes below at full width. A
/// vertical position puts it below too, in a centred column of at most 400 px.
class ModalActionRow extends StatefulWidget {
  const new _({
    required this.field,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.primaryFocus,
    required this.secondaryFocus,
    required this.tertiaryFocus,
    required this.position,
    required this.primaryLast,
    required this.space,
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
    required StratumBottomActionsPosition position,
    required bool primaryLast,
    required StratumSpaceTokens space,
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
      position: position,
      primaryLast: primaryLast,
      space: space,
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
  final StratumBottomActionsPosition position;

  /// Whether one row draws tertiary, secondary, primary from its start; a row
  /// with a field ignores it.
  final bool primaryLast;

  /// The tokens the gaps come from.
  final StratumSpaceTokens space;

  @override
  State<ModalActionRow> createState() => _ModalActionRowState();
}

class _ModalActionRowState extends State<ModalActionRow> {
  /// Keeps the primary button's state when a field comes or goes.
  final GlobalKey _primaryKey = GlobalKey(debugLabel: 'ModalPrimary');

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final primary = _slot(
      widget.primary,
      StratumButtonStyle.filledBrand,
      widget.primaryFocus,
      key: _primaryKey,
    );
    if (field != null) {
      return _FieldLayout(
        columnWidth: widget.position == StratumBottomActionsPosition.vertical
            ? bottomActionsColumnWidth
            : null,
        gap: widget.space.md,
        stackGap: widget.space.sm,
        textDirection: Directionality.of(context),
        children: [
          FeedbackSlotScope(
            key: const ValueKey('field'),
            fieldSize: WidgetSize.large,
            child: field,
          ),
          ?primary,
        ],
      );
    }
    // Each button with whether it shares a horizontal responsive row.
    final slots = [
      if (primary != null) (primary, true),
      if (_slot(
            widget.secondary,
            StratumButtonStyle.outline,
            widget.secondaryFocus,
          )
          case final secondary?)
        (secondary, true),
      if (_slot(widget.tertiary, StratumButtonStyle.ghost, widget.tertiaryFocus)
          case final tertiary?)
        (tertiary, false),
    ];
    // In drawn order, so focus and semantics meet them as they read.
    final drawn = widget.primaryLast ? slots.reversed.toList() : slots;
    return BottomActionsRun.positioned(
      position: widget.position,
      fills: [for (final (_, fills) in drawn) fills],
      space: widget.space,
      lastOnTop: widget.primaryLast,
      children: [for (final (button, _) in drawn) button],
    );
  }

  Widget? _slot(
    StratumButton? button,
    StratumButtonStyle style,
    FocusNode? focusNode, {
    Key? key,
  }) {
    if (button == null) return null;
    return FeedbackSlotScope(
      // Keeps a button's state when a neighbour comes or goes.
      key: key ?? ValueKey(style),
      buttonStyle: style,
      buttonSize: WidgetSize.large,
      child: focusNode == null
          ? button
          : ButtonFocusNode(focusNode: focusNode, child: button),
    );
  }
}

class _FieldLayout extends MultiChildRenderObjectWidget {
  const new({
    required this.columnWidth,
    required this.gap,
    required this.stackGap,
    required this.textDirection,
    required super.children,
  });

  /// The greatest width in px of the centred column of a vertical position;
  /// null lays the button beside the field.
  final double? columnWidth;
  final double gap;
  final double stackGap;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFieldRow(
    columnWidth: columnWidth,
    gap: gap,
    stackGap: stackGap,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderFieldRow renderObject) {
    renderObject
      ..columnWidth = columnWidth
      ..gap = gap
      ..stackGap = stackGap
      ..textDirection = textDirection;
  }
}

/// How a [_RenderFieldRow] sizes and places its children for one constraint.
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

/// The parent data of each child of a [_RenderFieldRow].
class _ActionParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of a [ModalActionRow] with a field.
class _RenderFieldRow extends RenderBox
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
    required double? columnWidth,
    required double gap,
    required double stackGap,
    required TextDirection textDirection,
  }) : _columnWidth = columnWidth,
       _gap = gap,
       _stackGap = stackGap,
       _textDirection = textDirection;

  double? _columnWidth;
  set columnWidth(double? value) {
    if (_columnWidth == value) return;
    _columnWidth = value;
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

  /// The field, then the primary button beside it or below it.
  _Fit _fit(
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
        _columnWidth != null ||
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
      : _kFieldMinWidth + _gap + buttonWidth;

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

  /// The field over the button, both as wide as the row or as the centred
  /// column of a vertical position.
  _Fit _stacked(
    BoxConstraints constraints,
    double width,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final part = math.min(width, _columnWidth ?? double.infinity);
    final childConstraints = BoxConstraints.tightFor(width: part);
    final offsets = <Offset>[];
    var bottom = -_stackGap;
    for (final child in _buttons) {
      final top = bottom + _stackGap;
      offsets.add(Offset((width - part) / 2, top));
      bottom = top + measure(child, childConstraints).height;
    }
    return _Fit(
      size: constraints.constrain(Size(width, bottom)),
      constraints: List.filled(offsets.length, childConstraints),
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
  double computeMinIntrinsicWidth(double height) => [
    _kFieldMinWidth,
    for (final button in _buttons.skip(1)) button.getMinIntrinsicWidth(height),
  ].reduce(math.max);

  @override
  double computeMaxIntrinsicWidth(double height) {
    final buttonWidth = _buttons
        .skip(1)
        .firstOrNull
        ?.getMaxIntrinsicWidth(height);
    return _columnWidth != null
        ? math.max(_kFieldMinWidth, buttonWidth ?? 0)
        : _fieldRowWidthOf(buttonWidth);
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
