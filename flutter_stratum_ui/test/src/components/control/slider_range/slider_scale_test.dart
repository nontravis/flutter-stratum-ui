import 'dart:math';

import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_test/flutter_test.dart';

/// A scale its step does not divide: stops 0, 30, 60, 90, and 100.
const _undivided = SliderScale(min: 0, max: 100, step: 30);

/// Every fraction of a track, in hundredths.
final List<double> _sweep = [for (var i = 0; i <= 100; i++) i / 100];

/// Scales whose maximum misses a whole step by a little: every third one by
/// about the rounding allowed for a stop, the rest by 1e-16 to half a step.
Iterable<SliderScale> _nearlyWholeScales(int count) sync* {
  final random = Random(1);
  for (var i = 0; i < count; i++) {
    final step = (random.nextInt(999) + 1) / pow(10, random.nextInt(7));
    final size = pow(10, random.nextInt(10));
    final side = random.nextInt(3) - 1;
    final min = (side * random.nextDouble() * size * 100).roundToDouble() / 100;
    final whole = min + (random.nextInt(40) + 1) * step;
    final double miss;
    if (i % 3 == 0) {
      final end = max(min.abs(), whole.abs());
      final allowed = max(step * 1e-9, end * 8.9e-16);
      final gap = max(end, step) * 2.2e-16;
      miss = allowed + (random.nextInt(9) - 4) * gap / 2;
    } else {
      miss = step * 0.5 * pow(2e-16, random.nextDouble());
    }
    yield SliderScale(
      min: min,
      max: random.nextBool() ? whole + miss : whole - miss,
      step: step,
    );
  }
}

/// What is wrong with the first stop of [stops] that is not above the one
/// before it, or not one move from each neighbour; null when all are.
String? _brokenStop(SliderScale scale, List<double> stops) {
  for (var i = 0; i < stops.length; i++) {
    final stop = stops[i];
    final below = stops[max(0, i - 1)];
    final above = stops[min(stops.length - 1, i + 1)];
    if (i > 0 && stop <= below) return 'is out of order at $stop';
    if (scale.moved(stop, -1) != below) return 'cannot step down from $stop';
    if (scale.moved(stop, 1) != above) return 'cannot step up from $stop';
  }
  return null;
}

void main() {
  test('a step gives only its stops and the maximum', () {
    final stops = _undivided.stopsUpTo(10)!;

    expect(stops, [0, 30, 60, 90, 100]);
    for (final fraction in _sweep) {
      expect(stops, contains(_undivided.valueAt(fraction)));
    }
    expect(_undivided.valueAt(1), 100);
  });

  test('a step of tenths lists no stop twice and gives clean numbers', () {
    const scale = SliderScale(min: 0, max: 0.7, step: 0.1);

    expect(scale.stopsUpTo(10), [0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7]);
    expect(scale.moved(0.3, 1), 0.4);
    expect(scale.moved(0.3, -1), 0.2);
    expect(scale.moved(0.1 + 0.2, 1), 0.4);
  });

  test('the stops count from the minimum', () {
    const above = SliderScale(min: 5, max: 100, step: 10);
    const below = SliderScale(min: -50, max: 50, step: 20);

    expect(above.stopsUpTo(20)!.take(3), [5, 15, 25]);
    expect(below.stopsUpTo(20)!.take(3), [-50, -30, -10]);
  });

  test('a scale of a billion stops lists none of them', () {
    const scale = SliderScale(min: 0, max: 1000000, step: 0.001);

    expect(scale.stopsUpTo(10), isNull);
    expect(scale.valueAt(0.1234567891234), 123456.789);
    expect(scale.moved(123456.789, 1), 123456.79);
    expect(scale.moved(123456.789, -10), 123456.779);
  });

  test('a step no count of stops can hold keeps the value continuous', () {
    const scale = SliderScale(min: 0, max: 1e10, step: 1e-320);

    expect(scale.stopsUpTo(10), isNull);
    expect(scale.valueAt(0.5), 5e9);
  });

  test('a step longer than the scale leaves its two ends', () {
    const scale = SliderScale(min: 0, max: 1, step: 1e12);

    expect(scale.stopsUpTo(10), [0, 1]);
    expect(scale.valueAt(0.1), 0);
    expect(scale.moved(0, 1), 1);
  });

  test('a scale far from zero lists each stop once', () {
    const scale = SliderScale(min: 1e7, max: 10000000.3, step: 0.1);

    expect(scale.stopsUpTo(10), [1e7, 10000000.1, 10000000.2, 10000000.3]);
    expect(scale.moved(10000000.3, -1), 10000000.2);
  });

  test('a value a rounding error off a stop far from zero is on it', () {
    const scale = SliderScale(min: 1e7, max: 10000001, step: 0.1);

    expect(scale.moved(10000000.2 - 4e-9, 1), 10000000.3);
    expect(scale.moved(10000000.2 + 4e-9, -1), 10000000.1);
  });

  test('a maximum a hair off a stop still steps down', () {
    const scale = SliderScale(min: 0, max: 10.0000000001, step: 1);

    expect(scale.moved(10.0000000001, -1), 9);
    expect(scale.nudged(10.0000000001, -1), 9);
  });

  test(
    'every stop is above the one before it, one move from each neighbour',
    () {
      const named = [
        SliderScale(min: 0, max: 10.0000000001, step: 1),
        SliderScale(min: 0, max: 10.000000001, step: 1),
        SliderScale(min: -1511802.72, max: -1511802.2579999985, step: 0.021),
        SliderScale(min: 1e7, max: 10000000.3, step: 0.1),
        SliderScale(min: 0, max: 0.3, step: 0.1),
        SliderScale(min: 0, max: 100, step: 30),
        SliderScale(min: -50, max: 50, step: 20),
      ];
      var checked = 0;

      for (final scale in named) {
        expect(scale.stopsUpTo(100), isNotNull, reason: '$scale');
      }
      for (final scale in [...named, ..._nearlyWholeScales(2000)]) {
        final stops = scale.stopsUpTo(100);
        // A step too fine to count against its ends has no stops to check.
        if (stops == null) continue;
        checked++;
        final failure = _brokenStop(scale, stops);
        if (failure != null) fail('$scale $failure');
      }

      expect(checked, greaterThan(1800));
    },
  );

  test('a step too fine to count moves as a continuous scale does', () {
    const scale = SliderScale(min: 0, max: 1e10, step: 1e-320);
    const far = SliderScale(min: 1e7, max: 10000001, step: 1e-9);

    expect(scale.moved(5e9, 1), 5.1e9);
    expect(scale.nudged(5e9, 1), 6e9);
    expect(far.stopsUpTo(10), isNull);
    expect(far.moved(1e7, 1), closeTo(10000000.01, 1e-6));
  });

  test('no step keeps the value continuous', () {
    const scale = SliderScale(min: 0, max: 100);

    expect(scale.stopsUpTo(10), isNull);
    expect(scale.valueAt(0.500001), isNot(scale.valueAt(0.500002)));
  });

  test('a move from the maximum lands on the stop below it', () {
    expect(_undivided.moved(100, -1), 90);
  });

  test('a move from between two stops lands on the next stop that way', () {
    expect(_undivided.moved(45, 1), 60);
    expect(_undivided.moved(45, -1), 30);
    expect(_undivided.moved(95, 1), 100);
    expect(_undivided.moved(95, -1), 90);
  });

  test('a move past an end stays at the end', () {
    expect(_undivided.moved(100, 1), 100);
    expect(_undivided.moved(0, -1), 0);
    expect(_undivided.moved(30, 10), 100);
    expect(const SliderScale(min: 0, max: 100).moved(95, 10), 100);
  });

  test('a key moves a continuous scale by its share, and a screen reader by '
      'its own', () {
    const scale = SliderScale(min: 0, max: 200);

    expect(scale.moved(100, 1), 102);
    expect(scale.moved(100, -10), 80);
    expect(scale.nudged(100, 1), 120);
    expect(scale.nudged(100, -1), 80);
    expect(_undivided.nudged(30, 1), 60);
  });

  test('a value kept inside bounds stays on a stop', () {
    expect(_undivided.valueWithin(100, 0, 75), 60);
    expect(_undivided.valueWithin(0, 45, 100), 60);
    expect(_undivided.valueWithin(40, 0, 100), 30);
    expect(const SliderScale(min: 0, max: 100).valueWithin(80, 10, 75), 75);
  });

  test('a value kept inside bounds never passes them by a rounding error', () {
    const scale = SliderScale(min: 0, max: 1, step: 0.1);
    const high = 0.7 - 0.4;

    expect(scale.valueWithin(1, 0, high), high);
  });

  test('the text takes the decimals of the step on whole ends', () {
    String textOf(double step, double value) =>
        SliderScale(min: 0, max: 100, step: step).textOf(value);

    expect(textOf(1, 75), '75');
    expect(textOf(0.1, 2), '2.0');
    expect(textOf(0.01, 2.5), '2.50');
    expect(textOf(0.1, 0.1 + 0.2), '0.3');
    expect(textOf(1e-7, 2), '2.0000000');
    expect(textOf(1.5e-7, 2), '2.00000000');
    expect(textOf(1e-30, 2), '2');
    expect(textOf(0.1, -0.01), '0.0');
  });

  test('the text shows the decimals of the minimum, maximum, or step', () {
    List<String> textsOf(double min, double max, double step) {
      final scale = SliderScale(min: min, max: max, step: step);
      return [for (final stop in scale.stopsUpTo(10)!) scale.textOf(stop)];
    }

    expect(textsOf(0.5, 2.5, 1), ['0.5', '1.5', '2.5']);
    expect(textsOf(0, 2.5, 1), ['0.0', '1.0', '2.0', '2.5']);
    expect(textsOf(0, 100, 30), ['0', '30', '60', '90', '100']);
  });

  test('the text reads no decimals from rounding noise', () {
    List<String> textsOf(double min, double max, double step) {
      final scale = SliderScale(min: min, max: max, step: step);
      return [for (final stop in scale.stopsUpTo(10)!) scale.textOf(stop)];
    }

    expect(textsOf(0, 0.1 + 0.2, 0.1), ['0.0', '0.1', '0.2', '0.3']);
    expect(textsOf(0.1 + 0.2, 0.6, 0.1), ['0.3', '0.4', '0.5', '0.6']);
    expect(textsOf(0, 0.3, 0.3 - 0.2), ['0.0', '0.1', '0.2', '0.3']);
    expect(textsOf(0, 100.3 - 100, 0.1), ['0.0', '0.1', '0.2', '0.3']);
    expect(textsOf(0.125, 2.125, 1), ['0.125', '1.125', '2.125']);
    expect(textsOf(10000000000.25, 10000000000.75, 0.25), [
      '10000000000.25',
      '10000000000.50',
      '10000000000.75',
    ]);
    expect(textsOf(1000000000000.25, 1000000000000.75, 0.25), [
      '1000000000000.25',
      '1000000000000.50',
      '1000000000000.75',
    ]);
  });

  test('a step too fine to count reads as a continuous scale does', () {
    const scale = SliderScale(min: 0, max: 100, step: 1e-30);

    expect(scale.textOf(2.5), '2.5');
  });

  test('a long step does not round away the decimals of a bound', () {
    const scale = SliderScale(min: 0.5, max: 10000000000.5, step: 1000000000);

    expect(scale.textOf(0.5), '0.5');
    expect(scale.textOf(1000000000.5), '1000000000.5');
  });

  test('the text takes no more than twenty decimals', () {
    const scale = SliderScale(min: 0, max: 1e-28, step: 1e-30);

    expect(scale.textOf(0), '0.00000000000000000000');
  });

  test('the text of a continuous value drops what it does not need', () {
    const scale = SliderScale(min: -100, max: 100);

    expect(scale.textOf(12.3456), '12.35');
    expect(scale.textOf(12.5), '12.5');
    expect(scale.textOf(100), '100');
    expect(scale.textOf(-0.001), '0');
    expect(scale.textOf(1e21), '1e+21');
  });

  test('an unusable scale says so', () {
    const nan = double.nan;
    const infinity = double.infinity;
    const unusable = [
      SliderScale(min: 10, max: 10),
      SliderScale(min: 10, max: 0),
      SliderScale(min: 0, max: 10, step: 0),
      SliderScale(min: 0, max: 10, step: -1),
      SliderScale(min: nan, max: 10),
      SliderScale(min: -infinity, max: 10),
      SliderScale(min: 0, max: nan),
      SliderScale(min: 0, max: infinity),
      SliderScale(min: 0, max: 10, step: nan),
      SliderScale(min: 0, max: 10, step: infinity),
      SliderScale(min: -double.maxFinite, max: double.maxFinite),
    ];

    for (final scale in unusable) {
      expect(scale.isUsable, isFalse, reason: '$scale');
      expect(scale.fractionOf(5), 0, reason: '$scale');
      expect(scale.stopsUpTo(10), isNull, reason: '$scale');
      expect(scale.textOf(5), isNotEmpty, reason: '$scale');
    }
  });

  test('an unusable scale gives its minimum and takes no move', () {
    const unusable = [
      SliderScale(min: 2, max: 2),
      SliderScale(min: 2, max: 0),
      SliderScale(min: 2, max: 10, step: 0),
      SliderScale(min: 2, max: double.infinity),
    ];

    for (final scale in unusable) {
      expect(scale.valueAt(0.5), 2, reason: '$scale');
      expect(scale.valueWithin(5, 0, 10), 2, reason: '$scale');
      expect(scale.moved(5, 1), 2, reason: '$scale');
      expect(scale.nudged(5, 1), 2, reason: '$scale');
    }
  });

  test('a value off the scale draws at the nearer end', () {
    expect(_undivided.fractionOf(-5), 0);
    expect(_undivided.fractionOf(50), 0.5);
    expect(_undivided.fractionOf(105), 1);
    expect(_undivided.fractionOf(double.nan), 0);
  });

  test('two scales are equal when their numbers are', () {
    var step = 0.5;
    final scale = SliderScale(min: 0, max: 1, step: step);

    expect(scale, SliderScale(min: 0, max: 1, step: step));
    expect(scale.hashCode, SliderScale(min: 0, max: 1, step: step).hashCode);
    step = 0.25;
    expect(scale, isNot(SliderScale(min: 0, max: 1, step: step)));
  });
}
