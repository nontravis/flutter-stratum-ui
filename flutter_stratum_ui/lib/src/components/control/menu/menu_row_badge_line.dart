import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show BoxHitTestResult, BoxParentData, PipelineOwner, RenderProxyBox;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The most of its row a text badge takes.
const double _maxRowShare = 0.5;

/// Wraps a whole menu row, padding included, and hands the row's max width to
/// the [MenuRowBadgeLine] below it, so the line caps its badge by the row.
///
/// A menu that hugs its rows sizes them by intrinsic width, which a
/// [LayoutBuilder] has none of; this box answers with its child's.
class MenuRowWidth extends SingleChildRenderObjectWidget {
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMenuRowWidth();
}

class _RenderMenuRowWidth extends RenderProxyBox {
  RenderMenuRowBadgeLine? _line;

  /// The row's max width at the last layout; infinite when unbounded.
  double _rowWidth = double.infinity;

  @override
  void performLayout() {
    final rowWidth = constraints.maxWidth;
    if (_rowWidth != rowWidth) {
      _rowWidth = rowWidth;
      // The line sits below this box, so only a layout callback may dirty it.
      invokeLayoutCallback<BoxConstraints>((_) => _line?.markNeedsLayout());
    }
    super.performLayout();
  }
}

/// The [label] of a menu row and, [gap] after it, the [badge], both centered
/// on the cross axis.
///
/// The badge keeps its own width while the line has room, and the label takes
/// what is left. With [capsBadge] the badge also takes at most half the width
/// of the [MenuRowWidth] above.
class MenuRowBadgeLine
    extends SlottedMultiChildRenderObjectWidget<MenuRowLineSlot, RenderBox> {
  const new({
    super.key,
    required this.label,
    this.badge,
    required this.capsBadge,
    required this.gap,
  });

  final Widget label;
  final Widget? badge;

  /// Whether the badge stops at half the row, as a text does and a count does
  /// not.
  final bool capsBadge;

  /// The space between the label and the badge, in logical px.
  final double gap;

  @override
  Iterable<MenuRowLineSlot> get slots => MenuRowLineSlot.values;

  @override
  Widget? childForSlot(MenuRowLineSlot slot) => switch (slot) {
    MenuRowLineSlot.label => label,
    MenuRowLineSlot.badge => badge,
  };

  @override
  SlottedContainerRenderObjectMixin<MenuRowLineSlot, RenderBox>
  createRenderObject(BuildContext context) => RenderMenuRowBadgeLine(
    capsBadge: capsBadge,
    gap: gap,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMenuRowBadgeLine renderObject,
  ) {
    renderObject
      ..capsBadge = capsBadge
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

/// The parts of a [MenuRowBadgeLine].
enum MenuRowLineSlot { label, badge }

/// The size of each part of a line for one constraint.
class _LineFit {
  const new({
    required this.labelConstraints,
    required this.label,
    required this.badge,
    required this.size,
  });

  final BoxConstraints labelConstraints;
  final Size label;

  /// Null while the line has no badge.
  final Size? badge;

  /// The size of the whole line.
  final Size size;
}

/// The render object of [MenuRowBadgeLine].
class RenderMenuRowBadgeLine extends RenderBox
    with SlottedContainerRenderObjectMixin<MenuRowLineSlot, RenderBox> {
  new({
    required bool capsBadge,
    required double gap,
    required TextDirection textDirection,
  }) : _capsBadge = capsBadge,
       _gap = gap,
       _textDirection = textDirection;

  bool _capsBadge;
  set capsBadge(bool value) {
    if (_capsBadge == value) return;
    _capsBadge = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  _RenderMenuRowWidth? _row;

  RenderBox get _label => childForSlot(MenuRowLineSlot.label)!;

  RenderBox? get _badge => childForSlot(MenuRowLineSlot.badge);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderMenuRowWidth) {
      above = above.parent;
    }
    _row = above as _RenderMenuRowWidth?;
    _row?._line = this;
  }

  @override
  void detach() {
    if (_row?._line == this) _row!._line = null;
    _row = null;
    super.detach();
  }

  /// The widest the badge may be in a line of [lineWidth].
  double _badgeLimit(double lineWidth) {
    if (!lineWidth.isFinite) return double.infinity;
    final room = math.max(0.0, lineWidth - _gap);
    final rowWidth = _row?._rowWidth ?? double.infinity;
    return _capsBadge ? math.min(rowWidth * _maxRowShare, room) : room;
  }

  /// What a badge of [badgeWidth] leaves the label in a line of [lineWidth].
  double _labelRoom(double lineWidth, double badgeWidth) =>
      math.max(0, lineWidth - _gap - badgeWidth);

  _LineFit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final lineWidth = constraints.maxWidth;
    final maxHeight = constraints.maxHeight;
    final badge = _badge;
    final badgeSize = badge == null
        ? null
        : measure(
            badge,
            BoxConstraints(
              maxWidth: _badgeLimit(lineWidth),
              maxHeight: maxHeight,
            ),
          );
    final labelWidth = badgeSize == null
        ? lineWidth
        : _labelRoom(lineWidth, badgeSize.width);
    final labelConstraints = BoxConstraints(
      minWidth: labelWidth.isFinite ? labelWidth : 0,
      maxWidth: labelWidth,
      maxHeight: maxHeight,
    );
    final labelSize = measure(_label, labelConstraints);
    final natural =
        labelSize.width + (badgeSize == null ? 0 : _gap + badgeSize.width);
    return _LineFit(
      labelConstraints: labelConstraints,
      label: labelSize,
      badge: badgeSize,
      size: constraints.constrain(
        Size(
          lineWidth.isFinite ? lineWidth : natural,
          math.max(labelSize.height, badgeSize?.height ?? 0),
        ),
      ),
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    });
    size = fit.size;
    final isLeftToRight = _textDirection == TextDirection.ltr;
    _place(_label, fit.label, atLeft: isLeftToRight);
    if ((_badge, fit.badge) case (final badge?, final badgeSize?)) {
      _place(badge, badgeSize, atLeft: !isLeftToRight);
    }
  }

  /// Sets [child] at the left or right edge, centered on the cross axis.
  void _place(RenderBox child, Size childSize, {required bool atLeft}) {
    (child.parentData! as BoxParentData).offset = Offset(
      atLeft ? 0 : size.width - childSize.width,
      _centeredTop(size, childSize),
    );
  }

  double _centeredTop(Size line, Size child) =>
      (line.height - child.height) / 2;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _fit(
    constraints,
    (child, childConstraints) => child.getDryLayout(childConstraints),
  ).size;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _label.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + (_label.parentData! as BoxParentData).offset.dy;
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final fit = _fit(
      constraints,
      (child, childConstraints) => child.getDryLayout(childConstraints),
    );
    final distance = _label.getDryBaseline(fit.labelConstraints, baseline);
    if (distance == null) return null;
    return distance + _centeredTop(fit.size, fit.label);
  }

  double _intrinsicWidth(double Function(RenderBox child) widthOf) {
    final badge = _badge;
    return widthOf(_label) + (badge == null ? 0 : _gap + widthOf(badge));
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMaxIntrinsicWidth(height));

  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    final badge = _badge;
    if (badge == null) return heightOf(_label, width);
    final badgeWidth = math.min(
      badge.getMaxIntrinsicWidth(double.infinity),
      _badgeLimit(width),
    );
    return math.max(
      heightOf(_label, _labelRoom(width, badgeWidth)),
      heightOf(badge, badgeWidth),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMaxIntrinsicHeight(width),
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final isHit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (isHit) return true;
    }
    return false;
  }
}
