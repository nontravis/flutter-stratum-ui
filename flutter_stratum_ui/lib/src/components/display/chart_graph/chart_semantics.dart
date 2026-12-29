import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_percent.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_layer.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_ticks.dart';

/// The decimals a chart change shows and reads.
const int _percentDecimals = 2;

/// The text a reader hears between the parts of a summary.
const String _partSeparator = ', ';

/// Returns [rounded], a percent already run through [roundedChartPercent], as
/// the digits a chart shows and reads, in [locale]'s numerals and decimal
/// mark.
///
/// Internal: no barrel exports this file.
String chartPercentDigits(double rounded, Locale locale) =>
    NumberFormat.decimalPatternDigits(
      locale: locale.toLanguageTag(),
      decimalDigits: _percentDecimals,
    ).format(rounded);

const String _minusSign = '−';

/// The text a chart change of [percent] shows in [locale], such as "+1.54%";
/// a change that rounds to zero has no sign.
///
/// Internal: no barrel exports this file.
String chartDiffText(double percent, Locale locale) {
  final rounded = roundedChartPercent(percent);
  final digits = chartPercentDigits(rounded, locale);
  if (rounded == 0) return '$digits%';
  return '${percent > 0 ? '+' : _minusSign}$digits%';
}

/// Returns what a screen reader reads for a change of [percent]: the up
/// phrase for a rise, the down phrase for a fall, the no-change phrase for a
/// change that rounds to zero or is not finite.
///
/// Each of [up], [down], and [noChange] replaces its whole built-in phrase. A
/// built-in one opens with a capital unless it [isInSentence].
///
/// Internal: no barrel exports this file.
String chartChangeReading(
  BuildContext context,
  double percent, {
  String? up,
  String? down,
  String? noChange,
  bool isInSentence = false,
}) {
  final labels = builtInLabelsOf(context);
  String cased(String phrase) => isInSentence ? phrase.toLowerCase() : phrase;
  final rounded = roundedChartPercent(percent);
  if (rounded == 0) return noChange ?? cased(labels.chartNoChange);
  final digits = chartPercentDigits(rounded, builtInLocaleOf(context));
  return percent > 0
      ? up ?? cased(labels.chartUpPercent(digits))
      : down ?? cased(labels.chartDownPercent(digits));
}

/// The most point, bar, or slice nodes a chart reads after its summary.
///
/// A chart whose points fit reads one node each; a chart with more groups
/// them into runs, so a reader never swipes through hundreds of stops.
const int chartNodeBudget = 32;

/// The built-in words, date format, and number format a chart reads with,
/// built once for a build and shared by every reading.
///
/// Internal: no barrel exports this file.
class ChartReadFormat {
  const new({
    required this.labels,
    required this.date,
    required this.dateTime,
    required this.value,
  });

  /// The formats for [context]'s locale; [formatValue] words the values.
  factory of(BuildContext context, {String Function(num value)? formatValue}) {
    final locale = builtInLocaleOf(context);
    return ChartReadFormat(
      labels: builtInLabelsOf(context),
      date: chartDateFormatter(locale),
      dateTime: chartDateTimeFormatter(locale),
      value: chartValueFormatter(locale, formatValue),
    );
  }

  final StratumLabels labels;
  final String Function(DateTime date) date;

  /// Words a date with its time of day, for points that share a day.
  final String Function(DateTime date) dateTime;
  final String Function(num value) value;

  /// The wording of [dates]: with the time of day when two of them fall on one
  /// calendar day, else the date alone.
  String Function(DateTime date) dateWordingOf(Iterable<DateTime> dates) {
    final days = <(int, int, int)>{};
    for (final date in dates) {
      if (!days.add((date.year, date.month, date.day))) return dateTime;
    }
    return date;
  }

  /// This format with [date] in the wording of [dates].
  ChartReadFormat forDates(Iterable<DateTime> dates) => ChartReadFormat(
    labels: labels,
    date: dateWordingOf(dates),
    dateTime: dateTime,
    value: value,
  );
}

/// Returns the one-line summary of a chart: the [type] word, or the no-data
/// word of an empty chart, then the [period] it covers, the [today] it marks,
/// its [latest] value, its [change], and its [threshold], each only when given.
/// A [latestText] is the latest value in words and stands in for [latest].
///
/// Internal: no barrel exports this file.
String chartSummary(
  ChartReadFormat format, {
  required String type,
  ChartDates? period,
  String? today,
  num? latest,
  String? latestText,
  String? change,
  String? threshold,
}) {
  final latestWords =
      latestText ?? (latest == null ? null : format.value(latest));
  return [
    type,
    if (period != null)
      format.labels.chartSummaryPeriod(
        format.date(period.from),
        format.date(period.to),
      ),
    ?today,
    if (latestWords != null) format.labels.chartLatest(latestWords),
    ?change,
    ?threshold,
  ].join(_partSeparator);
}

/// Returns what a screen reader reads for [threshold]: its label, else its
/// value after [word], or after the built-in word when [word] is null; null
/// for no threshold.
///
/// Internal: no barrel exports this file.
String? chartThresholdReading(
  ChartReadFormat format,
  StratumChartThreshold? threshold, {
  String? word,
}) {
  if (threshold == null) return null;
  final label = threshold.label;
  if (label != null) return label;
  final value = format.value(threshold.value);
  return word == null ? format.labels.chartThreshold(value) : '$word $value';
}

/// One stop a screen reader reaches inside a chart: its [label] over [rect],
/// whose sides are fractions of the plot from 0 to 1, left to right in
/// left-to-right text and top to bottom.
///
/// Internal: no barrel exports this file.
class ChartReadingNode {
  const new({required this.label, required this.rect, this.itemIndex});

  final String label;
  final Rect rect;

  /// The item this node reads, as the chart's map counts; null for a run of
  /// items, a whole line, and a chart whose items cannot be read.
  final int? itemIndex;
}

/// The lowest and highest of a list of values, which must not be empty.
class _Extent {
  const new(this.low, this.high);

  factory of(Iterable<num> values) {
    var low = values.first;
    var high = values.first;
    for (final value in values) {
      if (value < low) low = value;
      if (value > high) high = value;
    }
    return _Extent(low, high);
  }

  final num low;
  final num high;
}

/// Returns the nodes of a line chart: one for each series when there are two
/// or more, then the points.
///
/// Each series shares the plot's height with its fellows, a band each, so two
/// series never stack full height. When all the points fit the budget each
/// reads on its own, over the stretch of the period nearest it; otherwise
/// each series splits the period into equal runs, each read as one phrase of
/// its first and last date and its low, high, and last value. With two or
/// more series each reading names its series, by its label or "Series 1",
/// "Series 2" by place. [itemOf] gives the item of a point's date.
///
/// Internal: no barrel exports this file.
List<ChartReadingNode> chartLineNodes(
  ChartReadFormat format, {
  required List<String?> seriesLabels,
  required List<List<StratumLinePoint>> dated,
  required int? Function(DateTime date) itemOf,
  required DateTime from,
  required DateTime to,
}) {
  final count = dated.length;
  final named = count >= 2;
  final names = [
    for (var i = 0; i < count; i++)
      seriesLabels[i] ?? format.labels.chartSeriesNumbered(i + 1),
  ];
  final total = dated.fold(0, (sum, points) => sum + points.length);
  final fits = total <= chartNodeBudget;
  final runs = math.max(1, chartNodeBudget ~/ count);
  Rect band(int index) =>
      Rect.fromLTWH(0, named ? index / count : 0, 1, named ? 1 / count : 1);
  return [
    if (named)
      for (var i = 0; i < count; i++)
        if (dated[i].isNotEmpty)
          _seriesSummary(format, names[i], dated[i], band(i)),
    for (var i = 0; i < count; i++)
      if (dated[i].isNotEmpty)
        ...(fits
            ? _pointNodes(
                format,
                dated[i],
                itemOf,
                from,
                to,
                named ? names[i] : null,
                band(i),
              )
            : _runNodes(
                format,
                dated[i],
                from,
                to,
                runs,
                named ? names[i] : null,
                band(i),
              )),
  ];
}

ChartReadingNode _seriesSummary(
  ChartReadFormat format,
  String name,
  List<StratumLinePoint> points,
  Rect band,
) {
  final extent = _Extent.of([for (final point in points) point.value]);
  return ChartReadingNode(
    label: format.labels.chartSeriesSummary(
      name,
      points.length,
      format.value(extent.low),
      format.value(extent.high),
      format.value(points.last.value),
    ),
    rect: band,
  );
}

List<ChartReadingNode> _pointNodes(
  ChartReadFormat format,
  List<StratumLinePoint> points,
  int? Function(DateTime date) itemOf,
  DateTime from,
  DateTime to,
  String? name,
  Rect band,
) {
  final xs = [for (final point in points) xOf(point.date, from, to)];
  final word = format.dateWordingOf(points.map((point) => point.date));
  return [
    for (var i = 0; i < points.length; i++)
      ChartReadingNode(
        label: _withPinned(
          name == null
              ? format.labels.chartPoint(
                  word(points[i].date),
                  format.value(points[i].value),
                )
              : format.labels.chartSeriesPoint(
                  name,
                  word(points[i].date),
                  format.value(points[i].value),
                ),
          [points[i]],
        ),
        rect: _stretch(
          i == 0 ? 0 : (xs[i - 1] + xs[i]) / 2,
          i == points.length - 1 ? 1 : (xs[i] + xs[i + 1]) / 2,
          band,
        ),
        itemIndex: itemOf(points[i].date),
      ),
  ];
}

List<ChartReadingNode> _runNodes(
  ChartReadFormat format,
  List<StratumLinePoint> points,
  DateTime from,
  DateTime to,
  int runs,
  String? name,
  Rect band,
) {
  final groups = List.generate(runs, (_) => <StratumLinePoint>[]);
  final word = format.dateWordingOf(points.map((point) => point.date));
  for (final point in points) {
    final slot = (xOf(point.date, from, to) * runs).floor();
    groups[slot.clamp(0, runs - 1)].add(point);
  }
  return [
    for (var i = 0; i < runs; i++)
      if (groups[i].isNotEmpty)
        ChartReadingNode(
          label: _withPinned(
            _runLabel(
              format,
              name,
              word(groups[i].first.date),
              word(groups[i].last.date),
              [for (final point in groups[i]) point.value],
            ),
            groups[i],
          ),
          rect: _stretch(i / runs, (i + 1) / runs, band),
        ),
  ];
}

/// [reading] with the words pinned to [points] after it, in their order.
String _withPinned(String reading, List<StratumLinePoint> points) => [
  reading,
  for (final point in points) ?point.pinnedLabel?.text,
].join(_partSeparator);

/// The phrase of a run of [values] from [first] to [last], naming [name] when
/// it is not null.
String _runLabel(
  ChartReadFormat format,
  String? name,
  String first,
  String last,
  List<num> values,
) {
  final extent = _Extent.of(values);
  final low = format.value(extent.low);
  final high = format.value(extent.high);
  final end = format.value(values.last);
  return name == null
      ? format.labels.chartBucket(first, last, low, high, end)
      : format.labels.chartSeriesBucket(name, first, last, low, high, end);
}

/// The part of [band] from [left] to [right] of the plot's width.
Rect _stretch(double left, double right, Rect band) =>
    Rect.fromLTRB(left, band.top, right, band.bottom);

/// The values of one bar as words: 'Income 7,000, Expense 4,000', or the
/// value alone when the bar has one value.
@internal
String chartBarValuesText(
  ChartReadFormat format, {
  required num value,
  num? downValue,
  String? seriesLabel,
  String? downSeriesLabel,
}) {
  if (downValue == null) return format.value(value);
  return [
    _namedValue(seriesLabel, format.value(value)),
    _namedValue(downSeriesLabel, format.value(downValue)),
  ].join(_partSeparator);
}

String _namedValue(String? name, String value) =>
    name == null ? value : '$name $value';

/// What a reader hears for one item: the date or label, each value, the
/// change, and a pinned label.
///
/// - [namesSeries]: whether the values of a date name their lines, by label or
///   "Series 1" by place; a bar names its values when it has two
@internal
String chartHitText(
  ChartReadFormat format,
  StratumChartHit hit, {
  String? change,
  String? pinned,
  bool namesSeries = false,
}) => [
  switch (hit.date) {
    final date? => format.date(date),
    null => hit.label ?? '',
  },
  if (hit.date == null)
    chartBarValuesText(
      format,
      value: hit.values.first.value,
      downValue: hit.values.elementAtOrNull(1)?.value,
      seriesLabel: hit.values.first.seriesLabel,
      downSeriesLabel: hit.values.elementAtOrNull(1)?.seriesLabel,
    )
  else
    for (final value in hit.values)
      _namedValue(
        namesSeries
            ? value.seriesLabel ??
                  format.labels.chartSeriesNumbered(value.seriesIndex + 1)
            : null,
        format.value(value.value),
      ),
  ?change,
  ?pinned,
].join(_partSeparator);

/// What a reader hears for a chart whose items run from [first] to [last] while
/// none is read; never empty.
@internal
String chartItemsText(ChartReadFormat format, String first, String last) =>
    first == last && first.isNotEmpty
    ? first
    : format.labels.chartSummaryPeriod(first, last);

/// Returns the nodes of a bar chart: one for each bar over its slot, or,
/// with more bars than the budget, one for each run of neighboring bars
/// read as its first and last label and its low, high, and last value.
///
/// A bar with an entry in [downValues] reads both its values, and a run the
/// low, high, and last of each series.
///
/// Internal: no barrel exports this file.
List<ChartReadingNode> chartBarNodes(
  ChartReadFormat format, {
  required List<String> labels,
  required List<double> values,
  required List<double?> downValues,
  String? seriesLabel,
  String? downSeriesLabel,
}) {
  final count = labels.length;
  String words(num value, num? downValue) => chartBarValuesText(
    format,
    value: value,
    downValue: downValue,
    seriesLabel: seriesLabel,
    downSeriesLabel: downSeriesLabel,
  );
  if (count <= chartNodeBudget) {
    return [
      for (var i = 0; i < count; i++)
        ChartReadingNode(
          label: format.labels.chartPoint(
            labels[i],
            words(values[i], downValues[i]),
          ),
          rect: Rect.fromLTRB(i / count, 0, (i + 1) / count, 1),
          itemIndex: i,
        ),
    ];
  }
  return [
    for (var run = 0; run < chartNodeBudget; run++)
      ..._barRun(
        format,
        labels,
        values,
        downValues,
        words,
        seriesLabel,
        run * count ~/ chartNodeBudget,
        (run + 1) * count ~/ chartNodeBudget,
      ),
  ];
}

/// The node of the bars from [start] up to [end], none when it holds none.
List<ChartReadingNode> _barRun(
  ChartReadFormat format,
  List<String> labels,
  List<double> values,
  List<double?> downValues,
  String Function(num value, num? downValue) words,
  String? seriesLabel,
  int start,
  int end,
) {
  if (end <= start) return const [];
  final extent = _Extent.of(values.sublist(start, end));
  final downs = downValues.sublist(start, end).nonNulls;
  final downExtent = downs.isEmpty ? null : _Extent.of(downs);
  final lastDown = downValues[end - 1];
  // Beside the down values of its run, a bare number would not say which of
  // the two series it belongs to.
  final last = downExtent != null && lastDown == null
      ? _namedValue(seriesLabel, format.value(values[end - 1]))
      : words(values[end - 1], lastDown);
  return [
    ChartReadingNode(
      label: format.labels.chartBucket(
        labels[start],
        labels[end - 1],
        words(extent.low, downExtent?.low),
        words(extent.high, downExtent?.high),
        last,
      ),
      rect: Rect.fromLTRB(start / labels.length, 0, end / labels.length, 1),
    ),
  ];
}

/// Returns one node for each slice over the box that holds its sector of a
/// ring whose hole is [innerShare] of the outer radius, or, with more slices
/// than the budget, one node for each run of neighboring slices read as every
/// slice's label and share, in order, over the union of their boxes.
///
/// [shares] are the slices' shares of the ring, in order, from 0 to 1; the
/// first starts at the three o'clock mark and they run clockwise. [texts] are
/// the shares as the text a reader hears.
///
/// Internal: no barrel exports this file.
List<ChartReadingNode> chartPieNodes(
  ChartReadFormat format, {
  required List<String> labels,
  required List<double> shares,
  required List<String> texts,
  required double innerShare,
}) {
  var start = 0.0;
  final count = labels.length;
  final points = <ChartReadingNode>[];
  for (var i = 0; i < count; i++) {
    final end = start + shares[i];
    points.add(
      ChartReadingNode(
        label: format.labels.chartPoint(labels[i], texts[i]),
        rect: _sectorBounds(start, end, innerShare),
      ),
    );
    start = end;
  }
  return _withinBudget(points);
}

/// [points], or, with more than the budget, one node for each run of
/// neighbors, read as every one's label in order over the union of their
/// boxes.
List<ChartReadingNode> _withinBudget(List<ChartReadingNode> points) {
  final count = points.length;
  if (count <= chartNodeBudget) return points;
  return [
    for (var run = 0; run < chartNodeBudget; run++)
      _joined(
        points.sublist(
          run * count ~/ chartNodeBudget,
          (run + 1) * count ~/ chartNodeBudget,
        ),
      ),
  ];
}

ChartReadingNode _joined(List<ChartReadingNode> run) => ChartReadingNode(
  label: run.map((point) => point.label).join(_partSeparator),
  rect: run.map((point) => point.rect).reduce((a, b) => a.expandToInclude(b)),
);

/// The least share that reads as itself; one that rounds to 0% reads "<1%".
const double _minReadShare = 0.01;

/// Returns what words an item for a reader: its names, its value, and its true
/// share, such as "Food, 4,800, 20%".
@internal
String Function(ChartLevelItem item) chartShareWording(
  ChartReadFormat format,
  Locale locale,
) {
  final percent = NumberFormat.percentPattern(locale.toLanguageTag());
  String shareText(double share) => (share * 100).round() == 0
      ? '<${percent.format(_minReadShare)}'
      : percent.format(share);
  return (item) => [
    ...item.names,
    format.value(item.value),
    shareText(item.share),
  ].join(_partSeparator);
}

/// Returns one node for each of [items] over its box in [rects], read as
/// [wordsOf] words it; with more items than the budget, neighbors share a node.
@internal
List<ChartReadingNode> chartShareNodes({
  required List<ChartLevelItem> items,
  required List<Rect> rects,
  required String Function(ChartLevelItem item) wordsOf,
}) => _withinBudget([
  for (final (index, item) in items.indexed)
    ChartReadingNode(
      label: wordsOf(item),
      rect: rects[index],
      itemIndex: index,
    ),
]);

/// The box, in a unit square, around the ring sector from [start] to [end]
/// of a turn.
Rect _sectorBounds(double start, double end, double innerShare) {
  const center = 0.5;
  const outer = 0.5;
  const quarter = math.pi / 2;
  final first = start * 2 * math.pi;
  final last = end * 2 * math.pi;
  Offset at(double angle, double radius) => Offset(
    center + radius * math.cos(angle),
    center + radius * math.sin(angle),
  );
  final inner = outer * innerShare;
  final edges = [
    at(first, outer),
    at(last, outer),
    at(first, inner),
    at(last, inner),
    for (var k = (first / quarter).ceil(); k * quarter < last; k++)
      at(k * quarter, outer),
  ];
  return Rect.fromLTRB(
    edges.map((edge) => edge.dx).reduce(math.min<double>),
    edges.map((edge) => edge.dy).reduce(math.min<double>),
    edges.map((edge) => edge.dx).reduce(math.max<double>),
    edges.map((edge) => edge.dy).reduce(math.max<double>),
  );
}

/// Reads [child] as one image node labeled [label].
///
/// The [child] adds no node of its own: it excludes every part that carries
/// text, and holds a [ChartReadingOverlay] where it wants point nodes under
/// this one.
///
/// Internal: no barrel exports this file.
class ChartReading extends StatelessWidget {
  const new({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, image: true, label: label, child: child);
}

/// Fills its parent with one semantics node for each of [nodes], each over
/// its own part of the parent, in the order given, after the [readerNode].
///
/// A node of one item of [reader] is a button that picks it when the reader
/// takes a pick, and says whether it is the selected one.
///
/// The nodes draw nothing, and a pointer passes through them to the plot.
/// Right-to-left text mirrors them to follow the plot, which draws from the
/// right.
///
/// Internal: no barrel exports this file.
class ChartReadingOverlay extends StatelessWidget {
  const new({super.key, required this.nodes, this.readerNode, this.reader});

  final List<ChartReadingNode> nodes;

  /// Null for a chart whose items cannot be read or picked.
  final ChartReader? reader;

  /// The node that steps through the items, under all of [nodes] so a touch
  /// finds those; null for a chart with nothing to read.
  final Widget? readerNode;

  @override
  Widget build(BuildContext context) {
    final reader = this.reader;
    // A node that builds again has the layout builder above it paint again.
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) => reader == null
            ? _nodesOn(context, constraints.biggest)
            : ChartViewBuilder(
                reader: reader,
                valueOf: (view) => view.selected,
                builder: (context, _) => _nodesOn(context, constraints.biggest),
              ),
      ),
    );
  }

  Widget _nodesOn(BuildContext context, Size plot) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return StackLayout(
      fit: StackFit.expand,
      children: [
        ?readerNode,
        for (final (index, node) in nodes.indexed)
          Positioned.fromRect(
            rect: _placed(node.rect, plot, isRtl),
            child: _node(node, order: index.toDouble()),
          ),
      ],
    );
  }

  Widget _node(ChartReadingNode node, {required double order}) {
    final item = node.itemIndex;
    final reader = item == null ? null : this.reader;
    final takesPick = reader != null && reader.takesSelection;
    return Semantics(
      container: true,
      label: node.label,
      sortKey: OrdinalSortKey(order),
      button: takesPick ? true : null,
      selected: reader?.selectedStateOf(item),
      onTap: takesPick && item != null ? () => reader.pick(item) : null,
      child: const SizedBox.expand(),
    );
  }

  Rect _placed(Rect fraction, Size size, bool isRtl) {
    final left = isRtl ? 1 - fraction.right : fraction.left;
    return Rect.fromLTWH(
      left * size.width,
      fraction.top * size.height,
      fraction.width * size.width,
      fraction.height * size.height,
    );
  }
}
