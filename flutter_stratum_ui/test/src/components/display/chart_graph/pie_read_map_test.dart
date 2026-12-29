import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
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

/// Parts of which some draw nothing.
const _nested = [
  ChartCategory(
    label: 'Food',
    value: 10,
    color: ColorEnum.orange,
    parts: [
      StratumChartPart(label: 'Groceries', value: 6),
      StratumChartPart(label: 'None', value: 0),
      StratumChartPart(
        label: 'Eating out',
        value: 4,
        parts: [
          StratumChartPart(label: 'None', value: 0),
          StratumChartPart(label: 'Delivery', value: 4),
        ],
      ),
    ],
  ),
];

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

  test('a slice stands in the middle of its angle and of the ring', () {
    expect(three.anchorOf(0, _plot).center, const Offset(100, 190));
    for (var index = 0; index < three.count; index++) {
      expect(three.indexAt(three.anchorOf(index, _plot).center, _plot), index);
    }
  });

  test('the box of an item lies inside its slice around its middle, so it '
      'covers no other one', () {
    final maps = {
      'a quarter and the rest': _map([25, 75]),
      'a sliver beside a large one': _map([20, 70, 10]),
      'four slices': _map([40, 25, 20, 15]),
      'one slice': _map([1]),
      'forty slices': _map(List.filled(40, 1)),
      'three rings': PieReadMap(
        ChartLevels.of([
          const ChartCategory(
            label: 'Food',
            value: 50,
            color: ColorEnum.blue,
            parts: [
              StratumChartPart(label: 'Groceries', value: 25),
              StratumChartPart(
                label: 'Eating out',
                value: 25,
                parts: [
                  StratumChartPart(label: 'Restaurants', value: 15),
                  StratumChartPart(label: 'Delivery', value: 10),
                ],
              ),
            ],
          ),
          const ChartCategory(label: 'Bills', value: 50, color: ColorEnum.red),
        ]),
      ),
    };
    for (final MapEntry(key: name, value: map) in maps.entries) {
      for (var index = 0; index < map.count; index++) {
        final box = map.bandOf(index, _plot);
        final reason = '$name, item $index';
        final off = box.center - map.anchorOf(index, _plot).center;
        expect(off.distance, lessThan(0.001), reason: reason);
        const cuts = 8;
        for (var x = 0; x <= cuts; x++) {
          for (var y = 0; y <= cuts; y++) {
            final point =
                box.topLeft +
                Offset(box.width * x / cuts, box.height * y / cuts);
            expect(map.indexAt(point, _plot), index, reason: reason);
          }
        }
      }
    }
    // Wide along the flat bottom of the ring, tall along its side.
    final along = three.bandOf(0, _plot);
    expect(along.height, greaterThan(8));
    expect(along.width, greaterThan(40));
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

  test('a part gives its index among the parts it stands with, in the order '
      'the app gave', () {
    final map = PieReadMap(ChartLevels.of(_nested));

    expect(map.hitOf(2).place, const StratumChartPlace.slice(0, part: 2));
    expect(map.hitOf(2).values.single.index, 2);
    expect(
      map.hitOf(3).place,
      const StratumChartPlace.slice(0, part: 2, subpart: 1),
    );
    expect(map.hitOf(3).values.single.index, 1);
  });

  test('a ring with no slice reads nothing', () {
    final map = _map([0]);

    expect(map.count, 0);
    expect(map.indexAt(_at(90), _plot), isNull);
    expect(map.step(null, ChartReadStep.right), isNull);
  });
}
