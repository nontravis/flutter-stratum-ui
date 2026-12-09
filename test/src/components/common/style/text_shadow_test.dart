import 'package:flutter_stratum_ui/src/components/common/style/text_shadow.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

void main() {
  final light = defaultThemeSet.light;
  final dark = defaultThemeSet.dark!;

  group('textShadowOn', () {
    test('gives no shadow to on-color text on the FILLED indigo fill', () {
      final shadow = textShadowOn(
        light,
        fill: light.color.background.color.indigo,
        foreground: light.color.text.defaults.primaryOnColor,
      );

      expect(shadow, isEmpty);
    });

    test('gives shadow.text to on-color text on the FILLED brand fill', () {
      final shadow = textShadowOn(
        light,
        fill: light.color.background.color.brand,
        foreground: light.color.text.defaults.primaryOnColor,
      );

      expect(shadow, light.shadow.text);
      expect(shadow, isNotEmpty);
    });

    test('gives no shadow to the inverse pair', () {
      final shadow = textShadowOn(
        light,
        fill: light.color.background.defaults.normalInverse,
        foreground: light.color.text.defaults.primaryInverse,
      );

      expect(shadow, isEmpty);
    });

    test(
      'judges an app-supplied fill on each call and caches none of them',
      () {
        final data = light.copyWith();
        const white = Color(0xFFFFFFFF);
        final before = textShadowCacheSize(data);

        for (var i = 0; i < 20; i++) {
          textShadowOn(
            data,
            fill: Color(0xFF808080 + i),
            foreground: white,
            customColor: true,
          );
        }

        expect(textShadowCacheSize(data), before);
        expect(
          textShadowOn(
            data,
            fill: const Color(0xFF808080),
            foreground: white,
            customColor: true,
          ),
          data.shadow.text,
        );
        expect(
          textShadowOn(
            data,
            fill: const Color(0xFF102030),
            foreground: white,
            customColor: true,
          ),
          isEmpty,
        );
      },
    );

    test('gives a translucent app-supplied fill no shadow', () {
      final shadow = textShadowOn(
        light,
        fill: const Color(0x14000000),
        foreground: const Color(0xFFFFFFFF),
        customColor: true,
      );

      expect(shadow, isEmpty);
    });

    test('caches a theme fill once per pair', () {
      final data = light.copyWith();
      final fill = data.color.background.color.brand;
      final foreground = data.color.text.defaults.primaryOnColor;

      textShadowOn(data, fill: fill, foreground: foreground);
      textShadowOn(data, fill: fill, foreground: foreground);

      expect(textShadowCacheSize(data), 1);
    });

    test('answers from each theme data on its own colors', () {
      const fill = Color(0xFF808080);
      const foreground = Color(0xFFFFFFFF);
      final custom = light.copyWith(
        shadow: StratumShadowTokens.fromMap({
          '1': const [],
          '2': const [],
          '3': const [],
          '4': const [],
          '5': const [],
          '6': const [],
          'text': const [BoxShadow(blurRadius: 7)],
          'hover': const [],
          'hover-light': const [],
          'hover-destructive': const [],
        }),
      );

      expect(
        textShadowOn(light, fill: fill, foreground: foreground),
        light.shadow.text,
      );
      expect(textShadowOn(custom, fill: fill, foreground: foreground), const [
        BoxShadow(blurRadius: 7),
      ]);
      expect(
        textShadowOn(dark, fill: fill, foreground: foreground),
        dark.shadow.text,
      );
    });
  });
}
