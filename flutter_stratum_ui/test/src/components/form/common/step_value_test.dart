import 'package:flutter_stratum_ui/src/components/form/common/step_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('clampToBounds', () {
    test('a value below min takes min', () {
      expect(clampToBounds(-3, 0, 10), 0);
    });

    test('a value above max takes max', () {
      expect(clampToBounds(14, 0, 10), 10);
    });

    test('a value inside the bounds stays', () {
      expect(clampToBounds(4, 0, 10), 4);
    });

    test('a null bound leaves that side open', () {
      expect(clampToBounds(-999, null, 10), -999);
      expect(clampToBounds(999, 0, null), 999);
      expect(clampToBounds(5, null, null), 5);
    });
  });

  group('stepBy', () {
    test('one step up and one step down move by the step', () {
      expect(stepBy(5, 2, 1, null, null), 7);
      expect(stepBy(5, 2, -1, null, null), 3);
    });

    test('a count moves by that many steps and stops at max', () {
      expect(stepBy(5, 2, 3, null, null), 11);
      expect(stepBy(5, 2, 3, 0, 8), 8);
    });

    test('a count moves by that many steps and stops at min', () {
      expect(stepBy(5, 2, -10, 0, 8), 0);
    });

    test('a fractional step keeps its decimal precision', () {
      var value = 0.0;
      for (var i = 0; i < 3; i++) {
        value = stepBy(value, 0.1, 1, null, null).toDouble();
      }
      expect(value, 0.3);
      expect(stepBy(0, 0.1, 3, null, null), 0.3);
    });

    test('a fractional value keeps its own decimals under a whole step', () {
      expect(stepBy(1.25, 1, 1, null, null), 2.25);
    });

    test('an infinite result holds at the bound instead of throwing', () {
      expect(stepBy(double.infinity, 1, 1, 0, 10), 10);
      expect(stepBy(5, double.infinity, 1, null, 10), 10);
      expect(stepBy(5, double.infinity, 1, null, null), double.infinity);
    });

    test('a NaN value or step passes through instead of throwing', () {
      expect(stepBy(double.nan, 1, 1, 0, 10), isNaN);
      expect(stepBy(5, double.nan, 1, 0, 10), isNaN);
    });

    test('a huge double stays a double and keeps its magnitude', () {
      final result = stepBy(1e300, 1e299, 1, null, null);
      expect(result, isA<double>());
      expect(result, closeTo(1.1e300, 1e285));
    });

    test('whole numbers stay whole', () {
      expect(stepBy(5, 2, 1, null, null), isA<int>());
    });
  });
}
