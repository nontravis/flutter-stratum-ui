import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_test/flutter_test.dart';

List<double> _split(
  List<double> natural,
  double available, {
  double minMiddle = 20,
  double minEnds = 40,
}) => breadcrumbLabelWidths(
  natural: natural,
  available: available,
  minMiddle: minMiddle,
  minEnds: minEnds,
);

double _sum(List<double> widths) => widths.fold(0, (sum, width) => sum + width);

void main() {
  group('breadcrumbLabelWidths', () {
    test('wide enough: every label keeps its natural width, also in a parent '
        'with no bound', () {
      expect(_split([100, 80, 100], 400), [100, 80, 100]);
      expect(_split([100, 80, 100], 280), [100, 80, 100]);
      expect(_split([100, 80, 100], double.infinity), [100, 80, 100]);
    });

    test('a little short: only the middle labels shrink, and the row fits '
        'exactly', () {
      final widths = _split([100, 80, 80, 100], 340);

      expect(widths.first, 100);
      expect(widths.last, 100);
      expect(widths[1], lessThan(80));
      expect(widths[2], lessThan(80));
      expect(_sum(widths), closeTo(340, 1e-9));
    });

    test('shorter: the middle labels stop at the minimum and never go below '
        'it, then the end labels shrink', () {
      final widths = _split([100, 80, 100], 200);

      expect(widths[1], 20);
      expect(widths.first, lessThan(100));
      expect(widths.last, lessThan(100));
      expect(widths.first, greaterThanOrEqualTo(40));
      expect(widths.last, greaterThanOrEqualTo(40));
      expect(_sum(widths), closeTo(200, 1e-9));
    });

    test('shortest: the minimums come back whatever the room', () {
      expect(_split([100, 80, 100], 100), [40, 20, 40]);
      expect(_split([100, 80, 100], 10), [40, 20, 40]);
    });

    test('a label already below its minimum keeps its natural width', () {
      expect(_split([30, 10, 30], 20), [30, 10, 30]);
    });

    test('one label shrinks to the end minimum alone', () {
      expect(_split([100], 60), [60]);
      expect(_split([100], 10), [40]);
    });

    test('two labels are both ends and shrink to the end minimum', () {
      expect(_split([100, 100], 120), [60, 60]);
      expect(_split([100, 100], 10), [40, 40]);
    });

    test('no labels give no widths', () {
      expect(_split([], 100), isEmpty);
    });
  });
}
