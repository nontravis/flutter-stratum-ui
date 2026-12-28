import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_fit.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_percent.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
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

/// The same at the dot of a series with one point.
const double _dotClearance = 6;

/// The height of a digit as a share of the font size, a little over that of
/// the usual faces.
const double _digitShare = 0.75;

/// How far a round digit dips below the baseline, as a share of the font
/// size.
const double _overshootShare = 0.06;

/// The same for a comma.
const double _commaShare = 0.21;

/// The most of the plot the axis gives up to keep the percent's room.
const double _maxRoomShare = 0.7;

/// The compare marker over a plot: a [StratumChartArrowDiff] whose arrow runs
/// from the level of the start value to the level of the last value, at the
/// last point's place in the period.
///
/// The head and the percent sit past the tip the values draw. The percent's
/// box starts at the tip, above a rise or no change and below a fall, and
/// moves further out as far as it takes to keep its painted digits clear of
/// every line. The place follows the text direction, so right-to-left text
/// mirrors it. The percent stays inside the plot; the arrow's ends stay on
/// their values. An arrow too short for its head and foot draws none.
///
/// Internal: no barrel exports this file.
class ChartCompareMarker extends StatelessWidget {
  const new({super.key, required this.compare});

  final ChartCompare compare;

  /// The height the marker needs of a frame: the height of its percent.
  static double heightAt(BuildContext context) =>
      _Percent.of(context, '0').size.height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final plot = constraints.biggest;
      final column = _MarkerColumn.of(context, compare, plot.width);
      double levelOf(double value) =>
          (compare.maxY - value) / (compare.maxY - compare.minY) * plot.height;
      final tip = levelOf(compare.value);
      final foot = levelOf(compare.start);
      final drawn =
          roundedChartPercent(compare.percent) != 0 &&
          (foot - tip).abs() >= _minArrowLength;
      final top = drawn ? math.min(tip, foot) : tip;
      final textTop = column.textTop(tip, levelOf, plot.height);
      return StackLayout(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: column.arrowX - _arrowHalfWidth,
            top: top,
            width: _arrowHalfWidth * 2,
            child: ChartArrowFit(
              length: drawn ? (foot - tip).abs() : 0,
              rises: compare.value >= compare.start,
              textOffset: Offset(
                column.textLeft + column.text.width / 2 - column.arrowX,
                textTop - top,
              ),
              child: StratumChartArrowDiff(percent: compare.percent),
            ),
          ),
        ],
      );
    },
  );
}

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

/// [grid] with its range widened, for a plot [plot] in size, until the
/// percent of [compare] has room past every line under it.
///
/// A rise takes the room above and a fall below. A plot the percent would
/// take most of keeps its range.
///
/// Internal: no barrel exports this file.
ChartGrid chartGridWithRoom(
  BuildContext context,
  ChartGrid grid,
  ChartCompare compare,
  Size plot,
) {
  if (plot.height <= 0 || plot.width <= 0) return grid;
  final column = _MarkerColumn.of(context, compare, plot.width);
  final sides = _sidesOf(grid);
  var low = grid.minY;
  var high = grid.maxY;
  for (final obstacle in column.obstacles) {
    final share = (column.text.height + obstacle.gap) / plot.height;
    if (share * sides > _maxRoomShare) continue;
    if (column.isAbove) {
      high = math.max(high, obstacle.value / (1 - share * sides));
    } else if (grid.isMirrored) {
      low = math.min(low, obstacle.value / (1 - share * sides));
    } else {
      low = math.min(low, (obstacle.value - grid.maxY * share) / (1 - share));
    }
  }
  return grid.reaching(low: low, high: high);
}

/// A level of a line under the percent, and how far the percent's box keeps
/// from it; below zero the box's own leading already holds the digits clear.
class _Obstacle {
  const new(this.value, this.gap);

  final double value;
  final double gap;
}

/// The percent's box, and the blank it holds above and below its digits.
class _Percent {
  const new _(this.size, this.leadingAbove, this.leadingBelow);

  factory of(BuildContext context, String text) {
    final style = StratumTextStyle.number.s10.build(context);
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
    required this.text,
    required this.isAbove,
    required this.obstacles,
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
    final text = percent.size;
    final textLeft = _inside(arrowX - text.width / 2, 0, width - text.width);
    // By the values, so a data change never puts the percent on the arrow.
    final isAbove =
        roundedChartPercent(compare.percent) == 0 ||
        compare.value >= compare.start;
    final leading = isAbove ? percent.leadingBelow : percent.leadingAbove;
    return _MarkerColumn._(
      arrowX: arrowX,
      textLeft: textLeft,
      text: text,
      isAbove: isAbove,
      obstacles: [
        // The box starts where the tip ends.
        _Obstacle(compare.value, 0),
        for (final line in compare.lines)
          for (final under in _under(
            [for (final point in line) Offset(xOf(point.dx), point.dy)],
            textLeft,
            textLeft + text.width,
          ))
            _Obstacle(under.value, under.gap - leading),
      ],
    );
  }

  final double arrowX;
  final double textLeft;
  final Size text;

  /// Whether the percent sits above the tip, as for a rise or no change.
  final bool isAbove;
  final List<_Obstacle> obstacles;

  /// The top of the percent: past the [tip] and clear of every line under it,
  /// held inside a plot [height] tall.
  double textTop(
    double tip,
    double Function(double value) levelOf,
    double height,
  ) {
    var edge = tip;
    for (final obstacle in obstacles) {
      final level = levelOf(obstacle.value);
      edge = isAbove
          ? math.min(edge, level - obstacle.gap)
          : math.max(edge, level + obstacle.gap);
    }
    return _inside(
      isAbove ? edge - text.height : edge,
      0,
      height - text.height,
    );
  }

  /// The levels of [line], its x in px and its y a value, from [left] to
  /// [right].
  static Iterable<_Obstacle> _under(
    List<Offset> line,
    double left,
    double right,
  ) sync* {
    if (line.length == 1) {
      final dot = line.single;
      if (dot.dx >= left - _dotClearance && dot.dx <= right + _dotClearance) {
        yield _Obstacle(dot.dy, _dotClearance);
      }
    }
    for (var i = 1; i < line.length; i++) {
      final a = line[i - 1];
      final b = line[i];
      final from = math.max(math.min(a.dx, b.dx), left - _lineClearance);
      final to = math.min(math.max(a.dx, b.dx), right + _lineClearance);
      if (from > to) continue;
      for (final x in [from, to]) {
        final along = a.dx == b.dx ? 1.0 : (x - a.dx) / (b.dx - a.dx);
        yield _Obstacle(a.dy + (b.dy - a.dy) * along, _lineClearance);
      }
      if (a.dx == b.dx) yield _Obstacle(a.dy, _lineClearance);
    }
    for (var i = 1; i < line.length - 1; i++) {
      final bend = line[i];
      if (bend.dx >= left - _bendClearance &&
          bend.dx <= right + _bendClearance) {
        yield _Obstacle(bend.dy, _bendClearance);
      }
    }
  }
}

/// [value] held from [min] to [max]; [min] when the range is empty.
double _inside(double value, double min, double max) =>
    value.clamp(min, math.max(min, max));
