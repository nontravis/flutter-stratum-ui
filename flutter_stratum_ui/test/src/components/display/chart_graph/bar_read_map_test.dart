import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

/// Each of three bars has a place 100 px wide.
const _plot = Size(300, 100);

BarReadMap _map(List<StratumBar> bars) => BarReadMap(
  bars: bars,
  color: ColorEnum.brand,
  downColor: ColorEnum.red,
  seriesLabel: 'Income',
  downSeriesLabel: 'Expense',
);

void main() {
  final threeBars = _map(const [
    StratumBar(label: 'Mon', value: 4),
    StratumBar(label: 'Tue', value: -2, color: ColorEnum.green),
    StratumBar(label: 'Wed', value: 6),
  ]);

  test('a bar is read anywhere in its place', () {
    for (final (x, index) in [
      (0.0, 0),
      (99.0, 0),
      (100.0, 1),
      (299.0, 2),
      (300.0, 2),
    ]) {
      for (final y in [0.0, 100.0]) {
        expect(threeBars.indexAt(Offset(x, y), _plot), index, reason: '$x, $y');
      }
    }
    expect(threeBars.bandOf(1, _plot), const Rect.fromLTWH(100, 0, 100, 100));
    expect(threeBars.anchorOf(1, _plot), threeBars.bandOf(1, _plot));
  });

  test('a bar gives its label and its value in its own color', () {
    expect(
      threeBars.hitOf(1),
      const StratumChartHit(
        place: StratumChartPlace.bar(1),
        label: 'Tue',
        values: [
          StratumChartHitValue(
            seriesIndex: 0,
            seriesLabel: 'Income',
            index: 1,
            value: -2,
            color: ColorEnum.green,
          ),
        ],
      ),
    );
  });

  test('a two-way bar is one item with two values, both as given', () {
    final map = _map(const [
      StratumBar(label: 'May 2026', value: 7000, downValue: 4000),
    ]);

    expect(map.count, 1);
    expect(map.hitOf(0).values, const [
      StratumChartHitValue(
        seriesIndex: 0,
        seriesLabel: 'Income',
        index: 0,
        value: 7000,
        color: ColorEnum.brand,
      ),
      StratumChartHitValue(
        seriesIndex: 1,
        seriesLabel: 'Expense',
        index: 0,
        value: 4000,
        color: ColorEnum.red,
      ),
    ]);
  });

  test('a value that is not finite reads as zero', () {
    final map = _map(const [
      StratumBar(label: 'Mon', value: double.nan, downValue: double.infinity),
      StratumBar(label: 'Tue', value: double.negativeInfinity),
    ]);

    expect(map.hitOf(0).values.map((value) => value.value), [0, 0]);
    expect(map.hitOf(1).values.single.value, 0);
  });

  test('a place finds its bar, and one the data lacks finds none', () {
    expect(threeBars.indexOf(const StratumChartPlace.bar(2)), 2);
    for (final place in [
      null,
      const StratumChartPlace.bar(3),
      const StratumChartPlace.bar(-1),
      const StratumChartPlace.slice(1),
    ]) {
      expect(threeBars.indexOf(place), isNull, reason: '$place');
    }
  });

  test('up and down give null, and right the next bar', () {
    expect(threeBars.step(1, ChartReadStep.up), isNull);
    expect(threeBars.step(1, ChartReadStep.down), isNull);
    expect(threeBars.step(1, ChartReadStep.right), 2);
  });

  test('a chart with no bar reads nothing', () {
    final map = _map(const []);

    expect(map.count, 0);
    expect(map.indexAt(const Offset(50, 50), _plot), isNull);
  });

  test('a bar chart has no series', () {
    expect(threeBars.hitOfSeries(0), isNull);
  });
}
