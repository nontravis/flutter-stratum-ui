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

/// The least share of the frame's height the plot keeps before a date row
/// gives way; a marker or the today card may ask for more.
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
       ticks = chartTicks(low, high, _tickCount(layout));

  new _withTicks(ChartGrid source, this.ticks)
    : layout = source.layout,
      showNumbers = source.showNumbers,
      showGridRows = source.showGridRows,
      showBaseRow = source.showBaseRow,
      formatValue = source.formatValue,
      themeMode = source.themeMode,
      _isMirrored = source.isMirrored;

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

  /// This grid with whole steps added until its range takes in [low] and
  /// [high], or itself when it already does or either is not finite. It keeps
  /// its frame height: a
  /// mirrored range grows alike on both sides, and a range from zero reaches
  /// below it without mirroring.
  ChartGrid reaching({required double low, required double high}) {
    if (low >= minY && high <= maxY) return this;
    if (!low.isFinite || !high.isFinite) return this;
    final step = ticks[1] - ticks[0];
    var above = math.max(0, ((high - maxY) / step).ceil());
    var below = math.max(0, ((minY - low) / step).ceil());
    if (isMirrored) above = below = math.max(above, below);
    // Rounded, so a step such as 0.2 carries no float error into a number.
    num tick(double value) => double.parse(value.toStringAsPrecision(12));
    return ChartGrid._withTicks(this, [
      for (var i = below; i > 0; i--) tick(minY - step * i),
      ...ticks,
      for (var i = 1; i <= above; i++) tick(maxY + step * i),
    ]);
  }

  static int _tickCount(StratumChartLayout layout) =>
      layout == StratumChartLayout.compact ? _compactTickCount : _fullTickCount;
}

/// The grid that holds the percent of a marker, and the side of its arrow the
/// percent takes.
///
/// Internal: no barrel exports this file.
class ChartMarkerRoom {
  const new(this.grid, {required this.isPercentAbove});

  final ChartGrid grid;
  final bool isPercentAbove;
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
/// least half the height, and never less than [plotFloor] or than the card of
/// [today] needs to stay off the dates: when the date rows would leave it
/// less, the [topDates] row hides first, then the [bottomDates] row. A date
/// label shows two lines at most.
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
    this.withRoom,
    this.plotFloor,
    this.today,
    this.topDates,
    this.bottomDates,
    this.overlay,
  });

  final ChartGrid grid;

  /// Builds the plot over the grid drawn, with the side a marker's percent
  /// takes. Its bottom room is the gap down to
  /// the bottom date row, 0 with no such row, that a marker over the plot may
  /// reach into. Its line lead runs from the zero row's line start to the
  /// plot's start edge, negative when a wide number pushes that line into the
  /// plot.
  final Widget Function(
    ChartMarkerRoom room,
    double bottomRoom,
    double lineLead,
  )
  plot;

  /// Widens the range of the grid for a marker in a plot of the given size,
  /// or null to keep it.
  final ChartMarkerRoom Function(ChartGrid grid, Size plot)? withRoom;

  /// The least height [withRoom] needs of the plot; the date rows give way to
  /// it as to the today card.
  final double? plotFloor;

  /// The today marker [plot] draws, or null for none.
  final ChartToday? today;
  final ChartDates? topDates;
  final ChartDates? bottomDates;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = _columnsOf(context, grid, constraints.maxWidth);
      final dates = _fit(context, columns, constraints);
      ChartMarkerRoom roomFor(_Columns columns) =>
          withRoom?.call(
            grid,
            Size(constraints.maxWidth - columns.plotStart, dates.plotHeight),
          ) ??
          ChartMarkerRoom(grid, isPercentAbove: true);
      var room = roomFor(columns);
      var shownColumns = columns;
      if (!identical(room.grid, grid)) {
        shownColumns = _columnsOf(context, room.grid, constraints.maxWidth);
        // Wider numbers narrow the plot, and the percent then spans more of
        // the line.
        if (shownColumns.plotStart != columns.plotStart) {
          room = roomFor(shownColumns);
          shownColumns = _columnsOf(context, room.grid, constraints.maxWidth);
        }
      }
      return _rows(context, room, shownColumns, dates);
    },
  );

  /// Where the numbers, the lines, the plot, and the dates of [grid] start.
  _Columns _columnsOf(BuildContext context, ChartGrid grid, double width) {
    final theme = StratumTheme.of(context, themeMode: grid.themeMode);
    final text = chartValueFormatter(
      builtInLocaleOf(context),
      grid.formatValue,
    );
    final labels = [for (final tick in grid.ticks) text(tick)];
    final size = grid.hasNumbers ? _measure(context, labels) : const Size(0, 1);
    final gutter = grid.hasNumbers
        ? math.max(
            0.0,
            math.min(
              size.width + theme.space.xs3,
              width * _maxGutterShare - theme.space.xs2,
            ),
          )
        : 0.0;
    final numberWidth = math.max(0.0, gutter - theme.space.xs3);
    final lines = grid.hasNumbers
        ? math.max(numberWidth, _measure(context, [text(0)], floor: 0).width) +
              theme.space.xs3
        : 0.0;
    final isFull = grid.layout == StratumChartLayout.full;
    return _Columns(
      labels: labels,
      rowHeight: size.height,
      numberWidth: numberWidth,
      lineStart: lines,
      plotStart: isFull ? gutter + theme.space.xs2 : theme.space.xs4,
      dateStart: isFull ? numberWidth + theme.space.xs4 : theme.space.xs4,
      dateGap: isFull ? theme.space.sm : theme.space.xs2,
    );
  }

  /// Which date rows fit, and the height they leave the plot.
  _DateFit _fit(
    BuildContext context,
    _Columns columns,
    BoxConstraints constraints,
  ) {
    final style = chartDateStyle(context, grid.themeMode);
    double costOf(ChartDates? dates) => dates == null
        ? 0
        : columns.dateGap +
              ChartDateRow.heightAt(
                context,
                dates: dates,
                style: style,
                width: constraints.maxWidth - columns.dateStart,
              );
    final topCost = costOf(topDates);
    final bottomCost = costOf(bottomDates);
    final height = constraints.maxHeight;
    final cardFloor = today?.plotHeightFor(
      context,
      plotWidth: constraints.maxWidth - columns.plotStart,
      bottomRoom: bottomDates == null ? 0 : columns.dateGap,
    );
    final floor = [
      height * _minPlotShare,
      cardFloor ?? 0,
      plotFloor ?? 0,
    ].reduce(math.max);
    var top = topDates;
    var bottom = bottomDates;
    double plotHeight() =>
        height -
        (top == null ? 0 : topCost) -
        (bottom == null ? 0 : bottomCost);
    if (plotHeight() < floor) top = null;
    if (plotHeight() < floor) bottom = null;
    return _DateFit(top: top, bottom: bottom, plotHeight: plotHeight());
  }

  Widget _rows(
    BuildContext context,
    ChartMarkerRoom room,
    _Columns columns,
    _DateFit dates,
  ) {
    final grid = room.grid;
    final style = chartDateStyle(context, grid.themeMode);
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
                          _centerOf(
                            grid,
                            grid.ticks[i],
                            constraints.maxHeight,
                          ) -
                          columns.rowHeight / 2,
                      height: columns.rowHeight,
                      child: ChartEstimateLine(
                        number: grid.hasNumbers ? columns.labels[i] : null,
                        numberWidth: columns.numberWidth,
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
          start: columns.plotStart,
          end: 0,
          top: 0,
          bottom: 0,
          child: ExcludeSemantics(
            child: plot(
              room,
              bottomRoom,
              columns.plotStart - columns.lineStart,
            ),
          ),
        ),
        if (overlay != null)
          PositionedDirectional(
            start: columns.plotStart,
            end: 0,
            top: 0,
            bottom: 0,
            child: overlay!,
          ),
      ],
    );
    Widget dateRow(ChartDates dates) => Padding(
      padding: EdgeInsetsDirectional.only(start: columns.dateStart),
      child: ExcludeSemantics(
        child: ChartDateRow(dates: dates, style: style),
      ),
    );
    final top = dates.top;
    final bottom = dates.bottom;
    return ColumnLayout(
      gap: columns.dateGap,
      children: [
        if (top != null) dateRow(top),
        Expanded(child: rows(bottom == null ? 0 : columns.dateGap)),
        if (bottom != null) dateRow(bottom),
      ],
    );
  }

  /// The distance from the top of a plot [height] tall to the row at [tick].
  double _centerOf(ChartGrid grid, num tick, double height) =>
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

/// The start side columns of a chart and the row texts that size them.
class _Columns {
  const new({
    required this.labels,
    required this.rowHeight,
    required this.numberWidth,
    required this.lineStart,
    required this.plotStart,
    required this.dateStart,
    required this.dateGap,
  });

  final List<String> labels;
  final double rowHeight;
  final double numberWidth;
  final double lineStart;
  final double plotStart;
  final double dateStart;
  final double dateGap;
}

/// The date rows that show, and the height left for the plot.
class _DateFit {
  const new({
    required this.top,
    required this.bottom,
    required this.plotHeight,
  });

  final ChartDates? top;
  final ChartDates? bottom;
  final double plotHeight;
}
