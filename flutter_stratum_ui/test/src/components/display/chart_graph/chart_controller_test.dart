import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_test/flutter_test.dart';

// Not constant, so two places made from it are two objects.
int _index(int index) => index;

void main() {
  test('setting an item tells the listeners once, and setting the same one '
      'tells none', () {
    final controller = StratumChartController(
      selected: const StratumChartPlace.bar(0),
    );
    addTearDown(controller.dispose);
    final told = <(StratumChartPlace?, StratumChartPlace?)>[];
    controller.addListener(
      () => told.add((controller.highlighted, controller.selected)),
    );

    controller
      ..selected = StratumChartPlace.bar(_index(0))
      ..highlighted = null
      ..highlighted = StratumChartPlace.bar(_index(1))
      ..highlighted = StratumChartPlace.bar(_index(1))
      ..selected = null;

    expect(told, const [
      (StratumChartPlace.bar(1), StratumChartPlace.bar(0)),
      (StratumChartPlace.bar(1), null),
    ]);
  });

  test('a subpart with no part stops a debug build', () {
    expect(
      () => StratumChartPlace.slice(_index(0), subpart: 1),
      throwsAssertionError,
    );
    expect(
      StratumChartPlace.slice(_index(0), part: 2, subpart: 1),
      isA<StratumChartSlicePlace>(),
    );
  });

  test('places with equal fields are equal', () {
    expect(
      StratumChartPlace.slice(_index(0), part: 1),
      const StratumChartPlace.slice(0, part: 1),
    );
    expect(
      StratumChartPlace.date(DateTime.utc(2026, 3)),
      StratumChartPlace.date(DateTime.utc(2026, 3)),
    );
    expect(
      StratumChartPlace.bar(_index(1)),
      isNot(const StratumChartPlace.series(1)),
    );
  });
}
