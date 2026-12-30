import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_widths.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _near(List<double> widths) => pairwiseCompare<double, double>(
  widths,
  (expected, actual) => (expected - actual).abs() < 1e-6,
  'within a millionth of',
);

/// A part that holds [parts], or one of [value] with none.
StratumChartPart _part(num value, [List<num> parts = const []]) =>
    StratumChartPart(
      label: '$value',
      value: value,
      parts: [for (final part in parts) _part(part)],
    );

ChartLevels _levels(List<StratumChartPart> categories) => ChartLevels.of([
  for (final category in categories)
    ChartCategory(
      label: category.label,
      value: category.value,
      color: ColorEnum.blue,
      parts: category.parts,
    ),
]);

/// The widths of the items on [level], from the start side.
List<double> _row(ChartLevels levels, double width, int level) {
  final split = shareRowWidths(levels, width);
  return [for (final index in levels.itemsOn(level)) split.items[index].width];
}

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

  group('rows', () {
    final spending = _levels([
      _part(50, [25, 17, 8]),
      _part(30, [18, 12]),
      _part(20),
    ]);

    test('at 300 px the rows split as the design does', () {
      expect(shareRowWidths(spending, 300).gap, 4);
      expect(_row(spending, 300, 0), _near([146, 87.6, 58.4]));
      expect(
        _row(spending, 300, 1),
        _near([69, 46.92, 22.08, 83.6 * 0.6, 83.6 * 0.4]),
      );
    });

    test('a category takes at least what its parts need', () {
      final levels = _levels([
        _part(3, [1, 1, 1]),
        _part(97),
      ]);

      expect(_row(levels, 300, 0), _near([32, 264]));
      expect(_row(levels, 300, 1), _near([8, 8, 8]));
    });

    test('with too little room the gap shrinks in every row, then all items '
        'with no parts are equal and a category is as wide as its parts and '
        'their gaps', () {
      final levels = _levels([
        _part(3, [1, 1, 1]),
        _part(97),
      ]);

      // Four items with no parts need 44 px with gaps of 4, and 38 with 2.
      expect(shareRowWidths(levels, 44).gap, 4);
      expect(shareRowWidths(levels, 40).gap, 2);
      expect(_row(levels, 40, 0), _near([28, 10]));
      expect(_row(levels, 40, 1), _near([8, 8, 8]));

      expect(shareRowWidths(levels, 30).gap, 2);
      expect(_row(levels, 30, 0), _near([22, 6]));
      expect(_row(levels, 30, 1), _near([6, 6, 6]));
    });

    test('every part stays inside its category', () {
      final levels = _levels([
        StratumChartPart(
          label: 'Deep',
          value: 60,
          parts: [
            _part(58, [50, 7, 1]),
            _part(2, [1, 1]),
          ],
        ),
        _part(1, [0.5, 0.5]),
        _part(39),
      ]);
      for (var width = 20.0; width <= 400; width++) {
        final split = shareRowWidths(levels, width);
        for (final (index, item) in levels.items.indexed) {
          final span = split.items[index];
          expect(span.width, greaterThan(0), reason: '$index at $width px');
          if (item.children.isEmpty) continue;
          final first = split.items[item.children.first];
          final last = split.items[item.children.last];
          expect(first.start, span.start);
          expect(
            last.start + last.width,
            closeTo(span.start + span.width, 1e-6),
            reason: '$index at $width px',
          );
        }
      }
    });

    test('one row splits as a bar with no parts does', () {
      final levels = _levels([_part(95), _part(1), _part(1), _part(3)]);
      for (final width in [300.0, 40.0, 20.0]) {
        final split = shareBarWidths([95, 1, 1, 3], width);
        expect(shareRowWidths(levels, width).gap, split.gap);
        expect(_row(levels, width, 0), _near(split.widths));
      }
    });
  });
}
