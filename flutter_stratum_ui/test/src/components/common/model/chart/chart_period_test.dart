import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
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

    test('out-of-span point asserts', () {
      final span = LineChartSpan.ofDays(from, to);
      final inside = at(DateTime(2026, 1, 5));
      final outside = at(DateTime(2026, 2, 1));

      expect(
        () => placePointsInSpan([inside, outside], span),
        throwsAssertionError,
      );
      expect(placePointsInSpan([inside], span), [inside]);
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
    });

    test('reversed period places every date mid-way', () {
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

  group('line chart span', () {
    for (final last in [
      DateTime(2026, 1, 31),
      DateTime(2026, 12, 31),
      DateTime(2026, 3, 8),
      DateTime(2026, 3, 29),
      DateTime(2026, 10, 25),
      DateTime(2026, 11, 1),
    ]) {
      test('span ends at the calendar midnight after $last', () {
        final span = LineChartSpan.ofDays(DateTime(2026, 1, 1), last);

        expect(span.start, DateTime(2026, 1, 1));
        expect(span.end, DateTime(last.year, last.month, last.day + 1));
        expect(span.dayPosition(span.end), 1);
        expect(span.dayPosition(DateTime(2026, 1, 1, 15)), 0);
        expect(
          span.contains(DateTime(last.year, last.month, last.day, 23)),
          isTrue,
        );
        expect(span.contains(span.end), isFalse);
      });
    }

    test('a utc period builds its ends in utc', () {
      final span = LineChartSpan.ofDays(
        DateTime.utc(2026, 12, 30),
        DateTime.utc(2026, 12, 31),
      );

      expect(span.start, DateTime.utc(2026, 12, 30));
      expect(span.end, DateTime.utc(2027, 1, 1));
      expect(span.end.isUtc, isTrue);
    });
  });
}
