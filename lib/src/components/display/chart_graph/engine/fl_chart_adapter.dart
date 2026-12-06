import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';

/// One line of a [linePlot]: its [points] from 0 to 1 on x, drawn in [color],
/// with the area under it filled by a fading gradient when [showArea] is true.
class LinePlotSeries {
  const new({required this.points, required this.color, this.showArea = false});

  final List<Offset> points;
  final Color color;
  final bool showArea;
}

/// The y value every area and bar starts from: the one baseline the chart's
/// zero row shares with the plot.
const double _baseline = 0;

/// The opacity of the area gradient where it meets its line.
const double _areaTopAlpha = 0.24;

/// Builds a line plot with one line per entry of [series] over the y range
/// [minY] to [maxY] and the x range 0 to 1; no series, or a series with no
/// points, draws nothing for it.
///
/// The area under a line fills to the zero baseline, so a value below zero
/// fills upward to it. A series of one point draws a dot, since a line needs
/// two. The plot draws no axis, grid, or border. The only place that names
/// the chart engine; the chart widgets call this and its siblings. Touch is
/// off.
Widget linePlot({
  required List<LinePlotSeries> series,
  required double minY,
  required double maxY,
  required Duration duration,
  required Curve curve,
}) {
  return LineChart(
    LineChartData(
      minX: 0,
      maxX: 1,
      minY: minY,
      maxY: maxY,
      titlesData: const FlTitlesData(show: false),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      lineTouchData: const LineTouchData(
        enabled: false,
        handleBuiltInTouches: false,
      ),
      lineBarsData: [
        for (final line in series)
          if (line.points.isNotEmpty)
            LineChartBarData(
              color: line.color,
              preventCurveOverShooting: true,
              dotData: FlDotData(show: line.points.length == 1),
              belowBarData: BarAreaData(
                show: line.showArea,
                applyCutOffY: true,
                cutOffY: _baseline,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    line.color.withValues(alpha: _areaTopAlpha),
                    line.color.withValues(alpha: 0),
                  ],
                ),
              ),
              spots: [
                for (final point in line.points) FlSpot(point.dx, point.dy),
              ],
            ),
      ],
    ),
    duration: duration,
    curve: curve,
  );
}

/// One bar of a [barPlot]: its [value] from the baseline at 0, drawn in
/// [color].
class BarPlotBar {
  const new({required this.value, required this.color});

  final double value;
  final Color color;
}

/// Builds a bar plot with one rod per entry of [bars] over the y range
/// [minY] to [maxY]; no bars draws nothing.
///
/// Each rod grows from the zero baseline, [rodWidth] wide, and rounds by
/// [radius] at its free end only: the top of a positive bar, the bottom of a
/// negative one. The rods stand in equal slots with a rod centered in each, so
/// bar `i` of `n` is centered at `(i + 0.5) / n` of the plot width, where the
/// markers and the reading nodes expect it. The plot draws no axis, grid, or
/// border. Touch is off. A non-null [track] draws a rod of that color behind
/// each bar from [minY] to [maxY], rounded like the bar.
Widget barPlot({
  required List<BarPlotBar> bars,
  required double rodWidth,
  required double radius,
  required double minY,
  required double maxY,
  required Duration duration,
  required Curve curve,
  Color? track,
}) {
  final freeEnd = Radius.circular(radius);
  return BarChart(
    BarChartData(
      minY: minY,
      maxY: maxY,
      alignment: BarChartAlignment.spaceAround,
      titlesData: const FlTitlesData(show: false),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      barTouchData: const BarTouchData(
        enabled: false,
        handleBuiltInTouches: false,
      ),
      barGroups: [
        for (var index = 0; index < bars.length; index++)
          BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                fromY: _baseline,
                toY: bars[index].value,
                color: bars[index].color,
                width: rodWidth,
                borderRadius: bars[index].value < 0
                    ? BorderRadius.vertical(bottom: freeEnd)
                    : BorderRadius.vertical(top: freeEnd),
                backDrawRodData: BackgroundBarChartRodData(
                  show: track != null,
                  fromY: minY,
                  toY: maxY,
                  color: track,
                ),
              ),
            ],
          ),
      ],
    ),
    duration: duration,
    curve: curve,
  );
}

/// Builds a donut plot with one slice per entry of [values], each in the color
/// at the same index of [colors]; no values draws nothing.
///
/// The ring runs from [centerRadius] out by [ringWidth], starts at the three
/// o'clock mark, and goes clockwise. Neighbors keep [gap] between them, and
/// every slice rounds its corners by [cornerRadius]. Touch is off.
Widget piePlot({
  required List<double> values,
  required List<Color> colors,
  required double centerRadius,
  required double ringWidth,
  required double gap,
  required double cornerRadius,
  required Duration duration,
  required Curve curve,
}) {
  assert(values.length == colors.length, 'piePlot needs one color per value');
  return PieChart(
    PieChartData(
      pieTouchData: PieTouchData(enabled: false),
      centerSpaceRadius: centerRadius,
      sectionsSpace: gap,
      sections: [
        for (var index = 0; index < values.length; index++)
          PieChartSectionData(
            value: values[index],
            color: sliceColor(colors, index),
            radius: ringWidth,
            cornerRadius: cornerRadius,
            showTitle: false,
          ),
      ],
    ),
    duration: duration,
    curve: curve,
  );
}

/// Returns the color of slice [index], the last of [colors] when it runs out.
@visibleForTesting
Color sliceColor(List<Color> colors, int index) {
  if (colors.isEmpty) return const Color(0x00000000);
  return colors[index < colors.length ? index : colors.length - 1];
}
