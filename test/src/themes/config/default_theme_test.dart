import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_by_window_size.dart';
import 'package:flutter_test/flutter_test.dart';

import 'theme_fixtures.dart';

/// The WCAG 1.4.11 contrast ratio between [a] and [b].
double _contrast(Color a, Color b) {
  final luminanceA = a.computeLuminance();
  final luminanceB = b.computeLuminance();
  return (math.max(luminanceA, luminanceB) + 0.05) /
      (math.min(luminanceA, luminanceB) + 0.05);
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

const WidgetSize _small = WidgetSize.small;
const WidgetSize _medium = WidgetSize.medium;
const WidgetSize _large = WidgetSize.large;
const WidgetSize _huge = WidgetSize.huge;

/// The ladders of the badge, counter, tag, status dot, status indicator, and
/// badge close button, each holding only the steps its Figma set draws.
const _chipLadders = <String, Map<WidgetSize, double>>{
  'badge.height': {_small: 16, _medium: 20, _large: 24, _huge: 28},
  'badge.padding-x': {_small: 2, _medium: 2, _large: 4, _huge: 6},
  'badge.padding-y': {_small: 0, _medium: 2, _large: 0, _huge: 2},
  'badge.label-padding': {_small: 2, _medium: 4, _large: 4, _huge: 4},
  'badge.gap': {_small: 2, _medium: 0, _large: 0, _huge: 0},
  'badge.ghost-icon-space': {_small: 2, _medium: 4, _large: 4, _huge: 4},
  'badge.icon': {_small: 16, _medium: 16, _large: 20, _huge: 20},
  'badge.label-size': {_small: 12, _medium: 12, _large: 14, _huge: 16},
  'badge.radius': {_small: 6, _medium: 6, _large: 8, _huge: 8},
  'counter.height': {_small: 16, _medium: 20, _large: 24},
  'counter.padding-x': {_small: 4, _medium: 6, _large: 8},
  'counter.padding-y': {_small: 0, _medium: 2, _large: 0},
  'counter.label-size': {_small: 12, _medium: 12, _large: 14},
  'tag.height': {_small: 16, _medium: 24, _large: 32},
  'tag.padding-start': {_small: 0, _medium: 4, _large: 4},
  'tag.padding-end': {_small: 4, _medium: 4, _large: 8},
  'tag.padding-y': {_small: 0, _medium: 0, _large: 4},
  'tag.gap': {_small: 0, _medium: 4, _large: 0},
  'tag.inner-gap': {_small: 0, _medium: 0, _large: -4},
  'tag.label-padding-start': {_small: 4, _medium: 4, _large: 8},
  'tag.label-padding-end': {_small: 0, _medium: 4, _large: 4},
  'tag.icon-padding-start': {_small: 4, _medium: 0, _large: 4},
  'tag.icon': {_small: 16, _medium: 16, _large: 24},
  'tag.avatar': {_small: 16, _medium: 16, _large: 24},
  'tag.label-size': {_small: 12, _medium: 14, _large: 14},
  'tag.close-box': {_small: 16, _medium: 20, _large: 24},
  'tag.close-padding-start': {_small: 0, _medium: 0, _large: 4},
  'tag.close-padding-end': {_small: 0, _medium: 4, _large: 4},
  'status-dot.side': {_medium: 8},
  'status-indicator.height': {_small: 16, _medium: 24, _large: 32},
  'status-indicator.padding-x': {_small: 4, _medium: 8, _large: 12},
  'status-indicator.padding-y': {_small: 0, _medium: 0, _large: 4},
  'status-indicator.gap': {_small: 4, _medium: 6, _large: 8},
  'status-indicator.label-size': {_small: 12, _medium: 14, _large: 14},
  'badge-close-button.glyph': {_small: 7, _medium: 7, _large: 7, _huge: 7},
  'badge-close-button.box': {_small: 16, _medium: 16, _large: 16, _huge: 16},
  'badge-close-button.target': {_small: 24, _medium: 24, _large: 24, _huge: 24},
};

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
    expect(config.color.light, hasLength(298));
    expect(config.color.dark, hasLength(298));
    expect(config.color.highContrastLight, hasLength(298));
    expect(config.color.highContrastDark, hasLength(298));
    expect(config.palette, hasLength(27 * 11));
    expect(config.radius, hasLength(18));
    expect(
      config.radius['sheet'],
      const StratumByWindowSize.all(StratumDimension.fixed(40)),
    );
  });

  test('the default theme declares v2.4.0, an empty illustrations.files, and '
      'the three roles', () {
    const declared = 'stratum-theme/v2.4.0';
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
      'icon.default.tertiary-hover': 'icon.default.tertiary-hover',
      'icon.default.tertiary-pressed': 'icon.default.tertiary-pressed',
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

  test('page-space is 16, 16, 16, 32, 32 and page-space-half '
      '8, 8, 8, 16, 16 from watch to big desktop', () {
    expect(bySize(config.space, 'page-space'), fixed([16, 16, 16, 32, 32]));
    expect(bySize(config.space, 'page-space-half'), fixed([8, 8, 8, 16, 16]));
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

  test('space holds 25 tokens and layouts 10, with '
      'overlay-drawer-width 400, 400, 400, 400, 450, left-pane-width 260, '
      '260, 260, 260, 280, and right-pane-width 320, 320, 320, 320, 380', () {
    expect(config.space, hasLength(25));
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

  test('the high-contrast sets equal light and dark save the focus ring '
      'token', () {
    const ring = 'border.subtle.blue';

    expect(
      Map.of(config.color.highContrastLight)..remove(ring),
      Map.of(config.color.light)..remove(ring),
    );
    expect(
      Map.of(config.color.highContrastDark)..remove(ring),
      Map.of(config.color.dark)..remove(ring),
    );
    expect(config.color.highContrastLight[ring], config.palette['blue.600']);
    expect(config.color.highContrastDark[ring], config.palette['blue.400']);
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

  test('the raw yaml gives each color set 298 leaves, each an alias or a '
      'quoted hex color', () {
    final color = (loadYaml(text) as YamlMap)['color'] as YamlMap;

    for (final set in ['light', 'dark']) {
      final leaves = <Object?>[];
      _collectLeaves(color[set], leaves);

      expect(leaves, hasLength(298), reason: 'color.$set');
      expect(leaves, everyElement(matches(_aliasOrHex)), reason: 'color.$set');
    }
  });

  test('the animation group reads its durations, curves, and transitions', () {
    expect(
      config.animation,
      const StratumAnimationConfig(
        durations: {
          'micro': Duration(milliseconds: 30),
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

  test('the opacity group reads disabled and scrim 0.5', () {
    expect(config.opacity, {'disabled': 0.5, 'scrim': 0.5});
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
    });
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

  test('the default theme holds the caret, spinner, progress-bar, chip, '
      'shortcut, shortcut group, large shortcut, and avatar ladders with the '
      'steps '
      'their Figma sets draw', () {
    expect(config.ladders.keys, [
      'caret.side',
      'spinner.side',
      'spinner.stroke',
      'spinner.inset',
      'spinner.pie-outline',
      'spinner.pie-segment',
      'spinner.glyph',
      'spinner.label-gap',
      'icon-button.side',
      'icon-button.glyph-side',
      'icon-button.padding',
      'icon-button.radius',
      'media.icon-size',
      'media.gap',
      'media.close-inset',
      'progress-bar.thickness',
      'progress-bar.radius',
      ..._chipLadders.keys,
      'shortcut.side',
      'shortcut.glyph',
      'shortcut.depth',
      'shortcut.radius',
      'shortcut.inset',
      'shortcut-group.gap',
      'large-shortcut.depth',
      'large-shortcut.height',
      'large-shortcut.character-size',
      'large-shortcut.shift-min-width',
      'large-shortcut.control-min-width',
      'large-shortcut.option-min-width',
      'large-shortcut.command-min-width',
      'avatar.side',
      'avatar.radius',
      'avatar.initials-size',
      'avatar.icon',
      'avatar.status-dot',
      'avatar.cut-out',
      'avatar.ring-gap',
      'avatar.ring-width',
      'avatar.ring-radius',
      'avatar.circle-dot-inset',
      'avatar.circle-badge-inset',
    ]);
    expect(config.ladders['media.icon-size'], {WidgetSize.medium: 32});
    expect(config.ladders['media.gap'], {WidgetSize.medium: 4});
    expect(config.ladders['media.close-inset'], {WidgetSize.medium: 8});
    expect(config.ladders['caret.side'], {
      WidgetSize.extraTiny: 8,
      WidgetSize.tiny: 10,
      WidgetSize.small: 14,
      WidgetSize.medium: 16,
      WidgetSize.large: 20,
      WidgetSize.huge: 24,
      WidgetSize.extraHuge: 32,
    });
    expect(config.ladders['spinner.side'], {
      WidgetSize.extraTiny: 8,
      WidgetSize.tiny: 16,
      WidgetSize.small: 24,
      WidgetSize.medium: 40,
      WidgetSize.large: 48,
      WidgetSize.extraHuge: 96,
    });
    const spinnerSteps = [
      WidgetSize.extraTiny,
      WidgetSize.tiny,
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
      WidgetSize.extraHuge,
    ];
    const spinnerLadders = {
      'spinner.stroke': [1.0, 2.0, 2.0, 3.0, 4.0, 5.0],
      'spinner.inset': [0.0, 2.0, 4.0, 4.0, 4.0, 4.0],
      'spinner.pie-outline': [1.0, 1.0, 1.0, 2.0, 2.0, 3.0],
      'spinner.pie-segment': [6.0, 8.0, 12.0, 24.0, 32.0, 76.0],
      'spinner.glyph': [8.0, 16.0, 24.0, 20.0, 24.0, 24.0],
      'spinner.label-gap': [4.0, 0.0, 0.0, 0.0, 2.0, 4.0],
    };
    for (final MapEntry(:key, :value) in spinnerLadders.entries) {
      expect(config.ladders[key], {
        for (final (index, step) in spinnerSteps.indexed) step: value[index],
      }, reason: key);
    }
    const iconButtonSteps = [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
      WidgetSize.extraHuge,
    ];
    const iconButtonLadders = {
      'icon-button.side': [32.0, 40.0, 48.0, 56.0],
      'icon-button.glyph-side': [16.0, 20.0, 24.0, 28.0],
      'icon-button.padding': [8.0, 10.0, 12.0, 14.0],
      'icon-button.radius': [8.0, 10.0, 10.0, 10.0],
    };
    for (final MapEntry(:key, :value) in iconButtonLadders.entries) {
      expect(config.ladders[key], {
        for (final (index, step) in iconButtonSteps.indexed) step: value[index],
      }, reason: key);
    }
    expect(config.fontLadders.keys, ['text-skeleton.row-height']);
    expect(config.componentDurations, {
      'skeleton.shimmer-duration': const Duration(milliseconds: 1250),
      'indeterminate-progress-bar.cycle': const Duration(milliseconds: 1800),
      'buffering-bar.cycle': const Duration(milliseconds: 400),
    });
    expect(config.componentFractions, {'skeleton.shimmer-band': 0.8});
    expect(config.fontLadders['text-skeleton.row-height'], {
      FontSize.s10: 16,
      FontSize.s12: 16,
      FontSize.s14: 24,
      FontSize.s16: 24,
      FontSize.s18: 28,
      FontSize.s20: 34,
      FontSize.s24: 48,
      FontSize.s36: 48,
      FontSize.s56: 72,
    });
    expect(config.ladders['progress-bar.thickness'], {
      WidgetSize.small: 2,
      WidgetSize.medium: 8,
      WidgetSize.large: 24,
    });
    expect(config.ladders['progress-bar.radius'], {
      WidgetSize.small: 0,
      WidgetSize.medium: 6,
      WidgetSize.large: 8,
    });
    const shortcutLadders = {
      'shortcut.side': [14.0, 18.0, 22.0],
      'shortcut.glyph': [12.0, 14.0, 16.0],
      'shortcut.depth': [2.0, 2.0, 2.0],
      'shortcut.radius': [6.0, 6.0, 8.0],
      'shortcut.inset': [2.0, 3.0, 4.0],
      'shortcut-group.gap': [2.0, 3.0, 4.0],
    };
    for (final MapEntry(:key, :value) in shortcutLadders.entries) {
      expect(config.ladders[key], {
        WidgetSize.small: value[0],
        WidgetSize.medium: value[1],
        WidgetSize.large: value[2],
      }, reason: key);
    }
    const largeShortcutLadders = {
      'large-shortcut.depth': 4.0,
      'large-shortcut.height': 48.0,
      'large-shortcut.character-size': 24.0,
      'large-shortcut.shift-min-width': 104.0,
      'large-shortcut.control-min-width': 58.0,
      'large-shortcut.option-min-width': 58.0,
      'large-shortcut.command-min-width': 80.0,
    };
    for (final MapEntry(:key, :value) in largeShortcutLadders.entries) {
      expect(config.ladders[key], {WidgetSize.medium: value}, reason: key);
    }
  });

  test('the default theme holds the badge, counter, tag, status, and close '
      'button ladders with only the steps their Figma sets draw', () {
    for (final MapEntry(:key, :value) in _chipLadders.entries) {
      expect(config.ladders[key], value, reason: key);
    }
  });

  test('the default theme holds the avatar ladders for the six sizes the '
      'Figma sets draw', () {
    const tiny = WidgetSize.tiny;
    const extraHuge = WidgetSize.extraHuge;
    const avatarLadders = <String, Map<WidgetSize, double>>{
      'avatar.side': {
        tiny: 16,
        _small: 24,
        _medium: 32,
        _large: 48,
        _huge: 64,
        extraHuge: 96,
      },
      'avatar.radius': {
        tiny: 6,
        _small: 8,
        _medium: 10,
        _large: 10,
        _huge: 10,
        extraHuge: 10,
      },
      'avatar.initials-size': {
        tiny: 10,
        _small: 10,
        _medium: 14,
        _large: 18,
        _huge: 24,
        extraHuge: 36,
      },
      'avatar.icon': {
        tiny: 10,
        _small: 12,
        _medium: 16,
        _large: 24,
        _huge: 32,
        extraHuge: 48,
      },
      'avatar.status-dot': {
        tiny: 4,
        _small: 6,
        _medium: 8,
        _large: 12,
        _huge: 12,
        extraHuge: 12,
      },
      'avatar.cut-out': {
        tiny: 2,
        _small: 2,
        _medium: 2,
        _large: 2,
        _huge: 2,
        extraHuge: 2,
      },
      'avatar.ring-gap': {
        tiny: 1,
        _small: 1,
        _medium: 2,
        _large: 2,
        _huge: 2,
        extraHuge: 2,
      },
      'avatar.ring-width': {
        tiny: 1,
        _small: 1,
        _medium: 1,
        _large: 2,
        _huge: 2,
        extraHuge: 2,
      },
      'avatar.ring-radius': {
        tiny: 8,
        _small: 10,
        _medium: 12,
        _large: 12,
        _huge: 12,
        extraHuge: 12,
      },
      'avatar.circle-dot-inset': {
        tiny: 0,
        _small: 1,
        _medium: 1,
        _large: 1,
        _huge: 3,
        extraHuge: 8,
      },
      'avatar.circle-badge-inset': {
        tiny: 0,
        _small: 1,
        _medium: 1,
        _large: -1,
        _huge: 1,
        extraHuge: 6,
      },
    };
    for (final MapEntry(:key, :value) in avatarLadders.entries) {
      expect(config.ladders[key], value, reason: key);
    }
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
