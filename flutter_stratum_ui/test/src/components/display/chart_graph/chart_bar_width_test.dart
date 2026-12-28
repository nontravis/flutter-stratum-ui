import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_width.dart';
import 'package:flutter_test/flutter_test.dart';

/// The bar width in px for a plot width and a bar count.
const _table = {
  (300, 7): 30.0,
  (300, 12): 17.5,
  (300, 24): 10.5,
  (300, 31): 7.7,
  (300, 200): 1.05,
  (760, 7): 40.0,
  (760, 12): 40.0,
  (760, 24): 22.2,
  (760, 31): 17.2,
  (760, 200): 2.7,
};

void main() {
  group('chartBarWidth', () {
    test('a bar takes the width of the table', () {
      for (final MapEntry(key: (plot, count), value: width) in _table.entries) {
        expect(
          chartBarWidth(plot / count),
          closeTo(width, 0.1),
          reason: '$count bars in $plot px',
        );
      }
    });

    test('a bar never jumps as its place grows', () {
      var last = chartBarWidth(0.5);
      for (var tenth = 6; tenth <= 800; tenth++) {
        final width = chartBarWidth(tenth / 10);

        expect(width, greaterThanOrEqualTo(last), reason: '${tenth / 10}');
        expect(width - last, lessThanOrEqualTo(0.11), reason: '${tenth / 10}');
        last = width;
      }
    });

    test('a smaller maximum wins', () {
      expect(chartBarWidth(40, maxWidth: 8), 8);
    });

    test('a maximum that is not a finite number above zero gives the '
        'default one', () {
      for (final maxWidth in [0.0, -1.0, double.nan, double.infinity]) {
        expect(chartBarWidth(200, maxWidth: maxWidth), 40, reason: '$maxWidth');
      }
    });
  });
}
