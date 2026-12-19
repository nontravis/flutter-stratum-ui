import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lays out the content of a vertical tab that has a badge or a close button:
/// the `lead` (icon and label) with the `trail` beside it, or, when the trail
/// does not fit beside the narrowest the lead can be, under it, centered.
///
/// The lead keeps its wrap in both layouts. An end inset follows the content:
/// `besideEndInset` after the trail when they sit side by side, and
/// `stackedEndInset` after the lead when the trail sits under it.
///
/// Library-internal: the barrel never exports it; tests read it.
class TabTrailingFlow extends MultiChildRenderObjectWidget {
  new({
    super.key,
    required this.gap,
    this.besideEndInset = 0,
    this.stackedEndInset = 0,
    required Widget lead,
    required Widget trail,
  }) : super(children: [lead, trail]);

  /// The space in px between the lead and the trail when they sit side by
  /// side.
  final double gap;

  /// The space in px after the trail when the trail sits beside the lead.
  final double besideEndInset;

  /// The space in px after the lead when the trail sits under it.
  final double stackedEndInset;

  @override
  RenderTabTrailingFlow createRenderObject(BuildContext context) =>
      RenderTabTrailingFlow(
        gap: gap,
        besideEndInset: besideEndInset,
        stackedEndInset: stackedEndInset,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTabTrailingFlow renderObject,
  ) {
    renderObject
      ..gap = gap
      ..besideEndInset = besideEndInset
      ..stackedEndInset = stackedEndInset
      ..textDirection = Directionality.of(context);
  }
}

class _FlowParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [TabTrailingFlow]: its first child is the lead and
/// its second the trail.
class RenderTabTrailingFlow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FlowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FlowParentData> {
  new({
    required double gap,
    required double besideEndInset,
    required double stackedEndInset,
    required TextDirection textDirection,
  }) : _gap = gap,
       _besideEndInset = besideEndInset,
       _stackedEndInset = stackedEndInset,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _besideEndInset;
  set besideEndInset(double value) {
    if (_besideEndInset == value) return;
    _besideEndInset = value;
    markNeedsLayout();
  }

  double _stackedEndInset;
  set stackedEndInset(double value) {
    if (_stackedEndInset == value) return;
    _stackedEndInset = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _lead => firstChild!;
  RenderBox get _trail => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FlowParentData) {
      child.parentData = _FlowParentData();
    }
  }

  /// The sizes of the lead and the trail under [constraints], and whether the
  /// trail sits beside the lead; [layoutChild] measures a child.
  ({Size lead, Size trail, bool beside}) _plan(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final loose = constraints.loosen();
    final trail = layoutChild(_trail, loose);
    final beside =
        !loose.hasBoundedWidth ||
        _lead.getMinIntrinsicWidth(double.infinity) +
                _gap +
                trail.width +
                _besideEndInset <=
            loose.maxWidth;
    final lead = layoutChild(
      _lead,
      loose.hasBoundedWidth
          ? loose.copyWith(
              maxWidth: math.max(
                0,
                beside
                    ? loose.maxWidth - _gap - trail.width - _besideEndInset
                    : loose.maxWidth - _stackedEndInset,
              ),
            )
          : loose,
    );
    return (lead: lead, trail: trail, beside: beside);
  }

  Size _sizeOf(
    ({Size lead, Size trail, bool beside}) plan,
    BoxConstraints constraints,
  ) => constraints.constrain(
    plan.beside
        ? Size(
            plan.lead.width + _gap + plan.trail.width + _besideEndInset,
            math.max(plan.lead.height, plan.trail.height),
          )
        : Size(
            math.max(plan.lead.width + _stackedEndInset, plan.trail.width),
            plan.lead.height + plan.trail.height,
          ),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeOf(
    _plan(constraints, ChildLayoutHelper.dryLayoutChild),
    constraints,
  );

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild);
    size = _sizeOf(plan, constraints);
    final lead = plan.lead;
    final trail = plan.trail;
    final double leadTop;
    final double trailTop;
    final double leadStart;
    final double trailStart;
    if (plan.beside) {
      leadTop = (size.height - lead.height) / 2;
      trailTop = (size.height - trail.height) / 2;
      leadStart = 0;
      trailStart = lead.width + _gap;
    } else {
      leadTop = 0;
      trailTop = lead.height;
      leadStart = 0;
      trailStart = (size.width - trail.width) / 2;
    }
    double xOf(double start, double width) =>
        _textDirection == TextDirection.ltr
        ? start
        : size.width - start - width;
    (_lead.parentData! as _FlowParentData).offset = Offset(
      xOf(leadStart, lead.width),
      leadTop,
    );
    (_trail.parentData! as _FlowParentData).offset = Offset(
      xOf(trailStart, trail.width),
      trailTop,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _lead.getMinIntrinsicWidth(height) + _stackedEndInset,
    _trail.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _lead.getMaxIntrinsicWidth(height) +
      _gap +
      _trail.getMaxIntrinsicWidth(height) +
      _besideEndInset;

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
