import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_ticks.dart';
import 'package:flutter_test/flutter_test.dart';

class _Range {
  const new(this.min, this.max);

  final num min;
  final num max;

  @override
  String toString() => '$min..$max';
}

/// The step between two neighbors, as a mantissa of 1, 2, or 5.
double _mantissa(double step) {
  final power = math.pow(10, (math.log(step) / math.ln10).floor());
  return step / power;
}

void _expectRoundSteps(List<num> ticks, {required String reason}) {
  final step = (ticks[1] - ticks[0]).toDouble();
  final mantissa = _mantissa(step);
  expect(
    [1.0, 2.0, 5.0].any((m) => (mantissa - m).abs() < 1e-9),
    isTrue,
    reason: '$reason step $step',
  );
  for (var i = 1; i < ticks.length; i++) {
    expect(ticks[i] - ticks[i - 1], closeTo(step, step * 1e-9), reason: reason);
  }
}

void main() {
  group('chartTicks', () {
    test('ticks hold zero in round steps', () {
      const ranges = [
        _Range(0, 10),
        _Range(0, 7),
        _Range(3, 52),
        _Range(0, 1234567),
        _Range(0.0004, 0.0087),
        _Range(5, 5),
        _Range(0, 0),
        _Range(1e15, 8e15),
      ];
      for (final range in ranges) {
        final ticks = chartTicks(range.min, range.max, 5);

        expect(ticks, contains(0), reason: '$range');
        expect(ticks.length, greaterThanOrEqualTo(2), reason: '$range');
        expect(ticks.every((tick) => tick.isFinite), isTrue, reason: '$range');
        expect(ticks.first, lessThanOrEqualTo(range.min), reason: '$range');
        expect(ticks.last, greaterThanOrEqualTo(range.max), reason: '$range');
        expect(ticks.last, greaterThan(ticks.first), reason: '$range');
        _expectRoundSteps(ticks, reason: '$range');
      }
      expect(chartTicks(0, 10, 5), [0, 2, 4, 6, 8, 10]);
      expect(chartTicks(0, 0, 5), [0, 0.2, 0.4, 0.6, 0.8, 1]);
    });

    test('ticks mirror below zero', () {
      const ranges = [
        _Range(-10, 10),
        _Range(-3, 10),
        _Range(-10, -2),
        _Range(-8, -3),
        _Range(-0.5, 0.2),
      ];
      for (final range in ranges) {
        final ticks = chartTicks(range.min, range.max, 5);
        final bound = math.max(range.min.abs(), range.max.abs());

        expect(ticks, contains(0), reason: '$range');
        expect(ticks.first, -ticks.last, reason: '$range');
        expect(ticks.last, greaterThanOrEqualTo(bound), reason: '$range');
        for (var i = 0; i < ticks.length; i++) {
          expect(ticks[i], -ticks[ticks.length - 1 - i], reason: '$range');
        }
        _expectRoundSteps(ticks, reason: '$range');
      }
      expect(chartTicks(-10, 10, 5), [-10, -5, 0, 5, 10]);
      expect(chartTicks(-10, 10, 3), [-10, 0, 10]);
    });

    test('a smaller count gives fewer ticks', () {
      expect(
        chartTicks(0, 52, 3).length,
        lessThan(chartTicks(0, 52, 5).length),
      );
    });

    test('ticks of an extreme range end, stay finite, and reach the range', () {
      const ranges = [
        _Range(0, 4e18),
        _Range(0, 5e18),
        _Range(0, 3e19),
        _Range(-3e18, 0),
        _Range(0, 1e30),
        _Range(0, 1e-20),
        _Range(0, 4e-17),
        _Range(-1e-20, 1e-20),
        _Range(0, double.maxFinite),
        _Range(-double.maxFinite, double.maxFinite),
      ];
      for (final range in ranges) {
        final ticks = chartTicks(range.min, range.max, 5);

        expect(ticks, contains(0), reason: '$range');
        expect(ticks.every((tick) => tick.isFinite), isTrue, reason: '$range');
        for (var i = 1; i < ticks.length; i++) {
          expect(ticks[i], greaterThan(ticks[i - 1]), reason: '$range');
        }
        expect(ticks.first, lessThanOrEqualTo(range.min), reason: '$range');
        expect(ticks.last, greaterThanOrEqualTo(range.max), reason: '$range');
      }
    });
  });

  group('chartValueText', () {
    test('values format with locale thousands separators', () {
      expect(chartValueText(1234567, const Locale('en'), null), '1,234,567');
      expect(chartValueText(1234567, const Locale('de'), null), '1.234.567');
      expect(chartValueText(-2500, const Locale('en'), null), '-2,500');
      expect(chartValueText(0, const Locale('en'), null), '0');
      expect(
        chartValueText(1e15, const Locale('en'), null),
        '1,000,000,000,000,000',
      );
    });

    test('formatValue replaces the value text', () {
      String kilos(num value) => '${value.toInt()} kg';

      expect(chartValueText(1500, const Locale('en'), kilos), '1500 kg');
      expect(chartValueText(2.0, const Locale('en'), kilos), '2 kg');
      expect(chartValueText(2.5, const Locale('en'), (v) => '$v kg'), '2.5 kg');
      expect(chartValueText(2.0, const Locale('en'), (v) => '$v kg'), '2 kg');
    });
  });
}
