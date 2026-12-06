import 'package:flutter_stratum_ui/src/components/common/model/model.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final from = DateTime(2026, 1, 1);
  final to = DateTime(2026, 1, 11);

  StratumLinePoint at(DateTime date) => StratumLinePoint(date: date, value: 1);

  group('period math', () {
    test('point sits at its date', () {
      expect(xOf(from, from, to), 0);
      expect(xOf(DateTime(2026, 1, 6), from, to), 0.5);
      expect(xOf(to, from, to), 1);
    });

    test('out-of-period point asserts and drops', () {
      final inside = at(DateTime(2026, 1, 5));
      final outside = at(DateTime(2026, 2, 1));
      final before = at(DateTime(2025, 12, 31));

      expect(pointsInPeriod([before, inside, outside], from, to), [inside]);
      expect(
        () => placePointsInPeriod([inside, outside], from, to),
        throwsAssertionError,
      );
      expect(placePointsInPeriod([inside], from, to), [inside]);
    });

    test('bars spread evenly in order', () {
      expect(barPositions(4), [0.125, 0.375, 0.625, 0.875]);
      expect(barPositions(1), [0.5]);
      expect(barPositions(0), isEmpty);
    });

    test('one-point or zero-length period stays finite', () {
      expect(xOf(from, from, from), 0.5);
      expect(xOf(DateTime(2026, 1, 2), from, from), 0.5);
      expect(xOf(from, to, from), 0.5);
      expect(pointsInPeriod([at(from)], from, from), [at(from)]);
    });

    test('reversed period holds no point and places every date mid-way', () {
      expect(pointsInPeriod([at(DateTime(2026, 1, 5))], to, from), isEmpty);
      expect(xOf(DateTime(2026, 1, 5), to, from), 0.5);
    });
  });

  group('models', () {
    test('series and bar keep their color', () {
      final series = StratumLineSeries(
        points: [at(from)],
        color: ColorEnum.blue,
      );
      expect(series.color, ColorEnum.blue);
      expect(series.showArea, isFalse);
      expect(const StratumBar(label: 'March', value: 1240).color, isNull);
      expect(
        const StratumBar(
          label: 'March',
          value: 1240,
          color: ColorEnum.red,
        ).color,
        ColorEnum.red,
      );
    });
  });
}
