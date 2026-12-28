import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_fit.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_percent.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_threshold_line.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The half width of the dashed arrow box.
const double _arrowHalfWidth = 3;

/// The shortest arrow with room for its own head and foot.
const double _minArrowLength = 5;

/// How far the painted digits keep from the middle of a 2 px line: 1 px clear.
const double _lineClearance = 2;

/// The same at a bend, where the line's miter join reaches up to 4 px out.
const double _bendClearance = 5;

/// The same at a dot, that of a series with one point or one at a change.
const double _dotClearance = 6;

/// The height of a digit as a share of the font size, a little over that of
/// the usual faces.
const double _digitShare = 0.75;

/// How far a round digit dips below the baseline, as a share of the font
/// size.
const double _overshootShare = 0.06;

/// The same for a comma.
const double _commaShare = 0.21;

/// The least overlap in px that counts as the digits meeting a line.
const double _touch = 0.01;

/// The most of the plot the axis gives up to keep the percent's room.
const double _maxRoomShare = 0.7;

/// The compare marker over a plot: a [StratumChartArrowDiff] whose arrow runs
/// from the level of the start value to the level of the last value, at the end
/// of the drawn line: the last point, or in steps where its value is held to.
///
/// The head points past the tip the values draw. The percent's box starts
/// where the arrow ends, above or below it as [isPercentAbove] says, and moves
/// further out only as far as it takes to keep its painted digits clear of the
/// lines. The place follows the text direction, so right-to-left text mirrors
/// it. The percent stays inside the plot; the arrow's ends stay on their
/// values. An arrow too short for its head and foot draws none.
///
/// Internal: no barrel exports this file.
class ChartCompareMarker extends StatelessWidget {
  const new({super.key, required this.compare, required this.isPercentAbove});

  final ChartCompare compare;

  /// The side of the arrow the percent keeps, taken from the values at rest so
  /// it holds while they move.
  final bool isPercentAbove;

  /// The height the marker needs of a frame: the height of its percent.
  static double heightAt(BuildContext context) =>
      _Percent.of(context, '0').size.height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final _MarkerBoxes(:arrow, :percent) = _MarkerBoxes.of(
        context,
        compare,
        constraints.biggest,
        isPercentAbove: isPercentAbove,
      );
      return StackLayout(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: arrow.left,
            top: arrow.top,
            width: arrow.width,
            child: ChartArrowFit(
              length: arrow.height,
              rises: compare.value >= compare.start,
              textOffset: percent.topCenter - arrow.topCenter,
              child: StratumChartArrowDiff(percent: compare.percent),
            ),
          ),
        ],
      );
    },
  );
}

/// The box around the arrow and the percent [ChartCompareMarker] draws in
/// [plot], in the plot's own px: x runs from the left in either direction.
@internal
Rect chartCompareRect(
  BuildContext context,
  ChartCompare compare, {
  required Size plot,
  required bool isPercentAbove,
}) {
  final boxes = _MarkerBoxes.of(
    context,
    compare,
    plot,
    isPercentAbove: isPercentAbove,
  );
  return boxes.arrow.isEmpty
      ? boxes.percent
      : boxes.arrow.expandToInclude(boxes.percent);
}

/// [box] in [plot] with its x from the left turned into one from the start
/// edge, or back; the same box in left-to-right text.
@internal
Rect chartMirrored(BuildContext context, Rect box, Size plot) =>
    Directionality.of(context) == TextDirection.rtl
    ? Rect.fromLTWH(plot.width - box.right, box.top, box.width, box.height)
    : box;

/// Where the arrow and the percent stand in a plot, x from the left.
///
/// An arrow with no height is not drawn.
class _MarkerBoxes {
  const new({required this.arrow, required this.percent});

  factory of(
    BuildContext context,
    ChartCompare compare,
    Size plot, {
    required bool isPercentAbove,
  }) {
    final column = _MarkerColumn.of(context, compare, plot.width);
    final levelOf = _levelsOf(compare, plot.height);
    final tip = levelOf(compare.value);
    final foot = levelOf(compare.start);
    final drawn =
        roundedChartPercent(compare.percent) != 0 &&
        (foot - tip).abs() >= _minArrowLength;
    // The upper end of the arrow under a percent above it, else the lower.
    final isAtTip = !drawn || (tip < foot) == isPercentAbove;
    final spot = column.place(
      isAtTip ? compare.value : compare.start,
      isAbove: isPercentAbove,
      compare: compare,
      height: plot.height,
    );
    return _MarkerBoxes(
      arrow: Rect.fromLTWH(
        column.arrowX - _arrowHalfWidth,
        drawn ? math.min(tip, foot) : tip,
        _arrowHalfWidth * 2,
        drawn ? (foot - tip).abs() : 0,
      ),
      percent:
          Offset(
            column.textLeft,
            _inside(spot.top, 0, plot.height - column.text.height),
          ) &
          column.text,
    );
  }

  final Rect arrow;
  final Rect percent;
}

/// The y in px of a value in a plot [height] tall over the range of [compare].
double Function(double value) _levelsOf(ChartCompare compare, double height) =>
    (value) => (compare.maxY - value) / (compare.maxY - compare.minY) * height;

/// The least height of a plot whose axis can still keep the percent of a
/// marker over [grid] its room; the date rows give way to it.
///
/// Internal: no barrel exports this file.
double chartPlotFloor(BuildContext context, ChartGrid grid) {
  final percent = _Percent.of(context, '0');
  final leading = math.min(percent.leadingAbove, percent.leadingBelow);
  return (percent.size.height + math.max(0, _bendClearance - leading)) *
      _sidesOf(grid) /
      _maxRoomShare;
}

/// A mirrored axis takes the room on both of its sides.
int _sidesOf(ChartGrid grid) => grid.isMirrored ? 2 : 1;

/// The room for the percent of [compare], its values at rest, over [grid] in
/// a plot [plot] in size.
///
/// The percent takes the tip end. When a line leaves it no room there, it
/// takes the foot end, or, with lines across both, the end it moves less from.
/// When the percent would lie on the label of [threshold] at that end, it takes
/// the other one, if it is clear there. Only the end taken widens the range,
/// and a plot the percent would take most of keeps it.
///
/// Internal: no barrel exports this file.
ChartMarkerRoom chartMarkerRoom(
  BuildContext context,
  ChartGrid grid,
  ChartCompare compare,
  Size plot, {
  StratumChartThreshold? threshold,
}) {
  final rises =
      roundedChartPercent(compare.percent) == 0 ||
      compare.value >= compare.start;
  if (plot.height <= 0 || plot.width <= 0) {
    return ChartMarkerRoom(grid, isPercentAbove: rises);
  }
  final column = _MarkerColumn.of(context, compare, plot.width);
  final atTip = _roomAt(
    column,
    grid,
    compare,
    plot.height,
    end: compare.value,
    isAbove: rises,
  );
  final levelOf = _levelsOf(compare, plot.height);
  final length = (levelOf(compare.start) - levelOf(compare.value)).abs();
  final hasArrow = length >= _minArrowLength;
  final atOtherSide = _roomAt(
    column,
    grid,
    compare,
    plot.height,
    end: hasArrow ? compare.start : compare.value,
    isAbove: !rises,
  );
  final (usual, other) = hasArrow && atOtherSide.move < atTip.move
      ? (atOtherSide.room, atTip.room)
      : (atTip.room, atOtherSide.room);
  bool coversLabel(ChartMarkerRoom room) =>
      threshold != null &&
      _coversLabel(context, room, compare, threshold, plot);
  return coversLabel(usual) && !coversLabel(other) ? other : usual;
}

/// Whether the percent of [compare] lies on the label of [threshold] in [room].
bool _coversLabel(
  BuildContext context,
  ChartMarkerRoom room,
  ChartCompare compare,
  StratumChartThreshold threshold,
  Size plot,
) {
  final grid = room.grid;
  final shown = compare.copyWith(minY: grid.minY, maxY: grid.maxY);
  final label = chartThresholdLabelBox(
    context,
    threshold,
    plot: plot,
    y: _levelsOf(shown, plot.height)(threshold.value.toDouble()),
    themeMode: grid.themeMode,
  );
  if (label == null) return false;
  final marker = _MarkerBoxes.of(
    context,
    shown,
    plot,
    isPercentAbove: room.isPercentAbove,
  );
  return marker.percent.overlaps(chartMirrored(context, label, plot));
}

/// The room at the end of the arrow at the value [end], with the percent above
/// it or below, and how far a line pushes the percent off that end.
({ChartMarkerRoom room, double move}) _roomAt(
  _MarkerColumn column,
  ChartGrid grid,
  ChartCompare compare,
  double height, {
  required double end,
  required bool isAbove,
}) {
  _Spot spotOn(ChartGrid grid) => column.place(
    end,
    isAbove: isAbove,
    compare: compare.copyWith(minY: grid.minY, maxY: grid.maxY),
    height: height,
  );
  var shown = grid;
  // Twice, since a wider range draws the lines closer to the end.
  for (var pass = 0; pass < 2; pass++) {
    shown = _widened(shown, spotOn(shown), height, isAbove: isAbove);
  }
  return (
    room: ChartMarkerRoom(shown, isPercentAbove: isAbove),
    move: spotOn(shown).move,
  );
}

/// [grid] with the range that holds [spot] inside a plot [height] tall.
ChartGrid _widened(
  ChartGrid grid,
  _Spot spot,
  double height, {
  required bool isAbove,
}) {
  final sides = _sidesOf(grid);
  final share = spot.reach / height;
  if (share * sides > _maxRoomShare) return grid;
  var low = grid.minY;
  var high = grid.maxY;
  if (isAbove) {
    high = math.max(high, spot.anchor / (1 - share * sides));
  } else if (grid.isMirrored) {
    low = math.min(low, spot.anchor / (1 - share * sides));
  } else {
    low = math.min(low, (spot.anchor - grid.maxY * share) / (1 - share));
  }
  return grid.reaching(low: low, high: high);
}

/// A stretch of a line under the percent, from the value [low] to [high], and
/// how far the painted digits keep from it.
class _Span {
  const new(this.low, this.high, this.clearance);

  final double low;
  final double high;
  final double clearance;
}

/// Where the percent's box stands: its [top], how far it lies from the end it
/// was placed at, and the [reach] px it takes past the value [anchor].
class _Spot {
  const new({
    required this.top,
    required this.move,
    required this.anchor,
    required this.reach,
  });

  final double top;
  final double move;
  final double anchor;
  final double reach;
}

/// The percent's box, and the blank it holds above and below its digits.
class _Percent {
  const new _(this.size, this.leadingAbove, this.leadingBelow);

  factory of(BuildContext context, String text) {
    final style = StratumTextStyle.number.s10.colorPrimary.build(context);
    final layout = chartTextLayout(
      context,
      text: text,
      style: style,
      maxWidth: double.infinity,
    );
    final fontSize = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    final drop =
        fontSize * (text.contains(',') ? _commaShare : _overshootShare);
    return _Percent._(
      layout.size,
      math.max(0, layout.baseline - fontSize * _digitShare),
      math.max(0, layout.size.height - layout.baseline - drop),
    );
  }

  final Size size;
  final double leadingAbove;
  final double leadingBelow;
}

/// Where the marker stands across a plot: the arrow, the percent, and the
/// lines the percent passes over.
class _MarkerColumn {
  const new _({
    required this.arrowX,
    required this.textLeft,
    required this.percent,
    required this.spans,
  });

  factory of(BuildContext context, ChartCompare compare, double width) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    double xOf(double position) => (isRtl ? 1 - position : position) * width;
    final arrowX = _inside(
      xOf(compare.position),
      _arrowHalfWidth,
      width - _arrowHalfWidth,
    );
    final percent = _Percent.of(
      context,
      chartDiffText(compare.percent, builtInLocaleOf(context)),
    );
    final textLeft = _inside(
      arrowX - percent.size.width / 2,
      0,
      width - percent.size.width,
    );
    return _MarkerColumn._(
      arrowX: arrowX,
      textLeft: textLeft,
      percent: percent,
      spans: [
        for (final line in compare.lines)
          ..._under(
            [for (final point in line) Offset(xOf(point.dx), point.dy)],
            textLeft,
            textLeft + percent.size.width,
          ),
      ],
    );
  }

  final double arrowX;
  final double textLeft;
  final _Percent percent;
  final List<_Span> spans;

  Size get text => percent.size;

  /// The box of the percent at the end of value [end], above it or below, in a
  /// plot [height] tall over the range of [compare]: touching the end, else
  /// past every line it would meet on the way out.
  _Spot place(
    double end, {
    required bool isAbove,
    required ChartCompare compare,
    required double height,
  }) {
    final levelOf = _levelsOf(compare, height);
    final start = isAbove ? levelOf(end) - text.height : levelOf(end);
    var top = start;
    var anchor = end;
    var reach = text.height;
    bool meets(_Span span) =>
        top + percent.leadingAbove - span.clearance <
            levelOf(span.low) - _touch &&
        top + text.height - percent.leadingBelow + span.clearance >
            levelOf(span.high) + _touch;
    // Each step passes a line for good, so this ends.
    for (
      var span = spans.where(meets).firstOrNull;
      span != null;
      span = spans.where(meets).firstOrNull
    ) {
      final leading = isAbove ? percent.leadingBelow : percent.leadingAbove;
      anchor = isAbove ? span.high : span.low;
      reach = text.height + span.clearance - leading;
      top = isAbove
          ? levelOf(anchor) - reach
          : levelOf(anchor) + span.clearance - leading;
    }
    return _Spot(
      top: top,
      move: (top - start).abs(),
      anchor: anchor,
      reach: reach,
    );
  }

  /// The stretches of [line], its x in px and its y a value, from [left] to
  /// [right].
  static Iterable<_Span> _under(
    List<Offset> line,
    double left,
    double right,
  ) sync* {
    if (line.length == 1) {
      final dot = line.single;
      if (dot.dx >= left - _dotClearance && dot.dx <= right + _dotClearance) {
        yield _Span(dot.dy, dot.dy, _dotClearance);
      }
    }
    for (var i = 1; i < line.length; i++) {
      final a = line[i - 1];
      final b = line[i];
      final from = math.max(math.min(a.dx, b.dx), left - _lineClearance);
      final to = math.min(math.max(a.dx, b.dx), right + _lineClearance);
      if (from > to) continue;
      double valueAt(double x) =>
          a.dy + (b.dy - a.dy) * (x - a.dx) / (b.dx - a.dx);
      final one = a.dx == b.dx ? a.dy : valueAt(from);
      final other = a.dx == b.dx ? b.dy : valueAt(to);
      yield _Span(math.min(one, other), math.max(one, other), _lineClearance);
    }
    for (var i = 1; i < line.length - 1; i++) {
      final bend = line[i];
      if (bend.dx >= left - _bendClearance &&
          bend.dx <= right + _bendClearance) {
        yield _Span(bend.dy, bend.dy, _bendClearance);
      }
    }
  }
}

/// [value] held from [min] to [max]; [min] when the range is empty.
double _inside(double value, double min, double max) =>
    value.clamp(min, math.max(min, max));
