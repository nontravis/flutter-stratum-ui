import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// The icon token that [color] names, written out per hue so a swapped pair
/// in the mapping fails here.
Color _token(StratumThemeData theme, ColorEnum color) {
  final icon = theme.color.icon.color;
  return switch (color) {
    ColorEnum.gray => icon.gray,
    ColorEnum.brand => icon.brand,
    ColorEnum.blue => icon.blue,
    ColorEnum.red => icon.negative,
    ColorEnum.green => icon.positive,
    ColorEnum.amber => icon.warning,
    ColorEnum.violet => icon.violet,
    ColorEnum.teal => icon.teal,
    ColorEnum.orange => icon.orange,
    ColorEnum.yellow => icon.yellow,
    ColorEnum.lime => icon.lime,
    ColorEnum.emerald => icon.emerald,
    ColorEnum.cyan => icon.cyan,
    ColorEnum.sky => icon.sky,
    ColorEnum.indigo => icon.indigo,
    ColorEnum.purple => icon.purple,
    ColorEnum.fuchsia => icon.fuchsia,
    ColorEnum.pink => icon.pink,
    ColorEnum.rose => icon.rose,
  };
}

Future<Color> _read(
  WidgetTester tester,
  ColorEnum color, {
  StratumThemeData? theme,
}) async {
  late Color result;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          result = chartColorOf(context, color);
          return const SizedBox.shrink();
        },
      ),
      theme: theme,
    ),
  );
  return result;
}

void main() {
  group('chartColorOf', () {
    testWidgets('every color maps to its token', (tester) async {
      expect(ColorEnum.values, hasLength(19));
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        for (final color in ColorEnum.values) {
          expect(
            await _read(tester, color, theme: theme),
            _token(theme, color),
            reason: color.name,
          );
        }
      }
    });

    testWidgets('red, green, and amber take the state tokens', (tester) async {
      final icon = defaultThemeSet.light.color.icon.color;
      final theme = defaultThemeSet.light;

      expect(await _read(tester, ColorEnum.red, theme: theme), icon.negative);
      expect(await _read(tester, ColorEnum.green, theme: theme), icon.positive);
      expect(await _read(tester, ColorEnum.amber, theme: theme), icon.warning);
    });
  });
}
