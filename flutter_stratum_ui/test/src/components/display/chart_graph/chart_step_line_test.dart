import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_step_line.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final span = LineChartSpan.ofDays(DateTime(2026, 1, 1), DateTime(2026, 1, 4));

  group('stepLineEnd', () {
    test("the end is the period's end, or the end of today", () {
      expect(stepLineEnd(span: span, lastPoint: 0.1), 1);
      for (final (today, end) in [
        (DateTime(2026, 1, 1), 0.25),
        (DateTime(2026, 1, 2, 23), 0.5),
        (DateTime(2026, 1, 4), 1.0),
      ]) {
        expect(
          stepLineEnd(span: span, lastPoint: 0.1, today: today),
          closeTo(end, 1e-9),
          reason: '$today',
        );
      }
    });

    test('a point after today moves the end to that point', () {
      expect(
        stepLineEnd(span: span, lastPoint: 0.8, today: DateTime(2026, 1, 2)),
        0.8,
      );
    });
  });

  group('stepLineCorners', () {
    test('the corners run level, then jump', () {
      expect(stepLineCorners(const [Offset(0, 2), Offset(0.5, 5)], 1), const [
        Offset(0, 2),
        Offset(0.5, 2),
        Offset(0.5, 5),
        Offset(1, 5),
      ]);
    });

    test('equal values make one level run', () {
      expect(
        stepLineCorners(const [
          Offset(0, 2),
          Offset(0.3, 2),
          Offset(0.5, 2),
        ], 1),
        const [Offset(0, 2), Offset(1, 2)],
      );
    });

    test('no point has no corner, and a line of no length has one', () {
      expect(stepLineCorners(const [], 1), isEmpty);
      expect(stepLineCorners(const [Offset(0.8, 2)], 0.8), const [
        Offset(0.8, 2),
      ]);
    });
  });

  test('dots stand at changes', () {
    const values = [3, 3, 5, 5, 4];
    expect(chartDotIndexes(values, StratumLineCurve.step), {2, 4});
    expect(chartDotIndexes(values, StratumLineCurve.linear), {1, 2, 3, 4});
  });
}
