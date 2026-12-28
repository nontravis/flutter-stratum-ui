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
    ),
];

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
      'the next goes lighter', (tester) async {
    for (final color in ColorEnum.values) {
      final levels = _levels({
        color: [3, 3, 3, 3],
      });
      final (items, parts) = await _under(
        tester,
        light,
        (context) => (_row(context, levels, 1), _row(context, levels, 2)),
      );

      for (final (index, item) in items.indexed) {
        expect(parts[index * 3], item, reason: '${color.name} $index');
        expect(parts[index * 3 + 1], isNot(item), reason: color.name);
      }
    }

    final blue = _levels({
      ColorEnum.blue: [4, 1, 2],
    });
    expect(await _under(tester, light, (context) => _row(context, blue, 2)), [
      full.blue,
      subtle.blue,
      pale.blue,
      full.blue,
      muted.blue,
      subtle.blue,
      pale.blue,
    ]);
  });

  testWidgets('every color takes its own tokens in every theme', (
    tester,
  ) async {
    final themes = [
      defaultThemeSet.light,
      defaultThemeSet.dark!,
      defaultThemeSet.highContrastLight!,
      defaultThemeSet.highContrastDark!,
    ];
    final configs = [
      defaultThemeConfig.color.light,
      defaultThemeConfig.color.dark,
      defaultThemeConfig.color.highContrastLight,
      defaultThemeConfig.color.highContrastDark,
    ];
    for (final (index, theme) in themes.indexed) {
      final colors = configs[index];
      final shades = await _under(
        tester,
        theme,
        (context) => {
          for (final color in ColorEnum.values)
            color: {
              for (var shade = 0; shade < 4; shade++)
                chartShadeOf(context, color, shade, level: 2),
            },
        },
      );

      for (final color in ColorEnum.values) {
        final name = switch (color) {
          ColorEnum.red => 'negative',
          ColorEnum.green => 'positive',
          ColorEnum.amber => 'warning',
          _ => color.name,
        };
        expect(shades[color], {
          for (final group in [
            if (color == ColorEnum.gray) 'icon.color' else 'background.color',
            'border.muted',
            'border.subtle',
            'background.muted',
          ])
            colors['$group.$name'],
        }, reason: '${color.name}, theme $index');
      }
    }
  });
}
