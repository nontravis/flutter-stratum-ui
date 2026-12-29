import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

/// A ring 200 across: its hole ends 80 px from the center, its edge 100.
const _plot = Size.square(200);
const _middleOfRing = 90.0;

PieReadMap _map(List<num> values) => PieReadMap(
  ChartLevels.of([
    for (final (index, value) in values.indexed)
      ChartCategory(label: 's$index', value: value, color: ColorEnum.blue),
  ]),
);

/// The point at [degrees], clockwise from three o'clock, on a plot of [size].
Offset _at(
  double degrees, {
  double radius = _middleOfRing,
  Size size = _plot,
}) =>
    size.center(Offset.zero) +
    Offset.fromDirection(degrees * math.pi / 180, radius);

void main() {
  // Half, a quarter, and a quarter: they start at 0, 180, and 270 degrees.
  final three = _map([2, 1, 1]);

  test("the slice at the pointer's angle is read, by the angles drawn", () {
    for (final (degrees, index) in [
      (90.0, 0),
      (200.0, 1),
      (260.0, 1),
      (280.0, 2),
      (350.0, 2),
    ]) {
      expect(three.indexAt(_at(degrees), _plot), index, reason: '$degrees');
    }

    // The sliver is lifted to 3 of 103 parts, 10.5 degrees at the end.
    final lifted = _map([999, 1]);
    expect(lifted.indexAt(_at(351), _plot), 1);
    expect(lifted.indexAt(_at(348), _plot), 0);
  });

  test('the gap belongs to the nearer slice', () {
    expect(three.indexAt(_at(179.5), _plot), 0);
    expect(three.indexAt(_at(180.5), _plot), 1);
    expect(three.indexAt(_at(359.5), _plot), 2);
    expect(three.indexAt(_at(0.5), _plot), 0);
  });

  test('the hole and the corners outside the ring read nothing', () {
    expect(three.indexAt(_at(90, radius: 79), _plot), isNull);
    expect(three.indexAt(_at(90, radius: 81), _plot), 0);
    expect(three.indexAt(_at(90, radius: 99), _plot), 0);
    expect(three.indexAt(_at(90, radius: 101), _plot), isNull);
    expect(three.indexAt(const Offset(1, 1), _plot), isNull);
  });

  test('a ring in a box wider than tall reads in its own circle', () {
    const wide = Size(400, 200);

    expect(three.indexAt(_at(90, size: wide), wide), 0);
    expect(three.indexAt(const Offset(20, 90), wide), isNull);
    expect(three.anchorOf(0, wide).center, const Offset(200, 190));
  });

  test('a slice stands in the middle of its angle and of the ring, inside its '
      'own box', () {
    expect(three.anchorOf(0, _plot).center, const Offset(100, 190));
    for (var index = 0; index < three.count; index++) {
      final middle = three.anchorOf(index, _plot).center;
      expect(three.indexAt(middle, _plot), index);
      expect(three.bandOf(index, _plot).contains(middle), isTrue);
    }
    // The lower half of the ring.
    final half = three.bandOf(0, _plot);
    expect(half.left, closeTo(0, 0.001));
    expect(half.top, closeTo(100, 0.001));
    expect(half.right, closeTo(200, 0.001));
    expect(half.bottom, closeTo(200, 0.001));
  });

  test('right is the next slice and left the one before, and each stays at its '
      'end', () {
    expect(three.step(0, ChartReadStep.right), 1);
    expect(three.step(2, ChartReadStep.right), 2);
    expect(three.step(2, ChartReadStep.left), 1);
    expect(three.step(0, ChartReadStep.left), 0);
    expect(three.step(1, ChartReadStep.up), isNull);
    expect(three.step(1, ChartReadStep.down), isNull);
  });

  test('with nothing read right takes the first slice and left the last', () {
    expect(three.step(null, ChartReadStep.right), 0);
    expect(three.step(null, ChartReadStep.left), 2);
  });

  test("a slice that draws nothing is no item, and the places keep the app's "
      'indexes', () {
    final map = _map([0, 3, double.nan, 1, -2]);

    expect(map.count, 2);
    expect(map.placeAt(0), const StratumChartPlace.slice(1));
    expect(map.indexOf(const StratumChartPlace.slice(3)), 1);
    for (final place in [
      null,
      const StratumChartPlace.slice(0),
      const StratumChartPlace.slice(1, part: 0),
      const StratumChartPlace.bar(1),
    ]) {
      expect(map.indexOf(place), isNull, reason: '$place');
    }
    expect(
      map.hitOf(1),
      const StratumChartHit(
        place: StratumChartPlace.slice(3),
        label: 's3',
        values: [
          StratumChartHitValue(
            seriesIndex: 0,
            seriesLabel: 's3',
            index: 3,
            value: 1,
            color: ColorEnum.blue,
            share: 0.25,
          ),
        ],
      ),
    );
  });

  test('a ring with no slice reads nothing', () {
    final map = _map([0]);

    expect(map.count, 0);
    expect(map.indexAt(_at(90), _plot), isNull);
    expect(map.step(null, ChartReadStep.right), isNull);
  });
}
