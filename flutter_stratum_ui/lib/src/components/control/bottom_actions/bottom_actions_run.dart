import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show listEquals, precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Lays out the actions of a horizontal bottom bar as rows, in child order
/// from the leading edge.
///
/// A child with its [fills] entry true shares the width its row leaves, in
/// equal parts; any other child hugs its content. No child is narrower than
/// [leastWidth], and children that do not fit one row wrap onto the next,
/// [runSpacing] below. A row with no sharing child keeps its children at the
/// leading edge. With [stacks] true, children that do not fit one row stack
/// instead, one per line at the full width.
@internal
class BottomActionsRun extends MultiChildRenderObjectWidget {
  const new({
    super.key,
    required super.children,
    required this.fills,
    required this.spacing,
    required this.runSpacing,
    required this.leastWidth,
    this.stacks = false,
  }) : assert(
         fills.length == children.length,
         'fills needs one entry per child',
       );

  /// Whether the child at the same index shares leftover row width.
  final List<bool> fills;

  /// The gap in px between children on a row.
  final double spacing;

  /// The gap in px between rows.
  final double runSpacing;

  /// The narrowest width in px of any child.
  final double leastWidth;

  /// Whether children that do not fit one row stack, one per line at the full
  /// width, instead of wrapping into rows.
  final bool stacks;

  @override
  RenderBottomActionsRun createRenderObject(BuildContext context) =>
      RenderBottomActionsRun(
        fills: fills,
        spacing: spacing,
        runSpacing: runSpacing,
        leastWidth: leastWidth,
        stacks: stacks,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderBottomActionsRun renderObject,
  ) {
    renderObject
      ..fills = fills
      ..spacing = spacing
      ..runSpacing = runSpacing
      ..leastWidth = leastWidth
      ..stacks = stacks
      ..textDirection = Directionality.of(context);
  }
}

class _RunParentData extends ContainerBoxParentData<RenderBox>;

class _RunPlan {
  const new({required this.offsets, required this.size});

  final List<Offset> offsets;
  final Size size;
}

/// The render object of [BottomActionsRun].
@internal
class RenderBottomActionsRun extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RunParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RunParentData> {
  new({
    required List<bool> fills,
    required double spacing,
    required double runSpacing,
    required double leastWidth,
    required TextDirection textDirection,
    bool stacks = false,
  }) : _fills = fills,
       _spacing = spacing,
       _runSpacing = runSpacing,
       _leastWidth = leastWidth,
       _stacks = stacks,
       _textDirection = textDirection;

  List<bool> _fills;
  set fills(List<bool> value) {
    if (listEquals(_fills, value)) return;
    _fills = value;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double value) {
    if (_spacing == value) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _runSpacing;
  set runSpacing(double value) {
    if (_runSpacing == value) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  double _leastWidth;
  set leastWidth(double value) {
    if (_leastWidth == value) return;
    _leastWidth = value;
    markNeedsLayout();
  }

  bool _stacks;
  set stacks(bool value) {
    if (_stacks == value) return;
    _stacks = value;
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
    if (child.parentData is! _RunParentData) {
      child.parentData = _RunParentData();
    }
  }

  List<RenderBox> get _children {
    final children = <RenderBox>[];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      children.add(child);
    }
    return children;
  }

  /// The child indexes of each row: children fill a row in order while their
  /// least widths and the gaps fit [maxWidth].
  List<List<int>> _rowsOf(List<double> least, double maxWidth) {
    final rows = <List<int>>[];
    var rowWidth = 0.0;
    for (var i = 0; i < least.length; i++) {
      final next = rowWidth + _spacing + least[i];
      if (rows.isEmpty || next > maxWidth + precisionErrorTolerance) {
        rows.add([i]);
        rowWidth = least[i];
      } else {
        rows.last.add(i);
        rowWidth = next;
      }
    }
    return rows;
  }

  /// The width of each child in [row], written into [widths].
  void _widthsOf(
    List<int> row,
    List<double> least,
    double maxWidth,
    List<double> widths,
  ) {
    final fills = row.where((i) => _fills[i]).toList();
    if (fills.isEmpty || !maxWidth.isFinite) {
      for (final i in row) {
        widths[i] = least[i];
      }
      return;
    }
    final hugging = row
        .where((i) => !_fills[i])
        .fold<double>(0, (sum, i) => sum + least[i]);
    for (final i in row) {
      if (!_fills[i]) widths[i] = least[i];
    }
    var left = maxWidth - hugging - _spacing * (row.length - 1);
    var sharing = fills;
    while (true) {
      final share = left / sharing.length;
      final pinned = sharing.where((i) => least[i] > share).toList();
      if (pinned.isEmpty) {
        for (final i in sharing) {
          widths[i] = share;
        }
        return;
      }
      for (final i in pinned) {
        widths[i] = least[i];
        left -= least[i];
      }
      sharing = sharing.where((i) => !pinned.contains(i)).toList();
    }
  }

  /// The child indexes of each row, with each child's width written into
  /// [widths]: one row per child at the full width when [stacks] is true and
  /// the children do not fit one row at equal sharing widths.
  List<List<int>> _linesOf(
    List<double> least,
    double maxWidth,
    List<double> widths,
  ) {
    final rows = _rowsOf(least, maxWidth);
    if (!_stacks || (rows.length < 2 && _sharesEqually(least, maxWidth))) {
      for (final row in rows) {
        _widthsOf(row, least, maxWidth, widths);
      }
      return rows;
    }
    final lineWidth = maxWidth.isFinite
        ? maxWidth
        : least.fold<double>(0, math.max);
    widths.fillRange(0, widths.length, lineWidth);
    return [
      for (var i = 0; i < least.length; i++) [i],
    ];
  }

  /// Whether every sharing child of a one-row run fits the equal share of the
  /// width its hugging children and gaps leave.
  bool _sharesEqually(List<double> least, double maxWidth) {
    final sharing = [
      for (var i = 0; i < least.length; i++)
        if (_fills[i]) least[i],
    ];
    if (sharing.isEmpty || !maxWidth.isFinite) return true;
    final hugging = [
      for (var i = 0; i < least.length; i++)
        if (!_fills[i]) least[i],
    ].fold<double>(0, (sum, width) => sum + width);
    final share =
        (maxWidth - hugging - _spacing * (least.length - 1)) / sharing.length;
    return sharing.every((width) => width <= share + precisionErrorTolerance);
  }

  /// The offsets and size of the run under [constraints]; [layoutChild]
  /// measures a child at the width its row gives it.
  _RunPlan _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    final children = _children;
    final maxWidth = constraints.maxWidth;
    final least = [
      for (final child in children)
        math.min(
          math.max(child.getMaxIntrinsicWidth(double.infinity), _leastWidth),
          maxWidth,
        ),
    ];
    final widths = List<double>.filled(children.length, 0);
    final rows = _linesOf(least, maxWidth, widths);
    final rowExtents = [
      for (final row in rows)
        row.fold<double>(0, (sum, i) => sum + widths[i]) +
            _spacing * (row.length - 1),
    ];
    final width = maxWidth.isFinite
        ? maxWidth
        : rowExtents.fold<double>(0, math.max);

    final offsets = List<Offset>.filled(children.length, Offset.zero);
    var top = 0.0;
    for (var r = 0; r < rows.length; r++) {
      final heights = <double>[];
      var start = 0.0;
      for (final i in rows[r]) {
        final childSize = layoutChild(
          children[i],
          BoxConstraints(minWidth: widths[i], maxWidth: widths[i]),
        );
        heights.add(childSize.height);
        offsets[i] = Offset(start, top);
        start += widths[i] + _spacing;
      }
      final rowHeight = heights.fold<double>(0, math.max);
      for (var k = 0; k < heights.length; k++) {
        final i = rows[r][k];
        offsets[i] = Offset(
          offsets[i].dx,
          top + ((rowHeight - heights[k]) / 2).roundToDouble(),
        );
      }
      top += rowHeight + (r < rows.length - 1 ? _runSpacing : 0);
    }
    final size = constraints.constrain(Size(width, top));
    if (_textDirection == TextDirection.rtl) {
      for (var i = 0; i < offsets.length; i++) {
        offsets[i] = Offset(
          size.width - offsets[i].dx - widths[i],
          offsets[i].dy,
        );
      }
    }
    return _RunPlan(offsets: offsets, size: size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild);
    size = plan.size;
    final children = _children;
    for (var i = 0; i < children.length; i++) {
      (children[i].parentData! as _RunParentData).offset = plan.offsets[i];
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => _children.fold<double>(
    _leastWidth,
    (widest, child) => math.max(widest, child.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final children = _children;
    return children.fold<double>(
          0,
          (sum, child) =>
              sum + math.max(child.getMaxIntrinsicWidth(height), _leastWidth),
        ) +
        _spacing * math.max(0, children.length - 1);
  }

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
