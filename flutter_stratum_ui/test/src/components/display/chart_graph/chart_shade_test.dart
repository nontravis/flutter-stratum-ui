import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_shade.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// A part of value 1 for each of [counts], itself made of that many parts.
List<StratumChartPart> _parts(List<int> counts) => [
  for (final count in counts)
    StratumChartPart(
      label: '$count',
      value: count,
      parts: [
        for (var index = 0; index < count; index++)
          const StratumChartPart(label: 'One', value: 1),
      ],
    ),
];

ChartLevels _levels(Map<ColorEnum, List<int>> counts) => ChartLevels.of([
  for (final MapEntry(key: color, value: counts) in counts.entries)
    ChartCategory(
      label: color.name,
      value: counts.fold(0, (sum, count) => sum + count),
      color: color,
      parts: _parts(counts),
    ),
]);

/// Runs [read] with a context under [theme].
Future<T> _under<T>(
  WidgetTester tester,
  StratumThemeData theme,
  T Function(BuildContext context) read,
) async {
  late T result;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          result = read(context);
          return const SizedBox.shrink();
        },
      ),
      theme: theme,
    ),
  );
  return result;
}

/// The colors of the items on [level], along the ring.
List<Color> _row(BuildContext context, ChartLevels levels, int level) => [
  for (final index in levels.itemsOn(level))
    chartShadeOf(
      context,
      levels.items[index].color,
      levels.items[index].shade,
      level: level,
      step: levels.items[index].step,
    ),
];

final Map<String, StratumThemeData> _themes = {
  'light': defaultThemeSet.light,
  'dark': defaultThemeSet.dark!,
  'high-contrast light': defaultThemeSet.highContrastLight!,
  'high-contrast dark': defaultThemeSet.highContrastDark!,
};

/// How far the luminance of [color] is from that of [page].
double _distance(Color color, Color page) =>
    (color.computeLuminance() - page.computeLuminance()).abs();

void main() {
  final light = defaultThemeSet.light;
  final full = light.color.background.color;
  final muted = light.color.border.muted;
  final subtle = light.color.border.subtle;
  final pale = light.color.background.muted;

  testWidgets('three categories with parts take the shades of the design', (
    tester,
  ) async {
    final levels = _levels({
      ColorEnum.blue: [2, 2, 1],
      ColorEnum.teal: [2, 1],
      ColorEnum.violet: [1, 1],
    });

    final rows = await _under(
      tester,
      light,
      (context) => [
        for (var level = 0; level < 3; level++) _row(context, levels, level),
      ],
    );

    final icon = light.color.icon.color;
    expect(rows[0], [icon.blue, icon.teal, icon.violet]);
    expect(rows[1], [
      full.blue,
      muted.blue,
      subtle.blue,
      // The theme gives the second teal the color of the first.
      full.teal,
      subtle.teal,
      full.violet,
      muted.violet,
    ]);
    expect(rows[2], [
      full.blue,
      subtle.blue,
      muted.blue,
      pale.blue,
      subtle.blue,
      full.teal,
      pale.teal,
      subtle.teal,
      full.violet,
      muted.violet,
    ]);
  });

  testWidgets('the shades follow the order and start again after the last', (
    tester,
  ) async {
    final levels = _levels({
      ColorEnum.blue: [1, 1, 1, 1],
    });

    expect(await _under(tester, light, (context) => _row(context, levels, 1)), [
      full.blue,
      muted.blue,
      subtle.blue,
      full.blue,
    ]);
  });

  testWidgets("on the third level the first part keeps its item's shade and "
      'the next goes on toward the page', (tester) async {
    for (final MapEntry(key: name, value: theme) in _themes.entries) {
      final page = theme.color.background.defaults.normal;
      for (final color in ColorEnum.values) {
        final levels = _levels({
          color: [2, 2, 2],
        });
        final (items, parts) = await _under(
          tester,
          theme,
          (context) => (_row(context, levels, 1), _row(context, levels, 2)),
        );

        final reason = '$name ${color.name}';
        expect([parts[0], parts[2], parts[4]], items, reason: reason);
        expect(_distance(items[1], page), lessThan(_distance(items[0], page)));
        expect(_distance(items[2], page), lessThan(_distance(items[1], page)));
        for (final item in [0, 1]) {
          expect(
            _distance(parts[item * 2 + 1], page),
            lessThan(_distance(items[item], page)),
            reason: '$reason, item $item',
          );
        }
      }
    }
  });

  testWidgets('the parts of a part start again after the last shade', (
    tester,
  ) async {
    final levels = _levels({
      ColorEnum.blue: [4, 1, 2],
      ColorEnum.teal: [2, 2],
    });

    expect(await _under(tester, light, (context) => _row(context, levels, 2)), [
      full.blue,
      subtle.blue,
      pale.blue,
      full.blue,
      muted.blue,
      subtle.blue,
      pale.blue,
      full.teal,
      pale.teal,
      subtle.teal,
      pale.teal,
    ]);
  });

  testWidgets('every color takes its own tokens in every theme, but one that '
      'is the page or steps back from it', (tester) async {
    const leftOut = {
      'light': {'border.muted.warning'},
      'dark': {'border.subtle.gray'},
      'high-contrast light': {'border.muted.warning', 'border.subtle.blue'},
      'high-contrast dark': {'border.subtle.gray', 'border.subtle.blue'},
    };
    final configs = {
      'light': defaultThemeConfig.color.light,
      'dark': defaultThemeConfig.color.dark,
      'high-contrast light': defaultThemeConfig.color.highContrastLight,
      'high-contrast dark': defaultThemeConfig.color.highContrastDark,
    };
    for (final MapEntry(key: name, value: theme) in _themes.entries) {
      for (final color in ColorEnum.values) {
        final levels = _levels({
          color: [4, 1, 1],
        });
        final drawn = await _under(
          tester,
          theme,
          (context) => _row(context, levels, 2),
        );

        final hue = switch (color) {
          ColorEnum.red => 'negative',
          ColorEnum.green => 'positive',
          ColorEnum.amber => 'warning',
          _ => color.name,
        };
        final tokens = {
          if (color == ColorEnum.gray)
            'icon.color.$hue'
          else
            'background.color.$hue',
          'border.muted.$hue',
          'border.subtle.$hue',
          'background.muted.$hue',
        }.difference(leftOut[name]!);
        expect(drawn.toSet(), {
          for (final token in tokens) configs[name]![token],
        }, reason: '$name $hue');
      }
    }
  });
}
