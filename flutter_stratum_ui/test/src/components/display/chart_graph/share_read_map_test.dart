import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

const _bar = Size(300, 16);

ShareReadMap _map(List<ChartCategory> shares) =>
    ShareReadMap(ChartLevels.of(shares));

void main() {
  // Drawn at 0 to 146, 150 to 237.6, and 241.6 to 300.
  final map = _map(const [
    ChartCategory(label: 'Rent', value: 50, color: ColorEnum.violet),
    ChartCategory(label: 'None', value: 0, color: ColorEnum.red),
    ChartCategory(label: 'Food', value: 30, color: ColorEnum.orange),
    ChartCategory(label: 'Travel', value: 20, color: ColorEnum.blue),
  ]);

  test('a part is read over its width and half the gap on each side', () {
    for (final (x, index) in [
      (0.0, 0),
      (147.9, 0),
      (148.1, 1),
      (239.5, 1),
      (239.7, 2),
      (299.0, 2),
    ]) {
      for (final y in [0.0, 16.0]) {
        expect(map.indexAt(Offset(x, y), _bar), index, reason: '$x, $y');
      }
    }
    expect(
      map.bandOf(1, _bar),
      rectMoreOrLessEquals(const Rect.fromLTRB(148, 0, 239.6, 16)),
    );
    expect(
      map.anchorOf(1, _bar),
      rectMoreOrLessEquals(const Rect.fromLTRB(150, 0, 237.6, 16)),
    );
  });

  test('a point past an end reads the end part', () {
    expect(map.indexAt(const Offset(-5, 0), _bar), 0);
    expect(map.indexAt(const Offset(300, 0), _bar), 2);
    expect(map.indexAt(const Offset(340, 0), _bar), 2);
    expect(_map(const []).indexAt(Offset.zero, _bar), isNull);
    expect(map.indexAt(Offset.zero, Size.zero), isNull);
  });

  test('keys and reader steps follow the parts', () {
    for (final (step, from, to) in [
      (ChartReadStep.right, null, 0),
      (ChartReadStep.right, 0, 1),
      (ChartReadStep.right, 2, 2),
      (ChartReadStep.left, null, 2),
      (ChartReadStep.left, 2, 1),
      (ChartReadStep.left, 0, 0),
      (ChartReadStep.next, 1, 2),
      (ChartReadStep.previous, 1, 0),
      (ChartReadStep.first, 2, 0),
      (ChartReadStep.last, 0, 2),
      (ChartReadStep.up, 1, null),
      (ChartReadStep.down, 1, null),
    ]) {
      expect(map.step(from, step), to, reason: '$step from $from');
    }
  });

  test("a part keeps the app's index, and gives its name, value, and true "
      'share', () {
    expect(map.count, 3);
    expect(map.placeAt(1), const StratumChartPlace.slice(2));
    expect(map.indexOf(const StratumChartPlace.slice(2)), 1);
    for (final place in const [
      null,
      StratumChartPlace.slice(1),
      StratumChartPlace.slice(2, part: 0),
      StratumChartPlace.bar(2),
    ]) {
      expect(map.indexOf(place), isNull, reason: '$place');
    }
    expect(
      map.hitOf(1),
      const StratumChartHit(
        place: StratumChartPlace.slice(2),
        label: 'Food',
        values: [
          StratumChartHitValue(
            seriesIndex: 0,
            seriesLabel: 'Food',
            index: 2,
            value: 30,
            color: ColorEnum.orange,
            share: 0.3,
          ),
        ],
      ),
    );
  });

  test('in rows a band ends half a gap from the next row, and that of an item '
      'with no parts takes the empty place below it', () {
    final rows = _map(const [
      ChartCategory(
        label: 'Food',
        value: 50,
        color: ColorEnum.orange,
        parts: [
          StratumChartPart(label: 'Groceries', value: 25),
          StratumChartPart(label: 'Coffee', value: 25),
        ],
      ),
      ChartCategory(label: 'Rent', value: 50, color: ColorEnum.violet),
    ]);

    expect(rows.hitOf(2).place, const StratumChartPlace.slice(0, part: 1));
    expect(rows.hitOf(2).values.single.index, 1);

    // Food stands at 0 to 148 px, Groceries at 0 to 72, and Coffee from 76.
    for (final (index, band) in const [
      (0, Rect.fromLTRB(0, 0, 150, 18)),
      (1, Rect.fromLTRB(0, 18, 74, 36)),
      (2, Rect.fromLTRB(74, 18, 150, 36)),
      (3, Rect.fromLTRB(150, 0, 300, 36)),
    ]) {
      expect(
        rows.bandOf(index, const Size(300, 36)),
        rectMoreOrLessEquals(band),
        reason: '$index',
      );
    }
  });
}
