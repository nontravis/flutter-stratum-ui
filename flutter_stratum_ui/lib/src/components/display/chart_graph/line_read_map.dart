import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:meta/meta.dart';

/// The dates of a line chart: one item for each moment any series has a point.
///
/// A linear chart reads the date nearest to the pointer; one in steps reads
/// the last date before it, where each series gives the value it holds.
@internal
class LineReadMap implements ChartReadMap {
  new({
    required this._series,
    required this._span,
    this._curve = StratumLineCurve.linear,
    this._compareValue,
  });

  final List<StratumLineSeries> _series;
  final LineChartSpan _span;
  final StratumLineCurve _curve;

  /// The start of the change in place of the first point.
  final num? _compareValue;

  late final List<List<_GivenPoint>> _points = [
    for (final line in _series) _pointsOf(line),
  ];

  /// The points each series draws: the finite ones in the period, earliest
  /// first, those of one moment in the order given.
  ///
  /// A debug assert reports a point outside the period.
  late final List<List<StratumLinePoint>> drawnPoints = [
    for (final points in _points) [for (final given in points) given.point],
  ];

  /// The moment of each item, earliest first.
  late final List<DateTime> dates = _distinctDates();

  /// Each date's place from 0 at the period's start to 1 at its end.
  late final List<double> _positions = [
    for (final date in dates) xOf(date, _span.start, _span.end),
  ];

  /// Where each date's band begins, as [_positions] counts; it runs to the
  /// next one, the last to the plot's end.
  late final List<double> _bandStarts = _isStep
      ? _positions
      : [
          for (final (index, position) in _positions.indexed)
            if (index == 0) 0 else (_positions[index - 1] + position) / 2,
        ];

  /// For each series, the point it gives at each date, null for none.
  late final List<List<_GivenPoint?>> _readings = [
    for (final points in _points) _readingsOf(points),
  ];

  late final List<StratumChartHit> _seriesHits = [
    for (final (index, line) in _series.indexed)
      StratumChartHit(
        place: StratumChartPlace.series(index),
        label: line.label,
        values: [for (final given in _points[index]) _valueOf(index, given)],
      ),
  ];

  bool get _isStep => _curve == StratumLineCurve.step;

  @override
  int get count => dates.length;

  @override
  StratumChartPlace placeAt(int index) => StratumChartPlace.date(dates[index]);

  @override
  int? indexOf(StratumChartPlace? place) {
    if (place is! StratumChartDatePlace) return null;
    final index = _countWhile((at) => dates[at].isBefore(place.date));
    final isHeld = index < count && dates[index].isAtSameMomentAs(place.date);
    return isHeld ? index : null;
  }

  @override
  int? indexAt(Offset local, Size size) {
    if (count == 0) return null;
    // In px, so the x of a mark meets its own band with no rounding between.
    final begun = _countWhile((at) {
      final start = _bandStarts[at] * size.width;
      return _isStep ? start <= local.dx : start < local.dx;
    });
    if (begun == 0) return _isStep ? null : 0;
    return begun - 1;
  }

  @override
  int? step(int? from, ChartReadStep step) => stepAlongRow(count, from, step);

  @override
  StratumChartHit hitOf(int index) => StratumChartHit(
    place: placeAt(index),
    date: dates[index],
    values: [
      for (final (series, readings) in _readings.indexed)
        if (readings[index] case final given?)
          _valueOf(series, given, change: _changeTo(given)),
    ],
  );

  @override
  Rect bandOf(int index, Size size) => Rect.fromLTRB(
    _bandStarts[index] * size.width,
    0,
    (index + 1 < count ? _bandStarts[index + 1] : 1) * size.width,
    size.height,
  );

  @override
  Rect anchorOf(int index, Size size) =>
      Rect.fromLTWH(_positions[index] * size.width, 0, 0, size.height);

  @override
  StratumChartHit? hitOfSeries(int series) =>
      series < 0 || series >= _series.length ? null : _seriesHits[series];

  /// Where the dot of each series stands at the item [index], from 0 to 1
  /// across the plot and down it from the top; null for a series with none.
  List<Offset?> dotsOf(int index, ChartGrid grid) => [
    for (final readings in _readings)
      if (readings[index] case final given?)
        Offset(
          _positions[index],
          (grid.maxY - given.point.value) / (grid.maxY - grid.minY),
        )
      else
        null,
  ];

  /// The words pinned to the points at the item [index], line by line; null for
  /// none.
  String? pinnedWordsOf(int index) {
    final words = [
      for (final points in drawnPoints)
        for (final point in points)
          if (point.date.isAtSameMomentAs(dates[index]))
            ?point.pinnedLabel?.text,
    ];
    return words.isEmpty ? null : words.join(', ');
  }

  List<_GivenPoint> _pointsOf(StratumLineSeries line) {
    assert(
      line.points.every((point) => _span.contains(point.date)),
      'A line point lies outside the chart period.',
    );
    return [
      for (final (index, point) in line.points.indexed)
        if (point.value.isFinite && _span.contains(point.date))
          _GivenPoint(index, point),
    ]..sort((a, b) {
      final byDate = a.point.date.compareTo(b.point.date);
      return byDate != 0 ? byDate : a.index.compareTo(b.index);
    });
  }

  List<DateTime> _distinctDates() {
    final sorted = [
      for (final points in _points)
        for (final given in points) given.point.date,
    ]..sort();
    return [
      for (final (index, date) in sorted.indexed)
        if (index == 0 || !date.isAtSameMomentAs(sorted[index - 1])) date,
    ];
  }

  List<_GivenPoint?> _readingsOf(List<_GivenPoint> points) {
    final readings = <_GivenPoint?>[];
    var passed = 0;
    for (final date in dates) {
      while (passed < points.length &&
          !points[passed].point.date.isAfter(date)) {
        passed++;
      }
      final latest = passed == 0 ? null : points[passed - 1];
      final isRead =
          _isStep || (latest?.point.date.isAtSameMomentAs(date) ?? false);
      readings.add(isRead ? latest : null);
    }
    return readings;
  }

  StratumChartHitValue _valueOf(
    int series,
    _GivenPoint given, {
    double? change,
  }) => StratumChartHitValue(
    seriesIndex: series,
    seriesLabel: _series[series].label,
    index: given.index,
    value: given.point.value,
    color: _series[series].color,
    change: change,
  );

  /// The percent from the start to [given]; null with several series, and at
  /// the start itself.
  double? _changeTo(_GivenPoint given) {
    if (_series.length != 1) return null;
    final first = _points.single.first;
    if (_compareValue == null && identical(given, first)) return null;
    return ChartCompare.percentChange(
      _compareValue ?? first.point.value,
      given.point.value,
    );
  }

  /// How many dates from the first on pass [test], which no date passes after
  /// one that fails; found by halves.
  int _countWhile(bool Function(int index) test) {
    var low = 0;
    var high = count;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (test(middle)) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return low;
  }
}

/// A [point] with its [index] in the series as the app gave it.
class _GivenPoint {
  const new(this.index, this.point);

  final int index;
  final StratumLinePoint point;
}
