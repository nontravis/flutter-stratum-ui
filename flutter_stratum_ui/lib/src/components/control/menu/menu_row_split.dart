import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show BoxHitTestResult, BoxParentData, ChildLayoutHelper, ChildLayouter;
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lays a menu row out as two press targets with a [line] between them, all at
/// the height of the taller side.
///
/// The [control] and the [line] keep their own widths and the [content] takes
/// the rest. The control's tap area and semantics node reach past its drawn
/// box over the line, and on over the content up to [minimumTarget], never past
/// the row. They stop short of that where the content would keep less than
/// [minimumTarget] for itself.
class MenuRowSplit extends StatelessWidget {
  const new({
    super.key,
    required this.control,
    required this.line,
    required this.content,
    required this.controlAtEnd,
    required this.minimumTarget,
  });

  /// The side that sets the value, a surface with `TapTargetSize.hitOnly`.
  final Widget control;

  /// Drawn at its own width, at the height of the row; a press on it goes to
  /// the [control].
  final Widget line;

  /// The side that opens something else, a surface with
  /// `TapTargetSize.shrinkWrap`.
  final Widget content;

  /// Whether the [control] stands after the [content] in reading order.
  final bool controlAtEnd;

  /// The smallest tap target of a side; its height is not used, as both sides
  /// take the height of the row.
  final Size minimumTarget;

  @override
  Widget build(BuildContext context) => HitOnlyRegion(
    child: _SplitLayout(
      control: control,
      line: line,
      content: content,
      isControlOnLeft:
          controlAtEnd == (Directionality.of(context) == TextDirection.rtl),
      minimumTargetWidth: minimumTarget.width,
    ),
  );
}

enum _SplitSlot { content, control, line }

class _SplitLayout
    extends SlottedMultiChildRenderObjectWidget<_SplitSlot, RenderBox> {
  const new({
    required this.control,
    required this.line,
    required this.content,
    required this.isControlOnLeft,
    required this.minimumTargetWidth,
  });

  final Widget control;
  final Widget line;
  final Widget content;
  final bool isControlOnLeft;
  final double minimumTargetWidth;

  @override
  Iterable<_SplitSlot> get slots => _SplitSlot.values;

  @override
  Widget childForSlot(_SplitSlot slot) => switch (slot) {
    _SplitSlot.content => content,
    _SplitSlot.control => control,
    _SplitSlot.line => line,
  };

  @override
  _RenderSplitLayout createRenderObject(BuildContext context) =>
      _RenderSplitLayout(
        isControlOnLeft: isControlOnLeft,
        minimumTargetWidth: minimumTargetWidth,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSplitLayout renderObject,
  ) {
    renderObject
      ..isControlOnLeft = isControlOnLeft
      ..minimumTargetWidth = minimumTargetWidth;
  }
}

/// The sizes one layout pass settles.
class _SplitFit {
  const new({
    required this.controlWidth,
    required this.lineWidth,
    required this.contentConstraints,
    required this.contentWidth,
    required this.size,
  });

  final double controlWidth;
  final double lineWidth;
  final BoxConstraints contentConstraints;
  final double contentWidth;

  /// The size of the whole row.
  final Size size;
}

class _RenderSplitLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<_SplitSlot, RenderBox>
    implements HitOnlyReachOwner {
  new({required bool isControlOnLeft, required double minimumTargetWidth})
    : _isControlOnLeft = isControlOnLeft,
      _minimumTargetWidth = minimumTargetWidth;

  bool _isControlOnLeft;
  set isControlOnLeft(bool value) {
    if (_isControlOnLeft == value) return;
    _isControlOnLeft = value;
    markNeedsLayout();
  }

  double _minimumTargetWidth;
  set minimumTargetWidth(double value) {
    if (_minimumTargetWidth == value) return;
    _minimumTargetWidth = value;
    markNeedsLayout();
  }

  /// The hit area of the control, in this box's space.
  Rect _reach = Rect.zero;

  RenderBox get _control => childForSlot(_SplitSlot.control)!;

  RenderBox get _line => childForSlot(_SplitSlot.line)!;

  RenderBox get _content => childForSlot(_SplitSlot.content)!;

  /// The content first: the control's semantics node overlaps it, and a screen
  /// reader's touch finds the later of two nodes.
  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_SplitSlot.content),
    ?childForSlot(_SplitSlot.control),
    ?childForSlot(_SplitSlot.line),
  ];

  double get _lineWidth => _line.getMaxIntrinsicWidth(double.infinity);

  _SplitFit _fit(BoxConstraints constraints, ChildLayouter layoutChild) {
    // Asked for its size, not laid out: a control laid out at the row's tight
    // size alone would not tell this box when its own size changes.
    final control = _control.getDryLayout(constraints.loosen());
    final lineWidth = _lineWidth;
    final taken = control.width + lineWidth;
    final contentWidth = math.max(0.0, constraints.maxWidth - taken);
    final contentConstraints = BoxConstraints(
      minWidth: contentWidth.isFinite
          ? contentWidth
          : math.max(0, constraints.minWidth - taken),
      maxWidth: contentWidth,
      minHeight: math.max(constraints.minHeight, control.height),
      maxHeight: constraints.maxHeight,
    );
    final content = layoutChild(_content, contentConstraints);
    return _SplitFit(
      controlWidth: control.width,
      lineWidth: lineWidth,
      contentConstraints: contentConstraints,
      contentWidth: content.width,
      size: constraints.constrain(Size(taken + content.width, content.height)),
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, ChildLayoutHelper.layoutChild);
    size = fit.size;
    for (final (side, width) in [
      (_control, fit.controlWidth),
      (_line, fit.lineWidth),
    ]) {
      side.layout(BoxConstraints.tightFor(width: width, height: size.height));
    }
    _place(_control, start: 0, width: fit.controlWidth);
    _place(_line, start: fit.controlWidth, width: fit.lineWidth);
    final lineEnd = fit.controlWidth + fit.lineWidth;
    _place(_content, start: lineEnd, width: fit.contentWidth);
    _settleReach(lineEnd);
  }

  /// Sets [child] [start] px in from the row's edge at the control's side.
  void _place(RenderBox child, {required double start, required double width}) {
    _parentDataOf(child).offset = Offset(_leftOf(start, width), 0);
  }

  double _leftOf(double start, double width) =>
      _isControlOnLeft ? start : size.width - start - width;

  /// Grows the control's hit area to the minimum, but not into the content's
  /// own minimum, and at least to [lineEnd], the far edge of the line.
  void _settleReach(double lineEnd) {
    final spare = size.width - _minimumTargetWidth;
    final grown = math.max(lineEnd, math.min(_minimumTargetWidth, spare));
    final width = math.min(grown, size.width);
    final reach = Rect.fromLTWH(_leftOf(0, width), 0, width, size.height);
    if (_reach == reach) return;
    _reach = reach;
    _control.markNeedsSemanticsUpdate();
  }

  BoxParentData _parentDataOf(RenderBox child) =>
      child.parentData! as BoxParentData;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _fit(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _content.getDistanceToActualBaseline(baseline);

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => _content.getDryBaseline(
    _fit(constraints, ChildLayoutHelper.dryLayoutChild).contentConstraints,
    baseline,
  );

  /// The width the control and the line take, whatever the row's width.
  double get _takenWidth =>
      _control.getMaxIntrinsicWidth(double.infinity) + _lineWidth;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _takenWidth + _content.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _takenWidth + _content.getMaxIntrinsicWidth(height);

  double _contentWidthIn(double width) => math.max(0, width - _takenWidth);

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    _control.getMinIntrinsicHeight(double.infinity),
    _content.getMinIntrinsicHeight(_contentWidthIn(width)),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _control.getMaxIntrinsicHeight(double.infinity),
    _content.getMaxIntrinsicHeight(_contentWidthIn(width)),
  );

  @override
  Rect? hitOnlyReachOf(RenderTapTargetPadding surface) {
    if (!hasSize || !_isInControl(surface)) return null;
    return MatrixUtils.transformRect(getTransformTo(surface), _reach);
  }

  bool _isInControl(RenderObject node) {
    for (RenderObject? up = node; up != null; up = up.parent) {
      if (identical(up, _control)) return true;
    }
    return false;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (!_reach.contains(position)) {
      return _hitTestAt(result, _content, position: position, shiftX: 0);
    }
    final left = _parentDataOf(_control).offset.dx;
    final right = math.max(left, left + _control.size.width - _edgeInset);
    return _hitTestAt(
      result,
      _control,
      position: position,
      shiftX: position.dx.clamp(left, right) - position.dx,
    );
  }

  /// Hits [child] as if [position] were [shiftX] px further right; the rest of
  /// the gesture shifts by the same step.
  bool _hitTestAt(
    BoxHitTestResult result,
    RenderBox child, {
    required Offset position,
    required double shiftX,
  }) {
    final offset = _parentDataOf(child).offset;
    return result.addWithRawTransform(
      transform: Matrix4.translationValues(shiftX - offset.dx, -offset.dy, 0),
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  /// Keeps a shifted point inside the control, whose right edge does not hold
  /// it.
  static const _edgeInset = 0.001;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + _parentDataOf(child).offset);
    }
  }
}
