/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_item.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_loading_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/fl_chart_adapter.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws one or more series of values over a period as lines, each in its
/// own color, with an optional gradient area under a line.
///
/// Also called: Line Graph, Trend Chart.
///
/// Each [StratumLineSeries] draws in its `color` and, when its `showArea` is
/// true, fills the area under it with that color fading out. Points sit at
/// their date and time over the whole days from [from] to [to], so a point at
/// any hour of the [to] day is inside; a point outside the period is dropped (a
/// debug assert reports it). Series share one value range that spans every
/// value and zero, rounded out to the y ticks; a chart whose values are all
/// equal draws a flat line. Value rows at the ticks run under the lines, each
/// with its number at the start; [layout], [showNumbers], [showGridRows], and
/// [showBaseRow] thin or hide them, and [formatValue] words the numbers.
/// [showTopDates] and [showBottomDates] label the first and last date of the
/// period above and below the plot. [showDiff] marks the change of the first
/// series, from its first point or [compareValue] to its last, with a dashed
/// arrow and its percent.
/// While [loading] the plot is a placeholder line in the skeleton shimmer, held
/// still while motion is reduced; with no point in the period the grid draws
/// with no lines and reads the no-data word. Fills the parent's width at the
/// default chart height of its layout, taller when a value is below zero, or
/// at [customHeight], and keeps that height; the parent must give a bounded
/// width. A date label shows two lines at most and
/// ends in an ellipsis when cut. The change marker gives way in a frame
/// shorter than its percent, whether [customHeight] or the parent sets it, and
/// the summary still reads the change. When the date rows would leave the plot
/// under half the height, or the today card would cover them, the top date row
/// hides first, then the bottom one. The lines move to new
/// values over the theme's motion, at once while `context.reducesMotion` is
/// true. It takes no touch, hover, or focus.
///
/// ## Use when
///
/// - Showing how one or more values change over a period
///
/// ## Don't use when
///
/// - The values split one whole into parts; use the pie chart instead
/// - Each value stands alone as a share from 0 to 100; use
///   [StratumChartBarItem] instead
///
/// ## Accessibility
///
/// - Reads the loading word while loading and the no-data word with no point
///   in the period, then the today word with its weekday and day when it marks
///   today; else reads as one image whose summary names the chart
///   type, the period, the today word with its weekday and day when it marks
///   today, the latest value of the first series, and the change marker's
///   change, such as "Line chart, Mar 1, 2025 to Mar 31, 2025,
///   Latest 5, Up 1.54 percent"
/// - Reads one node for each series after the summary when there are two or
///   more, naming its `label` (or "Series 1" by place), point count, low,
///   high, and latest value; each series and each point has its own stretch
///   of the plot, so touch lands on the point under the finger
/// - Reads at most 32 point nodes: when the points fit each reads its date and
///   value, as "Mar 1, 2025, 2"; with more, each series splits the period
///   into equal runs read as first and last date, low, high, and last value
/// - [chartTypeLabel] replaces the type word, [upLabel] and [downLabel]
///   replace the change phrase, and [semanticsLabel] replaces the whole
///   summary; [formatValue] words the values it reads
/// - Tells lines apart by more than color only when the app pairs each with a
///   [StratumChartLegend] entry
/// - Holds the lines still while motion is reduced
class StratumLineChart extends StratumStatefulWidget {
  const new({
    super.key,
    required this.series,
    required this.from,
    required this.to,
    this.loadingLabel,
    this.noDataLabel,
    this.layout = StratumChartLayout.full,
    this.showNumbers = true,
    this.showGridRows = true,
    this.showBaseRow = true,
    this.showTopDates = true,
    this.showBottomDates = true,
    this.today,
    this.todayLabel,
    this.showDiff = false,
    this.compareValue,
    this.formatValue,
    this.chartTypeLabel,
    this.semanticsLabel,
    this.upLabel,
    this.downLabel,
    super.customHeight,
    super.loading,
    this.customStyle,
  }) : assert(
         loadingLabel != '',
         'StratumLineChart.loadingLabel must not be empty; pass null for the '
         'built-in loading label.',
       ),
       assert(
         noDataLabel != '',
         'StratumLineChart.noDataLabel must not be empty; pass null for the '
         'built-in no-data label.',
       ),
       assert(
         chartTypeLabel != '',
         'StratumLineChart.chartTypeLabel must not be empty; pass null for '
         'the built-in type word.',
       ),
       assert(
         semanticsLabel != '',
         'StratumLineChart.semanticsLabel must not be empty; pass null for '
         'the built-in summary.',
       ),
       assert(
         upLabel != '',
         'StratumLineChart.upLabel must not be empty; pass null for the '
         'built-in phrase.',
       ),
       assert(
         downLabel != '',
         'StratumLineChart.downLabel must not be empty; pass null for the '
         'built-in phrase.',
       );

  /// The lines to draw, first one first.
  final List<StratumLineSeries> series;

  /// The first day of the period, at the left end, or the right end in
  /// right-to-left text; the period opens at the start of this day.
  final DateTime from;

  /// The last day of the period, at the opposite end; the period runs to the
  /// midnight that closes this day.
  final DateTime to;

  /// The word read while [loading], instead of the built-in one.
  final String? loadingLabel;

  /// The word read when no series has a point in the period, instead of the
  /// built-in one.
  final String? noDataLabel;

  /// How much of the grid the chart draws: a value row at every tick, or
  /// fewer rows and no numbers.
  final StratumChartLayout layout;

  /// Whether each grid row shows its number; the compact layout shows none.
  final bool showNumbers;

  /// Whether the grid rows above and below zero draw their lines.
  final bool showGridRows;

  /// Whether the row at zero draws its line, darker than the others.
  final bool showBaseRow;

  /// Whether the first and last date of the period label the plot above it,
  /// formatted from the locale, in the Buddhist era under Thai.
  final bool showTopDates;

  /// Whether the same two dates label the plot below it.
  final bool showBottomDates;

  /// The day to mark inside the period, or null for no marker.
  ///
  /// A dashed line runs along the zero row from the start edge to the start
  /// of this day, then an arrowhead and a card reading the today word and the
  /// weekday and day. With no room up to the end edge the card sits below the
  /// line, or above it with no room below. A card on the line stays
  /// centered on it, moving up only to keep off the bottom dates and inside
  /// the chart. A day outside [from] to [to] draws
  /// nothing, and the time of day counts for nothing.
  final DateTime? today;

  /// The word on the today card and in the summary instead of the built-in
  /// one.
  final String? todayLabel;

  /// Whether to mark the change of the first series: a dashed arrow from the
  /// level of the start value to the level of its last value, with the signed
  /// percent at the tip end.
  ///
  /// The start is [compareValue], else the first point in the period. When a
  /// line leaves the percent no room beside the tip, it sits at the foot end,
  /// so it stays at the arrow; with lines across both ends it takes the one it
  /// moves less from. The value range widens to take in the start and to leave
  /// the percent its room. A change too short for the arrow's head shows the
  /// percent alone, at the last value. No point, one point with no
  /// [compareValue], and a start of 0 or one that is not finite draw no marker.
  final bool showDiff;

  /// The start value of the marker in place of the first point, such as last
  /// month's; alone it shows nothing without [showDiff].
  final num? compareValue;

  /// Returns the text of a value on the grid rows and in the reading, such as
  /// the value with a unit; null shows the value with the locale's thousands
  /// separators.
  final String Function(num value)? formatValue;

  /// The word that opens the summary, instead of "Line chart".
  final String? chartTypeLabel;

  /// The whole summary a screen reader reads, instead of the built-in one;
  /// the point nodes stay.
  final String? semanticsLabel;

  /// What a screen reader reads for a rise at the change marker, instead of
  /// "Up 1.54 percent".
  final String? upLabel;

  /// What a screen reader reads for a fall at the change marker, instead of
  /// "Down 1.54 percent".
  final String? downLabel;

  /// The chart's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  State<StratumLineChart> createState() => _StratumLineChartState();
}

class _StratumLineChartState extends State<StratumLineChart> {
  @override
  Widget build(BuildContext context) {
    final motion = ChartMotion.of(
      context,
      StratumTheme.of(context, themeMode: widget.themeMode).animation,
    );
    final span = _span;
    final dated = [for (final line in widget.series) _dated(line, span)];
    final start = _startValue(dated);
    final percent = start == null
        ? null
        : ChartCompare.percentChange(start, dated.first.last.value);
    final range = _ValueRange.of(
      dated,
      include: percent == null ? null : start,
    );
    final grid = ChartGrid(
      low: range.min,
      high: range.max,
      layout: widget.layout,
      showNumbers: widget.showNumbers,
      showGridRows: widget.showGridRows,
      showBaseRow: widget.showBaseRow,
      formatValue: widget.formatValue,
      themeMode: widget.themeMode,
    );
    final placed = [
      for (final points in dated)
        [
          for (final point in points)
            Offset(
              xOf(point.date, span.start, span.end),
              point.value.toDouble(),
            ),
        ],
    ];
    final series = [
      for (var index = 0; index < widget.series.length; index++)
        LinePlotSeries(
          points: placed[index],
          color: chartColorOf(context, widget.series[index].color),
          showArea: widget.series[index].showArea,
        ),
    ];
    final format = ChartReadFormat.of(context, formatValue: widget.formatValue);
    final dates = ChartDates(from: widget.from, to: widget.to);
    final today = _today(span);
    return ChartReading(
      label: _label(context, format, dated, percent, today),
      child: ContainerLayout(
        style: widget.resolveStyle(
          context,
          const WidgetStyle(),
          widget.customStyle,
        ),
        child: ChartFrame(
          customHeight: widget.customHeight,
          loading: widget.loading,
          motion: motion,
          grid: grid,
          overlay: _overlay(format, dated, span),
          topDates: widget.showTopDates ? dates : null,
          bottomDates: widget.showBottomDates ? dates : null,
          today: today,
          compare: percent == null
              ? null
              : _compare(grid, placed, start!, percent),
          plot: _directed(context, _plot(motion, series, grid)),
          plotFor: (shown) => _directed(context, _plot(motion, series, shown)),
        ),
      ),
    );
  }

  /// The loading word while loading, the no-data word with no point to draw,
  /// else the summary.
  String _label(
    BuildContext context,
    ChartReadFormat format,
    List<List<StratumLinePoint>> dated,
    double? percent,
    ChartToday? today,
  ) {
    final labels = format.labels;
    if (widget.loading) return widget.loadingLabel ?? labels.loadingLabel;
    if (!dated.any((points) => points.isNotEmpty)) {
      return chartSummary(
        format,
        type: widget.noDataLabel ?? labels.noDataLabel,
        today: widget.semanticsLabel == null ? today?.readingOf(context) : null,
      );
    }
    final custom = widget.semanticsLabel;
    if (custom != null) return custom;
    return chartSummary(
      format,
      type: widget.chartTypeLabel ?? labels.chartTypeLine,
      period: ChartDates(from: widget.from, to: widget.to),
      today: today?.readingOf(context),
      latest: dated.first.isEmpty ? null : dated.first.last.value,
      change: percent == null
          ? null
          : chartChangeReading(
              context,
              percent,
              up: widget.upLabel,
              down: widget.downLabel,
            ),
    );
  }

  /// The series and point nodes over the plot, none while loading or with no
  /// point to draw.
  Widget? _overlay(
    ChartReadFormat format,
    List<List<StratumLinePoint>> dated,
    LineChartSpan span,
  ) {
    if (widget.loading || !dated.any((points) => points.isNotEmpty)) {
      return null;
    }
    return ChartReadingOverlay(
      nodes: chartLineNodes(
        format,
        seriesLabels: [for (final line in widget.series) line.label],
        dated: dated,
        from: span.start,
        to: span.end,
      ),
    );
  }

  ChartToday? _today(LineChartSpan span) {
    final today = widget.today;
    if (today == null) return null;
    return ChartToday(
      date: today,
      from: widget.from,
      to: widget.to,
      drawnSpan: span,
      label: widget.todayLabel,
      themeMode: widget.themeMode,
    );
  }

  /// The value the marker measures from: [StratumLineChart.compareValue],
  /// else the first point of the first series; null with no marker to draw.
  double? _startValue(List<List<StratumLinePoint>> dated) {
    if (!widget.showDiff || dated.isEmpty || dated.first.isEmpty) return null;
    final compare = widget.compareValue;
    // One point has nothing of its own to measure from.
    if (compare == null && dated.first.length < 2) return null;
    return (compare ?? dated.first.first.value).toDouble();
  }

  ChartCompare _compare(
    ChartGrid grid,
    List<List<Offset>> placed,
    double start,
    double percent,
  ) {
    final last = placed.first.last;
    return ChartCompare(
      position: last.dx,
      value: last.dy,
      start: start,
      minY: grid.minY,
      maxY: grid.maxY,
      percent: percent,
      lines: placed,
    );
  }

  /// [plot] flipped in right-to-left text, so the period reads from the right.
  Widget _directed(BuildContext context, Widget plot) =>
      Directionality.of(context) == TextDirection.rtl
      ? Transform.flip(flipX: true, child: plot)
      : plot;

  /// The loading line while loading, else the engine plot of [series].
  Widget _plot(
    ChartMotion motion,
    List<LinePlotSeries> series,
    ChartGrid grid,
  ) => widget.loading
      ? ChartLoadingLine(themeMode: widget.themeMode)
      : _engine(motion, series, grid);

  Widget _engine(
    ChartMotion motion,
    List<LinePlotSeries> series,
    ChartGrid grid,
  ) => linePlot(
    series: series,
    minY: grid.minY,
    maxY: grid.maxY,
    duration: motion.duration,
    curve: motion.curve,
  );

  LineChartSpan get _span => LineChartSpan.ofDays(widget.from, widget.to);

  /// The finite points of [line] in [span], earliest first, whatever order
  /// they came in.
  List<StratumLinePoint> _dated(StratumLineSeries line, LineChartSpan span) => [
    for (final point in placePointsInSpan(line.points, span))
      if (point.value.isFinite) point,
  ]..sort((a, b) => a.date.compareTo(b.date));
}

/// The lowest and highest value of the points every series draws and of the
/// marker's start; an empty chart reads zero for both.
class _ValueRange {
  const new(this.min, this.max);

  static _ValueRange of(List<List<StratumLinePoint>> drawn, {double? include}) {
    final values = [
      for (final points in drawn)
        for (final point in points) point.value.toDouble(),
      ?include,
    ];
    if (values.isEmpty) return const _ValueRange(0, 0);
    return _ValueRange(
      values.reduce((a, b) => a < b ? a : b),
      values.reduce((a, b) => a > b ? a : b),
    );
  }

  final double min;
  final double max;
}
