import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_ticks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The tick count of the full layout.
const int _fullTickCount = 5;

/// The tick count of the compact layout.
const int _compactTickCount = 3;

/// The narrowest a number column draws.
const double _minNumberWidth = 32;

/// The share of the frame's height the plot keeps, when no compare marker
/// shows, before a date row gives way.
const double _minPlotShare = 0.5;

/// The most of its width the chart takes before the plot's start edge when it
/// shows numbers, so a wide label at a large text scale leaves the plot room.
const double _maxGutterShare = 0.4;

/// The opacity of a grid row's line, under the base row's full one.
const double _gridLineOpacity = 0.4;

/// The y scale and grid rows of a line or bar chart.
///
/// The [ticks] come from the values' range, and the engine plot takes its
/// range from the first and last tick, so rows and plot share one scale.
///
/// Internal: no barrel exports this file.
class ChartGrid {
  new({
    required num low,
    required num high,
    this.layout = StratumChartLayout.full,
    this.showNumbers = true,
    this.showGridRows = true,
    this.showBaseRow = true,
    this.formatValue,
    this.themeMode,
    bool? isMirrored,
  }) : _isMirrored = isMirrored,
       ticks = chartTicks(
         low,
         high,
         layout == StratumChartLayout.compact
             ? _compactTickCount
             : _fullTickCount,
       );

  final bool? _isMirrored;
  final List<num> ticks;
  final StratumChartLayout layout;
  final bool showNumbers;
  final bool showGridRows;
  final bool showBaseRow;
  final String Function(num value)? formatValue;
  final ThemeMode? themeMode;

  /// The lowest value the plot shows.
  double get minY => ticks.first.toDouble();

  /// The highest value the plot shows.
  double get maxY => ticks.last.toDouble();

  /// Whether the frame takes the mirrored height: the value given, else
  /// whether the ticks run below zero.
  bool get isMirrored => _isMirrored ?? minY < 0;

  /// Where the zero row sits from 0 at the top of the plot to 1 at the bottom.
  double get zeroFraction => maxY > minY ? (maxY / (maxY - minY)) : 1;

  /// Whether the rows carry numbers: the compact layout carries none.
  bool get hasNumbers => showNumbers && layout == StratumChartLayout.full;

  /// Whether the row at [tick] draws its line.
  bool showsLine(num tick) => tick == 0 ? showBaseRow : showGridRows;
}

/// The text style of a row's number.
TextStyle chartNumberStyle(BuildContext context, ThemeMode? themeMode) {
  final colors = StratumTheme.of(context, themeMode: themeMode).color.text;
  return StratumTextStyle.body.s10.regular
      .color(colors.defaults.tertiary)
      .build(context);
}

/// The text style of a date label.
TextStyle chartDateStyle(BuildContext context, ThemeMode? themeMode) {
  final colors = StratumTheme.of(context, themeMode: themeMode).color.text;
  return StratumTextStyle.body.s12.regular
      .color(colors.defaults.secondary)
      .build(context);
}

/// One grid row of a chart: a [number] at the start and a thin line across
/// the rest, in the base look when [isBase] is true.
///
/// A null [number] draws no number, and a false [showLine] draws no line. A
/// number wider than [numberWidth] takes the width it needs, so the line
/// starts after it.
///
/// Internal: no barrel exports this file.
class ChartEstimateLine extends StatelessWidget {
  const new({
    super.key,
    this.number,
    required this.numberWidth,
    this.isBase = false,
    this.showLine = true,
    this.themeMode,
  });

  final String? number;
  final double numberWidth;
  final bool isBase;
  final bool showLine;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final border = theme.color.border.defaults.normal;
    final number = this.number;
    final gap = theme.space.xs3;
    return LayoutBuilder(
      builder: (context, constraints) => RowLayout(
        crossAxisAlignment: CrossAxisAlignment.center,
        gap: gap,
        children: [
          if (number != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: numberWidth,
                // A number wider than the whole row still leaves the gap.
                maxWidth: math.max(numberWidth, constraints.maxWidth - gap),
              ),
              child: Text(
                number,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                textAlign: TextAlign.end,
                style: chartNumberStyle(context, themeMode),
              ),
            ),
          Expanded(
            child: showLine
                ? ContainerLayout(
                    style: WidgetStyle(
                      height: 1,
                      backgroundColor: isBase
                          ? border
                          : border.withValues(
                              alpha: border.a * _gridLineOpacity,
                            ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// The grid rows of [grid] under [plot], between the [topDates] row above the
/// plot and the [bottomDates] row under it, each when given.
///
/// From the start edge, the grid lines begin after the number column, the
/// plot a little after the lines, and the date rows just after the number
/// column's width.
///
/// It fills the height its parent gives and never grows. The plot keeps at
/// least [compareHeight], the compare marker's height, when it is given, else
/// half the height, and never less than the card of [today] needs to stay off
/// the dates: when the date rows would leave it less, the [topDates] row
/// hides first, then the [bottomDates] row. A date label shows two lines at
/// most.
///
/// Everything it draws is left out of semantics; the [overlay], when given,
/// fills the plot's box above it and keeps its own nodes.
///
/// Each row centers on its tick's height of the plot; rows use the start
/// side for numbers, so right-to-left text mirrors them. The number column
/// and the inset before the plot take at most two fifths of the width: a
/// number wider than its column draws past it, over the plot's start edge,
/// rather than squeeze the plot out, and its row's line starts after it.
///
/// Internal: no barrel exports this file.
class ChartValueRows extends StatelessWidget {
  const new({
    super.key,
    required this.grid,
    required this.plot,
    this.compareHeight,
    this.today,
    this.topDates,
    this.bottomDates,
    this.overlay,
  });

  final ChartGrid grid;

  /// Builds the plot. Its bottom room is the gap down to the bottom date row,
  /// 0 with no such row, that a marker over the plot may reach into. Its line
  /// lead runs from the zero row's line start to the plot's start edge,
  /// negative when a wide number pushes that line into the plot.
  final Widget Function(double bottomRoom, double lineLead) plot;
  final double? compareHeight;

  /// The today marker [plot] draws, or null for none.
  final ChartToday? today;
  final ChartDates? topDates;
  final ChartDates? bottomDates;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: grid.themeMode);
    final locale = builtInLocaleOf(context);
    final text = chartValueFormatter(locale, grid.formatValue);
    final labels = [for (final tick in grid.ticks) text(tick)];
    final size = grid.hasNumbers ? _measure(context, labels) : const Size(0, 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = grid.hasNumbers
            ? math.max(
                0.0,
                math.min(
                  size.width + theme.space.xs3,
                  constraints.maxWidth * _maxGutterShare - theme.space.xs2,
                ),
              )
            : 0.0;
        final numberWidth = math.max(0.0, gutter - theme.space.xs3);
        final lines = grid.hasNumbers
            ? math.max(
                    numberWidth,
                    _measure(context, [text(0)], floor: 0).width,
                  ) +
                  theme.space.xs3
            : 0.0;
        final starts = switch (grid.layout) {
          StratumChartLayout.full => (
            lines: lines,
            plot: gutter + theme.space.xs2,
            dates: numberWidth + theme.space.xs4,
            dateGap: theme.space.sm,
          ),
          StratumChartLayout.compact => (
            lines: lines,
            plot: theme.space.xs4,
            dates: theme.space.xs4,
            dateGap: theme.space.xs2,
          ),
        };
        return _rows(context, labels, size, numberWidth, starts, constraints);
      },
    );
  }

  Widget _rows(
    BuildContext context,
    List<String> labels,
    Size size,
    double numberWidth,
    ({double lines, double plot, double dates, double dateGap}) starts,
    BoxConstraints constraints,
  ) {
    final style = chartDateStyle(context, grid.themeMode);
    double costOf(ChartDates? dates) => dates == null
        ? 0
        : starts.dateGap +
              ChartDateRow.heightAt(
                context,
                dates: dates,
                style: style,
                width: constraints.maxWidth - starts.dates,
              );
    final topCost = costOf(topDates);
    final bottomCost = costOf(bottomDates);
    final height = constraints.maxHeight;
    final cardFloor = today?.plotHeightFor(
      context,
      plotWidth: constraints.maxWidth - starts.plot,
      bottomRoom: bottomDates == null ? 0 : starts.dateGap,
    );
    final floor = math.max(
      compareHeight ?? height * _minPlotShare,
      cardFloor ?? 0,
    );
    var shownTop = topDates;
    var shownBottom = bottomDates;
    double plotHeight() =>
        height -
        (shownTop == null ? 0 : topCost) -
        (shownBottom == null ? 0 : bottomCost);
    if (plotHeight() < floor) shownTop = null;
    if (plotHeight() < floor) shownBottom = null;
    Widget rows(double bottomRoom) => StackLayout(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) => StackLayout(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < grid.ticks.length; i++)
                  if (grid.hasNumbers || grid.showsLine(grid.ticks[i]))
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      top:
                          _centerOf(grid.ticks[i], constraints.maxHeight) -
                          size.height / 2,
                      height: size.height,
                      child: ChartEstimateLine(
                        number: grid.hasNumbers ? labels[i] : null,
                        numberWidth: numberWidth,
                        isBase: grid.ticks[i] == 0,
                        showLine: grid.showsLine(grid.ticks[i]),
                        themeMode: grid.themeMode,
                      ),
                    ),
              ],
            ),
          ),
        ),
        PositionedDirectional(
          start: starts.plot,
          end: 0,
          top: 0,
          bottom: 0,
          child: ExcludeSemantics(
            child: plot(bottomRoom, starts.plot - starts.lines),
          ),
        ),
        if (overlay != null)
          PositionedDirectional(
            start: starts.plot,
            end: 0,
            top: 0,
            bottom: 0,
            child: overlay!,
          ),
      ],
    );
    Widget dateRow(ChartDates dates) => Padding(
      padding: EdgeInsetsDirectional.only(start: starts.dates),
      child: ExcludeSemantics(
        child: ChartDateRow(dates: dates, style: style),
      ),
    );
    return ColumnLayout(
      gap: starts.dateGap,
      children: [
        if (shownTop != null) dateRow(shownTop),
        Expanded(child: rows(shownBottom == null ? 0 : starts.dateGap)),
        if (shownBottom != null) dateRow(shownBottom),
      ],
    );
  }

  /// The distance from the top of a plot [height] tall to the row at [tick].
  double _centerOf(num tick, double height) =>
      (grid.maxY - tick) / (grid.maxY - grid.minY) * height;

  /// The size of the widest label as `Text` draws it, never narrower than
  /// [floor].
  Size _measure(
    BuildContext context,
    List<String> labels, {
    double floor = _minNumberWidth,
  }) {
    final style = chartDrawnStyle(
      context,
      chartNumberStyle(context, grid.themeMode),
    );
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    var width = floor;
    var height = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: direction,
        textScaler: scaler,
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      )..layout();
      if (painter.width > width) width = painter.width;
      if (painter.height > height) height = painter.height;
      painter.dispose();
    }
    return Size(width, height);
  }
}
