import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_widths.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _near(List<double> widths) => pairwiseCompare<double, double>(
  widths,
  (expected, actual) => (expected - actual).abs() < 1e-6,
  'within a millionth of',
);

void main() {
  test('parts split the width by their shares, less the gaps', () {
    final split = shareBarWidths([50, 30, 20], 300);

    expect(split.gap, 4);
    expect(split.widths, _near([146, 87.6, 58.4]));
  });

  test('a part under 8 px takes 8 and the others give by their shares', () {
    final split = shareBarWidths([60, 39, 1], 208);

    expect(split.gap, 4);
    expect(split.widths, _near([192 * 60 / 99, 192 * 39 / 99, 8]));
  });

  test('a part that the giving pushes under 8 px takes 8 too', () {
    // Of 100 px the second has 8.05, and 7.7 once the last one takes its 8.
    final split = shareBarWidths([88.05, 8.05, 3.9], 108);

    expect(split.gap, 4);
    expect(split.widths, _near([84, 8, 8]));
  });

  test('when 8 px each do not fit the gap goes to 2 px, then every part is '
      'equal', () {
    // Six parts need 68 px with gaps of 4, and 58 with gaps of 2.
    final fitting = shareBarWidths([95, 1, 1, 1, 1, 1], 60);
    expect(fitting.gap, 2);
    expect(fitting.widths, _near([10, 8, 8, 8, 8, 8]));

    final equal = shareBarWidths([95, 1, 1, 1, 1, 1], 52);
    expect(equal.gap, 2);
    expect(equal.widths, _near(List.filled(6, 7)));
  });

  test('gaps never pass 30 % of the bar', () {
    final split = shareBarWidths([5, 3, 1, 1, 1, 1], 20);

    expect(split.gap, closeTo(1.2, 1e-9));
    expect(split.widths, _near(List.filled(6, 14 / 6)));
  });

  test('one part fills the bar', () {
    for (final width in [300.0, 5.0]) {
      expect(shareBarWidths([7], width).widths, [width]);
    }
  });

  test('the widths and gaps always add up to the bar', () {
    for (var count = 1; count <= 40; count++) {
      // From about even to very uneven, so parts rise to 8 px in turn.
      final values = [for (var i = 0; i < count; i++) 1.0 + i * i * i];
      for (var width = 1.0; width <= 400; width++) {
        final split = shareBarWidths(values, width);
        final gaps = split.gap * (count - 1);
        final parts = split.widths.fold(0.0, (sum, part) => sum + part);
        final reason = '$count parts at $width px';

        expect(parts + gaps, closeTo(width, 1e-6), reason: reason);
        expect(gaps, lessThanOrEqualTo(width * 0.3 + 1e-9), reason: reason);
        expect(split.widths.every((part) => part > 0), isTrue, reason: reason);
      }
    }
  });
}
