import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show listEquals, precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:meta/meta.dart';

/// The greatest width in px of a vertical column that sets none.
@internal
const double bottomActionsColumnWidth = 400;

/// Where a row whose children do not fill it sits.
@internal
enum BottomActionsRunAlignment { start, center, end }

/// Lays out a set of actions as rows, in child order from the leading edge,
/// or as one column.
///
/// A child with its [fills] entry true shares the width its row leaves, in
/// equal parts; any other child hugs its content. No child is narrower than
/// [leastWidth], and children that do not fit one row wrap onto the next,
/// [runSpacing] below; [alignment] places a row no child fills. With [stacks]
/// true, children that do not fit one row stack instead, one per line at the
/// full width. A [columnWidth] makes one centred column of at most that width.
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
    this.stackSpacing,
    this.lastOnTop = false,
    this.alignment = BottomActionsRunAlignment.start,
    this.columnWidth,
  }) : assert(
         fills.length == children.length,
         'fills needs one entry per child',
       );

  /// The run of [position], at the gaps and least widths of [size]; a null
  /// [size] is large.
  ///
  /// [fills] marks the children that share the row of a horizontal responsive
  /// position; the other positions ignore it.
  factory positioned({
    Key? key,
    required StratumBottomActionsPosition position,
    required List<bool> fills,
    required List<Widget> children,
    required StratumSpaceTokens space,
    WidgetSize? size,
    StratumBottomActionsStyle? style,
    bool lastOnTop = false,
  }) {
    final step = size ?? WidgetSize.large;
    final compact = step <= WidgetSize.medium;
    final responsive =
        position == StratumBottomActionsPosition.horizontalResponsive;
    final equal = position == StratumBottomActionsPosition.horizontal;
    return BottomActionsRun(
      key: key,
      fills: responsive ? fills : List.filled(children.length, equal),
      spacing: style?.spacing ?? (compact ? space.sm : space.md),
      runSpacing: style?.runSpacing ?? (compact ? space.xs2 : space.sm),
      stackSpacing: style?.verticalSpacing ?? space.sm,
      leastWidth: responsive
          ? StratumBottomActionsMetrics.of(step).minActionWidth
          : 0,
      stacks: equal,
      lastOnTop: lastOnTop,
      alignment: switch (position) {
        StratumBottomActionsPosition.center => BottomActionsRunAlignment.center,
        StratumBottomActionsPosition.end => BottomActionsRunAlignment.end,
        _ => BottomActionsRunAlignment.start,
      },
      columnWidth: position == StratumBottomActionsPosition.vertical
          ? style?.maxVerticalWidth ?? bottomActionsColumnWidth
          : null,
      children: children,
    );
  }

  /// Whether the child at the same index shares leftover row width.
  final List<bool> fills;

  /// The gap in px between children on a row.
  final double spacing;

  /// The gap in px between wrapped rows.
  final double runSpacing;

  /// The narrowest width in px of any child of a row.
  final double leastWidth;

  /// Whether children that do not fit one row stack, one per line at the full
  /// width, instead of wrapping into rows.
  final bool stacks;

  /// The gap in px between the lines of a stack or column; null takes
  /// [runSpacing].
  final double? stackSpacing;

  /// Whether a stack or column puts the last child at the top.
  final bool lastOnTop;

  /// Where a row no child fills sits.
  final BottomActionsRunAlignment alignment;

  /// The greatest width in px of the column; null lays out rows.
  final double? columnWidth;

  @override
  RenderBottomActionsRun createRenderObject(BuildContext context) =>
      RenderBottomActionsRun(
        fills: fills,
        spacing: spacing,
        runSpacing: runSpacing,
        leastWidth: leastWidth,
        stacks: stacks,
        stackSpacing: stackSpacing ?? runSpacing,
        lastOnTop: lastOnTop,
        alignment: alignment,
        columnWidth: columnWidth,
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
      ..stackSpacing = stackSpacing ?? runSpacing
      ..lastOnTop = lastOnTop
      ..alignment = alignment
      ..columnWidth = columnWidth
      ..textDirection = Directionality.of(context);
  }
}

class _RunParentData extends ContainerBoxParentData<RenderBox>;

class _RunPlan {
  const new({required this.offsets, required this.widths, required this.size});

  final List<Offset> offsets;
  final List<double> widths;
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
    double? stackSpacing,
    bool lastOnTop = false,
    BottomActionsRunAlignment alignment = BottomActionsRunAlignment.start,
    double? columnWidth,
  }) : _fills = fills,
       _stackSpacing = stackSpacing ?? runSpacing,
       _lastOnTop = lastOnTop,
       _alignment = alignment,
       _columnWidth = columnWidth,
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

  double _stackSpacing;
  set stackSpacing(double value) {
    if (_stackSpacing == value) return;
    _stackSpacing = value;
    markNeedsLayout();
  }

  bool _lastOnTop;
  set lastOnTop(bool value) {
    if (_lastOnTop == value) return;
    _lastOnTop = value;
    markNeedsLayout();
  }

  BottomActionsRunAlignment _alignment;
  set alignment(BottomActionsRunAlignment value) {
    if (_alignment == value) return;
    _alignment = value;
    markNeedsLayout();
  }

  double? _columnWidth;
  set columnWidth(double? value) {
    if (_columnWidth == value) return;
    _columnWidth = value;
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
  ///
  /// Under an unbounded width the filling children of a row that stacks take
  /// the widest one's width, since there is no leftover to share.
  void _widthsOf(
    List<int> row,
    List<double> least,
    double maxWidth,
    List<double> widths,
  ) {
    final fills = row.where((i) => _fills[i]).toList();
    if (fills.isEmpty || !maxWidth.isFinite) {
      final part = _stacks
          ? fills.fold<double>(0, (widest, i) => math.max(widest, least[i]))
          : 0.0;
      for (final i in row) {
        widths[i] = _fills[i] ? math.max(part, least[i]) : least[i];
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

  /// Whether the run of the [least] widths puts one child on each line.
  bool _isOnePerLine(List<double> least, double maxWidth) =>
      _columnWidth != null ||
      (_stacks &&
          (_rowsOf(least, maxWidth).length > 1 ||
              !_sharesEqually(least, maxWidth)));

  /// The child indexes of each line from the top, with each child's width
  /// written into [widths].
  List<List<int>> _linesOf(
    List<double> least,
    double maxWidth,
    bool onePerLine,
    List<double> widths,
  ) {
    if (!onePerLine) {
      final rows = _rowsOf(least, maxWidth);
      for (final row in rows) {
        _widthsOf(row, least, maxWidth, widths);
      }
      return rows;
    }
    final available = maxWidth.isFinite
        ? maxWidth
        : _columnWidth ?? least.fold<double>(0, math.max);
    widths.fillRange(
      0,
      widths.length,
      math.min(available, _columnWidth ?? double.infinity),
    );
    final lines = [
      for (var i = 0; i < least.length; i++) [i],
    ];
    return _lastOnTop ? lines.reversed.toList() : lines;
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
    final onePerLine = _isOnePerLine(least, maxWidth);
    final lines = _linesOf(least, maxWidth, onePerLine, widths);
    final extents = [
      for (final line in lines)
        line.fold<double>(0, (sum, i) => sum + widths[i]) +
            _spacing * (line.length - 1),
    ];
    final width = constraints.constrainWidth(
      maxWidth.isFinite ? maxWidth : extents.fold<double>(0, math.max),
    );

    final offsets = List<Offset>.filled(children.length, Offset.zero);
    final lineGap = onePerLine ? _stackSpacing : _runSpacing;
    var top = 0.0;
    for (var l = 0; l < lines.length; l++) {
      final heights = <double>[];
      var start = (width - extents[l]) * _leadingShare;
      for (final i in lines[l]) {
        final childSize = layoutChild(
          children[i],
          BoxConstraints.tightFor(width: widths[i]),
        );
        heights.add(childSize.height);
        offsets[i] = Offset(start, top);
        start += widths[i] + _spacing;
      }
      final rowHeight = heights.fold<double>(0, math.max);
      for (var k = 0; k < heights.length; k++) {
        final i = lines[l][k];
        offsets[i] = Offset(
          offsets[i].dx,
          top + ((rowHeight - heights[k]) / 2).roundToDouble(),
        );
      }
      top += rowHeight + (l < lines.length - 1 ? lineGap : 0);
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
    return _RunPlan(offsets: offsets, widths: widths, size: size);
  }

  /// The part of a line's leftover width that lies before its first child.
  double get _leadingShare => _columnWidth != null
      ? 0.5
      : switch (_alignment) {
          BottomActionsRunAlignment.start => 0,
          BottomActionsRunAlignment.center => 0.5,
          BottomActionsRunAlignment.end => 1,
        };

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
  double computeMinIntrinsicWidth(double height) {
    final widest = _children.fold<double>(
      _leastWidth,
      (widest, child) => math.max(widest, child.getMinIntrinsicWidth(height)),
    );
    return math.min(widest, _columnWidth ?? double.infinity);
  }

  /// The width of the column, else of the one row no child stacks or wraps
  /// from.
  @override
  double computeMaxIntrinsicWidth(double height) {
    final widths = [
      for (final child in _children)
        math.max(child.getMaxIntrinsicWidth(height), _leastWidth),
    ];
    final widest = widths.fold<double>(0, math.max);
    if (_columnWidth case final column?) return math.min(widest, column);
    var widestPart = 0.0;
    for (var i = 0; i < widths.length; i++) {
      if (_stacks && _fills[i]) widestPart = math.max(widestPart, widths[i]);
    }
    var sum = 0.0;
    for (var i = 0; i < widths.length; i++) {
      sum += _stacks && _fills[i] ? widestPart : widths[i];
    }
    return sum + _spacing * math.max(0, widths.length - 1);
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
  ) {
    final plan = _plan(constraints, ChildLayoutHelper.dryLayoutChild);
    final children = _children;
    double? highest;
    for (var i = 0; i < children.length; i++) {
      final own = children[i].getDryBaseline(
        BoxConstraints.tightFor(width: plan.widths[i]),
        baseline,
      );
      if (own == null) continue;
      final top = own + plan.offsets[i].dy;
      highest = highest == null ? top : math.min(highest, top);
    }
    return highest;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
