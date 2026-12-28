import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/font_data.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../components/common/fakes/default_theme_yaml.g.dart';
import 'theme_fixtures.dart';

/// [StratumThemeConfig.parse] of the base fixture or [base] under [layers].
StratumThemeConfig _parse(List<String> layers, {String base = baseYaml}) {
  final all = sources(layers, base: base);
  return StratumThemeConfig.parse(base: all.first, layers: all.sublist(1));
}

/// The text of the exception [_parse] throws for [layers].
String _report(List<String> layers, {String base = baseYaml}) {
  try {
    _parse(layers, base: base);
  } on StratumThemeFormatException catch (exception) {
    return '$exception';
  }
  return 'no exception';
}

/// The app theme `ocean`, which holds five problems.
const _ocean = r'''
$schema: stratum-theme/v2.0.0
name: Ocean
spcae:
  md: 12
space:
  md: { mobile: 12, laptop: 20 }
color:
  light:
    brand:
      normal: "#3B82F"
      hover: "{palette.brand.555}"
    app:
      mango: "{palette.app.mango.500}"
palette:
  app:
    mango:
      500: "#FFAA00"
''';

StratumThemeSource _oceanSource(String yaml) =>
    StratumThemeSource(id: 'ocean', folder: 'themes/ocean', yaml: yaml);

void main() {
  group('StratumThemeConfig.parse reports', () {
    test('five problems across the stages, text and order exactly', () {
      expect(
        () => StratumThemeConfig.parse(
          base: sources(const []).single,
          layers: [_oceanSource(_ocean)],
        ),
        throwsA(
          isA<StratumThemeFormatException>().having(
            (exception) => '$exception',
            'toString',
            'StratumThemeFormatException: 5 problem(s) in theme.yaml\n'
                '  ocean:3:1 spcae: unknown key "spcae" [unknown_key]\n'
                '  ocean:6:21 space.md.laptop: unknown window size "laptop" '
                '[unknown_key]\n'
                '  ocean:10:15 color.light.brand.normal: expected "#RRGGBB" '
                'or "#RRGGBBAA", got "#3B82F" [expected_color]\n'
                '  ocean:11:14 color.light.brand.hover: "{palette.brand.555}" '
                'names no token [unknown_alias]\n'
                '  ocean:13:7 color.dark.app.mango: required; '
                'color.light.app.mango has no dark value [required]',
          ),
        ),
      );
    });

    test('one stage-1 error and nothing else: the parse stops there, so the '
        'bad color is not reported', () {
      final newer = _ocean.replaceFirst('v2.0.0', 'v2.12.0');

      expect(
        () => StratumThemeConfig.parse(
          base: sources(const []).single,
          layers: [_oceanSource(newer)],
        ),
        throwsA(
          isA<StratumThemeFormatException>().having(
            (exception) => '$exception',
            'toString',
            'StratumThemeFormatException: 1 problem(s) in theme.yaml\n'
                r'  ocean:1:10 $schema: theme needs stratum-theme v2.12; '
                'this app reads up to v2.11 [unsupported_schema]',
          ),
        ),
      );
    });

    test('errors in file order, then by position, the unpositioned last', () {
      final base = baseYaml
          .replaceFirst('name: base', 'name: 12')
          .replaceFirst('      code: inter\n', '');

      const missingCode =
          '  base typography.families.default.code: no font for type '
          '"code" [missing_default_font]';
      const badColor =
          '  layer1:5:15 color.light.brand.normal: expected "#RRGGBB" or '
          '"#RRGGBBAA", got "#1" [expected_color]';
      const badRadius =
          '  layer2:3:7 radius.sm: expected a number or "N%", got "8px" '
          '[expected_dimension]';
      expect(
        _report([
          layer('color:\n  light:\n    brand:\n      normal: "#1"\nspcae: 1'),
          layer('radius:\n  sm: "8px"'),
        ], base: base).split('\n').skip(1),
        [
          '  base:2:7 name: expected a string, got 12 [expected_string]',
          missingCode,
          badColor,
          '  layer1:6:1 spcae: unknown key "spcae" [unknown_key]',
          badRadius,
        ],
      );
    });

    test('six problems over the package default, text and '
        'order exactly', () {
      const ocean = r'''
$schema: stratum-theme/v2.0.0
name: Ocean
space:
  md: 5%
animation:
  duration:
    default: medium
    fast: -10
  reverseDuration: 64
  curve:
    enter: easeInOutSin
    exit: "cubic(1.2, 0, 0.6, 1)"
''';
      final base = StratumThemeSource(
        id: 'stratum-default',
        folder: 'packages/flutter_stratum_ui/assets/themes/default',
        yaml: File('assets/themes/default/theme.yaml').readAsStringSync(),
      );
      const header = 'StratumThemeFormatException: 6 problem(s) in theme.yaml';
      const space =
          '  ocean:4:7 space.md: expected a number, got "5%"; a percent is '
          'allowed only in layouts [expected_dimension]';
      const level =
          '  ocean:7:14 animation.duration.default: expected one of micro, '
          'veryFast, fast, normal, slow, verySlow, macro, got "medium" '
          '[expected_duration]';
      const fast =
          '  ocean:8:11 animation.duration.fast: expected a number of '
          'milliseconds of 0 or more, got -10 [expected_duration]';
      const reverse =
          '  ocean:9:20 animation.reverseDuration: expected "N%" of 0% or '
          'more, got 64 [expected_duration]';
      const enter =
          '  ocean:11:12 animation.curve.enter: expected a Curves name or '
          '"cubic(a, b, c, d)", got "easeInOutSin" [expected_curve]';
      const exit =
          '  ocean:12:11 animation.curve.exit: expected cubic x values a and '
          'c within 0 and 1, got "cubic(1.2, 0, 0.6, 1)" [expected_curve]';

      expect(
        () =>
            StratumThemeConfig.parse(base: base, layers: [_oceanSource(ocean)]),
        throwsA(
          isA<StratumThemeFormatException>().having(
            (exception) => '$exception'.split('\n'),
            'lines',
            [header, space, level, fast, reverse, enter, exit],
          ),
        ),
      );
    });
  });

  group('StratumThemeConfig.parse the example remote themes', () {
    for (final name in ['ocean', 'sunset']) {
      test('$name parses as a layer over the default theme '
          'with no error', () {
        final base = StratumThemeSource(
          id: 'stratum-default',
          folder: 'packages/flutter_stratum_ui/assets/themes/default',
          yaml: File('assets/themes/default/theme.yaml').readAsStringSync(),
        );
        final layer = StratumThemeSource(
          id: name,
          folder: 'themes/$name',
          yaml: File('../apps/example/assets/remote_themes/$name/theme.yaml')
              .readAsStringSync(),
        );

        expect(
          () => StratumThemeConfig.parse(base: base, layers: [layer]),
          returnsNormally,
        );
      }, testOn: 'vm');
    }
  });

  group('StratumThemeConfig.parse layers', () {
    test('a file that sets the disabled slider color loads and holds no such '
        'token', () {
      final config = _parse([
        layer('color:\n  light:\n    misc:\n      slider-disabled: "#FFFFFF"'),
      ], base: defaultThemeYaml);

      expect(config.color.light, isNot(contains('misc.slider-disabled')));
    });

    test(
      'a v2.3 theme that leaves shadow.text out takes the default level',
      () {
        final base = baseYaml.replaceFirst(
          '  "6": []\n',
          '  "6": []\n'
              '  "text":\n'
              '    - {x: 0, y: 1, blur: 1, spread: 0, color: "#0000001F"}\n'
              '    - {x: 0, y: 0, blur: 1, spread: 0, color: "#00000026"}\n',
        );

        final config = _parse([
          '\$schema: stratum-theme/v2.3.0\nspace:\n  md: 12',
        ], base: base);

        expect(config.shadow['text'], hasLength(2));
      },
    );

    test('the package default, the app default, then the app theme', () {
      final config = _parse([
        layer('''
space:
  md: 12
color:
  light:
    app: { mango: "#FFAA00" }
  dark:
    app: { mango: "#AA7700" }'''),
        layer('space:\n  lg: 24\npalette:\n  brand:\n    500: "#000000"'),
      ]);

      expect(
        config.space['md'],
        const StratumByWindowSize.all(StratumDimension.fixed(12)),
      );
      expect(
        config.space['lg'],
        const StratumByWindowSize.all(StratumDimension.fixed(24)),
      );
      expect(config.color.light['brand.normal'], const Color(0xFF000000));
      expect(config.color.light['app.mango'], const Color(0xFFFFAA00));
      expect(
        config.color.highContrastDark['app.mango'],
        const Color(0xFFAA7700),
      );
    });

    test('each asset slot keeps the folder of the file that set it', () {
      final config = _parse(
        [
          layer('name: app default'),
          layer('assets:\n  loading: assets/loading.json'),
        ],
        base: baseYaml.replaceFirst(
          '  splash-screen:\n',
          '  splash-screen: images/splash.svg\n',
        ),
      );

      expect(config.assets, {
        'splash-screen': const StratumThemeAssetSlot.single(
          StratumThemeAsset(
            kind: StratumAssetKind.svg,
            path: '$baseFolder/images/splash.svg',
          ),
        ),
        'loading': const StratumThemeAssetSlot.single(
          StratumThemeAsset(
            kind: StratumAssetKind.lottie,
            path: 'themes/layer2/assets/loading.json',
          ),
        ),
      });
    });

    test(r'a layer that holds only $schema gives the base alone', () {
      expect(_parse([schemaLine]), _parse(const []));
    });

    test('parsing the same files twice gives equal values', () {
      final layers = [layer('extensions:\n  list: [1, { a: b }]')];

      expect(_parse(layers), _parse(layers));
      expect(_parse(layers).hashCode, _parse(layers).hashCode);
    });

    test('a font file keeps the folder and the id of the '
        'file that set it', () {
      final config = _parse([
        layer('''
typography:
  fonts:
    brand: { family: Brand, files: [fonts/Brand-Regular.ttf] }'''),
        layer('''
typography:
  fonts:
    brand: { adjustSize: 1 }
    night: { family: Night, files: [fonts/Night.otf] }'''),
      ]);

      expect(
        config.typography.fonts['brand'],
        const StratumFontData(
          family: 'layer1/Brand',
          adjustSize: StratumDimension.fixed(1),
          source: StratumFontSource.theme,
          files: ['themes/layer1/fonts/Brand-Regular.ttf'],
        ),
      );
      expect(
        config.typography.fonts['night'],
        const StratumFontData(
          family: 'layer2/Night',
          source: StratumFontSource.theme,
          files: ['themes/layer2/fonts/Night.otf'],
        ),
      );
    });

    test('an empty layers list parses the base alone', () {
      final config = _parse(const []);

      expect(config.name, 'base');
      expect(config.extensions, isEmpty);
      expect(config.typography.fonts.keys, ['inter']);
    });
  });

  group('StratumThemeSet.fromConfig illustrations', () {
    test("each color set's theme data carries its resolved roles and the "
        'merged files', () {
      final config = StratumThemeConfig.parse(
        base: StratumThemeSource(
          id: 'stratum-default',
          folder: 'packages/flutter_stratum_ui/assets/themes/default',
          yaml: File('assets/themes/default/theme.yaml').readAsStringSync(),
        ),
        layers: const [
          StratumThemeSource(
            id: 'app',
            folder: 'themes/app',
            yaml:
                '\$schema: stratum-theme/v2.2.0\n'
                'illustrations:\n'
                '  files:\n'
                '    hero: images/hero.svg\n'
                '    team: { light: images/team.svg, dark: images/team-dark.svg }\n'
                '  roles:\n'
                '    accent: "#123456"',
          ),
        ],
      );
      final set = StratumThemeSet.fromConfig(config);

      final byColors = {
        set.light: config.color.light,
        set.dark!: config.color.dark,
        set.highContrastLight!: config.color.highContrastLight,
        set.highContrastDark!: config.color.highContrastDark,
      };
      for (final MapEntry(key: data, value: colors) in byColors.entries) {
        expect(
          data.illustrationRoles,
          StratumIllustrationRoles(
            ink: colors['text.default.primary']!,
            accent: const Color(0xFF123456),
            fill: colors['background.default.surface']!,
          ),
          reason: '${data.themeMode} ${identical(data, set.light)}',
        );
        expect(data.illustrationFiles, config.illustrationFiles);
      }
      expect(
        set.light.illustrationRoles.ink,
        isNot(set.dark!.illustrationRoles.ink),
      );
      expect(config.illustrationFiles, {
        'hero': const StratumIllustrationFile.single(
          'themes/app/images/hero.svg',
        ),
        'team': const StratumIllustrationFile.pair(
          light: 'themes/app/images/team.svg',
          dark: 'themes/app/images/team-dark.svg',
        ),
      });
    });
  });
}
