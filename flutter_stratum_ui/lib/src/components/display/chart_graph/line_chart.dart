/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_item.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
library;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_pin.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_pins.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_host.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_placement.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_loading_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_layer.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_step_line.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/fl_chart_adapter.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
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
/// arrow and its percent. [threshold] draws a dashed line at a value that
/// matters. With [curve] in steps every line holds a value until
/// the next point, then jumps, and [showDots] puts a dot at each change.
/// A point with a [StratumLinePoint.pinnedLabel] shows its own dot and words at
/// all times: above the dot, or below it with no room above, inside the plot's
/// sides. The words hide, and the dot stays, when they would meet those of an
/// earlier point, the change marker, or the today card on both sides.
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
/// true.
///
/// A mouse that rests on the plot reads the date nearest to it, or in steps the
/// last date before it: a dashed line marks the date, a dot each line with a
/// value there, and a small card names them, as [tooltip] says. A finger or a
/// pen reads by a tap or a sideways drag, with a light haptic tick at each new
/// date; a vertical drag scrolls the page. What it read stays until a press
/// elsewhere, a scroll of the page, or data without that date. A tap reaches
/// the app's own parent too. [showHover] turns all of this off, and
/// [controller] sets the date from the app. With [onSelectionChanged] a click
/// or a tap selects the date, and the parent hears no tap: it keeps a solid
/// line and a ring around each of its dots until the same again clears it.
/// A whole line that a [StratumChartLegend] on the same [controller] reads or
/// selects fades the other lines to 40%.
///
/// ## Keyboard
///
/// - Tab stops once at a chart that has a date to read, with the focus ring
///   around it
/// - Left and Right read the date on that side of the screen; with none read,
///   Right takes the first date and Left the last, and in right-to-left text
///   the other way around
/// - Home and End read the first and the last date
/// - Up and Down scroll the page, or with a screen reader on read the next date
///   and the one before
/// - Enter and Space select the date read, or clear it when it is the selected
///   one, with [onSelectionChanged] only
/// - Escape clears the date read, then the selected one, then goes on to the
///   page, as every other key does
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
///   Latest 5, Up 1.54 percent", then the label of the threshold, or
///   "Threshold 250" when it has none
/// - Reads one node for each series after the summary when there are two or
///   more, naming its `label` (or "Series 1" by place), point count, low,
///   high, and latest value; each series and each point has its own stretch
///   of the plot, so touch lands on the point under the finger
/// - Reads at most 32 point nodes: when the points fit each reads its date and
///   value, as "Mar 1, 2025, 2"; with more, each series splits the period
///   into equal runs read as first and last date, low, high, and last value;
///   the words pinned to a point come last, shown or hidden
/// - Has one adjustable node between the summary and the other nodes when there
///   is a date to read: a swipe up or down reads the next or the one before,
///   every date in turn, with its mark and card, as "Mar 21, 2026, 4.4,
///   up 33.33 percent"; it is the stop the keys use, named "Read values" or
///   [readerLabel], and what it read clears when the reader leaves it
/// - With [onSelectionChanged] a double tap on that node selects the date it
///   reads, and each point node is a button that selects its date; both say
///   "selected". A node of several points does neither
/// - [chartTypeLabel] replaces the type word, [upLabel] and [downLabel]
///   replace the change phrase, [thresholdLabel] replaces the threshold word,
///   and [semanticsLabel] replaces the whole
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
    this.curve = StratumLineCurve.linear,
    this.showDots = false,
    this.layout = StratumChartLayout.full,
    this.showNumbers = true,
    this.showGridRows = true,
    this.showBaseRow = true,
    this.showTopDates = true,
    this.showBottomDates = true,
    this.today,
    this.todayLabel,
    this.threshold,
    this.thresholdLabel,
    this.showDiff = false,
    this.compareValue,
    this.formatValue,
    this.chartTypeLabel,
    this.semanticsLabel,
    this.readerLabel,
    this.upLabel,
    this.downLabel,
    this.controller,
    this.showHover = true,
    this.tooltip = const StratumChartTooltip(),
    super.customHeight,
    super.loading,
    super.themeMode,
    this.onHighlightChanged,
    this.onSelectionChanged,
    this.customStyle,
  }) : assert(
         thresholdLabel != '',
         'StratumLineChart.thresholdLabel must not be empty; pass null for the '
         'built-in word.',
       ),
       assert(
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
         readerLabel != '',
         'StratumLineChart.readerLabel must not be empty; pass null for the '
         'built-in name.',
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

  /// How every line runs from point to point.
  ///
  /// In steps the last value runs on to the end of the period, or of [today]'s
  /// day when it is marked, and the change marker stands at that end.
  final StratumLineCurve curve;

  /// Whether a dot in the line's color stands at each change: on a step line
  /// each point whose value differs from the one before, on a linear one each
  /// point but the first.
  final bool showDots;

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

  /// A dashed line across the plot at a value that matters, such as a limit or
  /// a goal, or null for none.
  ///
  /// It runs over the lines, its label above its start, or below it with no
  /// room above, on one line that ends in an ellipsis when cut. The value range
  /// grows by whole steps to take the value in. A value that is not finite, a
  /// chart with no data, and one that is [loading] draw none.
  final StratumChartThreshold? threshold;

  /// The word before the value in the summary when [threshold] has no label,
  /// instead of "Threshold".
  final String? thresholdLabel;

  /// Whether to mark the change of the first series: a dashed arrow from the
  /// level of the start value to the level of its last value, with the signed
  /// percent at the tip end, or at the foot end when only that one is clear of
  /// the label of [threshold].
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
  /// month's; without [showDiff] only the change in the card counts from it.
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

  /// The name of the node a screen reader steps through the items with,
  /// instead of "Read values".
  final String? readerLabel;

  /// What a screen reader reads for a rise at the change marker, instead of
  /// "Up 1.54 percent".
  final String? upLabel;

  /// What a screen reader reads for a fall at the change marker, instead of
  /// "Down 1.54 percent".
  final String? downLabel;

  /// Holds the item the chart reads, for an app that sets it or shares it with
  /// another chart or a [StratumChartLegend]; null keeps it in the chart.
  ///
  /// A date is `StratumChartPlace.date` with the exact moment of a point, not
  /// its day alone, and the line at index 1 as given is `.series(1)`.
  /// An item the app sets as `highlighted` or `selected` shows with [showHover]
  /// off too and calls no callback. One the data does not have shows nothing.
  final StratumChartController? controller;

  /// Whether a mouse, a finger, a pen, a key, a screen reader's swipe, or a
  /// legend entry reads the chart, item by item.
  ///
  /// With reading off no card shows but for an item the app sets as
  /// `highlighted` on [controller]. With [onSelectionChanged] the chart still
  /// takes a pick, and the keys and a screen reader move its mark alone.
  final bool showHover;

  /// What the card by the item read shows, or null for no card. With none read
  /// it names the selected one, while [showHover] is on.
  ///
  /// The card shows the date, a row for each line with a value there, and with
  /// one line the change from [compareValue], else from the first point. The
  /// words pinned to a point come last when the chart hides them or the card
  /// covers them.
  /// It stands beside the item for a mouse, a key, or a screen reader, and
  /// above the plot for a finger and on a compact chart. It needs an [Overlay]
  /// above the chart, which an app with a navigator has.
  final StratumChartTooltip? tooltip;

  /// Called with the item a pointer, a key, a screen reader, or a mouse on a
  /// legend entry reads, and with null when it clears.
  ///
  /// The item clears when the mouse leaves, when the finger that read it has
  /// lifted and the reader presses elsewhere or scrolls the page, when the
  /// focus leaves or the reader presses elsewhere after a key or a screen
  /// reader read it, when Escape or another tooltip closes its card, when
  /// another chart on the same [controller] reads instead, when the app swaps
  /// the [controller], and when new data has no such item, on this and on every
  /// other chart of the [controller]. Escape on an item the app set calls with
  /// null too. New values of an item call nothing, nor does a chart that leaves
  /// the page, while its [controller] drops the item it read.
  final ValueChanged<StratumChartHit?>? onHighlightChanged;

  /// Called with the item a click, a tap, Enter, Space, or a screen reader's
  /// double tap selects, here or on a legend entry of the [controller], and
  /// with null when the same again, Escape, or data without the item clears it;
  /// null for a chart nobody selects on.
  ///
  /// The chart then takes a tap for itself, so a parent's own `onTap` does not
  /// run. The item stays selected until it is cleared; an item the app sets as
  /// `selected` on [controller] shows with no callback too, and calls none. Of
  /// two charts on one [controller] only the one it was selected on calls, with
  /// null too when the other one clears it or selects another item. A legend
  /// entry selects on the first one that has this callback and the item. A
  /// [controller] swapped for one without the item calls with null. A chart
  /// that leaves the page calls nothing; give it a [controller] to keep the
  /// pick.
  final ValueChanged<StratumChartHit?>? onSelectionChanged;

  /// The chart's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  State<StratumLineChart> createState() => _StratumLineChartState();
}

class _StratumLineChartState extends State<StratumLineChart> {
  final ChartReader _reader = ChartReader();
  late LineReadMap _map;

  /// What the plot was built with last, to tell a lit line from new data.
  ChartReadView _drawnLines = const ChartReadView();
  List<StratumLineSeries>? _drawnSeries;

  @override
  void initState() {
    super.initState();
    _updateReader();
  }

  @override
  void didUpdateWidget(StratumLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateReader();
  }

  @override
  void dispose() {
    _reader.dispose();
    super.dispose();
  }

  void _updateReader() {
    _map = LineReadMap(
      series: widget.series,
      span: _span,
      curve: widget.curve,
      compareValue: widget.compareValue,
    );
    _reader.update(
      map: _map,
      isLoading: widget.loading,
      controller: widget.controller,
      isReadable: widget.showHover,
      onHighlightChanged: widget.onHighlightChanged,
      onSelectionChanged: widget.onSelectionChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final motion = ChartMotion.of(context, theme.animation);
    final span = _span;
    final dated = _map.drawnPoints;
    final start = _startValue(dated);
    final percent = start == null
        ? null
        : ChartCompare.percentChange(start, dated.first.last.value);
    final threshold = _thresholdOver(dated);
    final range = _ValueRange.of(
      dated,
      include: [if (percent != null) ?start, ?threshold?.value.toDouble()],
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
    final today = _today(span);
    final ends = [for (final points in placed) _endOf(points, span, today)];
    final dots = [for (final points in placed) _dotsOf(points)];
    final series = [
      for (var index = 0; index < widget.series.length; index++)
        LinePlotSeries(
          points: [
            ...placed[index],
            // The held last value; the engine moves it with the line.
            if (placed[index].lastOrNull case final last?
                when ends[index] > last.dx)
              Offset(ends[index], last.dy),
          ],
          color: chartColorOf(
            context,
            widget.series[index].color,
            themeMode: widget.themeMode,
          ),
          showArea: widget.series[index].showArea,
          isStep: _isStep,
          dots: dots[index],
        ),
    ];
    final format = ChartReadFormat.of(context, formatValue: widget.formatValue);
    final itemFormat = format.forDates(_map.dates);
    final dates = ChartDates(from: widget.from, to: widget.to);
    final style = widget.resolveStyle(
      context,
      const WidgetStyle(),
      widget.customStyle,
    );
    return ChartReading(
      label: _label(context, format, dated, percent, today, threshold),
      child: ChartFocus(
        reader: _reader,
        borderRadius: style.borderRadius,
        child: ContainerLayout(
          style: style,
          child: ChartFrame(
            customHeight: widget.customHeight,
            loading: widget.loading,
            motion: motion,
            reader: _reader,
            marksFor: (shown) => ChartPointMarks(
              reader: _reader,
              map: _map,
              series: series,
              grid: shown,
              duration: motion.duration,
              curve: motion.curve,
            ),
            cardFor: (surroundings, plot) => ChartCardHost(
              reader: _reader,
              tooltip: widget.tooltip,
              headOf: (hit) => switch (hit.date) {
                final date? => itemFormat.date(date),
                null => null,
              },
              wordValue: format.value,
              placeOf: (source) => chartCardPlaceOf(source, widget.layout),
              anchorOf: _map.anchorOf,
              gap: theme.space.sm,
              surroundings: surroundings,
              themeMode: widget.themeMode,
              child: plot,
            ),
            grid: grid,
            overlay: _overlay(format, itemFormat, dated, span),
            topDates: widget.showTopDates ? dates : null,
            bottomDates: widget.showBottomDates ? dates : null,
            today: today,
            threshold: threshold,
            pins: _pins(dated, series, grid),
            compare: percent == null
                ? null
                : _compare(
                    grid,
                    start: start!,
                    percent: percent,
                    tip: Offset(ends.first, placed.first.last.dy),
                    lines: [
                      for (final (index, points) in placed.indexed)
                        if (_isStep)
                          stepLineCorners(points, ends[index])
                        else
                          points,
                      // The marker keeps off a line of one point as off a dot.
                      for (final (index, points) in placed.indexed)
                        for (final (place, point) in points.indexed)
                          if (dots[index].contains(place) ||
                              dated[index][place].pinnedLabel != null)
                            [point],
                    ],
                  ),
            plot: _directed(context, _plot(motion, series, grid)),
            plotFor: (shown) =>
                _directed(context, _plot(motion, series, shown)),
          ),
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
    StratumChartThreshold? threshold,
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
      threshold: chartThresholdReading(
        format,
        threshold,
        word: widget.thresholdLabel,
      ),
    );
  }

  /// The adjustable, series, and point nodes over the plot, none while loading
  /// or with no point to draw; [itemFormat] words the dates of the first.
  Widget? _overlay(
    ChartReadFormat format,
    ChartReadFormat itemFormat,
    List<List<StratumLinePoint>> dated,
    LineChartSpan span,
  ) {
    if (widget.loading || !dated.any((points) => points.isNotEmpty)) {
      return null;
    }
    return ChartReadingOverlay(
      reader: _reader,
      readerNode: _reader.isStop
          ? ChartReaderNode(
              reader: _reader,
              label: widget.readerLabel ?? format.labels.chartReaderLabel,
              restingValue: chartItemsText(
                format,
                itemFormat.date(_map.dates.first),
                itemFormat.date(_map.dates.last),
              ),
              wordsOf: (index) => _itemText(itemFormat, index),
            )
          : null,
      nodes: chartLineNodes(
        format,
        seriesLabels: [for (final line in widget.series) line.label],
        dated: dated,
        itemOf: (date) => _map.indexOf(StratumChartPlace.date(date)),
        from: span.start,
        to: span.end,
      ),
    );
  }

  String _itemText(ChartReadFormat format, int index) {
    final hit = _map.hitOf(index);
    final change = hit.values.map((value) => value.change).nonNulls.firstOrNull;
    return chartHitText(
      format,
      hit,
      change: change == null
          ? null
          : chartChangeReading(context, change, isInSentence: true),
      pinned: _map.pinnedWordsOf(index),
      namesSeries: widget.series.length > 1,
    );
  }

  /// The threshold to draw over [dated], null with no point or a value that is
  /// not finite.
  StratumChartThreshold? _thresholdOver(List<List<StratumLinePoint>> dated) {
    final threshold = widget.threshold;
    if (threshold == null || !threshold.value.isFinite) return null;
    return dated.any((points) => points.isNotEmpty) ? threshold : null;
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

  bool get _isStep => widget.curve == StratumLineCurve.step;

  /// Where the line through [points] ends across the plot; 0 with no point.
  double _endOf(List<Offset> points, LineChartSpan span, ChartToday? today) {
    final last = points.lastOrNull?.dx ?? 0;
    if (!_isStep || points.isEmpty) return last;
    return stepLineEnd(
      span: span,
      lastPoint: last,
      today: today != null && today.isInPeriod ? today.date : null,
    );
  }

  Set<int> _dotsOf(List<Offset> points) => widget.showDots
      ? chartDotIndexes([for (final point in points) point.dy], widget.curve)
      : const {};

  /// The labels pinned to the points of [dated], on the lines the engine draws;
  /// null with none.
  ChartPins? _pins(
    List<List<StratumLinePoint>> dated,
    List<LinePlotSeries> series,
    ChartGrid grid,
  ) {
    final pins = <ChartPin>[];
    final lines = <List<Offset>>[];
    for (final (index, points) in dated.indexed) {
      // The engine draws no line for a series with no point.
      if (points.isEmpty) continue;
      for (final (place, point) in points.indexed) {
        if (point.pinnedLabel case final label?) {
          pins.add(ChartPin(line: lines.length, point: place, label: label));
        }
      }
      lines.add(series[index].points);
    }
    if (pins.isEmpty) return null;
    return ChartPins(
      pins: pins,
      lines: lines,
      minY: grid.minY,
      maxY: grid.maxY,
    );
  }

  /// The change marker with its head at [tip], the end of the first line.
  ChartCompare _compare(
    ChartGrid grid, {
    required double start,
    required double percent,
    required Offset tip,
    required List<List<Offset>> lines,
  }) => ChartCompare(
    position: tip.dx,
    value: tip.dy,
    start: start,
    minY: grid.minY,
    maxY: grid.maxY,
    percent: percent,
    lines: lines,
  );

  /// [plot] flipped in right-to-left text, so the period reads from the right.
  Widget _directed(BuildContext context, Widget plot) =>
      Directionality.of(context) == TextDirection.rtl
      ? Transform.flip(flipX: true, child: plot)
      : plot;

  /// The loading line while loading, else the engine plot of [series], where a
  /// line that is lit as a whole fades the others.
  Widget _plot(
    ChartMotion motion,
    List<LinePlotSeries> series,
    ChartGrid grid,
  ) => widget.loading
      ? ChartLoadingLine(themeMode: widget.themeMode)
      : ChartViewBuilder(
          reader: _reader,
          valueOf: (view) => view.ofSeries,
          builder: (context, lines) => _engine(
            motion,
            [
              for (final (index, line) in series.indexed)
                if (lines.fadesSeries(index)) _faded(line) else line,
            ],
            grid,
            lines,
          ),
        );

  LinePlotSeries _faded(LinePlotSeries line) => LinePlotSeries(
    points: line.points,
    color: chartFadedColor(line.color, isFaded: true),
    showArea: line.showArea,
    isStep: line.isStep,
    dots: line.dots,
  );

  /// How the plot moves to its next look: a lit line fades the others on a
  /// level of its own, and new data moves them by [motion].
  ChartMotion _motionTo(
    ChartReadView lines,
    ChartMotion motion,
    StratumAnimation animation,
  ) {
    final isFade =
        lines != _drawnLines && listEquals(widget.series, _drawnSeries);
    _drawnLines = lines;
    _drawnSeries = widget.series;
    return isFade ? chartFadeMotion(context, animation) : motion;
  }

  Widget _engine(
    ChartMotion dataMotion,
    List<LinePlotSeries> series,
    ChartGrid grid,
    ChartReadView lines,
  ) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final motion = _motionTo(lines, dataMotion, theme.animation);
    return linePlot(
      series: series,
      minY: grid.minY,
      maxY: grid.maxY,
      duration: motion.duration,
      curve: motion.curve,
      dotRing: BorderSide(
        color: theme.color.background.defaults.normal,
        width: theme.border.lg,
      ),
    );
  }

  LineChartSpan get _span => LineChartSpan.ofDays(widget.from, widget.to);
}

/// The lowest and highest value of the points every series draws and of the
/// marks beside them; an empty chart reads zero for both.
class _ValueRange {
  const new(this.min, this.max);

  static _ValueRange of(
    List<List<StratumLinePoint>> drawn, {
    List<double> include = const [],
  }) {
    final values = [
      for (final points in drawn)
        for (final point in points) point.value.toDouble(),
      ...include,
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
