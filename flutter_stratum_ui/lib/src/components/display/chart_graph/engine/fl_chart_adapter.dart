import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/donut_plot.dart';

/// One line of a [linePlot]: its [points] from 0 to 1 on x, drawn in [color],
/// with the area under it filled by a fading gradient when [showArea] is true.
///
/// With [isStep] each value holds until the next point. [dots] are the indexes
/// into [points] that carry a dot.
class LinePlotSeries {
  const new({
    required this.points,
    required this.color,
    this.showArea = false,
    this.isStep = false,
    this.dots = const {},
  });

  final List<Offset> points;
  final Color color;
  final bool showArea;
  final bool isStep;
  final Set<int> dots;
}

/// The y value every area and bar starts from: the one baseline the chart's
/// zero row shares with the plot.
const double _baseline = 0;

/// The opacity of the area gradient where it meets its line, of the line's own.
const double _areaTopAlpha = 0.24;

/// The radius of a dot at a change, its ring not counted.
const double _dotRadius = 3;

/// Builds a line plot with one line per entry of [series] over the y range
/// [minY] to [maxY] and the x range 0 to 1; no series, or a series with no
/// points, draws nothing for it.
///
/// The area under a line fills to the zero baseline, so a value below zero
/// fills upward to it. A series of one point draws a dot, since a line needs
/// two; the dots a series asks for stand in a ring of [dotRing]. The plot
/// draws no axis, grid, or border. The only place that names the chart engine;
/// the chart widgets call this and its siblings. Touch is off.
Widget linePlot({
  required List<LinePlotSeries> series,
  required double minY,
  required double maxY,
  required Duration duration,
  required Curve curve,
  BorderSide dotRing = BorderSide.none,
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
              isStepLineChart: line.isStep,
              lineChartStepData: const LineChartStepData(
                stepDirection: LineChartStepData.stepDirectionForward,
              ),
              dotData: line.points.length == 1
                  ? const FlDotData()
                  : _ChangeDots(line.dots, color: line.color, ring: dotRing),
              belowBarData: BarAreaData(
                show: line.showArea,
                applyCutOffY: true,
                cutOffY: _baseline,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    line.color.withValues(alpha: line.color.a * _areaTopAlpha),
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

/// The dots at some points of a line, equal when they look the same, so a
/// rebuild with the same data does not restart the engine's animation.
class _ChangeDots extends FlDotData {
  new(this.indexes, {required this.color, required this.ring})
    : super(
        show: indexes.isNotEmpty,
        // The engine asks which point carries a dot by its place alone, which
        // two points can share, so the painter for each index decides.
        getDotPainter: (_, _, _, index) => indexes.contains(index)
            ? FlDotCirclePainter(
                radius: _dotRadius,
                color: color,
                strokeColor: ring.color,
                strokeWidth: ring.width,
              )
            : const _NoDotPainter(),
      );

  final Set<int> indexes;
  final Color color;
  final BorderSide ring;

  @override
  List<Object?> get props => [indexes, color, ring];
}

/// Draws nothing, for a point with no dot.
class _NoDotPainter extends FlDotPainter {
  const new();

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offsetInCanvas) {}

  @override
  Size getSize(FlSpot spot) => Size.zero;

  @override
  Color get mainColor => const Color(0x00000000);

  @override
  FlDotPainter lerp(FlDotPainter a, FlDotPainter b, double t) => b;

  @override
  List<Object?> get props => const [];
}

/// One bar of a [barPlot]: its [value] from the baseline at 0, drawn in
/// [color], and the amount [down] hanging below it in [downColor], or null for
/// a bar of one value.
class BarPlotBar {
  const new({
    required this.value,
    required this.color,
    this.down,
    this.downColor,
  });

  final double value;
  final Color color;
  final double? down;
  final Color? downColor;
}

/// Builds a bar plot with one bar per entry of [bars], and under it the down
/// value of a bar that has one, over the y range [minY] to [maxY]; no bars
/// draws nothing.
///
/// Each rod grows from the zero baseline, [rodWidth] wide, and rounds by
/// [radius] at its free end only: the top of a positive bar, the bottom of a
/// negative one. The rods stand in equal slots with a rod centered in each, so
/// bar `i` of `n` is centered at `(i + 0.5) / n` of the plot width, where the
/// markers and the reading nodes expect it. Nothing paints outside the plot,
/// though a rod shorter than its corners draws as tall as them. The plot draws
/// no axis, grid, or border. Touch is off. A non-null [track] draws a rod of
/// that color behind each bar from [minY] to [maxY], rounded like the bar, or
/// at both ends behind a bar with a down value.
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
  final top = BorderRadius.vertical(top: freeEnd);
  final bottom = BorderRadius.vertical(bottom: freeEnd);
  BarChartRodData rodTo(
    double end,
    Color? color,
    BorderRadius corners, {
    Color? track,
  }) => BarChartRodData(
    fromY: _baseline,
    toY: end,
    color: color,
    width: rodWidth,
    borderRadius: corners,
    backDrawRodData: BackgroundBarChartRodData(
      show: track != null,
      fromY: minY,
      toY: maxY,
      color: track,
    ),
  );
  // Every bar keeps the same three rods, since the engine does not animate a
  // rod it did not have before. The first has no length: it draws the track
  // alone, so the track's corners do not depend on the rod of either value.
  List<BarChartRodData> rodsOf(BarPlotBar bar) {
    final corners = bar.value < 0 ? bottom : top;
    return [
      rodTo(
        _baseline,
        bar.color,
        bar.down == null ? corners : BorderRadius.all(freeEnd),
        track: track,
      ),
      rodTo(bar.value, bar.color, corners),
      rodTo(-(bar.down ?? 0), bar.downColor, bottom),
    ];
  }

  return ClipRect(
    child: BarChart(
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
              groupVertically: true,
              barRods: rodsOf(bars[index]),
            ),
        ],
      ),
      duration: duration,
      curve: curve,
    ),
  );
}

/// Builds a donut plot with one slice per entry of [values], each in the color
/// at the same index of [colors]; no values draws nothing.
///
/// The ring runs from [centerRadius] out by [ringWidth], starts at the three
/// o'clock mark, and goes clockwise. Neighbors keep [gap] between them, less
/// when it would be wider than what the thinnest slice draws, so every value
/// above zero shows. Every slice rounds its corners by [cornerRadius], less
/// where the slice or the ring is too thin for it. One value above zero draws
/// a whole ring. The package paints it itself. Touch is off.
///
/// The ring listens to [look] and draws it with no build above it: the slices
/// that are not lit fade to [fadedOpacity] over [fadeDuration] on [fadeCurve],
/// and the grown one reaches [growth] px farther toward the center at once.
Widget piePlot({
  required List<double> values,
  required List<Color> colors,
  required double centerRadius,
  required double ringWidth,
  required double gap,
  required double cornerRadius,
  required Duration duration,
  required Curve curve,
  ValueListenable<DonutLook> look = const AlwaysStoppedAnimation(DonutLook()),
  double growth = 0,
  double fadedOpacity = 1,
  Duration fadeDuration = Duration.zero,
  Curve fadeCurve = Curves.easeInOutSine,
}) {
  assert(values.length == colors.length, 'piePlot needs one color per value');
  return DonutPlot(
    values: values,
    colors: colors,
    centerRadius: centerRadius,
    ringWidth: ringWidth,
    gap: gap,
    cornerRadius: cornerRadius,
    look: look,
    growth: growth,
    fadedOpacity: fadedOpacity,
    fadeDuration: fadeDuration,
    fadeCurve: fadeCurve,
    duration: duration,
    curve: curve,
  );
}
