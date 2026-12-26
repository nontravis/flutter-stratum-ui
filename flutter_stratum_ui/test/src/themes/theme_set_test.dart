import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/behavior/scroll_behavior.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/shadow_layer.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../components/common/fakes/fake_stratum_theme.dart';
import 'config/theme_fixtures.dart';

/// An app theme over the package default: app colors, an app ramp, an
/// asset slot, and extensions.
const _ocean = r'''
$schema: stratum-theme/v2.0.0
name: Ocean
assets:
  loading: images/loading.json
palette:
  app:
    mint: { 500: "#00FF88", 600: "#00CC66" }
color:
  light:
    app: { mango: "#FFAA00", brand-accent: "#112233" }
  dark:
    app: { mango: "#AA7700", brand-accent: "#445566" }
extensions:
  promo: { enabled: true }
''';

StratumThemeSet _oceanSet() => StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: const StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: defaultThemeSource,
    ),
    layers: const [
      StratumThemeSource(id: 'ocean', folder: 'themes/ocean', yaml: _ocean),
    ],
  ),
);

/// Black at [alpha], as a built-in transparent step holds it.
Color _black(double alpha) =>
    Color.from(alpha: alpha, red: 0, green: 0, blue: 0);

void main() {
  group('StratumThemeSet.fromConfig', () {
    test('the package default gives four data, light, dark, light, dark', () {
      final set = defaultThemeSet;

      expect(
        [
          set.light.themeMode,
          set.dark?.themeMode,
          set.highContrastLight?.themeMode,
          set.highContrastDark?.themeMode,
        ],
        [ThemeMode.light, ThemeMode.dark, ThemeMode.light, ThemeMode.dark],
      );
    });

    test('each data reads its set through the generated classes', () {
      final set = defaultThemeSet;

      expect(set.light.color.brand.normal, const Color(0xFF2B7FFF));
      expect(set.dark!.color.brand.normal, const Color(0xFF155DFC));
      expect(
        set.light.color.state.hover,
        defaultThemeConfig.color.light['state.hover'],
      );
      expect(
        set.dark!.color.text.defaults.primary,
        defaultThemeConfig.color.dark['text.default.primary'],
      );
      expect(
        set.light.color.transparent.p3Inverse,
        defaultThemeConfig.color.light['transparent.3-inverse'],
      );
      expect(
        set.light.palette.brand.c500,
        defaultThemeConfig.palette['brand.500'],
      );
      expect(set.light.transparent.black.p3, _black(0.03));
    });

    test('the default text.default.secondary holds black at alpha 0.5', () {
      final color = defaultThemeConfig.color.light['text.default.secondary']!;

      expect(color.a, 0.5);
      expect([color.r, color.g, color.b], [0.0, 0.0, 0.0]);
      expect(defaultThemeSet.light.color.text.defaults.secondary, color);
    });

    group('the built-in transparent steps hold alpha N / 100 exactly', () {
      const tokens = StratumTransparentTokens.builtIn;
      final steps = [
        (1, tokens.black.p1, tokens.white.p1),
        (25, tokens.black.p25, tokens.white.p25),
        (50, tokens.black.p50, tokens.white.p50),
        (90, tokens.black.p90, tokens.white.p90),
      ];
      for (final (step, black, white) in steps) {
        test('p$step', () {
          expect(black.a, step / 100);
          expect([black.r, black.g, black.b], [0.0, 0.0, 0.0]);
          expect(white.a, step / 100);
          expect([white.r, white.g, white.b], [1.0, 1.0, 1.0]);
        });
      }
    });

    test('the high-contrast overlays keep the light and dark colors '
        'beyond the focus ring', () {
      final set = defaultThemeSet;
      final pairs = [
        (set.light, set.highContrastLight!),
        (set.dark!, set.highContrastDark!),
      ];

      for (final (base, contrast) in pairs) {
        expect(contrast.color.brand.normal, base.color.brand.normal);
        expect(
          contrast.color.text.defaults.primary,
          base.color.text.defaults.primary,
        );
        expect(
          contrast.color.background.defaults.normal,
          base.color.background.defaults.normal,
        );
      }
    });

    test('the four data share every group but the colors', () {
      final set = defaultThemeSet;
      final all = [
        set.light,
        set.dark!,
        set.highContrastLight!,
        set.highContrastDark!,
      ];

      for (final data in all.skip(1)) {
        expect(data.palette, same(set.light.palette));
        // freezed wraps a Map field in a fresh `EqualUnmodifiableMapView` per
        // getter read, so `same()` never holds; the view's `==` compares the
        // wrapped map by identity, so this still proves the shared map.
        expect(
          data.space == set.light.space,
          isTrue,
          reason: 'space should wrap the one shared config map',
        );
        expect(
          data.appPalettes == set.light.appPalettes,
          isTrue,
          reason: 'appPalettes should wrap the one shared config map',
        );
        expect(data.animation, same(set.light.animation));
        expect(data.typography, same(set.light.typography));
        expect(data.border, same(set.light.border));
        expect(data.blur, same(set.light.blur));
      }
      expect(set.light.animation, StratumAnimation.packageDefault);
      expect(set.light.opacity.disabled, 0.5);
      expect(set.light.opacity.scrim, 0.5);
    });

    test('each data reads the opacity set of its own mode: 0.5 in light and '
        'dark, and a scrim of 0.7 in both high-contrast sets', () {
      final set = defaultThemeSet;

      for (final data in [set.light, set.dark!]) {
        expect(data.opacity.disabled, 0.5);
        expect(data.opacity.scrim, 0.5);
      }
      for (final contrast in [set.highContrastLight!, set.highContrastDark!]) {
        expect(contrast.opacity.disabled, 0.5);
        expect(contrast.opacity.scrim, 0.7);
      }
    });

    test('an app set changes the matching data only, and a high-contrast set '
        'takes what it leaves out from its base set', () {
      final set = StratumThemeSet.fromConfig(
        StratumThemeConfig.parse(
          base: const StratumThemeSource(
            id: 'stratum-default',
            folder: 'packages/flutter_stratum_ui/assets/themes/default',
            yaml: defaultThemeSource,
          ),
          layers: const [
            StratumThemeSource(
              id: 'veil',
              folder: 'themes/veil',
              yaml:
                  '\$schema: stratum-theme/v2.9.0\n'
                  'opacity:\n'
                  '  dark:\n'
                  '    disabled: 0.8\n'
                  '    scrim: 0.9\n',
            ),
          ],
        ),
      );

      expect(set.dark!.opacity.disabled, 0.8);
      expect(set.dark!.opacity.scrim, 0.9);
      expect(set.highContrastDark!.opacity.disabled, 0.8);
      expect(set.highContrastDark!.opacity.scrim, 0.7);
      expect(set.light.opacity.disabled, 0.5);
      expect(set.light.opacity.scrim, 0.5);
      expect(set.highContrastLight!.opacity.disabled, 0.5);
      expect(set.highContrastLight!.opacity.scrim, 0.7);
    });

    test('each data reads the plate opacity of its own mode', () {
      final set = defaultThemeSet;

      expect(
        [
          set.light.opacity.mediaPlate,
          set.dark!.opacity.mediaPlate,
          set.highContrastLight!.opacity.mediaPlate,
          set.highContrastDark!.opacity.mediaPlate,
        ],
        [0.6, 0.6, 0.8, 0.8],
      );
    });

    test("an app theme's plate opacity reaches its base set and leaves the "
        'high-contrast one', () {
      final set = StratumThemeSet.fromConfig(
        StratumThemeConfig.parse(
          base: const StratumThemeSource(
            id: 'stratum-default',
            folder: 'packages/flutter_stratum_ui/assets/themes/default',
            yaml: defaultThemeSource,
          ),
          layers: [
            StratumThemeSource(
              id: 'plate',
              folder: 'themes/plate',
              yaml: layerV211(
                'opacity:\n'
                '  light: { media-plate: 0.7 }\n'
                '  dark: { media-plate: 0.9 }',
              ),
            ),
          ],
        ),
      );

      expect(set.light.opacity.mediaPlate, 0.7);
      expect(set.dark!.opacity.mediaPlate, 0.9);
      expect(set.highContrastLight!.opacity.mediaPlate, 0.8);
      expect(set.highContrastDark!.opacity.mediaPlate, 0.8);
    });

    test('app colors per set, app ramps shared, extensions, assets', () {
      final set = _oceanSet();

      expect(set.light.appColors, {
        'mango': const Color(0xFFFFAA00),
        'brand-accent': const Color(0xFF112233),
      });
      expect(set.dark!.appColor('mango'), const Color(0xFFAA7700));
      expect(set.highContrastDark!.appColor('mango'), const Color(0xFFAA7700));
      expect(set.light.appPalettes, {
        'mint': {
          '500': const Color(0xFF00FF88),
          '600': const Color(0xFF00CC66),
        },
      });
      expect(set.light.extensions, {
        'promo': {'enabled': true},
      });
      expect(
        set.light.assets.loading,
        const StratumThemeAsset(
          kind: StratumAssetKind.lottie,
          path: 'themes/ocean/images/loading.json',
        ),
      );
      expect(set.light.assets.splashScreen, isNull);
      expect(defaultThemeSet.light.extensions, isEmpty);
      expect(defaultThemeSet.light.assets.loading, isNull);
    });

    test('a pair slot gives its light file to both light data and its dark '
        'file to both dark data', () {
      const lightFile = StratumThemeAsset(
        kind: StratumAssetKind.svg,
        path: 'x/logo-light.svg',
      );
      const darkFile = StratumThemeAsset(
        kind: StratumAssetKind.image,
        path: 'x/logo-dark.png',
      );
      final config = StratumThemeConfig.parse(
        base: const StratumThemeSource(
          id: 'stratum-default',
          folder: 'packages/flutter_stratum_ui/assets/themes/default',
          yaml: defaultThemeSource,
        ),
        layers: const [
          StratumThemeSource(id: 'ocean', folder: 'themes/ocean', yaml: _ocean),
        ],
      );

      final set = StratumThemeSet.fromConfig(
        config.copyWith(
          assets: {
            ...config.assets,
            'logo': const StratumThemeAssetSlot.pair(
              light: lightFile,
              dark: darkFile,
            ),
          },
        ),
      );

      expect(set.light.assets.logo, lightFile);
      expect(set.highContrastLight!.assets.logo, lightFile);
      expect(set.dark!.assets.logo, darkFile);
      expect(set.highContrastDark!.assets.logo, darkFile);
    });

    test('the default light data has the medium widget size, no splash, '
        'and clamping physics', () {
      final set = defaultThemeSet;
      final light = set.light;

      expect(
        light.defaultWidgetSize,
        const StratumByWindowSize.all(WidgetSize.medium),
      );
      expect(light.splashFactory, same(NoSplash.splashFactory));
      expect(light.scrollBehavior, isA<StratumScrollBehavior>());
      expect(light.physics, isA<ClampingScrollPhysics>());
      expect(light.transparent, same(StratumTransparentTokens.builtIn));
    });

    test('each data carries the system set of its own mode, '
        'with no bar mode, rotation lock, or label', () {
      final set = defaultThemeSet;
      final system = defaultThemeConfig.system;

      expect(set.light.systemStyle, system['light']);
      expect(set.dark!.systemStyle, system['dark']);
      expect(set.highContrastLight!.systemStyle, system['highContrastLight']);
      expect(set.highContrastDark!.systemStyle, system['highContrastDark']);
      expect(
        set.dark!.systemStyle.appSwitcherColor,
        set.dark!.color.background.defaults.normal,
      );
      for (final data in [set.light, set.dark!]) {
        expect(data.systemStyle.barMode, isNull);
        expect(data.systemStyle.orientations, isNull);
        expect(data.systemStyle.appSwitcherLabel, isNull);
      }
    });

    test('an app theme that sets one high-contrast system '
        'key changes that data only', () {
      final set = StratumThemeSet.fromConfig(
        StratumThemeConfig.parse(
          base: const StratumThemeSource(
            id: 'stratum-default',
            folder: 'packages/flutter_stratum_ui/assets/themes/default',
            yaml: defaultThemeSource,
          ),
          layers: const [
            StratumThemeSource(
              id: 'bars',
              folder: 'themes/bars',
              yaml:
                  '\$schema: stratum-theme/v2.0.0\n'
                  'system:\n'
                  '  highContrastDark:\n'
                  '    statusBarIcons: light\n',
            ),
          ],
        ),
      );

      expect(
        set.highContrastDark!.systemStyle.statusBarIcons,
        SystemBarIcons.light,
      );
      expect(set.dark!.systemStyle.statusBarIcons, SystemBarIcons.auto);
    });

    test('a config with no system set throws an ArgumentError naming '
        'it', () {
      final config = defaultThemeConfig.copyWith(system: const {});

      expect(
        () => StratumThemeSet.fromConfig(config),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.invalidValue,
            'invalidValue',
            'system.light',
          ),
        ),
      );
    });

    test('each data takes the '
        'focus set of its own name', () {
      final set = defaultThemeSet;

      for (final (name, data) in [
        ('light', set.light),
        ('dark', set.dark!),
        ('highContrastLight', set.highContrastLight!),
        ('highContrastDark', set.highContrastDark!),
      ]) {
        expect(data.focus, defaultThemeConfig.focus[name], reason: name);
        expect(
          data.focus.outsideColor,
          isSameColorAs(data.color.border.subtle.blue),
          reason: name,
        );
      }
    });

    test('a config with no focus set throws an '
        'ArgumentError naming it', () {
      final config = defaultThemeConfig.copyWith(focus: const {});

      expect(
        () => StratumThemeSet.fromConfig(config),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.invalidValue,
            'invalidValue',
            'focus.light',
          ),
        ),
      );
    });

    test('a config over a small base throws an ArgumentError naming the '
        'first path the generated classes need', () {
      final config = StratumThemeConfig.parse(base: sources(const []).single);

      expect(
        () => StratumThemeSet.fromConfig(config),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.invalidValue,
            'invalidValue',
            'background.color.blue',
          ),
        ),
      );
    });

    test('an app theme that sets opacity.disabled to '
        '0.3 gives every data 0.3', () {
      final set = StratumThemeSet.fromConfig(
        StratumThemeConfig.parse(
          base: const StratumThemeSource(
            id: 'stratum-default',
            folder: 'packages/flutter_stratum_ui/assets/themes/default',
            yaml: defaultThemeSource,
          ),
          layers: const [
            StratumThemeSource(
              id: 'dim',
              folder: 'themes/dim',
              yaml:
                  '\$schema: stratum-theme/v2.0.0\n'
                  'opacity:\n'
                  '  disabled: 0.3\n',
            ),
          ],
        ),
      );

      expect(set.light.opacity.disabled, 0.3);
      expect(set.dark!.opacity.disabled, 0.3);
      expect(set.highContrastDark!.opacity.disabled, 0.3);
    });

    test('an app theme that leaves opacity out gives '
        '0.5', () {
      expect(_oceanSet().light.opacity.disabled, 0.5);
    });

    StratumThemeSet graySet(List<String> bodies) => StratumThemeSet.fromConfig(
      StratumThemeConfig.parse(
        base: const StratumThemeSource(
          id: 'stratum-default',
          folder: 'packages/flutter_stratum_ui/assets/themes/default',
          yaml: defaultThemeSource,
        ),
        layers: [
          for (final (index, body) in bodies.indexed)
            StratumThemeSource(
              id: 'gray$index',
              folder: 'themes/gray$index',
              yaml: layerV26(body),
            ),
        ],
      ),
    );

    test('an app theme that sets component.disabled-grayscale to true gives '
        'every data true', () {
      final set = graySet(['component:\n  disabled-grayscale: true']);

      expect(set.light.disabledGrayscale, isTrue);
      expect(set.dark!.disabledGrayscale, isTrue);
      expect(set.highContrastLight!.disabledGrayscale, isTrue);
      expect(set.highContrastDark!.disabledGrayscale, isTrue);
    });

    test('an app theme that leaves component.disabled-grayscale out gives '
        'false', () {
      expect(_oceanSet().light.disabledGrayscale, isFalse);
    });

    test('a later layer sets component.disabled-grayscale over the default '
        'and over an earlier layer', () {
      final later = graySet([
        'component:\n  default-size: small',
        'component:\n  disabled-grayscale: true',
      ]);
      expect(later.light.disabledGrayscale, isTrue);

      final back = graySet([
        'component:\n  disabled-grayscale: true',
        'component:\n  disabled-grayscale: false',
      ]);
      expect(back.light.disabledGrayscale, isFalse);
    });

    test('border, shadow, and blur come from the theme file at '
        'the Figma values', () {
      final light = defaultThemeSet.light;
      final levels = [
        light.shadow.level1,
        light.shadow.level2,
        light.shadow.level3,
        light.shadow.level4,
        light.shadow.level5,
        light.shadow.level6,
      ];
      const ambient = [
        (1.0, 1.0),
        (4.0, 4.0),
        (8.0, 8.0),
        (12.0, 12.0),
        (24.0, 16.0),
        (40.0, 32.0),
      ];

      expect(
        [light.border.sm, light.border.md, light.border.lg],
        [0.5, 1, 1.5],
      );
      expect(
        [
          light.blur.level1,
          light.blur.level2,
          light.blur.level3,
          light.blur.level4,
          light.blur.level5,
          light.blur.level6,
        ],
        [
          for (final sigma in [2.0, 4.0, 8.0, 12.0, 20.0, 40.0])
            ImageBlurFilter(sigmaX: sigma, sigmaY: sigma),
        ],
      );
      for (final (index, layers) in levels.indexed) {
        final (y, sigma) = ambient[index];
        final reason = 'level${index + 1}';
        expect(layers, hasLength(2), reason: reason);
        expect(layers[0].offset, Offset(0, y), reason: reason);
        expect(layers[0].spreadRadius, 0, reason: reason);
        expect(layers[0].blurSigma, sigma, reason: reason);
        expect(layers[1].offset, Offset.zero, reason: reason);
        expect(layers[1].blurSigma, 0.5, reason: reason);
      }
    });

    test('each data colors its shadows from its own set', () {
      final set = defaultThemeSet;
      List<Color> colorsOf(StratumThemeData data) => [
        for (final shadow in data.shadow.level2) shadow.color,
      ];

      expect(colorsOf(set.light), [_black(0.08), _black(0.15)]);
      expect(colorsOf(set.dark!), [_black(0.30), _black(0.45)]);
      expect(colorsOf(set.highContrastLight!), colorsOf(set.light));
      expect(colorsOf(set.highContrastDark!), colorsOf(set.dark!));
    });

    test('a high-contrast overlay of color.<set>.shadow reaches '
        "that set's shadows only", () {
      final set = StratumThemeSet.fromConfig(
        StratumThemeConfig.parse(
          base: const StratumThemeSource(
            id: 'stratum-default',
            folder: 'packages/flutter_stratum_ui/assets/themes/default',
            yaml: defaultThemeSource,
          ),
          layers: const [
            StratumThemeSource(
              id: 'contrast',
              folder: 'themes/contrast',
              yaml:
                  '\$schema: stratum-theme/v2.0.0\n'
                  'color:\n'
                  '  highContrastDark:\n'
                  '    shadow:\n'
                  '      primary: "#FF0000"\n',
            ),
          ],
        ),
      );

      expect(
        set.highContrastDark!.shadow.level1[1].color,
        const Color(0xFFFF0000),
      );
      expect(set.highContrastDark!.shadow.level1[0].color, _black(0.30));
      expect(set.dark!.shadow.level1[1].color, _black(0.45));
    });

    test('an app theme that sets a level to '
        '[] gives that level no shadow', () {
      final set = StratumThemeSet.fromConfig(
        StratumThemeConfig.parse(
          base: const StratumThemeSource(
            id: 'stratum-default',
            folder: 'packages/flutter_stratum_ui/assets/themes/default',
            yaml: defaultThemeSource,
          ),
          layers: const [
            StratumThemeSource(
              id: 'flat',
              folder: 'themes/flat',
              yaml: '\$schema: stratum-theme/v2.0.0\nshadow:\n  "3": []\n',
            ),
          ],
        ),
      );

      expect(set.light.shadow.level3, isEmpty);
      expect(set.light.shadow.level2, hasLength(2));
    });

    test('a hand-built config whose layer names a color its set '
        'lacks throws an ArgumentError naming the path', () {
      final config = defaultThemeConfig.copyWith(
        shadow: {
          ...defaultThemeConfig.shadow,
          '1': const [
            StratumShadowLayer(
              x: 0,
              y: 1,
              blur: 2,
              spread: 0,
              color: StratumSetLayerColor('shadow.tertiary'),
            ),
          ],
        },
      );

      expect(
        () => StratumThemeSet.fromConfig(config),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.invalidValue,
            'invalidValue',
            'shadow.tertiary',
          ),
        ),
      );
    });
  });

  group('StratumThemeSet.pick', () {
    final light = fakeTheme;
    final dark = fakeTheme.copyWith(themeMode: ThemeMode.dark);
    final contrastLight = fakeTheme.copyWith();
    final contrastDark = dark.copyWith();

    List<StratumThemeData> picks(StratumThemeSet set) => [
      set.pick(dark: false, highContrast: false),
      set.pick(dark: true, highContrast: false),
      set.pick(dark: false, highContrast: true),
      set.pick(dark: true, highContrast: true),
    ];

    test('a full set picks each member', () {
      final set = StratumThemeSet(
        light: light,
        dark: dark,
        highContrastLight: contrastLight,
        highContrastDark: contrastDark,
      );

      expect(picks(set), [light, dark, contrastLight, contrastDark]);
    });

    test('pick falls back for every missing member', () {
      expect(picks(StratumThemeSet(light: light)), [
        light,
        light,
        light,
        light,
      ]);
      expect(picks(StratumThemeSet(light: light, dark: dark)), [
        light,
        dark,
        light,
        dark,
      ]);
      expect(
        picks(StratumThemeSet(light: light, highContrastDark: contrastDark)),
        [light, light, light, contrastDark],
      );
    });
  });

  test('two sets compare their four data by value', () {
    final light = fakeTheme;

    expect(StratumThemeSet(light: light), StratumThemeSet(light: light));
    expect(
      StratumThemeSet(light: light).hashCode,
      StratumThemeSet(light: light).hashCode,
    );
    expect(
      StratumThemeSet(light: light),
      StratumThemeSet(light: light.copyWith()),
    );
    expect(
      StratumThemeSet(light: light),
      isNot(
        StratumThemeSet(
          light: light.copyWith(physics: const BouncingScrollPhysics()),
        ),
      ),
    );
    expect(StratumThemeSet(light: light).copyWith(dark: light).dark, light);
  });

  test('two parses of one config differ, since the token '
      'groups compare by identity', () {
    expect(
      StratumThemeSet.fromConfig(defaultThemeConfig),
      isNot(StratumThemeSet.fromConfig(defaultThemeConfig)),
    );
  });
}
