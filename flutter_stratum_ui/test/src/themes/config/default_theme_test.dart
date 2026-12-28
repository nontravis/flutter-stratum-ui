import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/curve_convert.dart';
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/schema_version.dart';
import 'package:flutter_stratum_ui/src/themes/config/shadow_layer.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/focus_tokens.dart';
import 'package:flutter_stratum_ui/src/themes/font_data.dart';
import 'package:flutter_stratum_ui/src/themes/inner_shadow.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import 'theme_fixtures.dart';

/// The WCAG 1.4.11 contrast ratio between [a] and [b].
double _contrast(Color a, Color b) {
  final luminanceA = a.computeLuminance();
  final luminanceB = b.computeLuminance();
  return (math.max(luminanceA, luminanceB) + 0.05) /
      (math.min(luminanceA, luminanceB) + 0.05);
}

/// The color of a `#RRGGBB` or `#RRGGBBAA` literal.
Color _hex(String literal) {
  final digits = literal.substring(1);
  final value = int.parse(digits, radix: 16);
  return digits.length == 8
      ? Color.fromARGB(
          value & 0xFF,
          (value >> 24) & 0xFF,
          (value >> 16) & 0xFF,
          (value >> 8) & 0xFF,
        )
      : Color(0xFF000000 | value);
}

/// Adds every leaf of [node] outside `app` to [leaves].
void _collectLeaves(Object? node, List<Object?> leaves) {
  if (node is! Map) {
    leaves.add(node);
    return;
  }
  for (final MapEntry(:key, :value) in node.entries) {
    if (key != 'app') _collectLeaves(value, leaves);
  }
}

/// An alias `{...}` or a quoted hex color, `#RRGGBB` or `#RRGGBBAA`.
final _aliasOrHex = RegExp(r'^(\{[^{}]+\}|#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?)$');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late String text;
  late StratumThemeConfig config;

  setUpAll(() async {
    text = await rootBundle.loadString('assets/themes/default/theme.yaml');
    config = StratumThemeConfig.parse(
      base: StratumThemeSource(
        id: 'stratum-default',
        folder: 'packages/flutter_stratum_ui/assets/themes/default',
        yaml: text,
      ),
    );
  });

  test('parses alone into the Figma token counts', () {
    expect(config.name, 'stratum-default');
    expect(config.color.light, hasLength(307));
    expect(config.color.dark, hasLength(307));
    expect(config.color.highContrastLight, hasLength(307));
    expect(config.color.highContrastDark, hasLength(307));
    expect(config.palette, hasLength(27 * 11));
    expect(config.radius, hasLength(18));
    expect(
      config.radius['sheet'],
      const StratumByWindowSize.all(StratumDimension.fixed(40)),
    );
  });

  test('the default theme declares v2.11.0, an empty illustrations.files, and '
      'the three roles', () {
    const declared = 'stratum-theme/v2.11.0';
    final document = loadYaml(text) as YamlMap;
    final illustrations = document['illustrations'] as YamlMap;

    expect(document[r'$schema'], declared);
    expect(StratumSchemaVersion.current.toString(), declared);
    expect(illustrations['files'], isEmpty);
    expect(Map<Object?, Object?>.of(illustrations['roles'] as YamlMap), {
      'ink': '{color.text.default.primary}',
      'accent': '{color.brand.normal}',
      'fill': '{color.background.default.surface}',
    });
    expect(config.illustrationFiles, isEmpty);
  });

  test('the default theme leaves the disabled grayscale off', () {
    expect(config.disabledGrayscale, isFalse);
  });

  group('each key dropped from the default theme is refused at its path', () {
    /// A `v2.1` layer file that sets only `color.<set>.<tokenPath>`.
    String layerSetting(String set, String tokenPath) {
      final segments = ['color', set, ...tokenPath.split('.')];
      final lines = [
        for (final (depth, segment) in segments.indexed)
          '${'  ' * depth}$segment:',
      ];
      lines[lines.length - 1] += ' "#123456"';
      return layerV21(lines.join('\n'));
    }

    // The whole `background.surface` group left, so its four keys are refused
    // at the group, the first segment the default theme lacks.
    const refusedPathOf = {
      'background.surface.light': 'background.surface',
      'background.surface.medium': 'background.surface',
      'background.surface.strong': 'background.surface',
      'background.surface.progress': 'background.surface',
      'background.control.loading-1': 'background.control.loading-1',
      'background.control.loading-2': 'background.control.loading-2',
    };

    for (final set in [
      'light',
      'dark',
      'highContrastLight',
      'highContrastDark',
    ]) {
      for (final MapEntry(key: tokenPath, value: refusedPath)
          in refusedPathOf.entries) {
        test('color.$set.$tokenPath', () {
          final base = StratumThemeSource(
            id: 'stratum-default',
            folder: 'packages/flutter_stratum_ui/assets/themes/default',
            yaml: text,
          );
          final source = StratumThemeSource(
            id: 'layer',
            folder: 'themes/layer',
            yaml: layerSetting(set, tokenPath),
          );

          late final StratumThemeFormatException refusal;
          try {
            StratumThemeConfig.parse(base: base, layers: [source]);
            fail('the layer loaded');
          } on StratumThemeFormatException catch (exception) {
            refusal = exception;
          }

          expect(refusal.errors, hasLength(1));
          expect(refusal.errors.single.code, StratumThemeErrorCode.unknownKey);
          expect(refusal.errors.single.path, 'color.$set.$refusedPath');
        });
      }
    }
  });

  /// The value of [token] for each window size, watch first.
  List<StratumDimension> bySize(
    Map<String, StratumByWindowSize<StratumDimension>> group,
    String token,
  ) => [for (final size in WindowSize.values) group[token]!.valueFor(size)];

  /// Fixed dimensions of [pixels], in order.
  List<StratumDimension> fixed(List<double> pixels) => [
    for (final px in pixels) StratumDimension.fixed(px),
  ];

  test('border.color.white in light and border.color.black in dark are '
      'gray.200', () {
    final gray = config.palette['gray.200'];
    expect(config.color.light['border.color.white'], gray);
    expect(config.color.dark['border.color.black'], gray);
  });

  test('page-space is 16, 16, 20, 32, 32 and page-space-half '
      '8, 8, 10, 16, 16 from watch to big desktop', () {
    expect(bySize(config.space, 'page-space'), fixed([16, 16, 20, 32, 32]));
    expect(bySize(config.space, 'page-space-half'), fixed([8, 8, 10, 16, 16]));
  });

  test('modal-space is 24 and modal-space-half 12 on every window size', () {
    expect(bySize(config.space, 'modal-space'), fixed([24, 24, 24, 24, 24]));
    expect(
      bySize(config.space, 'modal-space-half'),
      fixed([12, 12, 12, 12, 12]),
    );
  });

  test('every other space token of the default theme '
      'holds one value', () {
    for (final MapEntry(:key, :value) in config.space.entries) {
      if (key == 'page-space' || key == 'page-space-half') continue;
      expect(value.isUniform, isTrue, reason: 'space.$key');
    }
  });

  test('no space token name holds a window size name', () {
    for (final name in config.space.keys) {
      for (final size in windowSizeNames) {
        expect(name.contains(size), isFalse, reason: 'space.$name');
      }
    }
  });

  test('space holds 27 tokens and layouts 10, with '
      'overlay-drawer-width 400, 400, 400, 400, 450, left-pane-width 260, '
      '260, 260, 260, 280, and right-pane-width 320, 320, 320, 320, 380', () {
    expect(config.space, hasLength(27));
    expect(config.layouts, hasLength(10));
    expect(
      bySize(config.layouts, 'overlay-drawer-width'),
      fixed([400, 400, 400, 400, 450]),
    );
    expect(
      bySize(config.layouts, 'left-pane-width'),
      fixed([260, 260, 260, 260, 280]),
    );
    expect(
      bySize(config.layouts, 'right-pane-width'),
      fixed([320, 320, 320, 320, 380]),
    );
  });

  test(
    'resolves Figma values through palette, theme, and built-in aliases',
    () {
      expect(config.color.light['brand.normal'], const Color(0xFF2B7FFF));
      expect(config.color.dark['brand.normal'], const Color(0xFF155DFC));
      expect(
        config.color.light['button.primary.normal'],
        const Color(0xFF2B7FFF),
      );
      expect(
        config.color.light['state.hover-destructive'],
        const Color(0x14FF0000),
      );
      expect(
        config.color.light['background.control.input-disabled'],
        const Color.from(alpha: 0.03, red: 0, green: 0, blue: 0),
      );
      expect(
        config.color.dark['background.default.surface-inverse'],
        const Color(0xFFF5F6F7),
      );
      expect(
        config.color.light['text.color.positive'],
        const Color(0xFF008236),
      );
    },
  );

  test('the dark keycap colors read the same in light and dark, and the '
      'light keycap colors turn dark in dark', () {
    const darkKeys = {
      'keycap.dark-top': Color(0xFF4D4D4D),
      'keycap.dark-bottom': Color(0xFF333333),
      'keycap.dark-shadow': Color(0xFF1A1A1A),
    };
    const lightKeysInLight = {
      'keycap.light-top': Color(0xFFF2F2F2),
      'keycap.light-bottom': Color(0xFFD9D9D9),
      'keycap.light-shadow': Color(0xFFBFBFBF),
    };
    const lightKeysInDark = {
      'keycap.light-top': Color(0xFF4D4D4D),
      'keycap.light-bottom': Color(0xFF333333),
      'keycap.light-shadow': Color(0xFF1A1A1A),
    };

    for (final MapEntry(:key, :value) in darkKeys.entries) {
      expect(config.color.light[key], value, reason: 'light $key');
      expect(config.color.dark[key], value, reason: 'dark $key');
    }
    for (final MapEntry(:key, :value) in lightKeysInLight.entries) {
      expect(config.color.light[key], value, reason: 'light $key');
    }
    for (final MapEntry(:key, :value) in lightKeysInDark.entries) {
      expect(config.color.dark[key], value, reason: 'dark $key');
    }
  });

  test('misc.sheet-handle is black at 35% in light and white at 35% in '
      'dark', () {
    final light = config.color.light['misc.sheet-handle']!;
    final dark = config.color.dark['misc.sheet-handle']!;

    expect(light.a, closeTo(0.35, 0.005));
    expect(dark.a, closeTo(0.35, 0.005));
    expect([light.r, light.g, light.b], everyElement(0));
    expect([dark.r, dark.g, dark.b], everyElement(1));
    expect(config.color.highContrastLight['misc.sheet-handle'], light);
    expect(config.color.highContrastDark['misc.sheet-handle'], dark);
  });

  test('the light and dark sets hold no disabled slider color', () {
    for (final colorSet in [config.color.light, config.color.dark]) {
      expect(colorSet.keys, isNot(contains('misc.slider-disabled')));
    }
  });

  test('the rating misc colors are the same in light and dark', () {
    const keys = [
      'misc.rating-star',
      'misc.rating-emoji-selected',
      'misc.rating-emoji-selected-parts',
    ];

    for (final key in keys) {
      final light = config.color.light[key];

      expect(light, isNotNull, reason: key);
      expect(config.color.dark[key], light, reason: 'dark $key');
      expect(config.color.highContrastLight[key], light, reason: 'hcl $key');
      expect(config.color.highContrastDark[key], light, reason: 'hcd $key');
    }
  });

  test('the rating pairs keep their Figma contrast', () {
    for (final (name, colorSet, star, emoji, solid, shaded) in [
      ('light', config.color.light, 1.50, 1.45, 1.09, 1.04),
      ('dark', config.color.dark, 7.84, null, 1.24, 1.10),
    ]) {
      final page = colorSet['background.default.normal']!;
      final track = Color.alphaBlend(
        colorSet['background.control.progress']!,
        page,
      );
      Color over(String token) => Color.alphaBlend(colorSet[token]!, page);

      expect(
        _contrast(colorSet['misc.rating-star']!, track),
        closeTo(star, 0.01),
        reason: '$name star on the unselected fill',
      );
      if (emoji != null) {
        expect(
          _contrast(colorSet['misc.rating-emoji-selected']!, page),
          closeTo(emoji, 0.01),
          reason: '$name selected face on the page',
        );
        expect(
          _contrast(colorSet['misc.rating-star']!, page),
          closeTo(1.71, 0.01),
          reason: '$name star on the page',
        );
      }
      expect(
        _contrast(over('border.control.solid'), page),
        closeTo(solid, 0.01),
        reason: '$name selected border',
      );
      expect(
        _contrast(over('border.control.shaded'), page),
        closeTo(shaded, 0.01),
        reason: '$name unselected border',
      );
    }
  });

  test('the macOS and Windows scrollbar roles hold their neutral values in '
      'light and dark and resolve in both high-contrast sets', () {
    const roles = {
      'misc.scrollbar-macos-thumb': ('#0000003D', '#6B6B6B'),
      'misc.scrollbar-macos-border': ('#DEDEDE', '#3D3D3D'),
      'misc.scrollbar-windows-track': ('#F1F1F1', '#424242'),
      'misc.scrollbar-windows-thumb': ('#C1C1C1', '#686868'),
      'misc.scrollbar-windows-arrow': ('#505050', '#FFFFFF'),
    };

    for (final MapEntry(:key, value: (light, dark)) in roles.entries) {
      expect(config.color.light[key], _hex(light), reason: 'light $key');
      expect(config.color.dark[key], _hex(dark), reason: 'dark $key');
      expect(config.color.highContrastLight[key], _hex(light), reason: key);
      expect(config.color.highContrastDark[key], _hex(dark), reason: key);
    }
  });

  test('contrast in every theme: the macOS and Windows scrollbar parts keep '
      'their Figma contrast at rest', () {
    for (final (name, colorSet, macos, windowsThumb, arrow) in [
      ('light', config.color.light, 1.78, 1.59, 7.14),
      ('dark', config.color.dark, 3.33, 1.80, 10.05),
    ]) {
      final page = colorSet['background.default.normal']!;
      final track = colorSet['misc.scrollbar-windows-track']!;

      expect(
        _contrast(
          Color.alphaBlend(colorSet['misc.scrollbar-macos-thumb']!, page),
          page,
        ),
        closeTo(macos, 0.01),
        reason: '$name macOS thumb on the page',
      );
      expect(
        _contrast(colorSet['misc.scrollbar-windows-thumb']!, track),
        closeTo(windowsThumb, 0.01),
        reason: '$name Windows thumb on its track',
      );
      expect(
        _contrast(colorSet['misc.scrollbar-windows-arrow']!, track),
        closeTo(arrow, 0.01),
        reason: '$name Windows arrow on its track',
      );
    }
  });

  test('the progress track keeps its Figma contrast', () {
    final light = config.color.light;
    final page = light['background.default.normal']!;

    expect(
      _contrast(
        Color.alphaBlend(light['background.control.progress']!, page),
        page,
      ),
      closeTo(1.14, 0.01),
    );
  });

  test('the high-contrast sets equal light and dark save the focus ring '
      'token, the secondary and tertiary text tokens, and the secondary and '
      'tertiary icon tokens', () {
    const ring = 'border.subtle.blue';
    const textKeys = [
      'text.default.secondary',
      'text.default.secondary-inverse',
      'text.default.tertiary',
      'text.default.tertiary-inverse',
    ];
    const iconKeys = [
      'icon.default.secondary',
      'icon.default.tertiary',
      'icon.default.tertiary-hover',
      'icon.default.tertiary-pressed',
    ];
    bool named(String key) => textKeys.contains(key) || iconKeys.contains(key);

    for (final (overlay, base) in [
      (config.color.highContrastLight, config.color.light),
      (config.color.highContrastDark, config.color.dark),
    ]) {
      expect(
        Map.of(overlay)
          ..remove(ring)
          ..removeWhere((key, _) => named(key)),
        Map.of(base)
          ..remove(ring)
          ..removeWhere((key, _) => named(key)),
      );
    }
    expect(config.color.highContrastLight[ring], config.palette['blue.600']);
    expect(config.color.highContrastDark[ring], config.palette['blue.400']);
  });

  test('the high-contrast sets draw the secondary and tertiary icon tokens '
      'in black (light) or white (dark) at 70, 60, 70, and 80 percent, and '
      'the light and dark tokens stay as they are', () {
    const keys = {
      'icon.default.secondary': 0.7,
      'icon.default.tertiary': 0.6,
      'icon.default.tertiary-hover': 0.7,
      'icon.default.tertiary-pressed': 0.8,
    };

    for (final (overlay, base, channel) in [
      (config.color.highContrastLight, config.color.light, 0.0),
      (config.color.highContrastDark, config.color.dark, 1.0),
    ]) {
      for (final MapEntry(:key, value: alpha) in keys.entries) {
        final color = overlay[key]!;

        expect(color.a, closeTo(alpha, 0.005), reason: key);
        expect([color.r, color.g, color.b], everyElement(channel));
        expect(color, isNot(base[key]), reason: key);
      }
    }
    expect(
      config.color.light['icon.default.tertiary']!.a,
      closeTo(0.25, 0.005),
    );
    expect(config.color.dark['icon.default.tertiary']!.a, closeTo(0.25, 0.005));
  });

  test('the high-contrast sets keep secondary text apart from tertiary, '
      'normal and inverse', () {
    for (final colorSet in [
      config.color.highContrastLight,
      config.color.highContrastDark,
    ]) {
      expect(
        colorSet['text.default.secondary'],
        isNot(colorSet['text.default.tertiary']),
      );
      expect(
        colorSet['text.default.secondary-inverse'],
        isNot(colorSet['text.default.tertiary-inverse']),
      );
    }
  });

  test('contrast in every theme: secondary and tertiary text meet the text '
      'floor on every default background, normal and inverse, in both '
      'high-contrast sets', () {
    const textFloor = 4.5;
    const surfaces = ['normal', 'surface', 'surface-light', 'surface-strong'];

    for (final (name, colorSet) in [
      ('highContrastLight', config.color.highContrastLight),
      ('highContrastDark', config.color.highContrastDark),
    ]) {
      for (final suffix in ['', '-inverse']) {
        for (final level in ['secondary', 'tertiary']) {
          final token = colorSet['text.default.$level$suffix']!;

          for (final surface in surfaces) {
            final background = colorSet['background.default.$surface$suffix']!;

            expect(
              _contrast(Color.alphaBlend(token, background), background),
              greaterThanOrEqualTo(textFloor),
              reason:
                  '$name text.default.$level$suffix on '
                  'background.default.$surface$suffix',
            );
          }
        }
      }
    }
  });

  test('the high-contrast ring takes its palette shade in both sets', () {
    final color = (loadYaml(text) as YamlMap)['color'] as YamlMap;

    for (final MapEntry(:key, :value) in {
      'highContrastLight': '{palette.blue.600}',
      'highContrastDark': '{palette.blue.400}',
    }.entries) {
      final overlay = color[key] as YamlMap;
      final border = overlay['border'] as YamlMap;
      final subtle = border['subtle'] as YamlMap;

      expect(subtle['blue'], value, reason: 'color.$key');
    }
  });

  test('the focus ring holds 3:1 in both high-contrast sets and keeps its '
      'exception in light and dark', () {
    const ring = 'border.subtle.blue';

    for (final contrastSet in [
      config.color.highContrastLight,
      config.color.highContrastDark,
    ]) {
      expect(
        _contrast(
          contrastSet[ring]!,
          contrastSet['background.default.normal']!,
        ),
        greaterThanOrEqualTo(3),
      );
      expect(
        _contrast(
          contrastSet[ring]!,
          contrastSet['background.default.surface']!,
        ),
        greaterThanOrEqualTo(3),
      );
    }

    expect(
      _contrast(
        config.color.light[ring]!,
        config.color.light['background.default.normal']!,
      ),
      closeTo(1.81, 0.01),
    );
    expect(
      _contrast(
        config.color.dark[ring]!,
        config.color.dark['background.default.normal']!,
      ),
      closeTo(2.01, 0.01),
    );
  });

  test('contrast: the primary icon '
      'color holds the non-text contrast on the page background in light and '
      'dark', () {
    for (final colorSet in [config.color.light, config.color.dark]) {
      final background = colorSet['background.default.normal']!;
      expect(background.a, 1, reason: 'the page background must be opaque');
      final icon = Color.alphaBlend(
        colorSet['icon.default.primary']!,
        background,
      );

      expect(_contrast(icon, background), greaterThanOrEqualTo(3));
    }
  });

  test('contrast in every theme: the icon button glyph holds the non-text '
      'contrast on each style fill in light and dark', () {
    for (final colorSet in [config.color.light, config.color.dark]) {
      final background = colorSet['background.default.normal']!;
      Color over(String fill, Color under) =>
          Color.alphaBlend(colorSet[fill]!, under);
      final pairs = {
        'filled brand': (
          'icon.default.primary-on-color',
          over('button.primary.normal', background),
        ),
        'outline': (
          'icon.default.primary',
          over('background.control.input', background),
        ),
        'ghost': ('icon.default.primary', background),
        'shaded': (
          'icon.default.primary',
          over('button.shaded.normal', background),
        ),
        'filled': (
          'icon.default.primary-inverse',
          over('button.filled.normal', background),
        ),
        'destructive': (
          'icon.color.negative-on-color',
          over('button.destructive.normal', background),
        ),
      };
      for (final MapEntry(key: style, value: (glyph, fill)) in pairs.entries) {
        expect(
          _contrast(Color.alphaBlend(colorSet[glyph]!, fill), fill),
          greaterThanOrEqualTo(3),
          reason: style,
        );
      }
    }
  });

  test('contrast in every theme: the split step button glyph holds the '
      'non-text contrast on its fill in light and dark', () {
    for (final colorSet in [config.color.light, config.color.dark]) {
      final surface = colorSet['background.default.surface']!;
      expect(surface.a, 1, reason: 'the step button fill must be opaque');
      final glyph = Color.alphaBlend(
        colorSet['icon.default.primary']!,
        surface,
      );

      expect(_contrast(glyph, surface), greaterThanOrEqualTo(3));
    }
  });

  test('contrast in every theme: the select background outline border holds '
      'the non-text contrast on the page background', () {
    for (final MapEntry(key: name, value: colorSet) in {
      'light': config.color.light,
      'dark': config.color.dark,
      'highContrastLight': config.color.highContrastLight,
      'highContrastDark': config.color.highContrastDark,
    }.entries) {
      final background = colorSet['background.default.normal']!;
      expect(background.a, 1, reason: 'the page background must be opaque');
      final border = Color.alphaBlend(
        colorSet['border.color.brand']!,
        background,
      );
      expect(
        _contrast(border, background),
        greaterThanOrEqualTo(3),
        reason: name,
      );
    }
  });

  test('contrast in every theme: each field status border holds the non-text '
      'contrast on its fill, and the plain borders keep their pinned '
      'shortfall', () {
    final sets = [
      config.color.light,
      config.color.dark,
      config.color.highContrastLight,
      config.color.highContrastDark,
    ];
    final statusLow = <String>[];
    final plainRatios = <String, List<double>>{};
    for (final (index, colorSet) in sets.indexed) {
      final page = colorSet['background.default.normal']!;
      Color over(String fill) => Color.alphaBlend(colorSet[fill]!, page);
      double ratio(String border, Color fill) =>
          _contrast(Color.alphaBlend(colorSet[border]!, fill), fill);

      for (final status in ['negative', 'warning', 'positive']) {
        final value = ratio(
          'border.color.$status',
          over('background.subtle.$status'),
        );
        if (value < 3) statusLow.add('$index: $status $value');
      }
      final outlined = over('background.control.input-outlined');
      for (final border in [
        'border.default.normal',
        'border.default.hover',
        'border.default.active',
      ]) {
        plainRatios.putIfAbsent(border, () => []).add(ratio(border, outlined));
      }
    }

    expect(statusLow, isEmpty);
    // Figma's plain field borders stay as drawn; light and high-contrast
    // light share one set, as do dark and high-contrast dark.
    expect(plainRatios['border.default.normal'], [
      closeTo(1.25, 0.01),
      closeTo(1.32, 0.01),
      closeTo(1.25, 0.01),
      closeTo(1.32, 0.01),
    ]);
    expect(plainRatios['border.default.hover'], [
      closeTo(1.61, 0.01),
      closeTo(1.88, 0.01),
      closeTo(1.61, 0.01),
      closeTo(1.88, 0.01),
    ]);
    expect(plainRatios['border.default.active'], [
      closeTo(2.11, 0.01),
      closeTo(2.70, 0.01),
      closeTo(2.11, 0.01),
      closeTo(2.70, 0.01),
    ]);
  });

  test('contrast in every theme: the slider fill and handle hold the non-text '
      'contrast on the page and on the rail', () {
    for (final (name, colorSet) in [
      ('light', config.color.light),
      ('dark', config.color.dark),
    ]) {
      final page = colorSet['background.default.normal']!;
      final rail = Color.alphaBlend(
        colorSet['background.default.surface-strong']!,
        page,
      );
      for (final token in ['button.primary.normal', 'button.filled.normal']) {
        for (final (under, background) in [('page', page), ('rail', rail)]) {
          expect(
            _contrast(
              Color.alphaBlend(colorSet[token]!, background),
              background,
            ),
            greaterThanOrEqualTo(3),
            reason: '$name $token on the $under',
          );
        }
      }
    }
  });

  test('contrast in every theme: the slider keeps its pinned Figma gaps', () {
    for (final (name, colorSet, rail, tick, tickLabel, helper) in [
      ('light', config.color.light, 1.13, 1.83, 1.83, 3.98),
      ('dark', config.color.dark, 1.03, 2.25, 2.25, 6.99),
    ]) {
      final page = colorSet['background.default.normal']!;

      for (final (token, ratio) in [
        ('background.default.surface-strong', rail),
        ('icon.default.tertiary', tick),
        ('text.default.tertiary', tickLabel),
        ('text.default.secondary', helper),
      ]) {
        expect(
          _contrast(Color.alphaBlend(colorSet[token]!, page), page),
          closeTo(ratio, 0.01),
          reason: '$name $token on the page',
        );
      }
    }
  });

  test('extensions and both asset slots are empty', () {
    expect(config.extensions, isEmpty);
    expect(config.assets, isEmpty);
  });

  test('typography equals StratumTypography.fromYaml of the same subtree', () {
    final document = loadYaml(text) as YamlMap;

    expect(
      config.typography,
      StratumTypography.fromYaml(document['typography'] as YamlMap),
    );
  });

  test('Thai text takes Kanit from Google Fonts for the prose types', () {
    final kanit = config.typography.fonts['kanit'];
    final thai = config.typography.families['th']!.types;

    expect(kanit?.family, 'Kanit');
    expect(kanit?.source, StratumFontSource.google);
    expect(
      {for (final MapEntry(:key, :value) in thai.entries) key: value.font},
      {
        FontType.header: 'kanit',
        FontType.paragraph: 'kanit',
        FontType.body: 'kanit',
        FontType.table: 'kanit',
      },
    );
  });

  test('the raw yaml gives each color set 307 leaves, each an alias or a '
      'quoted hex color', () {
    final color = (loadYaml(text) as YamlMap)['color'] as YamlMap;

    for (final set in ['light', 'dark']) {
      final leaves = <Object?>[];
      _collectLeaves(color[set], leaves);

      expect(leaves, hasLength(307), reason: 'color.$set');
      expect(leaves, everyElement(matches(_aliasOrHex)), reason: 'color.$set');
    }
  });

  test('the package default carries the pageSnap spring beside the four chat '
      'curves and the two swipe springs', () {
    final document = loadYaml(text) as YamlMap;
    final animation = document['animation'] as YamlMap;
    final curve = animation['curve'] as YamlMap;
    final spring = animation['spring'] as YamlMap;

    expect(
      {
        for (final role in ['chat', 'emphasizedOut', 'overshoot', 'change'])
          role: curve[role],
      },
      {
        'chat': 'cubic(0.199, 0.011, 0.279, 0.910)',
        'emphasizedOut': 'easeOutQuint',
        'overshoot': 'cubic(0.34, 1.56, 0.64, 1)',
        'change': 'ease',
      },
    );
    expect(
      {
        for (final name in ['swipeSnap', 'swipeFill', 'pageSnap'])
          name: Map<Object?, Object?>.of(spring[name] as YamlMap),
      },
      {
        'swipeSnap': {'stiffness': 1500, 'dampingRatio': 1, 'mass': 1},
        'swipeFill': {'stiffness': 400, 'dampingRatio': 0.5, 'mass': 1},
        'pageSnap': {'stiffness': 900, 'dampingRatio': 1, 'mass': 1},
      },
    );
  });

  test('the animation group reads its durations, curves, and transitions', () {
    expect(
      config.animation,
      const StratumAnimationConfig(
        durations: {
          'micro': Duration(milliseconds: 40),
          'veryFast': Duration(milliseconds: 75),
          'fast': Duration(milliseconds: 100),
          'normal': Duration(milliseconds: 200),
          'slow': Duration(milliseconds: 300),
          'verySlow': Duration(milliseconds: 400),
          'macro': Duration(milliseconds: 600),
        },
        defaultLevel: 'fast',
        transitionLevel: 'verySlow',
        reverseRatio: 0.64,
        curves: {
          'standard': StratumNamedCurve('easeInOutSine'),
          'enter': StratumNamedCurve('easeOut'),
          'exit': StratumNamedCurve('easeIn'),
          'chat': StratumCubicCurve(0.199, 0.011, 0.279, 0.910),
          'emphasizedOut': StratumNamedCurve('easeOutQuint'),
          'overshoot': StratumCubicCurve(0.34, 1.56, 0.64, 1),
          'change': StratumNamedCurve('ease'),
        },
        springs: {
          'swipeSnap': StratumSpringConfig(
            stiffness: 1500,
            dampingRatio: 1,
            mass: 1,
          ),
          'swipeFill': StratumSpringConfig(
            stiffness: 400,
            dampingRatio: 0.5,
            mass: 1,
          ),
          'pageSnap': StratumSpringConfig(
            stiffness: 900,
            dampingRatio: 1,
            mass: 1,
          ),
        },
        transitions: {
          'watch': 'platform',
          'mobile': 'platform',
          'tablet': 'platform',
          'desktop': 'platform',
          'big-desktop': 'platform',
        },
        presence: 'sizeAndFade',
        swap: 'crossFade',
      ),
    );
  });

  test('the opacity group reads disabled and scrim 0.5 in light and dark, '
      'each high-contrast set darkens the scrim to 0.7 and keeps disabled, '
      'and media-plate is 0.6, or 0.8 in high contrast', () {
    for (final colorSet in ['light', 'dark']) {
      expect(config.opacity[colorSet], {
        'disabled': 0.5,
        'scrim': 0.5,
        'media-plate': 0.6,
      });
    }
    for (final colorSet in ['highContrastLight', 'highContrastDark']) {
      expect(config.opacity[colorSet], {
        'disabled': 0.5,
        'scrim': 0.7,
        'media-plate': 0.8,
      });
    }
  });

  test("an app theme's media-plate leaves the high-contrast sets at the "
      "default's value", () {
    final themed = StratumThemeConfig.parse(
      base: StratumThemeSource(
        id: 'stratum-default',
        folder: 'packages/flutter_stratum_ui/assets/themes/default',
        yaml: text,
      ),
      layers: [
        StratumThemeSource(
          id: 'app',
          folder: 'themes/app',
          yaml: layerV211(
            'name: app\n'
            'opacity:\n'
            '  light: { media-plate: 0.7 }\n'
            '  dark: { media-plate: 0.7 }',
          ),
        ),
      ],
    );

    expect(themed.opacity['light']!['media-plate'], 0.7);
    expect(themed.opacity['highContrastLight']!['media-plate'], 0.8);
    expect(themed.opacity['highContrastDark']!['media-plate'], 0.8);
  });

  test('border, shadow, and blur read the Figma values, '
      'each shadow level ambient then contact', () {
    expect(config.border, {'sm': 0.5, 'md': 1.0, 'lg': 1.5});
    expect(config.blur, {
      '1': 4.0,
      '2': 8.0,
      '3': 16.0,
      '4': 24.0,
      '5': 40.0,
      '6': 80.0,
    });
    const contact = StratumShadowLayer(
      x: 0,
      y: 0,
      blur: 1,
      spread: 0,
      color: StratumSetLayerColor('shadow.primary'),
    );
    StratumShadowLayer ambient(double y, double blur) => StratumShadowLayer(
      x: 0,
      y: y,
      blur: blur,
      spread: 0,
      color: const StratumSetLayerColor('shadow.secondary'),
    );
    List<StratumShadowLayer> hoverBevel(int top, int bottom) => [
      StratumShadowLayer(
        x: 0,
        y: -2,
        blur: 0,
        spread: 0,
        color: StratumFixedLayerColor(top),
        inset: true,
      ),
      StratumShadowLayer(
        x: 0,
        y: 2,
        blur: 2,
        spread: 0,
        color: StratumFixedLayerColor(bottom),
        inset: true,
      ),
    ];
    StratumShadowLayer textLayer(double y, double blur, int argb) =>
        StratumShadowLayer(
          x: 0,
          y: y,
          blur: blur,
          spread: 0,
          color: StratumFixedLayerColor(argb),
        );
    expect(config.shadow, {
      '1': [ambient(1, 2), contact],
      '2': [ambient(4, 8), contact],
      '3': [ambient(8, 16), contact],
      '4': [ambient(12, 24), contact],
      '5': [ambient(24, 32), contact],
      '6': [ambient(40, 64), contact],
      'text': [textLayer(1, 1, 0x1F000000), textLayer(0, 1, 0x26000000)],
      'hover': hoverBevel(0x1A000000, 0x1AFFFFFF),
      'hover-light': hoverBevel(0x0A000000, 0x0FFFFFFF),
      'hover-destructive': hoverBevel(0x14FF0000, 0x33FFFFFF),
    });
  });

  test('the hover bevel levels draw the same in both color sets', () {
    final themes = StratumThemeSet.fromConfig(config);

    for (final level in [
      (StratumThemeData data) => data.shadow.hover,
      (StratumThemeData data) => data.shadow.hoverLight,
      (StratumThemeData data) => data.shadow.hoverDestructive,
    ]) {
      expect(level(themes.light), level(themes.dark!));
      expect(level(themes.light), hasLength(2));
      expect(level(themes.light), everyElement(isA<StratumInnerShadow>()));
    }
  });

  test('the system group reads auto icons, '
      'transparent bars, the Android scrim defaults, and the page '
      'background', () {
    SystemStyle look(Color appSwitcherColor) => SystemStyle(
      statusBarIcons: SystemBarIcons.auto,
      statusBarColor: const Color(0x00000000),
      statusBarContrast: false,
      navigationBarIcons: SystemBarIcons.auto,
      navigationBarColor: const Color(0x00000000),
      navigationBarDividerColor: const Color(0x00000000),
      navigationBarContrast: true,
      appSwitcherColor: appSwitcherColor,
    );
    final light = config.color.light['background.default.normal']!;
    final dark = config.color.dark['background.default.normal']!;

    expect(light, const Color(0xFFFFFFFF));
    expect(dark, const Color(0xFF101828));
    expect(config.system, {
      'light': look(light),
      'dark': look(dark),
      'highContrastLight': look(
        config.color.highContrastLight['background.default.normal']!,
      ),
      'highContrastDark': look(
        config.color.highContrastDark['background.default.normal']!,
      ),
    });
  });

  test('the focus group reads the Figma '
      'FocusBorder look in each set, from its own colors', () {
    StratumFocusTokens look(Map<String, Color> colors) => StratumFocusTokens(
      outsideColor: colors['border.subtle.blue']!,
      outsideWidth: 3,
      outsideGap: 2,
      insideColor: colors['border.default.normal']!,
      insideHoveredWidth: 3,
      insideFocusedWidth: 2,
    );

    expect(config.color.light['border.subtle.blue'], const Color(0xFF8EC5FF));
    expect(config.focus, {
      'light': look(config.color.light),
      'dark': look(config.color.dark),
      'highContrastLight': look(config.color.highContrastLight),
      'highContrastDark': look(config.color.highContrastDark),
    });
  });

  test('the default theme gives medium on all five window '
      'sizes', () {
    for (final size in WindowSize.values) {
      expect(config.defaultWidgetSize.valueFor(size), WidgetSize.medium);
    }
  });

  test('the default theme component group holds the default size, the '
      'disabled grayscale flag, and the four timing values alone', () {
    final component = (loadYaml(text) as YamlMap)['component'] as YamlMap;

    expect(component.keys, [
      'default-size',
      'disabled-grayscale',
      'skeleton',
      'indeterminate-progress-bar',
      'buffering-bar',
    ]);
    expect((component['skeleton'] as YamlMap).keys, [
      'shimmer-duration',
      'shimmer-band',
    ]);
    expect((component['indeterminate-progress-bar'] as YamlMap).keys, [
      'cycle',
    ]);
    expect((component['buffering-bar'] as YamlMap).keys, ['cycle']);
    expect(config.componentDurations, {
      'skeleton.shimmer-duration': const Duration(milliseconds: 1250),
      'indeterminate-progress-bar.cycle': const Duration(milliseconds: 1800),
      'buffering-bar.cycle': const Duration(milliseconds: 400),
    });
    expect(config.componentFractions, {'skeleton.shimmer-band': 0.8});
  });

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  test("the curve table equals the SDK's Curves constants", () {
    final source = File(
      '$flutterRoot/packages/flutter/lib/src/animation/curves.dart',
    ).readAsStringSync();
    final curves = source.substring(
      source.indexOf('abstract final class Curves'),
    );
    final names = RegExp(r'static const \w+ (\w+) =')
        .allMatches(curves)
        .map((match) => match[1]!)
        .toList();

    expect(names, hasLength(43));
    expect(StratumNamedCurve.names, names);
    expect(StratumCurveConvert.byName['easeInOutSine'], Curves.easeInOutSine);
    expect(StratumCurveConvert.byName['elasticInOut'], Curves.elasticInOut);
  }, skip: flutterRoot == null ? 'FLUTTER_ROOT is not set' : null);
}
