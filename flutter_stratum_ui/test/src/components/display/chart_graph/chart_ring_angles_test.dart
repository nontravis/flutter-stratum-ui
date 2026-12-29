import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_ring_angles.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

StratumChartPart _part(num value, [List<StratumChartPart> parts = const []]) =>
    StratumChartPart(label: 'part', value: value, parts: parts);

ChartCategory _category(num value, [List<StratumChartPart> parts = const []]) =>
    ChartCategory(
      label: 'category',
      value: value,
      color: ColorEnum.blue,
      parts: parts,
    );

void _expectArc(RingArc arc, double start, double sweep) {
  expect(arc.start, closeTo(start, 1e-9));
  expect(arc.sweep, closeTo(sweep, 1e-9));
}

void main() {
  test("parts fill exactly their item's angles", () {
    final levels = ChartLevels.of([
      _category(50, [
        _part(25),
        _part(17, [_part(10), _part(7)]),
        _part(8),
      ]),
      _category(30),
      _category(20, [_part(20)]),
    ]);

    final arcs = chartRingArcs(levels);
    for (final (index, (start, sweep)) in const [
      (0.0, 0.5),
      (0.0, 0.25),
      (0.25, 0.17),
      (0.25, 0.1),
      (0.35, 0.07),
      (0.42, 0.08),
      (0.5, 0.3),
      (0.8, 0.2),
      (0.8, 0.2),
    ].indexed) {
      _expectArc(arcs[index], start, sweep);
    }
  });

  test('the least share goes to the items with no parts, and an item with '
      'parts takes their sum', () {
    final levels = ChartLevels.of([
      _category(98),
      _category(2, List.filled(10, _part(0.2))),
    ]);

    // Ten parts at 3 of 100 each beside 98.
    final arcs = chartRingArcs(levels);
    _expectArc(arcs[0], 0, 98 / 128);
    _expectArc(arcs[1], 98 / 128, 30 / 128);
    for (var part = 0; part < 10; part++) {
      _expectArc(arcs[2 + part], (98 + 3 * part) / 128, 3 / 128);
    }
    expect(levels.items[1].share, closeTo(0.02, 1e-9));
  });

  test('parts that do not add up are scaled first', () {
    final levels = ChartLevels.unchecked([
      _category(50, [
        _part(300, [_part(1), _part(2)]),
        _part(100),
      ]),
      _category(50),
    ]);

    final arcs = chartRingArcs(levels);
    _expectArc(arcs[0], 0, 0.5);
    _expectArc(arcs[1], 0, 0.375);
    _expectArc(arcs[2], 0, 0.125);
    _expectArc(arcs[3], 0.125, 0.25);
    _expectArc(arcs[4], 0.375, 0.125);
  });

  test('each ring goes once around, with an empty place inside an item with no '
      'parts', () {
    final rings = chartRingPlaces(
      ChartLevels.of([
        _category(60, [
          _part(40, [_part(30), _part(10)]),
          _part(20),
        ]),
        _category(40),
      ]),
    );

    expect(
      [
        for (final ring in rings)
          [for (final place in ring) (place.index, place.value.round())],
      ],
      [
        [(0, 60), (5, 40)],
        [(1, 40), (4, 20), (null, 40)],
        [(2, 30), (3, 10), (null, 20), (null, 40)],
      ],
    );
  });

  test('two and three rings are 8% of the side thick, 2.3% apart', () {
    for (final depth in [2, 3]) {
      final bands = chartRingBands(350, depth);
      expect(bands, hasLength(depth));
      expect(bands.first.outer, 175);
      for (final RingBand(:inner, :outer) in bands) {
        expect(outer - inner, closeTo(28, 0.001));
      }
      for (var ring = 1; ring < depth; ring++) {
        expect(bands[ring - 1].inner - bands[ring].outer, closeTo(8, 0.1));
      }
      expect(chartRingGap(350, depth), closeTo(8, 0.1));
    }
  });

  test("one ring keeps today's 10% and its gap", () {
    final band = chartRingBands(350, 1).single;
    expect(band.outer, 175);
    expect(band.inner, closeTo(140, 0.001));
    expect(chartRingGap(350, 1), closeTo(10.5, 0.001));
  });
}
