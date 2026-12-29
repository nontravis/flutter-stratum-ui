import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

/// Four days across, so a day is 100 px wide.
const _plot = Size(400, 100);
final LineChartSpan _span = LineChartSpan.ofDays(_day(1), _day(4));

DateTime _day(int day) => DateTime.utc(2026, 3, day);

StratumLinePoint _point(int day, num value) =>
    StratumLinePoint(date: _day(day), value: value);

StratumLineSeries _line(
  List<StratumLinePoint> points, {
  ColorEnum color = ColorEnum.brand,
  String? label,
}) => StratumLineSeries(points: points, color: color, label: label);

LineReadMap _map(
  List<StratumLineSeries> series, {
  StratumLineCurve curve = StratumLineCurve.linear,
  num? compareValue,
}) => LineReadMap(
  series: series,
  span: _span,
  curve: curve,
  compareValue: compareValue,
);

List<num> _valuesAt(ChartReadMap map, int index) => [
  for (final value in map.hitOf(index).values) value.value,
];

double? _changeAt(ChartReadMap map, int index) =>
    map.hitOf(index).values.single.change;

void main() {
  test("the nearest date is read anywhere in the plot's height", () {
    final map = _map([
      _line([_point(1, 4), _point(2, 6), _point(4, 5)]),
    ]);

    for (final (x, index) in [
      (0.0, 0),
      (49.0, 0),
      (50.0, 0), // halfway: the earlier one
      (51.0, 1),
      (200.0, 1), // halfway: the earlier one
      (201.0, 2),
      (400.0, 2),
    ]) {
      for (final y in [0.0, 100.0]) {
        expect(map.indexAt(Offset(x, y), _plot), index, reason: '$x, $y');
      }
    }
  });

  test('a chart with no point in its period reads nothing', () {
    for (final curve in StratumLineCurve.values) {
      final map = _map([_line(const [])], curve: curve);

      expect(map.count, 0);
      expect(map.indexAt(const Offset(50, 50), _plot), isNull);
      expect(map.step(null, ChartReadStep.right), isNull);
    }
  });

  test('the dates of every series are one list, and a series with no point '
      'there gives no value', () {
    final map = _map([
      _line([_point(4, 9), _point(1, 7)], label: 'Revenue'),
      _line([_point(1, 3), _point(2, 5)], color: ColorEnum.green),
    ]);

    expect(
      [for (var i = 0; i < map.count; i++) map.placeAt(i)],
      [
        StratumChartPlace.date(_day(1)),
        StratumChartPlace.date(_day(2)),
        StratumChartPlace.date(_day(4)),
      ],
    );
    final first = map.hitOf(0);
    expect(first.place, StratumChartPlace.date(_day(1)));
    expect(first.date, _day(1));
    expect(first.label, isNull);
    expect(first.values, const [
      StratumChartHitValue(
        seriesIndex: 0,
        seriesLabel: 'Revenue',
        index: 1, // where the app put it
        value: 7,
        color: ColorEnum.brand,
      ),
      StratumChartHitValue(
        seriesIndex: 1,
        index: 0,
        value: 3,
        color: ColorEnum.green,
      ),
    ]);
    expect(map.hitOf(1).values.single.seriesIndex, 1);
    expect(map.dotsOf(1, ChartGrid(low: 0, high: 10)), [
      null,
      const Offset(0.25, 0.5),
    ]);
  });

  test('two points of one series at one moment are one item, and the later '
      'given one counts', () {
    final map = _map([
      _line([_point(1, 1), _point(2, 8), _point(2, 6)]),
    ]);

    expect(map.count, 2);
    expect(_valuesAt(map, 1), [6]);
  });

  test('a point outside the period stops a debug build', () {
    final map = _map([
      _line([_point(1, 4), _point(9, 6)]),
    ]);

    expect(() => map.count, throwsAssertionError);
  });

  test('a point whose value is not finite is no item', () {
    final map = _map([
      _line([_point(1, double.nan), _point(2, 6)]),
    ]);

    expect(map.count, 1);
    expect(map.hitOf(0).values.single.index, 1);
  });

  test('a place finds its item, and one the data lacks finds none', () {
    final map = _map([
      _line([_point(1, 1), _point(2, 2), _point(4, 3)]),
    ]);

    for (var index = 0; index < map.count; index++) {
      expect(map.indexOf(map.placeAt(index)), index);
    }
    expect(map.indexOf(StratumChartPlace.date(_day(2).toLocal())), 1);
    for (final place in [
      null,
      StratumChartPlace.date(_day(3)),
      StratumChartPlace.date(_day(9)),
      const StratumChartPlace.bar(0),
      const StratumChartPlace.series(0),
    ]) {
      expect(map.indexOf(place), isNull, reason: '$place');
    }
  });

  group('a step line', () {
    final map = _map([
      _line([_point(2, 4), _point(4, 7)]),
      _line([_point(3, 5)]),
    ], curve: StratumLineCurve.step);

    test('reads the earlier date, never the nearest', () {
      for (final (x, index) in [
        (100.0, 0),
        (199.0, 0),
        (200.0, 1),
        (299.0, 1),
        (300.0, 2),
        (400.0, 2),
      ]) {
        expect(map.indexAt(Offset(x, 50), _plot), index, reason: '$x');
      }
    });

    test('before the first point nothing is read', () {
      expect(map.indexAt(const Offset(99, 50), _plot), isNull);
    });

    test('each series gives the value it holds, and one with no point yet '
        'gives none', () {
      expect(_valuesAt(map, 0), [4]);
      expect(_valuesAt(map, 1), [4, 5]);
      expect(_valuesAt(map, 2), [7, 5]);
      expect(map.hitOf(2).values.last.index, 0);
    });

    test('the mark stands at the read date', () {
      expect(map.anchorOf(1, _plot), const Rect.fromLTWH(200, 0, 0, 100));
      expect(map.dotsOf(1, ChartGrid(low: 0, high: 10)), const [
        Offset(0.5, 0.6),
        Offset(0.5, 0.5),
      ]);
    });
  });

  group('the change', () {
    test('of one series counts from its first point, which has none', () {
      final map = _map([
        _line([_point(1, 3), _point(2, 4)]),
      ]);

      expect(_changeAt(map, 0), isNull);
      expect(_changeAt(map, 1), closeTo(33.33, 0.01));
    });

    // The map takes the compare value alone, so no marker has a say in it.
    test('a compare value sets the start of the change with showDiff off '
        'too', () {
      final map = _map([
        _line([_point(1, 3), _point(2, 4)]),
      ], compareValue: 2);

      expect(_changeAt(map, 0), 50);
      expect(_changeAt(map, 1), 100);
    });

    test('is none from a start of 0', () {
      final map = _map([
        _line([_point(1, 0), _point(2, 4)]),
      ]);

      expect(_changeAt(map, 1), isNull);
    });

    test('is none with two series', () {
      final map = _map([
        _line([_point(1, 3), _point(2, 4)]),
        _line([_point(1, 3), _point(2, 4)]),
      ], compareValue: 2);

      expect(map.hitOf(1).values.map((value) => value.change), [null, null]);
    });
  });

  test('365 dates of two series find each date from its own x', () {
    final dates = [
      for (var day = 1; day <= 365; day++) DateTime.utc(2026, 1, day),
    ];
    List<StratumLinePoint> every(int start) => [
      for (var i = start; i < dates.length; i += 2)
        StratumLinePoint(date: dates[i], value: i),
    ];
    const plot = Size(360, 100);

    for (final curve in StratumLineCurve.values) {
      final map = LineReadMap(
        series: [_line(every(0)), _line(every(1))],
        span: LineChartSpan.ofDays(dates.first, dates.last),
        curve: curve,
      );

      expect(map.count, 365);
      for (var index = 0; index < map.count; index++) {
        final x = map.anchorOf(index, plot).left;
        expect(map.indexAt(Offset(x, 0), plot), index, reason: '$curve $index');
      }
    }
  });

  test('next, previous, first, and last follow the dates, left and right stop '
      'at the ends', () {
    final map = _map([
      _line([_point(1, 1), _point(2, 2), _point(4, 3)]),
    ]);

    for (final (from, step, to) in [
      (0, ChartReadStep.next, 1),
      (2, ChartReadStep.next, 2),
      (2, ChartReadStep.previous, 1),
      (0, ChartReadStep.previous, 0),
      (1, ChartReadStep.first, 0),
      (1, ChartReadStep.last, 2),
      (1, ChartReadStep.right, 2),
      (2, ChartReadStep.right, 2),
      (1, ChartReadStep.left, 0),
      (0, ChartReadStep.left, 0),
      (1, ChartReadStep.up, null),
      (1, ChartReadStep.down, null),
    ]) {
      expect(map.step(from, step), to, reason: '$from $step');
    }
  });

  test('with nothing read right takes the first and left the last', () {
    final map = _map([
      _line([_point(1, 1), _point(2, 2), _point(4, 3)]),
    ]);

    expect(map.step(null, ChartReadStep.right), 0);
    expect(map.step(null, ChartReadStep.next), 0);
    expect(map.step(null, ChartReadStep.left), 2);
    expect(map.step(null, ChartReadStep.previous), 2);
  });

  test("the anchor is the mark's place, not the middle of the band", () {
    final points = [
      _line([_point(1, 1), _point(3, 2)]),
    ];
    final linear = _map(points);
    final step = _map(points, curve: StratumLineCurve.step);

    expect(linear.bandOf(0, _plot), const Rect.fromLTRB(0, 0, 100, 100));
    expect(linear.anchorOf(0, _plot), const Rect.fromLTWH(0, 0, 0, 100));
    expect(linear.bandOf(1, _plot), const Rect.fromLTRB(100, 0, 400, 100));
    expect(step.bandOf(0, _plot), const Rect.fromLTRB(0, 0, 200, 100));
    expect(step.anchorOf(1, _plot), const Rect.fromLTWH(200, 0, 0, 100));
    expect(step.bandOf(1, _plot), const Rect.fromLTRB(200, 0, 400, 100));
  });

  test('a series gives every point of its own in date order', () {
    final map = _map([
      _line([_point(1, 1)]),
      _line(
        [_point(4, 9), _point(2, 5)],
        color: ColorEnum.green,
        label: 'Orders',
      ),
    ]);

    final hit = map.hitOfSeries(1)!;

    expect(hit.place, const StratumChartPlace.series(1));
    expect(hit.label, 'Orders');
    expect(hit.date, isNull);
    expect(hit.values, const [
      StratumChartHitValue(
        seriesIndex: 1,
        seriesLabel: 'Orders',
        index: 1,
        value: 5,
        color: ColorEnum.green,
      ),
      StratumChartHitValue(
        seriesIndex: 1,
        seriesLabel: 'Orders',
        index: 0,
        value: 9,
        color: ColorEnum.green,
      ),
    ]);
  });

  test('a series gives no change, and one the chart lacks gives nothing', () {
    final map = _map([
      _line([_point(1, 3), _point(2, 4)]),
    ]);

    expect(map.hitOfSeries(0)!.values.last.change, isNull);
    expect(map.hitOfSeries(1), isNull);
    expect(map.hitOfSeries(-1), isNull);
  });
}
