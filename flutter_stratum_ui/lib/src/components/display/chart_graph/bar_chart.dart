/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_item.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_width.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_host.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_placement.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_loading_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_layer.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/fl_chart_adapter.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws one bar per value, side by side from a shared baseline at zero, each
/// in its own color and rounded at the free end.
///
/// Also called: Column Chart, Vertical Bar Chart.
///
/// A [StratumBar] draws in its own `color`, or in [color] when it has none. A
/// positive bar grows up from the baseline and a negative one hangs down; bars
/// share one scale that always includes zero, and a value that is not finite
/// draws as zero. A bar with a `downValue` hangs that amount down from the
/// baseline in the same place, in its own `downColor` or in [downColor], and
/// the axis counts it below zero. Bars sit in the order given, left to right,
/// or right to left in right-to-left text. Each bar takes 70% of its place,
/// from 12 px to [maxBarWidth], and narrows when 12 px do not fit. The period
/// [from] to [to] names the span the bars cover; [showTopDates] and
/// [showBottomDates] label its first and last date above and below the plot.
/// [threshold] draws a dashed line at a value that matters.
/// While [loading] the plot is placeholder rods in the skeleton shimmer, held
/// still while motion is reduced; with no bar the grid draws empty and reads
/// the no-data word. Fills the parent's width at the default chart height of
/// its layout, taller when a value or a down value lies below the baseline,
/// or at [customHeight], and keeps that height; the parent must give a
/// bounded width. A date label shows
/// two lines at most and ends in an ellipsis when cut. When the date rows would
/// leave the plot under half the height, or the today card would cover them,
/// the top date row hides first, then the bottom one. The bars move to new
/// values over the theme's motion, at once while `context.reducesMotion` is
/// true.
///
/// A mouse that rests anywhere in a bar's place reads that bar: a gray band
/// marks it from behind, and a small card names it, as [tooltip] says. A finger
/// or a pen reads by a tap or a sideways drag, with a light haptic tick at each
/// new bar; a vertical drag scrolls the page. What it read stays until a press
/// elsewhere, a scroll of the page, or data without that bar. A tap reaches the
/// app's own parent too. [showHover] turns all of this off, and [controller]
/// sets the bar from the app. With [onSelectionChanged] a click or a tap
/// selects the bar, and the parent hears no tap: it keeps a stronger band and
/// the other bars fade to 40% until the same again clears it.
///
/// ## Keyboard
///
/// - Tab stops once at a chart that has a bar to read, with the focus ring
///   around it
/// - Left and Right read the bar on that side of the screen; with none read,
///   Right takes the first bar and Left the last, and in right-to-left text
///   the other way around
/// - Home and End read the first and the last bar
/// - Up and Down scroll the page, or with a screen reader on read the next bar
///   and the one before
/// - Enter and Space select the bar read, or clear it when it is the selected
///   one, with [onSelectionChanged] only
/// - Escape clears the bar read, then the selected one, then goes on to the
///   page, as every other key does
///
/// ## Use when
///
/// - Comparing values side by side, such as a count per day or per category
///
/// ## Don't use when
///
/// - The values split one whole into parts; use the pie chart instead
/// - The reader follows change over time; use [StratumLineChart] instead
/// - Each value stands alone as a share from 0 to 100; use
///   [StratumChartBarItem] instead
///
/// ## Accessibility
///
/// - Reads as one image whose summary names the chart type, the period, the
///   today word with its weekday and day when it marks today, and the last
///   bar's value, such as "Bar chart, Mar 1, 2025 to Mar 7, 2025,
///   Latest 9", then the label of the threshold, or "Threshold 250" when it
///   has none; reads the loading word while loading and the no-data word
///   with no bar, then the today word with its weekday and day when it marks
///   today
/// - Reads one node over each bar's slot, as "Mon, 4", so touch lands on the
///   bar under the finger; with more than 32 bars, neighboring bars share a
///   node read as first and last label, low, high, and last value
/// - Has one adjustable node between the summary and the bar nodes: a swipe up
///   or down reads the next bar or the one before, every bar in turn, with its
///   mark and card; it is the stop the keys use, named "Read values" or
///   [readerLabel], and what it read clears when the reader leaves it
/// - With [onSelectionChanged] a double tap on that node selects the bar it
///   reads, and each bar node is a button that selects its bar; both say
///   "selected". A node of several bars does neither
/// - Reads both amounts of a bar with a `downValue` as given, each after its
///   [seriesLabel] or [downSeriesLabel], as "May 2026, Income 7,000,
///   Expense 4,000"
/// - [chartTypeLabel] replaces the type word, [thresholdLabel] replaces the
///   threshold word, and [semanticsLabel] replaces the whole summary;
///   [formatValue] words the values it reads
/// - Tells bars apart by more than color when the app pairs each with a
///   [StratumChartLegend] entry or a text label beside the chart
/// - Holds the bars still while motion is reduced
class StratumBarChart extends StratumStatefulWidget {
  const new({
    super.key,
    required this.bars,
    required this.from,
    required this.to,
    this.loadingLabel,
    this.noDataLabel,
    this.layout = StratumChartLayout.full,
    this.showNumbers = true,
    this.showGridRows = true,
    this.showBaseRow = true,
    this.showBackground = false,
    this.showTopDates = true,
    this.showBottomDates = true,
    this.today,
    this.todayLabel,
    this.threshold,
    this.thresholdLabel,
    this.maxBarWidth = 40,
    this.seriesLabel,
    this.downSeriesLabel,
    this.downColor = ColorEnum.red,
    this.formatValue,
    this.chartTypeLabel,
    this.semanticsLabel,
    this.readerLabel,
    this.controller,
    this.showHover = true,
    this.tooltip = const StratumChartTooltip(),
    super.color = ColorEnum.brand,
    super.customHeight,
    super.loading,
    super.themeMode,
    this.onHighlightChanged,
    this.onSelectionChanged,
    this.customStyle,
  }) : assert(
         thresholdLabel != '',
         'StratumBarChart.thresholdLabel must not be empty; pass null for the '
         'built-in word.',
       ),
       assert(
         maxBarWidth > 0 && maxBarWidth < double.infinity,
         'StratumBarChart.maxBarWidth must be a finite number above 0.',
       ),
       assert(
         loadingLabel != '',
         'StratumBarChart.loadingLabel must not be empty; pass null for the '
         'built-in loading label.',
       ),
       assert(
         noDataLabel != '',
         'StratumBarChart.noDataLabel must not be empty; pass null for the '
         'built-in no-data label.',
       ),
       assert(
         seriesLabel != '',
         'StratumBarChart.seriesLabel must not be empty; pass null for no '
         'name.',
       ),
       assert(
         downSeriesLabel != '',
         'StratumBarChart.downSeriesLabel must not be empty; pass null for no '
         'name.',
       ),
       assert(
         chartTypeLabel != '',
         'StratumBarChart.chartTypeLabel must not be empty; pass null for '
         'the built-in type word.',
       ),
       assert(
         semanticsLabel != '',
         'StratumBarChart.semanticsLabel must not be empty; pass null for '
         'the built-in summary.',
       ),
       assert(
         readerLabel != '',
         'StratumBarChart.readerLabel must not be empty; pass null for the '
         'built-in name.',
       );

  /// The bars to draw, first one first.
  final List<StratumBar> bars;

  /// The date at the start of the period the bars cover.
  final DateTime from;

  /// The date at the end of the period the bars cover.
  final DateTime to;

  /// The word read while [loading], instead of the built-in one.
  final String? loadingLabel;

  /// The word read when [bars] is empty, instead of the built-in one.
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

  /// Whether a gray track as tall as the plot draws behind each bar, one for
  /// both amounts of a bar with a `downValue`.
  final bool showBackground;

  /// The widest a bar draws, in logical px, while [loading] too; a finite
  /// number above 0.
  final double maxBarWidth;

  /// The name of the bars' `value`s, such as "Income", in the card, and to a
  /// screen reader when the bar has a `downValue`; null names neither.
  final String? seriesLabel;

  /// The name of the `downValue`s, such as "Expense", in the card and to a
  /// screen reader; null names neither.
  final String? downSeriesLabel;

  /// The color of the down values whose [StratumBar] has no `downColor`.
  final ColorEnum downColor;

  /// Whether the first and last date of the period label the plot above it,
  /// formatted from the locale, in the Buddhist era under Thai.
  final bool showTopDates;

  /// Whether the same two dates label the plot below it.
  final bool showBottomDates;

  /// The day to mark inside the period, or null for no marker.
  ///
  /// A dashed line runs along the zero row from the start edge to today's
  /// place, then an arrowhead and a card reading the today word and the
  /// weekday and day. With no room up to the end edge the card sits below the
  /// line, or above it with no room below. A card on the line stays
  /// centered on it, moving up only to keep off the bottom dates and inside
  /// the chart. A day outside [from] to [to] draws
  /// nothing, and the time of day counts for nothing.
  /// Bars carry no dates: when there is one bar for each day of the period,
  /// the line ends at the middle of today's bar; with any other count it ends
  /// at today's date along the period.
  final DateTime? today;

  /// The word on the today card and in the summary instead of the built-in
  /// one.
  final String? todayLabel;

  /// A dashed line across the plot at a value that matters, such as a limit or
  /// a goal, or null for none.
  ///
  /// It runs over the bars, its label above its start, or below it with no
  /// room above, on one line that ends in an ellipsis when cut. The value range
  /// grows by whole steps to take the value in. A value that is not finite, a
  /// chart with no data, and one that is [loading] draw none.
  final StratumChartThreshold? threshold;

  /// The word before the value in the summary when [threshold] has no label,
  /// instead of "Threshold".
  final String? thresholdLabel;

  /// Returns the text of a value on the grid rows and in the label, such as
  /// the value with a unit; null shows the value with the locale's thousands
  /// separators.
  final String Function(num value)? formatValue;

  /// The word that opens the summary, instead of "Bar chart".
  final String? chartTypeLabel;

  /// The whole summary a screen reader reads, instead of the built-in one;
  /// the bar nodes stay.
  final String? semanticsLabel;

  /// The name of the node a screen reader steps through the items with,
  /// instead of "Read values".
  final String? readerLabel;

  /// Holds the item the chart reads, for an app that sets it or shares it with
  /// another chart or a [StratumChartLegend]; null keeps it in the chart.
  ///
  /// The bar at index 1 as given is `StratumChartPlace.bar(1)`.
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
  /// The card shows the bar's label and its value, or both amounts of a bar
  /// with a `downValue`, each after its [seriesLabel] or [downSeriesLabel].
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
  State<StratumBarChart> createState() => _StratumBarChartState();
}

class _StratumBarChartState extends State<StratumBarChart> {
  final ChartReader _reader = ChartReader();
  late BarReadMap _map;

  /// What the plot was built with last, to tell a pick from new data.
  int? _drawnSelected;
  List<StratumBar>? _drawnBars;

  @override
  void initState() {
    super.initState();
    _updateReader();
  }

  @override
  void didUpdateWidget(StratumBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateReader();
  }

  @override
  void dispose() {
    _reader.dispose();
    super.dispose();
  }

  void _updateReader() {
    _map = BarReadMap(
      bars: widget.bars,
      color: widget.color ?? ColorEnum.brand,
      downColor: widget.downColor,
      seriesLabel: widget.seriesLabel,
      downSeriesLabel: widget.downSeriesLabel,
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
    final values = [for (final bar in widget.bars) _valueOf(bar)];
    final downValues = [for (final bar in widget.bars) _downValueOf(bar)];
    final threshold = _threshold;
    final marked = [...values, ?threshold?.value.toDouble()];
    final low = math.min(_lowest(marked), -_highest(downValues.nonNulls));
    // A loading chart draws placeholder rods that stand on the plot's bottom,
    // so its rows come from no values and the base row sits there too. The
    // frame's direction still follows the bars, so its height holds.
    final grid = ChartGrid(
      low: widget.loading ? 0 : low,
      high: widget.loading ? 0 : _highest(marked),
      isMirrored: low < 0,
      layout: widget.layout,
      showNumbers: widget.showNumbers,
      showGridRows: widget.showGridRows,
      showBaseRow: widget.showBaseRow,
      formatValue: widget.formatValue,
      themeMode: widget.themeMode,
    );
    Widget plot(double rodWidth, int? selected, ChartMotion motion) => barPlot(
      bars: [
        for (var index = 0; index < values.length; index++)
          BarPlotBar(
            value: values[index],
            color: _barColor(
              widget.bars[index].color ?? widget.color ?? ColorEnum.brand,
              isFaded: selected != null && selected != index,
            ),
            down: downValues[index],
            downColor: _barColor(
              widget.bars[index].downColor ?? widget.downColor,
              isFaded: selected != null && selected != index,
            ),
          ),
      ],
      rodWidth: rodWidth,
      radius: theme.radius.xs,
      track: widget.showBackground
          ? theme.color.background.control.progress
          : null,
      minY: grid.minY,
      maxY: grid.maxY,
      duration: motion.duration,
      curve: motion.curve,
    );
    final format = ChartReadFormat.of(context, formatValue: widget.formatValue);
    final dates = ChartDates(from: widget.from, to: widget.to);
    final today = _today();
    final style = widget.resolveStyle(
      context,
      const WidgetStyle(),
      widget.customStyle,
    );
    return ChartReading(
      label: _label(context, format, values, downValues, today, threshold),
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
            band: ChartHoverBand(
              reader: _reader,
              map: _map,
              maxBarWidth: widget.maxBarWidth,
              themeMode: widget.themeMode,
            ),
            cardFor: (surroundings, plot) => ChartCardHost(
              reader: _reader,
              tooltip: widget.tooltip,
              headOf: (hit) => hit.label,
              wordValue: format.value,
              placeOf: (source) => chartCardPlaceOf(source, widget.layout),
              anchorOf: (index, plot) => chartBandRect(
                _map,
                index,
                plot,
                maxBarWidth: widget.maxBarWidth,
              ),
              gap: theme.space.xs4,
              surroundings: surroundings,
              themeMode: widget.themeMode,
              child: plot,
            ),
            grid: grid,
            overlay: _overlay(format, values, downValues),
            topDates: widget.showTopDates ? dates : null,
            bottomDates: widget.showBottomDates ? dates : null,
            today: today,
            threshold: threshold,
            plot: LayoutBuilder(
              builder: (context, constraints) {
                final drawn = widget.loading
                    ? ChartLoadingBars(
                        radius: theme.radius.xs,
                        maxBarWidth: widget.maxBarWidth,
                        themeMode: widget.themeMode,
                      )
                    : ChartViewBuilder(
                        reader: _reader,
                        valueOf: (view) => view.selected,
                        builder: (context, selected) => plot(
                          _rodWidthFor(constraints.maxWidth),
                          selected,
                          _motionTo(selected, motion, theme.animation),
                        ),
                      );
                return Directionality.of(context) == TextDirection.rtl
                    ? Transform.flip(flipX: true, child: drawn)
                    : drawn;
              },
            ),
          ),
        ),
      ),
    );
  }

  Color _barColor(ColorEnum color, {required bool isFaded}) => chartFadedColor(
    chartColorOf(context, color, themeMode: widget.themeMode),
    isFaded: isFaded,
  );

  /// How the plot moves to its next look: a pick fades the bars on a level of
  /// its own, and new data moves them by [motion].
  ChartMotion _motionTo(
    int? selected,
    ChartMotion motion,
    StratumAnimation animation,
  ) {
    final isPick =
        selected != _drawnSelected && listEquals(widget.bars, _drawnBars);
    _drawnSelected = selected;
    _drawnBars = widget.bars;
    return isPick ? chartFadeMotion(context, animation) : motion;
  }

  /// The threshold to draw, null with no bar or a value that is not finite.
  StratumChartThreshold? get _threshold {
    final threshold = widget.threshold;
    if (threshold == null || !threshold.value.isFinite) return null;
    return widget.bars.isEmpty ? null : threshold;
  }

  ChartToday? _today() {
    final today = widget.today;
    if (today == null) return null;
    return ChartToday(
      date: today,
      from: widget.from,
      to: widget.to,
      label: widget.todayLabel,
      slots: widget.bars.length,
      themeMode: widget.themeMode,
    );
  }

  /// The rod width for a plot [width] wide.
  double _rodWidthFor(double width) => chartBarWidth(
    width / (widget.bars.isEmpty ? 1 : widget.bars.length),
    maxWidth: widget.maxBarWidth,
  );

  double _finite(num value) => value.isFinite ? value.toDouble() : 0;

  /// The value of [bar] as drawn and read, never below zero beside a down
  /// value.
  double _valueOf(StratumBar bar) => bar.downValue == null
      ? _finite(bar.value)
      : math.max(0, _finite(bar.value));

  /// The down value of [bar] as an amount at or above zero, or null for none.
  double? _downValueOf(StratumBar bar) => switch (bar.downValue) {
    null => null,
    final downValue => math.max(0, _finite(downValue)),
  };

  /// The lowest value, or zero when none hangs below it.
  double _lowest(List<double> values) =>
      values.fold(0.0, (low, value) => value < low ? value : low);

  /// The highest value, or zero when none rises above it.
  double _highest(Iterable<double> values) =>
      values.fold(0.0, (top, value) => value > top ? value : top);

  /// The loading word while loading, the no-data word with no bar, else the
  /// summary.
  String _label(
    BuildContext context,
    ChartReadFormat format,
    List<double> values,
    List<double?> downValues,
    ChartToday? today,
    StratumChartThreshold? threshold,
  ) {
    final labels = format.labels;
    if (widget.loading) return widget.loadingLabel ?? labels.loadingLabel;
    if (widget.bars.isEmpty) {
      return chartSummary(
        format,
        type: widget.noDataLabel ?? labels.noDataLabel,
        today: widget.semanticsLabel == null ? today?.readingOf(context) : null,
      );
    }
    return widget.semanticsLabel ??
        chartSummary(
          format,
          type: widget.chartTypeLabel ?? labels.chartTypeBar,
          period: ChartDates(from: widget.from, to: widget.to),
          today: today?.readingOf(context),
          latestText: chartBarValuesText(
            format,
            value: values.last,
            downValue: downValues.last,
            seriesLabel: widget.seriesLabel,
            downSeriesLabel: widget.downSeriesLabel,
          ),
          threshold: chartThresholdReading(
            format,
            threshold,
            word: widget.thresholdLabel,
          ),
        );
  }

  /// The adjustable node and one node for each bar over its slot, none while
  /// loading or with no bar.
  Widget? _overlay(
    ChartReadFormat format,
    List<double> values,
    List<double?> downValues,
  ) {
    if (widget.loading || widget.bars.isEmpty) return null;
    return ChartReadingOverlay(
      reader: _reader,
      readerNode: _reader.isStop
          ? ChartReaderNode(
              reader: _reader,
              label: widget.readerLabel ?? format.labels.chartReaderLabel,
              restingValue: chartItemsText(
                format,
                widget.bars.first.label,
                widget.bars.last.label,
              ),
              wordsOf: (index) => chartHitText(format, _map.hitOf(index)),
            )
          : null,
      nodes: chartBarNodes(
        format,
        labels: [for (final bar in widget.bars) bar.label],
        values: values,
        downValues: downValues,
        seriesLabel: widget.seriesLabel,
        downSeriesLabel: widget.downSeriesLabel,
      ),
    );
  }
}
