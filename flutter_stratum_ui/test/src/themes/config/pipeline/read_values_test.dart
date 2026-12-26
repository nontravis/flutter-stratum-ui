import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/curve_convert.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_roles_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/check_keys.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/load.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/merge.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/read_values.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/resolve_aliases.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_color.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/reader.dart';
import 'package:flutter_stratum_ui/src/themes/config/shadow_layer.dart';
import 'package:flutter_stratum_ui/src/themes/config/system_names.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_convert.dart';
import 'package:flutter_stratum_ui/src/themes/config/transition_names.dart';
import 'package:flutter_stratum_ui/src/themes/config/widget_size_names.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../theme_fixtures.dart';

/// Runs stages 1 to 5 on [base] and [layers].
(PlainThemeConfig, ThemeErrors) _plain(
  List<String> layers, {
  String base = baseYaml,
}) {
  final all = sources(layers, base: base);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  final checked = checkThemeKeys(roots, errors);
  final merged = mergeThemes(checked, errors);
  final resolved = resolveThemeAliases(merged, checked.schema, errors);
  return (
    readThemeValues(
      resolved,
      checked.schema,
      all,
      errors,
      googleFontExists: (name) => GoogleFontsLookup.exists(name),
    ),
    errors,
  );
}

/// Runs stages 1 to 5 on [base] and [layers] and converts the result.
(StratumThemeConfig, ThemeErrors) _read(
  List<String> layers, {
  String base = baseYaml,
}) {
  final (plain, errors) = _plain(layers, base: base);
  return (convertThemeConfig(plain), errors);
}

/// A layer file with the `v2.6` `$schema` line, the first that takes `inset`.
String _layerV26(String body) => '\$schema: stratum-theme/v2.6.0\n$body';

/// A layer file with the `v2.8` `$schema` line, the first that takes a pair in
/// an asset slot.
String _layerV28(String body) => '\$schema: stratum-theme/v2.8.0\n$body';

/// A layer file with the `v2.9` `$schema` line, the first that takes the
/// `light`, `dark`, and high-contrast sets of the `opacity` group.
String _layerV29(String body) => '\$schema: stratum-theme/v2.9.0\n$body';

/// A layer file with the `v2.10` `$schema` line, the first that takes the
/// `pageSnap` spring.
String _layerV210(String body) => '\$schema: stratum-theme/v2.10.0\n$body';

/// The errors stages 1 to 5 report for one `v2.9` layer of [body].
List<String> _problemsV29(String body) => problems(_read([_layerV29(body)]).$2);

/// The errors stages 1 to 5 report for one layer of [body].
List<String> _problems(String body) => problems(_read([layer(body)]).$2);

/// The errors stages 1 to 5 report for one `v2.7` layer of [body].
List<String> _problemsV27(String body) => problems(_read([layerV27(body)]).$2);

/// A base whose `space` also holds `page-space: <value>`.
String _baseWithPageSpace(String value) =>
    baseYaml.replaceFirst('space:\n', 'space:\n  page-space: $value\n');

/// The errors stages 1 to 5 report for a base holding `page-space: <value>`.
List<String> _baseProblems(String value) =>
    problems(_read([], base: _baseWithPageSpace(value)).$2);

const _hex = 'expected "#RRGGBB" or "#RRGGBBAA", got';

const _buttonPrimaryNumber =
    'layer1 color.light.button.primary.normal: $_hex 12 [expected_color]';

const _backgroundInputDisabled =
    'layer1 color.light.background.control.input-disabled: required '
    '[required]';

/// A base whose `splash-screen` slot names `images/splash.svg`.
final String _baseWithSplash = baseYaml.replaceFirst(
  '  splash-screen:\n',
  '  splash-screen: images/splash.svg\n',
);

/// The errors stages 1 to 5 report for one layer of [body] over
/// [componentBaseYaml].
List<String> _componentProblems(String body) =>
    problems(_read([layer(body)], base: componentBaseYaml).$2);

List<String> _problemsOn(String base, String body) =>
    problems(_read([layer(body)], base: base).$2);

const _widgetSizes =
    'expected one of extra-tiny, tiny, small, medium, large, huge, '
    'extra-huge, got';

/// [componentBaseYaml] with a scalar duration beside the default size.
final String _durationBase = componentBaseYaml.replaceFirst(
  'extensions: {}',
  '  skeleton:\n'
      '    shimmer-duration: 1500\n'
      'extensions: {}',
);

/// [componentBaseYaml] with a scalar percent beside the default size.
final String _percentBase = componentBaseYaml.replaceFirst(
  'extensions: {}',
  '  skeleton:\n'
      '    shimmer-band: 50%\n'
      'extensions: {}',
);

/// [baseYaml] with the default `illustrations` group: no files, three roles.
final String _baseWithIllustrations = baseYaml.replaceFirst(
  'extensions: {}',
  'illustrations:\n'
      '  files: {}\n'
      '  roles:\n'
      '    ink: "#111111"\n'
      '    accent: "#2563EB"\n'
      '    fill: "#F5F6F7"\n'
      'extensions: {}',
);

/// A layer file with the `v2.2` `$schema` line whose `illustrations.files`
/// holds [files], each line indented under `files:`.
String _illustrationLayer(String files) =>
    '\$schema: stratum-theme/v2.2.0\nillustrations:\n  files:\n$files';

/// A layer file with the `v2.2` `$schema` line whose `illustrations.roles`
/// holds [roles], each line indented under `roles:`.
String _rolesLayer(String roles) =>
    '\$schema: stratum-theme/v2.2.0\nillustrations:\n  roles:\n$roles';

/// The errors stages 1 to 5 report for one illustration layer of [files].
List<String> _illustrationProblems(String files) => problems(
  _read([_illustrationLayer(files)], base: _baseWithIllustrations).$2,
);

void main() {
  group('readThemeValues colors', () {
    test('the base fixture reads whole; the high-contrast sets are full', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.name, 'base');
      expect(config.color.light, {
        'brand.normal': const Color(0xFF3B82F6),
        'brand.hover': const Color(0xFF2563EB),
        'button.primary.normal': const Color(0xFF3B82F6),
        'background.control.input-disabled': const Color.from(
          alpha: 0.03,
          red: 0,
          green: 0,
          blue: 0,
        ),
        'transparent.0': const Color(0x00FFFFFF),
      });
      expect(config.color.highContrastLight, config.color.light);
      expect(config.color.highContrastDark, config.color.dark);
      expect(config.palette, {
        'brand.500': const Color(0xFF3B82F6),
        'brand.600': const Color(0xFF2563EB),
        'brand.700': const Color(0xFF1D4ED8),
        'gray.950': const Color(0xFF030712),
      });
    });

    test('reads #RRGGBB and #RRGGBBAA, alpha last, in either case', () {
      final (config, errors) = _read([
        layer('''
palette:
  brand:
    700: "#1d4ed8cc"
color:
  light:
    brand:
      normal: "#FF000014"
      hover: "#3b82f6"'''),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.color.light['brand.normal'], const Color(0x14FF0000));
      expect(config.color.light['brand.hover'], const Color(0xFF3B82F6));
      expect(
        config.color.light['button.primary.normal'],
        const Color(0x14FF0000),
      );
      expect(config.color.dark['brand.hover'], const Color(0xCC1D4ED8));
    });

    group('an alias to a built-in transparent step', () {
      const channels = {'black': 0.0, 'white': 1.0};
      for (final MapEntry(key: ramp, value: channel) in channels.entries) {
        for (final step in [1, 25, 50, 90]) {
          test('transparent.$ramp.$step holds alpha $step / 100 exactly', () {
            final (config, errors) = _read([
              layer(
                'color:\n  light:\n    brand:\n      normal: '
                '"{transparent.$ramp.$step}"',
              ),
            ]);

            expect(problems(errors), isEmpty);
            final color = config.color.light['brand.normal']!;
            expect(color.a, step / 100);
            expect([color.r, color.g, color.b], [channel, channel, channel]);
          });
        }
      }

      test('beside a literal #RRGGBBAA, which keeps its 8-bit alpha', () {
        final (config, errors) = _read([
          layer('''
color:
  light:
    brand:
      normal: "#00000080"
      hover: "{transparent.black.50}"'''),
        ]);

        expect(problems(errors), isEmpty);
        expect(config.color.light['brand.normal'], const Color(0x80000000));
        expect(config.color.light['brand.hover']!.a, 0.5);
      });
    });

    test('reports a short hex, a hex without #, a number, and null', () {
      expect(
        _problems('''
color:
  light:
    brand:
      normal: "#FFF"
      hover: "FFFFFF"
    button:
      primary:
        normal: 12
    background:
      control:
        input-disabled:'''),
        [
          'layer1 color.light.brand.normal: $_hex "#FFF" [expected_color]',
          'layer1 color.light.brand.hover: $_hex "FFFFFF" [expected_color]',
          _buttonPrimaryNumber,
          _backgroundInputDisabled,
        ],
      );
    });

    test('an unquoted hex color reads as a yaml comment, so '
        'the value is empty and the color path is reported required', () {
      expect(_problems('color:\n  light:\n    brand:\n      normal: #FFFFFF'), [
        'layer1 color.light.brand.normal: required [required]',
      ]);
    });

    test('checks the kind after resolution, at the holder, naming the '
        'alias', () {
      const expected =
          'layer1 color.light.brand.normal: $_hex 16 (from "{space.md}") '
          '[expected_color]';
      expect(
        _problems('color:\n  light:\n    brand:\n      normal: "{space.md}"'),
        [expected],
      );
    });

    test('reports a failed target once, at the target', () {
      expect(_problems('palette:\n  brand:\n    500: "#XYZ"'), [
        'layer1 palette.brand.500: $_hex "#XYZ" [expected_color]',
      ]);
    });

    test('reports an unquoted alias in a shade once, at the shade', () {
      const expected =
          'layer1 palette.brand.500: $_hex {palette.gray.950: null} '
          '[expected_color]';
      expect(_problems('palette:\n  brand:\n    500: {palette.gray.950}'), [
        expected,
      ]);
    });

    test('reports a window-size map on a color token as expected_color', () {
      const expected =
          'layer1 color.light.brand.normal: $_hex {mobile: #FFFFFF} '
          '[expected_color]';
      expect(
        _problems(
          'color:\n  light:\n    brand:\n      normal: { mobile: "#FFFFFF" }',
        ),
        [expected],
      );
    });

    test('reports a palette.app ramp written as one color', () {
      const expected =
          'layer1 palette.app.mango: expected a map, got "#FFAA00" '
          '[expected_map]';
      expect(_problems('palette:\n  app:\n    mango: "#FFAA00"'), [expected]);
    });

    test('reports a palette.app ramp written as an alias string once', () {
      const expected =
          'layer1 palette.app.mango: expected a map, got '
          '"{palette.brand.555}" [expected_map]';
      expect(_problems('palette:\n  app:\n    mango: "{palette.brand.555}"'), [
        expected,
      ]);
    });

    test('reads app colors and app ramps', () {
      final (config, errors) = _read([
        layer('''
palette:
  app:
    mango: { 500: "#FFAA00" }
color:
  light:
    app: { mango: "{palette.app.mango.500}" }
  dark:
    app: { mango: "#AA7700" }'''),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.palette['app.mango.500'], const Color(0xFFFFAA00));
      expect(config.color.light['app.mango'], const Color(0xFFFFAA00));
      expect(
        config.color.highContrastLight['app.mango'],
        const Color(0xFFFFAA00),
      );
      expect(
        config.color.highContrastDark['app.mango'],
        const Color(0xFFAA7700),
      );
    });
  });

  group('readThemeValues dimensions', () {
    test('reads a scalar for every window size and a map per window size', () {
      final (config, _) = _read([]);

      expect(
        config.space['md'],
        const StratumByWindowSize.all(StratumDimension.fixed(16)),
      );
      expect(
        config.space['gutter']!.valueFor(WindowSize.tablet),
        const StratumDimension.fixed(16),
      );
      expect(
        config.space['gutter']!.valueFor(WindowSize.bigDesktop),
        const StratumDimension.fixed(32),
      );
      expect(
        config.layouts['max-width-read'],
        const StratumByWindowSize.all(StratumDimension.fixed(720)),
      );
    });

    test('big-desktop reads as the big desktop entry', () {
      final (config, errors) = _read([
        layer('space:\n  md: { big-desktop: 20 }'),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.space['md']!.valueFor(WindowSize.bigDesktop),
        const StratumDimension.fixed(20),
      );
    });

    test('bigDesktop is unknown_key, with no alias', () {
      final (_, errors) = _read([layer('space:\n  md: { bigDesktop: 20 }')]);

      const unknown =
          'layer1 space.md.bigDesktop: unknown window size "bigDesktop" '
          '[unknown_key]';
      expect(problems(errors), [unknown]);
    });

    test('a semantic token per window size '
        'loads with both values', () {
      final (config, errors) = _read(
        [],
        base: _baseWithPageSpace('{ mobile: 16, desktop: 32 }'),
      );

      expect(problems(errors), isEmpty);
      expect(
        config.space['page-space']!.valueFor(WindowSize.mobile),
        const StratumDimension.fixed(16),
      );
      expect(
        config.space['page-space']!.valueFor(WindowSize.desktop),
        const StratumDimension.fixed(32),
      );
    });

    test('a laptop entry is unknown_key at '
        'space.page-space.laptop', () {
      const expected =
          'base space.page-space.laptop: unknown window size "laptop" '
          '[unknown_key]';

      expect(_baseProblems('{ mobile: 16, laptop: 32 }'), [expected]);
    });

    test('a non-dimension entry is expected_dimension '
        'at its path', () {
      const expected =
          'base space.page-space.mobile: expected a number or "N%", got '
          '"16px" [expected_dimension]';

      expect(_baseProblems('{ mobile: "16px", desktop: 32 }'), [expected]);
    });

    test('a space token that aliases a built-in step prints its quoted hex '
        'in expected_dimension', () {
      const expected =
          'layer1 space.md: expected a number or "N%", got "#00000080" '
          '[expected_dimension]';

      expect(_problems('space:\n  md: "{transparent.black.50}"'), [expected]);
    });

    test('one value gives every window size', () {
      final (config, errors) = _read([], base: _baseWithPageSpace('16'));

      expect(problems(errors), isEmpty);
      expect(
        config.space['page-space'],
        const StratumByWindowSize.all(StratumDimension.fixed(16)),
      );
    });

    test('reports an unknown window size, an empty map, and a bad value; '
        'the valid entries still read', () {
      final (config, errors) = _read([
        layer(
          'space:\n  md: { mobile: 12, laptop: 20 }\n  lg: {}\n'
          '  gutter: "16px"',
        ),
      ]);

      const gutterBadValue =
          'layer1 space.gutter: expected a number or "N%", got "16px" '
          '[expected_dimension]';
      expect(problems(errors), [
        'layer1 space.md.laptop: unknown window size "laptop" [unknown_key]',
        'layer1 space.lg: required [required]',
        gutterBadValue,
      ]);
      expect(
        config.space['md']!.valueFor(WindowSize.desktop),
        const StratumDimension.fixed(12),
      );
    });

    test('reports an entry whose alias names a window-size map', () {
      const expected =
          'layer1 radius.sm.desktop: expected a number or "N%", got '
          '{mobile: 16, desktop: 32} [expected_dimension]';
      expect(
        _problems('radius:\n  sm: { mobile: 4, desktop: "{space.gutter}" }'),
        [expected],
      );
    });

    test('an entry that aliases its own window-size token reports '
        'expected_dimension at the entry, and the token drops', () {
      const expected =
          'layer1 space.md.mobile: expected a number or "N%", got '
          '{mobile: {space.md}} [expected_dimension]';
      final (config, errors) = _read([
        layer('space:\n  md: { mobile: "{space.md}" }'),
      ]);

      expect(problems(errors), [expected]);
      expect(config.space.containsKey('md'), isFalse);
    });

    test('an entry that aliases a sibling still holding alias text '
        'reports expected_dimension; the sibling itself still reads', () {
      final (config, errors) = _read([
        layer(
          'space:\n  md: { mobile: "{space.lg}" }\n'
          '  lg: { mobile: "{radius.sm}" }',
        ),
      ]);
      const expected =
          'layer1 space.md.mobile: expected a number or "N%", got '
          '{mobile: {radius.sm}} [expected_dimension]';

      expect(problems(errors), [expected]);
      expect(config.space.containsKey('md'), isFalse);
      expect(
        config.space['lg']!.valueFor(WindowSize.mobile),
        const StratumDimension.fixed(8),
      );
    });

    test('a percent in space, radius, or a window-size entry is '
        'expected_dimension, and the token drops', () {
      final (config, errors) = _read([
        layer(
          'space:\n  md: 5%\n  gutter: { mobile: 16, desktop: "10%" }\n'
          'radius:\n  sm: "50%"',
        ),
      ]);

      const spaceMd =
          'layer1 space.md: expected a number, got "5%"; a percent is '
          'allowed only in layouts [expected_dimension]';
      const gutterDesktop =
          'layer1 space.gutter.desktop: expected a number, got "10%"; a '
          'percent is allowed only in layouts [expected_dimension]';
      const radiusSm =
          'layer1 radius.sm: expected a number, got "50%"; a percent is '
          'allowed only in layouts [expected_dimension]';
      expect(problems(errors), [spaceMd, gutterDesktop, radiusSm]);
      expect(config.space.containsKey('md'), isFalse);
      expect(
        config.space['gutter']!.valueFor(WindowSize.bigDesktop),
        const StratumDimension.fixed(16),
      );
    });

    test('a percent in layouts reads, scalar and per window size', () {
      final (config, errors) = _read([
        layer('layouts:\n  max-width-read: { mobile: 100%, desktop: 80% }'),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.layouts['max-width-read']!.valueFor(WindowSize.mobile),
        const StratumDimension.percent(1),
      );
      expect(
        config.layouts['max-width-read']!.valueFor(WindowSize.desktop),
        const StratumDimension.percent(0.8),
      );
    });

    test('a space alias to a layouts percent reports at the holder', () {
      const expected =
          'layer1 space.lg: expected a number, got "80%"; a percent is '
          'allowed only in layouts [expected_dimension]';

      expect(
        _problems(
          'layouts:\n  max-width-read: 80%\nspace:\n'
          '  lg: "{layouts.max-width-read}"',
        ),
        [expected],
      );
    });

    test('a radius alias to a space percent reports once, at the space '
        'token', () {
      const expected =
          'layer1 space.md: expected a number, got "5%"; a percent is '
          'allowed only in layouts [expected_dimension]';

      expect(_problems('space:\n  md: 5%\nradius:\n  sm: "{space.md}"'), [
        expected,
      ]);
    });
  });

  group('readThemeValues length bound', () {
    const fixed = 'expected a number from -10000 to 10000, got';
    const layout = 'expected a number or "N%" from -10000 to 10000, got';
    final cases = <(String, String, String)>[
      (
        'a space token past the bound',
        'space:\n  md: 10001',
        'layer1 space.md: $fixed 10001 [expected_dimension]',
      ),
      (
        'an infinite space token',
        'space:\n  lg: .inf',
        'layer1 space.lg: $fixed Infinity [expected_dimension]',
      ),
      (
        'a NaN radius token',
        'radius:\n  sm: .nan',
        'layer1 radius.sm: $fixed NaN [expected_dimension]',
      ),
      (
        'a radius token below the bound',
        'radius:\n  sm: -10001',
        'layer1 radius.sm: $fixed -10001 [expected_dimension]',
      ),
      (
        'a window-size entry of 1e300',
        'space:\n  gutter: { mobile: 16, desktop: 1e300 }',
        'layer1 space.gutter.desktop: $fixed 1e+300 [expected_dimension]',
      ),
      (
        'a layouts width past the bound',
        'layouts:\n  max-width-read: 10001',
        'layer1 layouts.max-width-read: $layout 10001 [expected_dimension]',
      ),
      (
        'a layouts percent past the bound',
        'layouts:\n  max-width-read: "10001%"',
        'layer1 layouts.max-width-read: $layout "10001%" '
            '[expected_dimension]',
      ),
    ];
    for (final (name, body, expected) in cases) {
      test('reports $name', () {
        expect(_problems(body), [expected]);
      });
    }

    test('reports a layouts percent whose digits '
        'overflow to infinity', () {
      final found = _problems('layouts:\n  max-width-read: "${'9' * 400}%"');

      expect(found, hasLength(1));
      expect(
        found.single,
        startsWith('layer1 layouts.max-width-read: $layout "999'),
      );
      expect(found.single, endsWith('[expected_dimension]'));
    });

    test('values at the bound read in space, radius, '
        'and layouts', () {
      final (config, errors) = _read([
        layer(
          'space:\n  md: 10000\n  lg: -10000\nradius:\n  sm: 10000\n'
          'layouts:\n  max-width-read: { mobile: "10000%", desktop: -10000 }',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.space['md'],
        const StratumByWindowSize.all(StratumDimension.fixed(10000)),
      );
      expect(
        config.space['lg'],
        const StratumByWindowSize.all(StratumDimension.fixed(-10000)),
      );
      expect(
        config.radius['sm'],
        const StratumByWindowSize.all(StratumDimension.fixed(10000)),
      );
      expect(
        config.layouts['max-width-read']!.valueFor(WindowSize.mobile),
        const StratumDimension.percent(100),
      );
      expect(
        config.layouts['max-width-read']!.valueFor(WindowSize.desktop),
        const StratumDimension.fixed(-10000),
      );
    });

    test('a space alias to a token past the bound '
        'reports once, at the target', () {
      expect(_problems('space:\n  md: 10001\n  lg: "{space.md}"'), [
        'layer1 space.md: $fixed 10001 [expected_dimension]',
      ]);
    });

    test('a space alias to a layouts percent past the '
        'bound reports once, at the layouts token', () {
      const expected =
          'layer1 layouts.max-width-read: $layout "20000%" '
          '[expected_dimension]';
      expect(
        _problems(
          'layouts:\n  max-width-read: "20000%"\nspace:\n'
          '  lg: "{layouts.max-width-read}"',
        ),
        [expected],
      );
    });

    test('a layer typography length past the bound is '
        'expected_dimension at its path', () {
      const expected =
          'layer1 typography.scaleByWindowSize.tablet: expected a number or '
          '"N%" from -10000 to 10000, got 10001 [expected_dimension]';

      expect(_problems('typography:\n  scaleByWindowSize: { tablet: 10001 }'), [
        expected,
      ]);
    });
  });

  group('readThemeValues assets', () {
    test('each kind maps from its extension, in any case', () {
      expect(
        {
          for (final extension in [
            'png',
            'jpg',
            'jpeg',
            'webp',
            'gif',
            'svg',
            'json',
            'lottie',
            'PNG',
            'bmp',
          ])
            extension: StratumAssetKind.fromExtension(extension),
        },
        {
          'png': StratumAssetKind.image,
          'jpg': StratumAssetKind.image,
          'jpeg': StratumAssetKind.image,
          'webp': StratumAssetKind.image,
          'gif': StratumAssetKind.image,
          'svg': StratumAssetKind.svg,
          'json': StratumAssetKind.lottie,
          'lottie': StratumAssetKind.lottie,
          'PNG': StratumAssetKind.image,
          'bmp': null,
        },
      );
    });

    test('a slot resolves against the folder of the file that set it', () {
      final (config, errors) = _read([
        layer('assets:\n  loading: anim/Loading.LOTTIE'),
      ], base: _baseWithSplash);

      expect(problems(errors), isEmpty);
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
            path: 'themes/layer1/anim/Loading.LOTTIE',
          ),
        ),
      });
    });

    test('a null or empty slot names no asset and clears a lower one', () {
      final (config, errors) = _read([
        layer('assets:\n  splash-screen: ""'),
      ], base: _baseWithSplash);

      expect(problems(errors), isEmpty);
      expect(config.assets, isEmpty);
    });

    final cases = <(String, String, String)>[
      (
        'a .. segment',
        'assets/../splash.png',
        'expected a path inside the theme folder, got "assets/../splash.png" '
            '[invalid_asset]',
      ),
      (
        'a leading /',
        '/splash.png',
        'expected a path inside the theme folder, got "/splash.png" '
            '[invalid_asset]',
      ),
      (
        'a .bmp file',
        'splash.bmp',
        'expected one of png, jpg, jpeg, webp, svg, gif, json, lottie, got '
            '"splash.bmp" [invalid_asset]',
      ),
      (
        'no extension',
        'splash',
        'expected one of png, jpg, jpeg, webp, svg, gif, json, lottie, got '
            '"splash" [invalid_asset]',
      ),
      (
        'a number',
        '12',
        'expected a path or a light and dark pair, got 12 [invalid_asset]',
      ),
    ];
    for (final (name, value, expected) in cases) {
      test('reports $name', () {
        expect(_problems('assets:\n  loading: $value'), [
          'layer1 assets.loading: $expected',
        ]);
      });
    }

    const outside = 'expected a path inside the theme folder, got';
    const unread =
        'expected one of png, jpg, jpeg, webp, svg, gif, json, lottie, got';
    const notAPair = 'expected a path or a light and dark pair, got';

    List<String> pairProblems(String slot) =>
        problems(_read([_layerV28('assets:\n  loading: $slot')]).$2);

    test('a slot pair reads a light and a dark file, each of its own kind', () {
      final (config, errors) = _read([
        _layerV28(
          'assets:\n  loading: { light: anim/logo.svg, dark: logo-dark.PNG }',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.assets['loading'],
        const StratumThemeAssetSlot.pair(
          light: StratumThemeAsset(
            kind: StratumAssetKind.svg,
            path: 'themes/layer1/anim/logo.svg',
          ),
          dark: StratumThemeAsset(
            kind: StratumAssetKind.image,
            path: 'themes/layer1/logo-dark.PNG',
          ),
        ),
      );
    });

    test('a slot pair missing its dark half reports required at that half', () {
      expect(pairProblems('{ light: a.svg }'), [
        'layer1 assets.loading.dark: required [required]',
      ]);
    });

    test('a slot pair over a lower pair takes no half of it, so a missing '
        'half reports required at the layer that set the pair', () {
      final (_, errors) = _read([
        _layerV28('assets:\n  loading: { light: a.svg, dark: b.svg }'),
        _layerV28('assets:\n  loading: { light: c.svg }'),
      ]);

      expect(problems(errors), [
        'layer2 assets.loading.dark: required [required]',
      ]);
    });

    test('a slot pair half that is a number reports invalid_asset at that '
        'half', () {
      expect(pairProblems('{ light: a.svg, dark: 12 }'), [
        'layer1 assets.loading.dark: expected a path, got 12 [invalid_asset]',
      ]);
    });

    test('a slot pair half outside the theme folder reports invalid_asset at '
        'that half', () {
      expect(pairProblems('{ light: ../x.png, dark: b.svg }'), [
        'layer1 assets.loading.light: $outside "../x.png" [invalid_asset]',
      ]);
    });

    test('a slot pair half with an unread extension reports invalid_asset at '
        'that half', () {
      expect(pairProblems('{ light: a.svg, dark: logo.bmp }'), [
        'layer1 assets.loading.dark: $unread "logo.bmp" [invalid_asset]',
      ]);
    });

    test('an empty map in a slot reports invalid_asset at the slot alone', () {
      expect(pairProblems('{}'), [
        'layer1 assets.loading: $notAPair {} [invalid_asset]',
      ]);
    });

    test('a slot value that is a list reports invalid_asset at the slot', () {
      expect(pairProblems('[a.svg]'), [
        'layer1 assets.loading: $notAPair [a.svg] [invalid_asset]',
      ]);
    });
  });

  group('readThemeValues illustrations', () {
    test('a path and a pair read with the theme folder prefix', () {
      final (config, errors) = _read([
        _illustrationLayer(
          '    hero: images/hero.svg\n'
          '    team: { light: images/team.svg, dark: images/team-dark.svg }',
        ),
      ], base: _baseWithIllustrations);

      expect(problems(errors), isEmpty);
      expect(config.illustrationFiles, {
        'hero': const StratumIllustrationFile.single(
          'themes/layer1/images/hero.svg',
        ),
        'team': const StratumIllustrationFile.pair(
          light: 'themes/layer1/images/team.svg',
          dark: 'themes/layer1/images/team-dark.svg',
        ),
      });
    });

    test('a theme without the group has no illustration file', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.illustrationFiles, isEmpty);
    });

    test('a theme without the group reads transparent roles', () {
      final (plain, errors) = _plain([]);

      expect(problems(errors), isEmpty);
      expect(
        plain.illustrationRoles,
        const StratumIllustrationRolesConfig(
          ink: StratumFixedLayerColor(0),
          accent: StratumFixedLayerColor(0),
          fill: StratumFixedLayerColor(0),
        ),
      );
    });

    test('an upper-case SVG extension is accepted', () {
      final (config, errors) = _read([
        _illustrationLayer('    hero: images/Hero.SVG'),
      ], base: _baseWithIllustrations);

      expect(problems(errors), isEmpty);
      expect(
        config.illustrationFiles['hero'],
        const StratumIllustrationFile.single('themes/layer1/images/Hero.SVG'),
      );
    });

    final pathCases = <(String, String, String)>[
      (
        'an illustration path outside the theme folder',
        '../hero.svg',
        'expected a path inside the theme folder, got "../hero.svg" '
            '[invalid_asset]',
      ),
      (
        'an illustration path with a leading slash',
        '/hero.svg',
        'expected a path inside the theme folder, got "/hero.svg" '
            '[invalid_asset]',
      ),
      (
        'an illustration path not ending in svg',
        'images/hero.png',
        'expected a path ending in .svg, got "images/hero.png" '
            '[invalid_asset]',
      ),
      (
        'an illustration value that is neither string nor map',
        '12',
        'expected a path or a light and dark pair, got 12 [invalid_asset]',
      ),
    ];
    for (final (name, value, expected) in pathCases) {
      test('$name is invalid_asset', () {
        expect(_illustrationProblems('    hero: $value'), [
          'layer1 illustrations.files.hero: $expected',
        ]);
      });
    }

    test('an illustration pair half that breaks the rule is invalid_asset at '
        'the half', () {
      const problem =
          'layer1 illustrations.files.team.dark: expected a path ending in '
          '.svg, got "b.png" [invalid_asset]';
      expect(_illustrationProblems('    team: { light: a.svg, dark: b.png }'), [
        problem,
      ]);
    });

    test('a pair lacking dark is required at its path', () {
      expect(_illustrationProblems('    team: { light: a.svg }'), [
        'layer1 illustrations.files.team.dark: required [required]',
      ]);
    });

    test('a pair half that is no string is invalid_asset at the half', () {
      const problem =
          'layer1 illustrations.files.team.light: expected a path, got 12 '
          '[invalid_asset]';
      expect(_illustrationProblems('    team: { light: 12, dark: b.svg }'), [
        problem,
      ]);
    });

    test('a layer pair with only light after a layer pair is required at its '
        'own dark, never filled from the lower layer', () {
      final (_, errors) = _read([
        _illustrationLayer(
          '    team: { light: images/a.svg, dark: images/a-dark.svg }',
        ),
        _illustrationLayer('    team: { light: images/b.svg }'),
      ], base: _baseWithIllustrations);

      expect(problems(errors), [
        'layer2 illustrations.files.team.dark: required [required]',
      ]);
    });

    test('a role neither hex nor alias is expected_color at its path', () {
      final (_, errors) = _read([
        _rolesLayer('    ink: red'),
      ], base: _baseWithIllustrations);

      const problem =
          'layer1 illustrations.roles.ink: expected "#RRGGBB" or "#RRGGBBAA", '
          'got "red" [expected_color]';
      expect(problems(errors), [problem]);
    });

    test('each role reads as a fixed color or a color set reference', () {
      final (plain, errors) = _plain([
        _rolesLayer(
          '    ink: "{color.brand.normal}"\n'
          '    accent: "{palette.brand.600}"\n'
          '    fill: "{transparent.black.12}"',
        ),
      ], base: _baseWithIllustrations);

      expect(problems(errors), isEmpty);
      expect(
        plain.illustrationRoles,
        const StratumIllustrationRolesConfig(
          ink: StratumSetLayerColor('brand.normal'),
          accent: StratumFixedLayerColor(0xFF2563EB),
          fill: StratumFixedLayerColor(0x1F000000),
        ),
      );
    });
  });

  group('readThemeValues extensions and typography', () {
    test('extensions read as plain values, '
        'brace strings kept, unmodifiable', () {
      final (config, errors) = _read([
        layer('''
extensions:
  1: one
  link: "{palette.brand.500}"
  list: [a, { b: 2 }]
  flag: true'''),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.extensions, {
        '1': 'one',
        'link': '{palette.brand.500}',
        'list': [
          'a',
          {'b': 2},
        ],
        'flag': true,
      });
      expect(() => config.extensions['x'] = 1, throwsUnsupportedError);
    });

    test("typography errors join the list, each at its layer's position", () {
      final (_, errors) = _read([
        layer('''
color:
  light:
    brand:
      normal: "#1"
typography:
  scaleByWindowSize: { laptop: 1 }
  types:
    header: { weight: 650 }'''),
      ]);

      const scaleError =
          'layer1 typography.scaleByWindowSize.laptop: '
          'unknown window size "laptop" [unknown_key]';
      const weightError =
          'layer1 typography.types.header.weight: '
          'expected 100 to 900 in steps of 100, got 650 [invalid_weight]';
      expect(problems(errors), [
        'layer1 color.light.brand.normal: $_hex "#1" [expected_color]',
        scaleError,
        weightError,
      ]);
      expect(errors.sorted[1].line, 7);
      expect(errors.sorted[1].column, 24);
    });
  });

  group('readThemeValues typography draw size', () {
    test('an adjustSize a layer sets is checked on the '
        'font the base defines, at its layer position', () {
      const expected =
          'layer1 typography.fonts.inter.adjustSize: expected an adjustSize '
          'that keeps s10 above 0 px, got -12 (s10 draws at -2 px) '
          '[expected_dimension]';
      final (_, errors) = _read([
        layer('typography:\n  fonts:\n    inter: { adjustSize: -12 }'),
      ]);

      expect(problems(errors), [expected]);
      expect(errors.sorted.single.line, 4);
    });

    test("a layer's spaceHeight joins the base's sizes "
        'before the check', () {
      const expected =
          'layer1 typography.types.body.sizes.s10.spaceHeight: expected a '
          'spaceHeight that keeps s10 above 0 px, got -11 (line box -1 px) '
          '[expected_dimension]';

      expect(
        _problems(
          'typography:\n  types:\n    body:\n      sizes:\n'
          '        s10: { spaceHeight: -11 }',
        ),
        [expected],
      );
    });
  });

  group('readThemeValues animation', () {
    test('reads the levels, the default, the reverse ratio, and the '
        'curves', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.animation.durations, {
        'micro': const Duration(milliseconds: 30),
        'veryFast': const Duration(milliseconds: 75),
        'fast': const Duration(milliseconds: 100),
        'normal': const Duration(milliseconds: 200),
        'slow': const Duration(milliseconds: 300),
        'verySlow': const Duration(milliseconds: 400),
        'macro': const Duration(milliseconds: 600),
      });
      expect(config.animation.defaultLevel, 'fast');
      expect(config.animation.transitionLevel, 'verySlow');
      expect(config.animation.reverseRatio, 0.64);
      expect(config.animation.curves, {
        'standard': const StratumNamedCurve('easeInOutSine'),
        'enter': const StratumNamedCurve('easeOut'),
        'exit': const StratumNamedCurve('easeIn'),
        'chat': const StratumCubicCurve(0.199, 0.011, 0.279, 0.910),
        'emphasizedOut': const StratumNamedCurve('easeOutQuint'),
        'overshoot': const StratumCubicCurve(0.34, 1.56, 0.64, 1),
        'change': const StratumNamedCurve('ease'),
      });
      expect(config.animation.curves['standard']!.curve, Curves.easeInOutSine);
    });

    for (final (role, value, expected) in <(String, String, StratumCurve)>[
      ('chat', 'easeOutCubic', const StratumNamedCurve('easeOutCubic')),
      (
        'emphasizedOut',
        '"cubic(0.2, 0, 0, 1)"',
        const StratumCubicCurve(0.2, 0, 0, 1),
      ),
      (
        'overshoot',
        '"cubic(0.3, 2, 0.6, 1)"',
        const StratumCubicCurve(0.3, 2, 0.6, 1),
      ),
      ('change', 'linear', const StratumNamedCurve('linear')),
    ]) {
      test('a v2.7 file sets the $role chat curve and keeps the other '
          'curves', () {
        final (config, errors) = _read([
          layerV27('animation:\n  curve:\n    $role: $value'),
        ]);

        expect(problems(errors), isEmpty);
        expect(config.animation.curves[role], expected);
        expect(config.animation.curves, hasLength(7));
      });
    }

    test('reads the swipe springs of the package default', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.animation.springs, {
        'swipeSnap': const StratumSpringConfig(
          stiffness: 1500,
          dampingRatio: 1,
          mass: 1,
        ),
        'swipeFill': const StratumSpringConfig(
          stiffness: 400,
          dampingRatio: 0.5,
          mass: 1,
        ),
        'pageSnap': const StratumSpringConfig(
          stiffness: 900,
          dampingRatio: 1,
          mass: 1,
        ),
      });
    });

    for (final (name, field, value, expected)
        in <(String, String, num, double)>[
          ('swipeSnap', 'stiffness', 900, 900),
          ('swipeSnap', 'dampingRatio', 0.8, 0.8),
          ('swipeFill', 'mass', 2, 2),
          ('swipeFill', 'stiffness', 350.5, 350.5),
        ]) {
      test('a v2.7 file sets $name.$field alone and keeps the rest of both '
          'springs', () {
        final (config, errors) = _read([
          layerV27('animation:\n  spring:\n    $name:\n      $field: $value'),
        ]);
        final (defaults, _) = _read([]);

        expect(problems(errors), isEmpty);
        final spring = config.animation.springs[name]!;
        expect(
          {
            'stiffness': spring.stiffness,
            'dampingRatio': spring.dampingRatio,
            'mass': spring.mass,
          }[field],
          expected,
        );
        expect(config.animation.springs.keys, defaults.animation.springs.keys);
        final other = name == 'swipeSnap' ? 'swipeFill' : 'swipeSnap';
        expect(
          config.animation.springs[other],
          defaults.animation.springs[other],
        );
      });
    }

    test('a v2.9 file that sets no pageSnap reads the default spring', () {
      final (config, errors) = _read([
        _layerV29(
          'animation:\n  spring:\n    swipeSnap:\n      stiffness: 900',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.animation.springs['pageSnap'],
        const StratumSpringConfig(stiffness: 900, dampingRatio: 1, mass: 1),
      );
    });

    test('a v2.10 file sets pageSnap alone and keeps the other springs', () {
      final (config, errors) = _read([
        _layerV210(
          'animation:\n  spring:\n    pageSnap:\n      stiffness: 700',
        ),
      ]);
      final (defaults, _) = _read([]);

      expect(problems(errors), isEmpty);
      expect(
        config.animation.springs['pageSnap'],
        const StratumSpringConfig(stiffness: 700, dampingRatio: 1, mass: 1),
      );
      expect(
        config.animation.springs['swipeSnap'],
        defaults.animation.springs['swipeSnap'],
      );
    });

    test('a config built by hand without springs holds the three default '
        'springs', () {
      final (config, _) = _read([]);
      final byHand = StratumAnimationConfig(
        durations: config.animation.durations,
        defaultLevel: 'fast',
        reverseRatio: 0.64,
        curves: config.animation.curves,
      );

      expect(byHand.springs, config.animation.springs);
    });

    test('a layer that changes fast alone keeps the other levels', () {
      final (config, errors) = _read([
        layer('animation:\n  duration:\n    fast: 100'),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.animation.durations['fast'],
        const Duration(milliseconds: 100),
      );
      expect(
        config.animation.durations['slow'],
        const Duration(milliseconds: 300),
      );
    });

    test('a layer that sets no micro keeps the base 30 ms', () {
      final (config, errors) = _read([
        layer('animation:\n  duration:\n    veryFast: 60'),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.animation.durations['micro'],
        const Duration(milliseconds: 30),
      );
      expect(
        config.animation.durations['veryFast'],
        const Duration(milliseconds: 60),
      );
    });

    test('a layer may name micro as the default', () {
      final (config, errors) = _read([
        layer('animation:\n  duration:\n    default: micro'),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.animation.defaultLevel, 'micro');
    });

    test('a layer that names another level moves the transition level', () {
      final (config, errors) = _read([
        layerV24('animation:\n  duration:\n    transition: macro'),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.animation.transitionLevel, 'macro');
      expect(config.animation.durations, hasLength(7));
    });

    test('a layer may set its own micro value', () {
      final (config, errors) = _read([
        layer('animation:\n  duration:\n    micro: 20'),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.animation.durations['micro'],
        const Duration(milliseconds: 20),
      );
    });

    test('reads animation.transition, platform for every '
        'window size in the base', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.animation.transitions, {
        'watch': 'platform',
        'mobile': 'platform',
        'tablet': 'platform',
        'desktop': 'platform',
        'big-desktop': 'platform',
      });
    });

    test('a layer that changes desktop alone keeps the other window '
        'sizes', () {
      final (config, errors) = _read([
        layer('animation:\n  transition:\n    desktop: rightToLeft'),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.animation.transitions['desktop'], 'rightToLeft');
      expect(config.animation.transitions['mobile'], 'platform');
    });

    test('every one of the 19 type names reads', () {
      expect(transitionTypeNames, hasLength(19));
      for (final name in transitionTypeNames) {
        final (config, errors) = _read([
          layer('animation:\n  transition:\n    mobile: $name'),
        ]);

        expect(problems(errors), isEmpty, reason: name);
        expect(config.animation.transitions['mobile'], name);
      }
    });

    test('0 ms, a fraction, 150%, and a new default read', () {
      final (config, errors) = _read([
        layer(
          'animation:\n  duration:\n    default: normal\n    fast: 0\n'
          '    slow: 12.5\n  reverseDuration: "150%"',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.animation.durations['fast'], Duration.zero);
      expect(
        config.animation.durations['slow'],
        const Duration(microseconds: 12500),
      );
      expect(config.animation.defaultLevel, 'normal');
      expect(config.animation.reverseRatio, 1.5);
    });

    test('reads cubic with spaces, without spaces, and with .5', () {
      final (config, errors) = _read([
        layer(
          'animation:\n  curve:\n    standard: "cubic(0.37, 0, 0.63, 1)"\n'
          '    enter: "cubic(0.4,0,0.2,1)"\n'
          '    exit: "cubic( .5 , -0.28 , .5 , 1.2 )"',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.animation.curves, {
        'standard': const StratumCubicCurve(0.37, 0, 0.63, 1),
        'enter': const StratumCubicCurve(0.4, 0, 0.2, 1),
        'exit': const StratumCubicCurve(0.5, -0.28, 0.5, 1.2),
        'chat': const StratumCubicCurve(0.199, 0.011, 0.279, 0.910),
        'emphasizedOut': const StratumNamedCurve('easeOutQuint'),
        'overshoot': const StratumCubicCurve(0.34, 1.56, 0.64, 1),
        'change': const StratumNamedCurve('ease'),
      });
      final standard = config.animation.curves['standard']!;
      expect(standard.curve, isA<Cubic>());
      expect(standard.curve, same(standard.curve));
    });

    test('every curve name of the table reads', () {
      for (final name in StratumNamedCurve.names) {
        final (config, errors) = _read([
          layer('animation:\n  curve:\n    standard: $name'),
        ]);

        expect(problems(errors), isEmpty, reason: name);
        expect(
          config.animation.curves['standard']!.curve,
          same(StratumCurveConvert.byName[name]),
          reason: name,
        );
      }
    });

    final cases = <(String, String, String)>[
      (
        'a negative level',
        'animation:\n  duration:\n    fast: -10',
        'layer1 animation.duration.fast: expected a number of milliseconds '
            'of 0 or more, got -10 [expected_duration]',
      ),
      (
        'a level written as text',
        'animation:\n  duration:\n    fast: "125ms"',
        'layer1 animation.duration.fast: expected a number of milliseconds '
            'of 0 or more, got "125ms" [expected_duration]',
      ),
      (
        'a level written as a window-size map',
        'animation:\n  duration:\n    fast: { mobile: 100 }',
        'layer1 animation.duration.fast: expected a number of milliseconds '
            'of 0 or more, got {mobile: 100} [expected_duration]',
      ),
      (
        'an infinite level',
        'animation:\n  duration:\n    fast: .inf',
        'layer1 animation.duration.fast: expected a number of milliseconds '
            'of 0 or more, got Infinity [expected_duration]',
      ),
      (
        'a negative micro level',
        'animation:\n  duration:\n    micro: -10',
        'layer1 animation.duration.micro: expected a number of milliseconds '
            'of 0 or more, got -10 [expected_duration]',
      ),
      (
        'a default that names no level',
        'animation:\n  duration:\n    default: medium',
        'layer1 animation.duration.default: expected one of micro, '
            'veryFast, fast, normal, slow, verySlow, macro, got "medium" '
            '[expected_duration]',
      ),
      (
        'a reverse duration without %',
        'animation:\n  reverseDuration: 64',
        'layer1 animation.reverseDuration: expected "N%" of 0% or more, got '
            '64 [expected_duration]',
      ),
      (
        'a negative reverse duration',
        'animation:\n  reverseDuration: "-5%"',
        'layer1 animation.reverseDuration: expected "N%" of 0% or more, got '
            '"-5%" [expected_duration]',
      ),
      (
        'a misspelled curve name',
        'animation:\n  curve:\n    enter: easeInOutSin',
        'layer1 animation.curve.enter: expected a Curves name or "cubic(a, '
            'b, c, d)", got "easeInOutSin" [expected_curve]',
      ),
      (
        'a curve name in the wrong case',
        'animation:\n  curve:\n    enter: EaseIn',
        'layer1 animation.curve.enter: expected a Curves name or "cubic(a, '
            'b, c, d)", got "EaseIn" [expected_curve]',
      ),
      (
        'a cubic x value outside 0 and 1',
        'animation:\n  curve:\n    exit: "cubic(1.2, 0, 0.6, 1)"',
        'layer1 animation.curve.exit: expected cubic x values a and c within '
            '0 and 1, got "cubic(1.2, 0, 0.6, 1)" [expected_curve]',
      ),
      (
        'a cubic with three values',
        'animation:\n  curve:\n    exit: "cubic(0.4, 0, 0.2)"',
        'layer1 animation.curve.exit: expected a Curves name or "cubic(a, '
            'b, c, d)", got "cubic(0.4, 0, 0.2)" [expected_curve]',
      ),
      (
        'a brace string, which is no alias here',
        'animation:\n  curve:\n    standard: "{animation.curve.enter}"',
        'layer1 animation.curve.standard: expected a Curves name or '
            '"cubic(a, b, c, d)", got "{animation.curve.enter}" '
            '[expected_curve]',
      ),
    ];
    for (final (name, body, expected) in cases) {
      test('reports $name', () {
        expect(_problems(body), [expected]);
      });
    }

    // Each field's bounds, then the nearest value just outside each.
    const springRanges = <String, (num, num, String, String)>{
      'stiffness': (50, 10000, '49.9', '10000.1'),
      'dampingRatio': (0.2, 2, '0.19', '2.1'),
      'mass': (0.1, 10, '0.09', '10.1'),
    };
    final hugeNumber = '9' * 400;
    for (final spring in const ['swipeSnap', 'swipeFill', 'pageSnap']) {
      for (final MapEntry(key: field, value: (min, max, below, above))
          in springRanges.entries) {
        for (final (value, shown) in <(String, String)>[
          ('${min / 2}', '${min / 2}'),
          (below, below),
          (above, above),
          ('0', '0'),
          ('-1', '-1'),
          ('${max * 2}', '${max * 2}'),
          ('.inf', 'Infinity'),
          ('-.inf', '-Infinity'),
          ('.nan', 'NaN'),
          ('"stiff"', '"stiff"'),
        ]) {
          test('a $spring $field of $shown records expected_spring at its '
              'path', () {
            final (_, errors) = _read([
              _layerV210(
                'animation:\n  spring:\n    $spring:\n      $field: $value',
              ),
            ]);

            final expected =
                'layer1 animation.spring.$spring.$field: expected a number '
                'from $min to $max, got $shown [expected_spring]';
            expect(problems(errors), [expected]);
          });
        }

        test('a $spring $field of 400 digits records expected_spring at its '
            'path', () {
          final (_, errors) = _read([
            _layerV210(
              'animation:\n  spring:\n    $spring:\n      $field: '
              '$hugeNumber',
            ),
          ]);

          expect(problems(errors), [
            predicate<String>(
              (problem) =>
                  problem.startsWith(
                    'layer1 animation.spring.$spring.$field: expected a '
                    'number from $min to $max, got ',
                  ) &&
                  problem.endsWith('[expected_spring]'),
            ),
          ]);
        });

        for (final edge in [min, max]) {
          test('a $spring $field of the bound $edge reads', () {
            final (config, errors) = _read([
              _layerV210(
                'animation:\n  spring:\n    $spring:\n      $field: $edge',
              ),
            ]);

            expect(problems(errors), isEmpty);
            expect(config.animation.springs[spring], isNotNull);
          });
        }
      }
    }

    for (final (name, value, shown) in <(String, String, String)>[
      (
        'a b above 2',
        '"cubic(0.5, 2.01, 0.5, 1)"',
        '"cubic(0.5, 2.01, 0.5, 1)"',
      ),
      (
        'a d above 2',
        '"cubic(0.5, 0, 0.5, 2.01)"',
        '"cubic(0.5, 0, 0.5, 2.01)"',
      ),
      (
        'a b below -1',
        '"cubic(0.5, -1.01, 0.5, 1)"',
        '"cubic(0.5, -1.01, 0.5, 1)"',
      ),
      (
        'a d below -1',
        '"cubic(0.5, 0, 0.5, -1.01)"',
        '"cubic(0.5, 0, 0.5, -1.01)"',
      ),
    ]) {
      test('reports $name as expected_curve', () {
        final expected =
            'layer1 animation.curve.overshoot: expected cubic y values b and '
            'd within -1 and 2, got $shown [expected_curve]';
        expect(_problemsV27('animation:\n  curve:\n    overshoot: $value'), [
          expected,
        ]);
      });
    }

    for (final (name, value) in <(String, String)>[
      ('a 400-digit b', '"cubic(0.5, 1${'0' * 400}, 0.5, 1)"'),
      ('a 400-digit d', '"cubic(0.5, 0, 0.5, 1${'0' * 400})"'),
      ('a 400-digit a', '"cubic(1${'0' * 400}, 0, 0.5, 1)"'),
    ]) {
      test('reports $name as expected_curve', () {
        expect(_problemsV27('animation:\n  curve:\n    chat: $value'), [
          predicate<String>(
            (problem) =>
                problem.startsWith('layer1 animation.curve.chat: expected ') &&
                problem.endsWith('[expected_curve]'),
          ),
        ]);
      });
    }

    for (final value in ['-1', '2']) {
      test('a cubic b and d of the bound $value reads', () {
        final (config, errors) = _read([
          layerV27(
            'animation:\n  curve:\n    overshoot: "cubic(0.5, $value, 0.5, '
            '$value)"',
          ),
        ]);

        expect(problems(errors), isEmpty);
        expect(config.animation.curves['overshoot'], isNotNull);
      });
    }

    for (final (name, value) in <(String, String)>[
      ('a percent of 400 digits', '${'9' * 400}%'),
      ('a percent that makes the longest level run past 60,000 ms', '10001%'),
    ]) {
      test('animation.reverseDuration with $name records expected_duration '
          'at its path', () {
        final (_, errors) = _read([
          layer('animation:\n  reverseDuration: "$value"'),
        ]);

        expect(problems(errors), [
          predicate<String>(
            (problem) =>
                problem.startsWith('layer1 animation.reverseDuration: ') &&
                problem.endsWith('[expected_duration]'),
          ),
        ]);
      });
    }

    test('animation.reverseDuration of 10000% keeps the longest level at '
        '60,000 ms and reads', () {
      final (config, errors) = _read([
        layer('animation:\n  reverseDuration: "10000%"'),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.animation.reverseRatio, 100);
    });

    test(
      'animation.reverseDuration follows the longest level a layer sets',
      () {
        final (_, errors) = _read([
          layerV27(
            'animation:\n  duration:\n    macro: 60000\n'
            '  reverseDuration: 101%',
          ),
        ]);

        expect(problems(errors), [
          predicate<String>(
            (problem) =>
                problem.startsWith('layer1 animation.reverseDuration: ') &&
                problem.endsWith('[expected_duration]'),
          ),
        ]);
      },
    );

    for (final (value, shown) in [
      ('7', '7'),
      ('quick', '"quick"'),
      ('default', '"default"'),
      ('', 'null'),
    ]) {
      test('animation.duration.transition that names no level records '
          'expected_duration at its path: $value', () {
        const levels = 'micro, veryFast, fast, normal, slow, verySlow, macro';
        final expected =
            'layer1 animation.duration.transition: expected one of $levels, '
            'got $shown [expected_duration]';

        final (_, errors) = _read([
          layerV24('animation:\n  duration:\n    transition: $value'),
        ]);

        expect(problems(errors), [expected]);
      });
    }

    final transitionCases = <(String, String, String)>[
      (
        'an unknown transition type',
        'animation:\n  transition:\n    desktop: slideUp',
        'layer1 animation.transition.desktop: expected one of the 19 page '
            'transition types, such as platform or fade, got "slideUp" '
            '[expected_transition]',
      ),
      (
        'a transition type in the wrong case',
        'animation:\n  transition:\n    mobile: Fade',
        'layer1 animation.transition.mobile: expected one of the 19 page '
            'transition types, such as platform or fade, got "Fade" '
            '[expected_transition]',
      ),
      (
        'a number as a transition type',
        'animation:\n  transition:\n    watch: 3',
        'layer1 animation.transition.watch: expected one of the 19 page '
            'transition types, such as platform or fade, got 3 '
            '[expected_transition]',
      ),
    ];
    for (final (name, body, expected) in transitionCases) {
      test('reports $name', () {
        expect(_problems(body), [expected]);
      });
    }

    final contentTransitionCases = <(String, String, String)>[
      (
        'an unknown animation.presence',
        'animation:\n  presence: spin',
        'layer1 animation.presence: expected one of the show transitions, '
            'such as fade or sizeAndFade, got "spin" [expected_transition]',
      ),
      (
        'an animation.presence in the wrong case',
        'animation:\n  presence: SizeAndFade',
        'layer1 animation.presence: expected one of the show transitions, '
            'such as fade or sizeAndFade, got "SizeAndFade" '
            '[expected_transition]',
      ),
      (
        'an unknown animation.swap',
        'animation:\n  swap: wipe',
        'layer1 animation.swap: expected one of the swap transitions, such '
            'as crossFade or fadeThrough, got "wipe" [expected_transition]',
      ),
      (
        'a number as animation.swap',
        'animation:\n  swap: 3',
        'layer1 animation.swap: expected one of the swap transitions, such '
            'as crossFade or fadeThrough, got 3 [expected_transition]',
      ),
    ];
    for (final (name, body, expected) in contentTransitionCases) {
      test('reports $name', () {
        expect(problems(_read([layerV21(body)]).$2), [expected]);
      });
    }

    test('a v2.1 layer reaches animation.presence and '
        'animation.swap', () {
      final (config, errors) = _read([
        layerV21('animation:\n  presence: slide\n  swap: sharedAxisScaled'),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.animation.presence, 'slide');
      expect(config.animation.swap, 'sharedAxisScaled');
    });

    test('a merged tree with neither key reads the default '
        'names', () {
      final (config, errors) = _read(
        const [],
        base: baseYaml.replaceFirst(
          '  presence: sizeAndFade\n  swap: crossFade\n',
          '',
        ),
      );

      expect(problems(errors), isEmpty);
      expect(config.animation.presence, 'sizeAndFade');
      expect(config.animation.swap, 'crossFade');
    });

    test('a token alias to an animation value is alias_not_token', () {
      const expected =
          'layer1 space.md: "{animation.duration.fast}" is outside the token '
          'groups [alias_not_token]';

      expect(_problems('space:\n  md: "{animation.duration.fast}"'), [
        expected,
      ]);
    });
  });

  group('readThemeValues opacity', () {
    const sets = ['light', 'dark', 'highContrastLight', 'highContrastDark'];

    test('reads disabled and scrim 0.5 in each of the four sets from the '
        'base', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.opacity.keys, sets);
      for (final set in sets) {
        expect(config.opacity[set], {
          'disabled': 0.5,
          'scrim': 0.5,
        }, reason: set);
      }
    });

    test('a v2.9 layer sets each set apart, and a high-contrast set takes '
        'the key it leaves out from its base set', () {
      final (config, errors) = _read([
        _layerV29(
          'opacity:\n'
          '  light: { disabled: 0.3 }\n'
          '  dark: { disabled: 0.4, scrim: 0.6 }\n'
          '  highContrastLight: { scrim: 0.7 }\n'
          '  highContrastDark: { disabled: 0.8 }',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.opacity['light'], {'disabled': 0.3, 'scrim': 0.5});
      expect(config.opacity['dark'], {'disabled': 0.4, 'scrim': 0.6});
      expect(config.opacity['highContrastLight'], {
        'disabled': 0.3,
        'scrim': 0.7,
      });
      expect(config.opacity['highContrastDark'], {
        'disabled': 0.8,
        'scrim': 0.6,
      });
    });

    test('a layer that leaves opacity out keeps the base values', () {
      final (config, errors) = _read([layer('name: ocean')]);

      expect(problems(errors), isEmpty);
      expect(config.opacity['light'], {'disabled': 0.5, 'scrim': 0.5});
    });

    test('a file below v2.9 writes flat keys that read as the value of both '
        'the light and the dark set, and the high-contrast sets inherit '
        'them', () {
      final (config, errors) = _read([
        layer('opacity:\n  disabled: 0.3\n  scrim: 0.4'),
      ]);

      expect(problems(errors), isEmpty);
      for (final set in sets) {
        expect(config.opacity[set], {
          'disabled': 0.3,
          'scrim': 0.4,
        }, reason: set);
      }
    });

    test('a file below v2.9 that writes a set map is unknown_key at that '
        'map', () {
      expect(_problems('opacity:\n  dark:\n    scrim: 0.7'), [
        'layer1 opacity.dark: unknown key "dark" [unknown_key]',
      ]);
    });

    test('a flat key at v2.9 is unknown_key at its path', () {
      expect(_problemsV29('opacity:\n  scrim: 0.7'), [
        'layer1 opacity.scrim: unknown key "scrim" [unknown_key]',
      ]);
    });

    test('a key other than disabled or scrim is unknown_key at its path', () {
      const expected =
          'layer1 opacity.highContrastLight.shade: unknown key "shade" '
          '[unknown_key]';

      expect(_problemsV29('opacity:\n  highContrastLight:\n    shade: 0.2'), [
        expected,
      ]);
    });

    test('0, 1, a whole number, and a fraction read as opacities', () {
      for (final (yaml, expected) in [
        ('0', 0.0),
        ('1', 1.0),
        ('1.0', 1.0),
        ('0.25', 0.25),
      ]) {
        final (config, errors) = _read([
          _layerV29('opacity:\n  light:\n    disabled: $yaml'),
        ]);

        expect(problems(errors), isEmpty, reason: yaml);
        expect(config.opacity['light']!['disabled'], expected, reason: yaml);
      }
    });

    const expectedNumber =
        'layer1 opacity.light.disabled: expected a number from 0 to 1, got';
    final opacityCases = <(String, String, String)>[
      ('a value above 1', '1.5', '$expectedNumber 1.5 [expected_opacity]'),
      ('a value below 0', '-0.1', '$expectedNumber -0.1 [expected_opacity]'),
      ('NaN', '.nan', '$expectedNumber NaN [expected_opacity]'),
      ('infinity', '.inf', '$expectedNumber Infinity [expected_opacity]'),
      (
        'minus infinity',
        '-.inf',
        '$expectedNumber -Infinity [expected_opacity]',
      ),
      ('a quoted number', '"0.5"', '$expectedNumber "0.5" [expected_opacity]'),
      ('a boolean', 'true', '$expectedNumber true [expected_opacity]'),
      ('a percent', '50%', '$expectedNumber "50%" [expected_opacity]'),
      (
        'a brace string, which is no alias here',
        '"{space.md}"',
        '$expectedNumber "{space.md}" [expected_opacity]',
      ),
    ];
    for (final (name, value, expected) in opacityCases) {
      test('reports $name once, at the set that holds it', () {
        expect(_problemsV29('opacity:\n  light:\n    disabled: $value'), [
          expected,
        ]);
      });
    }

    test('a bad value in an overlay is expected_opacity at the overlay '
        'path', () {
      const expected =
          'layer1 opacity.highContrastDark.scrim: expected a number from 0 '
          'to 1, got 1.5 [expected_opacity]';

      expect(_problemsV29('opacity:\n  highContrastDark:\n    scrim: 1.5'), [
        expected,
      ]);
    });

    test('an empty disabled value is required', () {
      expect(_problemsV29('opacity:\n  dark:\n    disabled:'), [
        'layer1 opacity.dark.disabled: required [required]',
      ]);
    });

    test('a later layer that sets only the light set leaves the invalid flat '
        'value of an older layer reported, not dropped from the dark set', () {
      const expected =
          'layer1 opacity.scrim: expected a number from 0 to 1, got '
          '1.2 [expected_opacity]';
      final (_, errors) = _read([
        layer('opacity:\n  scrim: 1.2'),
        _layerV29('opacity:\n  light: { scrim: 0.5 }'),
      ]);

      expect(problems(errors), [expected]);
    });

    for (final key in ['scrim', 'disabled']) {
      test('a v2.0 file with $key 1.2 reports expected_opacity once, at the '
          'flat path the author wrote', () {
        final (_, errors) = _read([
          '\$schema: stratum-theme/v2.0.0\nopacity:\n  $key: 1.2\n',
        ]);

        const tail =
            'expected a number from 0 to 1, got 1.2 [expected_opacity]';
        expect(problems(errors), ['layer1 opacity.$key: $tail']);
      });
    }

    /// Stages 1 to 5 for one `v2.11` layer of [body] over a base that holds
    /// `media-plate`.
    (StratumThemeConfig, ThemeErrors) readMediaPlate(String body) =>
        _read([layerV211(body)], base: mediaPlateBaseYaml);

    test('media-plate reads 0.54 and 1, the ends of its range', () {
      final (config, errors) = readMediaPlate(
        'opacity:\n'
        '  light: { media-plate: 0.54 }\n'
        '  dark: { media-plate: 1 }',
      );

      expect(problems(errors), isEmpty);
      expect(config.opacity['light']!['media-plate'], 0.54);
      expect(config.opacity['dark']!['media-plate'], 1.0);
    });

    test('media-plate outside its range, or no number, is expected_opacity '
        'at its path', () {
      for (final (value, shown) in [
        ('0.53', '0.53'),
        ('1.01', '1.01'),
        ('.nan', 'NaN'),
        ('"0.6"', '"0.6"'),
      ]) {
        final (_, errors) = readMediaPlate(
          'opacity:\n  light:\n    media-plate: $value',
        );

        final expected =
            'layer1 opacity.light.media-plate: expected a number from 0.54 to '
            '1, got $shown [expected_opacity]';

        expect(problems(errors), [expected], reason: value);
      }
    });

    test('a bad media-plate in a high-contrast overlay reports once, at the '
        'overlay path', () {
      const expected =
          'layer1 opacity.highContrastLight.media-plate: expected a number '
          'from 0.54 to 1, got 0.5 [expected_opacity]';
      final (_, errors) = readMediaPlate(
        'opacity:\n  highContrastLight:\n    media-plate: 0.5',
      );

      expect(problems(errors), [expected]);
    });

    test('a bad media-plate in the light set reports once, not again for the '
        'high-contrast set that takes it', () {
      const expected =
          'layer1 opacity.light.media-plate: expected a number from 0.54 to 1, '
          'got 0.5 [expected_opacity]';
      final (_, errors) = readMediaPlate(
        'opacity:\n  light:\n    media-plate: 0.5',
      );

      expect(problems(errors), [expected]);
    });
  });

  group('readThemeValues border, shadow, and blur', () {
    test('reads the three groups from the base', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.border, {'sm': 0.5, 'md': 1.0, 'lg': 1.5});
      expect(config.blur, {
        '1': 4.0,
        '2': 8.0,
        '3': 16.0,
        '4': 24.0,
        '5': 40.0,
        '6': 80.0,
      });
      expect(config.shadow.keys, ['1', '2', '3', '4', '5', '6']);
      expect(config.shadow['1'], const [
        StratumShadowLayer(
          x: 0,
          y: 1,
          blur: 2,
          spread: 0,
          color: StratumSetLayerColor('brand.hover'),
        ),
        StratumShadowLayer(
          x: 0,
          y: 0,
          blur: 1,
          spread: 0,
          color: StratumFixedLayerColor(0x26000000),
        ),
      ]);
      expect(config.shadow['2'], isEmpty);
    });

    test('a layer that leaves the three groups out keeps '
        "the base's values", () {
      final (config, errors) = _read([layer('name: ocean')]);

      expect(problems(errors), isEmpty);
      expect(config.border['md'], 1);
      expect(config.shadow['1'], hasLength(2));
      expect(config.blur['3'], 16);
    });

    test('a layer that sets one border width keeps the '
        'other two', () {
      final (config, errors) = _read([layer('border:\n  md: 2')]);

      expect(problems(errors), isEmpty);
      expect(config.border, {'sm': 0.5, 'md': 2.0, 'lg': 1.5});
    });

    test('a list of three layers replaces the default '
        'list whole; x, y, and spread may be negative', () {
      final (config, errors) = _read([
        layer('''
shadow:
  "1":
    - {x: 1, y: 2, blur: 3, spread: 4, color: "#FF0000"}
    - {x: -1, y: -2, blur: 0, spread: -4, color: "#00FF0080"}
    - {x: 0, y: 0, blur: 0.5, spread: 0, color: "{color.brand.normal}"}'''),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.shadow['1'], const [
        StratumShadowLayer(
          x: 1,
          y: 2,
          blur: 3,
          spread: 4,
          color: StratumFixedLayerColor(0xFFFF0000),
        ),
        StratumShadowLayer(
          x: -1,
          y: -2,
          blur: 0,
          spread: -4,
          color: StratumFixedLayerColor(0x8000FF00),
        ),
        StratumShadowLayer(
          x: 0,
          y: 0,
          blur: 0.5,
          spread: 0,
          color: StratumSetLayerColor('brand.normal'),
        ),
      ]);
    });

    test('an empty list replaces the default list and '
        'means no shadow', () {
      final (config, errors) = _read([layer('shadow:\n  "1": []')]);

      expect(problems(errors), isEmpty);
      expect(config.shadow['1'], isEmpty);
      expect(config.shadow, hasLength(6));
    });

    const insetLayer = '{x: 0, y: -2, blur: 0, spread: 0, color: "#0000001A"';

    test('a shadow layer with inset true reads as an inner layer', () {
      final (config, errors) = _read([
        _layerV26('shadow:\n  "2":\n    - $insetLayer, inset: true}'),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.shadow['2'], const [
        StratumShadowLayer(
          x: 0,
          y: -2,
          blur: 0,
          spread: 0,
          color: StratumFixedLayerColor(0x1A000000),
          inset: true,
        ),
      ]);
    });

    test('a shadow layer with inset false or no inset reads as a drop '
        'layer', () {
      for (final tail in const [', inset: false}', '}']) {
        final (config, errors) = _read([
          _layerV26('shadow:\n  "2":\n    - $insetLayer$tail'),
        ]);

        expect(problems(errors), isEmpty, reason: tail);
        expect(config.shadow['2']!.single.inset, isFalse, reason: tail);
      }
    });

    test('a shadow layer whose inset is not a boolean reports '
        'expected_shadow at the layer path', () {
      for (final (tail, shown) in const [
        (', inset: "yes"}', '"yes"'),
        (', inset: 1}', '1'),
      ]) {
        final (_, errors) = _read([
          _layerV26('shadow:\n  "2":\n    - $insetLayer$tail'),
        ]);

        const message = 'expected inset to be true or false, got';
        expect(problems(errors), [
          'layer1 shadow.2.0: $message $shown [expected_shadow]',
        ], reason: tail);
      }
    });

    test('a shadow layer with any other extra key still reports '
        'expected_shadow', () {
      final (_, errors) = _read([
        _layerV26('shadow:\n  "2":\n    - $insetLayer, inset: true, glow: 1}'),
      ]);

      const message =
          'expected the keys x, y, blur, spread, and color, got "x", "y", '
          '"blur", "spread", "color", "inset", "glow"';
      expect(problems(errors), [
        'layer1 shadow.2.0: $message [expected_shadow]',
      ]);
    });

    final textBase = baseYaml.replaceFirst(
      '  "6": []\n',
      '  "6": []\n'
          '  "text":\n'
          '    - {x: 0, y: 1, blur: 1, spread: 0, color: "#0000001F"}\n',
    );

    test('a shadow.text layer with inset true reports expected_shadow at the '
        'layer path', () {
      final (_, errors) = _read([
        _layerV26('shadow:\n  "text":\n    - $insetLayer, inset: true}'),
      ], base: textBase);

      expect(problems(errors), [
        'layer1 shadow.text.0: a text shadow takes no inset [expected_shadow]',
      ]);
    });

    test('a shadow.text layer with inset false still reads', () {
      final (config, errors) = _read([
        _layerV26('shadow:\n  "text":\n    - $insetLayer, inset: false}'),
      ], base: textBase);

      expect(problems(errors), isEmpty);
      expect(config.shadow['text']!.single.inset, isFalse);
    });

    const layerOf = '{x: 0, y: 1, blur: 2, spread: 0, color: "#000000"}';
    String level2(String item) => 'shadow:\n  "2":\n    - $item';
    const nonNegative = 'expected a number from 0 to 10000, got';
    const signed = 'expected a number from -10000 to 10000, got';
    const keys = 'expected the keys x, y, blur, spread, and color, got';
    final cases = <(String, String, String)>[
      (
        'a negative border width',
        'border:\n  sm: -1',
        'layer1 border.sm: $nonNegative -1 [expected_dimension]',
      ),
      (
        'a border width that is a word',
        'border:\n  md: thin',
        'layer1 border.md: $nonNegative "thin" [expected_dimension]',
      ),
      (
        'a border width per window size',
        'border:\n  md: { mobile: 1 }',
        'layer1 border.md: $nonNegative {mobile: 1} [expected_dimension]',
      ),
      (
        'an infinite border width',
        'border:\n  lg: .inf',
        'layer1 border.lg: $nonNegative Infinity [expected_dimension]',
      ),
      (
        'a negative blur radius',
        'blur:\n  "3": -4',
        'layer1 blur.3: $nonNegative -4 [expected_dimension]',
      ),
      (
        'a quoted blur radius',
        'blur:\n  "1": "4"',
        'layer1 blur.1: $nonNegative "4" [expected_dimension]',
      ),
      (
        'a NaN blur radius',
        'blur:\n  "2": .nan',
        'layer1 blur.2: $nonNegative NaN [expected_dimension]',
      ),
      (
        'a negative layer blur',
        level2(layerOf.replaceFirst('blur: 2', 'blur: -2')),
        'layer1 shadow.2.0.blur: $nonNegative -2 [expected_dimension]',
      ),
      (
        'a quoted layer x',
        level2(layerOf.replaceFirst('x: 0', 'x: "0"')),
        'layer1 shadow.2.0.x: $signed "0" [expected_dimension]',
      ),
      (
        'a word for layer y',
        level2(layerOf.replaceFirst('y: 1', 'y: one')),
        'layer1 shadow.2.0.y: $signed "one" [expected_dimension]',
      ),
      (
        'a boolean layer spread',
        level2(layerOf.replaceFirst('spread: 0', 'spread: true')),
        'layer1 shadow.2.0.spread: $signed true [expected_dimension]',
      ),
      (
        'an infinite layer x',
        level2(layerOf.replaceFirst('x: 0', 'x: -.inf')),
        'layer1 shadow.2.0.x: $signed -Infinity [expected_dimension]',
      ),
      (
        'a shadow level that is a number',
        'shadow:\n  "2": 4',
        'layer1 shadow.2: expected a list of shadow layers, got 4 '
            '[expected_shadow]',
      ),
      (
        'a shadow level that is one layer, not a list',
        'shadow:\n  "2": $layerOf',
        'layer1 shadow.2: expected a list of shadow layers, got {x: 0, y: 1, '
            'blur: 2, spread: 0, color: #000000} [expected_shadow]',
      ),
      (
        'a layer that is a number',
        level2('4'),
        'layer1 shadow.2.0: expected a map of x, y, blur, spread, and color, '
            'got 4 [expected_shadow]',
      ),
      (
        'a layer without a color',
        level2('{x: 0, y: 1, blur: 2, spread: 0}'),
        'layer1 shadow.2.0: $keys "x", "y", "blur", "spread" '
            '[expected_shadow]',
      ),
      (
        'a layer with a sixth key',
        level2(layerOf.replaceFirst('}', ', z: 1}')),
        'layer1 shadow.2.0: $keys "x", "y", "blur", "spread", "color", "z" '
            '[expected_shadow]',
      ),
      (
        'an empty layer',
        level2('{}'),
        'layer1 shadow.2.0: $keys none [expected_shadow]',
      ),
      (
        'a layer color that is a word',
        level2(layerOf.replaceFirst('"#000000"', 'red')),
        'layer1 shadow.2.0.color: $_hex "red" [expected_color]',
      ),
      (
        'a layer color that is a number',
        level2(layerOf.replaceFirst('"#000000"', '12')),
        'layer1 shadow.2.0.color: $_hex 12 [expected_color]',
      ),
      (
        'a bad color in the second layer, at its own index',
        'shadow:\n  "2":\n    - $layerOf\n'
            '    - ${layerOf.replaceFirst('"#000000"', 'nope')}',
        'layer1 shadow.2.1.color: $_hex "nope" [expected_color]',
      ),
      (
        'an empty border width',
        'border:\n  sm:',
        'layer1 border.sm: required [required]',
      ),
      (
        'an empty shadow level',
        'shadow:\n  "2":',
        'layer1 shadow.2: required [required]',
      ),
      (
        'an empty layer x',
        level2(layerOf.replaceFirst('x: 0', 'x: null')),
        'layer1 shadow.2.0.x: required [required]',
      ),
      (
        'a border width past the length bound',
        'border:\n  md: 10001',
        'layer1 border.md: $nonNegative 10001 [expected_dimension]',
      ),
      (
        'a blur radius of 1e300',
        'blur:\n  "1": 1e300',
        'layer1 blur.1: $nonNegative 1e+300 [expected_dimension]',
      ),
      (
        'a layer blur past the length bound',
        level2(layerOf.replaceFirst('blur: 2', 'blur: 10000.5')),
        'layer1 shadow.2.0.blur: $nonNegative 10000.5 [expected_dimension]',
      ),
      (
        'a layer x of 1e200',
        level2(layerOf.replaceFirst('x: 0', 'x: 1e200')),
        'layer1 shadow.2.0.x: $signed 1e+200 [expected_dimension]',
      ),
      (
        'a layer spread below the length bound',
        level2(layerOf.replaceFirst('spread: 0', 'spread: -10001')),
        'layer1 shadow.2.0.spread: $signed -10001 [expected_dimension]',
      ),
      (
        'a NaN layer y',
        level2(layerOf.replaceFirst('y: 1', 'y: .nan')),
        'layer1 shadow.2.0.y: $signed NaN [expected_dimension]',
      ),
      (
        'a layer x of int min',
        level2(layerOf.replaceFirst('x: 0', 'x: -9223372036854775808')),
        'layer1 shadow.2.0.x: $signed -9223372036854775808 '
            '[expected_dimension]',
      ),
      (
        'a layer y of int min',
        level2(layerOf.replaceFirst('y: 1', 'y: -9223372036854775808')),
        'layer1 shadow.2.0.y: $signed -9223372036854775808 '
            '[expected_dimension]',
      ),
      (
        'a layer spread of int min',
        level2(
          layerOf.replaceFirst('spread: 0', 'spread: -9223372036854775808'),
        ),
        'layer1 shadow.2.0.spread: $signed -9223372036854775808 '
            '[expected_dimension]',
      ),
      (
        'a shadow level of nine layers',
        'shadow:\n  "2":\n${'    - $layerOf\n' * 9}',
        'layer1 shadow.2: expected at most 8 shadow layers, got 9 '
            '[expected_shadow]',
      ),
      (
        'a nine-layer level once; stage 5 reads none of its layers',
        'shadow:\n  "2":\n${'    - {x: 0, color: red}\n' * 9}',
        'layer1 shadow.2: expected at most 8 shadow layers, got 9 '
            '[expected_shadow]',
      ),
    ];
    for (final (name, body, expected) in cases) {
      test('reports $name', () {
        expect(_problems(body), [expected]);
      });
    }

    test('a level of eight layers reads all eight', () {
      final (config, errors) = _read([
        layer('shadow:\n  "2":\n${'    - $layerOf\n' * 8}'),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.shadow['2'], hasLength(8));
    });

    test('a width, a radius, and a layer at the length '
        'bound read', () {
      final (config, errors) = _read([
        layer('''
border:
  md: 10000
blur:
  "1": 10000
shadow:
  "2":
    - {x: -10000, y: 10000, blur: 10000, spread: -10000, color: "#000000"}'''),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.border['md'], 10000);
      expect(config.blur['1'], 10000);
      expect(config.shadow['2'], const [
        StratumShadowLayer(
          x: -10000,
          y: 10000,
          blur: 10000,
          spread: -10000,
          color: StratumFixedLayerColor(0xFF000000),
        ),
      ]);
    });
  });

  group('readThemeValues border, blur, and shadow color aliases', () {
    test('a layer reads a color set reference, a palette '
        'alias, a transparent alias, and a hex', () {
      final (config, errors) = _read([
        layer('''
shadow:
  "1":
    - {x: 0, y: 1, blur: 2, spread: 0, color: "{color.brand.normal}"}
    - {x: 0, y: 1, blur: 2, spread: 0, color: "{palette.brand.600}"}
    - {x: 0, y: 1, blur: 2, spread: 0, color: "{transparent.black.12}"}
    - {x: 0, y: 1, blur: 2, spread: 0, color: "#123456"}'''),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        [for (final layer in config.shadow['1']!) layer.color],
        const [
          StratumSetLayerColor('brand.normal'),
          StratumFixedLayerColor(0xFF2563EB),
          StratumFixedLayerColor(0x1F000000),
          StratumFixedLayerColor(0xFF123456),
        ],
      );
    });

    test('an app theme that sets blur."4" to "{blur.3}" '
        'reads radius 16', () {
      final (config, errors) = _read([layer('blur:\n  "4": "{blur.3}"')]);

      expect(problems(errors), isEmpty);
      expect(config.blur['4'], 16);
    });

    test("a border alias inside its group reads its target's "
        'width', () {
      final (config, errors) = _read([layer('border:\n  lg: "{border.md}"')]);

      expect(problems(errors), isEmpty);
      expect(config.border['lg'], 1);
    });

    test('a blur alias to a negative radius reports '
        'once, at the target', () {
      const expected =
          'layer1 blur.3: expected a number from 0 to 10000, got -1 '
          '[expected_dimension]';
      expect(_problems('blur:\n  "3": -1\n  "4": "{blur.3}"'), [expected]);
    });

    test('a border alias to a width past the length '
        'bound reports once, at the target', () {
      const expected =
          'layer1 border.md: expected a number from 0 to 10000, got 10001 '
          '[expected_dimension]';
      expect(_problems('border:\n  md: 10001\n  lg: "{border.md}"'), [
        expected,
      ]);
    });

    test('a layer color alias to a bad shade reports '
        'once, at the shade', () {
      const layer =
          'palette:\n  brand:\n    600: red\nshadow:\n  "1":\n'
          '    - {x: 0, y: 1, blur: 2, spread: 0, '
          'color: "{palette.brand.600}"}';
      expect(_problems(layer), [
        'layer1 palette.brand.600: $_hex "red" [expected_color]',
      ]);
    });

    test('a layer color alias that fails in stage 4 '
        'reports nothing in stage 5', () {
      const expected =
          'layer1 shadow.1.0.color: "{space.md}" names a space token, not a '
          'color [alias_not_token]';
      expect(
        _problems(
          'shadow:\n  "1":\n'
          '    - {x: 0, y: 1, blur: 2, spread: 0, color: "{space.md}"}',
        ),
        [expected],
      );
    });
  });

  group('readThemeValues system', () {
    const lightLook = SystemStyle(
      statusBarIcons: SystemBarIcons.auto,
      statusBarColor: Color(0x00000000),
      statusBarContrast: false,
      navigationBarIcons: SystemBarIcons.auto,
      navigationBarColor: Color(0x00000000),
      navigationBarDividerColor: Color(0x00000000),
      navigationBarContrast: true,
      appSwitcherColor: Color(0xFF3B82F6),
    );

    test('reads the four sets of the base, each alias '
        'resolved', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.system, {
        'light': lightLook,
        'dark': lightLook.copyWith(appSwitcherColor: const Color(0xFF2563EB)),
        'highContrastLight': lightLook,
        'highContrastDark': lightLook.copyWith(
          appSwitcherColor: const Color(0xFF2563EB),
        ),
      });
    });

    test('a high-contrast set lays its keys over its base '
        'set and leaves the base alone', () {
      final (config, errors) = _read([
        layer('system:\n  highContrastDark:\n    statusBarIcons: light'),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.system['highContrastDark']!.statusBarIcons,
        SystemBarIcons.light,
      );
      expect(config.system['dark']!.statusBarIcons, SystemBarIcons.auto);
      expect(
        config.system['highContrastDark']!.appSwitcherColor,
        const Color(0xFF2563EB),
      );
    });

    test('a high-contrast set reads its color aliases in '
        'its own color set', () {
      final (config, errors) = _read([
        layer(
          'color:\n  highContrastLight:\n    brand:\n'
          '      normal: "#000001"',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        config.system['highContrastLight']!.appSwitcherColor,
        const Color(0xFF000001),
      );
      expect(config.system['light']!.appSwitcherColor, const Color(0xFF3B82F6));
    });

    test('a layer sets a color by hex or by a palette '
        'alias', () {
      final (config, errors) = _read([
        layer(
          'system:\n  light:\n    statusBarColor: "{palette.gray.950}"\n'
          '    navigationBarColor: "#11223344"',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(config.system['light']!.statusBarColor, const Color(0xFF030712));
      expect(
        config.system['light']!.navigationBarColor,
        const Color(0x44112233),
      );
    });

    final cases = <(String, String, String)>[
      (
        'a number for a color',
        'system:\n  light:\n    statusBarColor: 12',
        'layer1 system.light.statusBarColor: $_hex 12 [expected_color]',
      ),
      (
        'an alias to a space token',
        'system:\n  dark:\n    appSwitcherColor: "{space.md}"',
        'layer1 system.dark.appSwitcherColor: $_hex 16 (from "{space.md}") '
            '[expected_color]',
      ),
      (
        'an alias into the system group',
        'system:\n  light:\n    statusBarColor: '
            '"{system.dark.statusBarColor}"',
        'layer1 system.light.statusBarColor: "{system.dark.statusBarColor}" '
            'is outside the token groups [alias_not_token]',
      ),
      (
        'an alias elsewhere names the system group',
        'space:\n  md: "{system.light.statusBarColor}"',
        'layer1 space.md: "{system.light.statusBarColor}" is outside the '
            'token groups [alias_not_token]',
      ),
      (
        'an icons value outside auto, light, dark',
        'system:\n  light:\n    statusBarIcons: bright',
        'layer1 system.light.statusBarIcons: expected one of auto, light, '
            'dark, got "bright" [expected_bar_icons]',
      ),
      (
        'an icons value in another case',
        'system:\n  dark:\n    navigationBarIcons: Auto',
        'layer1 system.dark.navigationBarIcons: expected one of auto, light, '
            'dark, got "Auto" [expected_bar_icons]',
      ),
      (
        'a quoted boolean',
        'system:\n  light:\n    navigationBarContrast: "true"',
        'layer1 system.light.navigationBarContrast: expected true or false, '
            'got "true" [expected_boolean]',
      ),
      (
        'a number for a contrast flag',
        'system:\n  dark:\n    statusBarContrast: 1',
        'layer1 system.dark.statusBarContrast: expected true or false, got 1 '
            '[expected_boolean]',
      ),
      (
        'an empty icons value',
        'system:\n  light:\n    statusBarIcons:',
        'layer1 system.light.statusBarIcons: required [required]',
      ),
    ];
    for (final (name, body, expected) in cases) {
      test('$name reports once, in its base set only', () {
        expect(_problems(body), [expected]);
      });
    }

    test('systemBarIconNames follows SystemBarIcons', () {
      expect(systemBarIconNames, [
        for (final icons in SystemBarIcons.values) icons.name,
      ]);
    });
  });

  group('readThemeValues focus', () {
    const light = <String, Object>{
      'outside.color': PlainColor.argb(0xFF3B82F6),
      'outside.width': 3.0,
      'outside.gap': 2.0,
      'inside.color': PlainColor.argb(0xFF2563EB),
      'inside.width.hovered': 3.0,
      'inside.width.focused': 2.0,
    };
    const dark = <String, Object>{
      'outside.color': PlainColor.argb(0xFF2563EB),
      'outside.width': 3.0,
      'outside.gap': 2.0,
      'inside.color': PlainColor.argb(0xFF1D4ED8),
      'inside.width.hovered': 3.0,
      'inside.width.focused': 2.0,
    };

    test('reads the four focus sets of the base, each alias '
        'resolved', () {
      final (plain, errors) = _plain([]);

      expect(problems(errors), isEmpty);
      expect(plain.focus, {
        'light': light,
        'dark': dark,
        'highContrastLight': light,
        'highContrastDark': dark,
      });
    });

    test('a layer sets one focus value and keeps the rest', () {
      final (plain, errors) = _plain([
        layer('focus:\n  light:\n    outside:\n      width: 4'),
      ]);

      expect(problems(errors), isEmpty);
      expect(plain.focus['light'], {...light, 'outside.width': 4.0});
      expect(plain.focus['highContrastLight'], {
        ...light,
        'outside.width': 4.0,
      });
      expect(plain.focus['dark'], dark);
    });

    test('a high-contrast focus '
        'set reads its color aliases in its own color set', () {
      final (plain, errors) = _plain([
        layer(
          'color:\n  highContrastLight:\n    brand:\n'
          '      normal: "#000001"',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(
        plain.focus['highContrastLight']!['outside.color'],
        const PlainColor.argb(0xFF000001),
      );
      expect(
        plain.focus['light']!['outside.color'],
        const PlainColor.argb(0xFF3B82F6),
      );
    });

    test('a file that leaves the group out takes the base '
        'values, so an older file still loads', () {
      const older =
          r'$schema: stratum-theme/v2.0.0'
          '\nname: older';
      final (plain, errors) = _plain([older]);

      expect(problems(errors), isEmpty);
      expect(plain.focus['light'], light);
    });

    test('a v2.0.0 file loads', () {
      const newer =
          r'$schema: stratum-theme/v2.0.0'
          '\nfocus:\n  dark:\n    inside:\n      width:\n        focused: 1.5';
      final (plain, errors) = _plain([newer]);

      expect(problems(errors), isEmpty);
      expect(plain.focus['dark']!['inside.width.focused'], 1.5);
    });

    test('a color that a high-contrast overlay makes '
        'fully transparent fails once, at the color token', () {
      final (plain, errors) = _plain([
        layer(
          'color:\n  highContrastLight:\n    brand:\n'
          '      normal: "#00000000"',
        ),
      ]);

      const clearedHighContrast =
          'layer1 color.highContrastLight.brand.normal: expected a color '
          'with an alpha above 0, since '
          'focus.highContrastLight.outside.color names it and a fully '
          'transparent color hides the focus ring, got "#00000000" '
          '[expected_color]';
      expect(problems(errors), [clearedHighContrast]);
      expect(plain.focus['highContrastLight']!['outside.color'], isNull);
    });

    test('a transparent base color fails once, not '
        'again at its high-contrast inherited copy', () {
      final (plain, errors) = _plain([
        layer('color:\n  light:\n    brand:\n      normal: "#00000000"'),
      ]);

      const clearedBase =
          'base focus.light.outside.color: expected a color with an alpha '
          'above 0, since a fully transparent color hides the focus ring, '
          'got "#00000000" (from "{color.light.brand.normal}") '
          '[expected_color]';
      expect(problems(errors), [clearedBase]);
      expect(plain.focus['light']!['outside.color'], isNull);
      expect(plain.focus['highContrastLight']!['outside.color'], isNull);
    });

    final cases = <(String, String, String)>[
      (
        'a width of 0',
        'focus:\n  light:\n    outside:\n      width: 0',
        'layer1 focus.light.outside.width: expected a number above 0 up to '
            '10000, since a width of 0 hides the focus ring, got 0 '
            '[expected_dimension]',
      ),
      (
        'a negative inside width',
        'focus:\n  dark:\n    inside:\n      width:\n        focused: -1',
        'layer1 focus.dark.inside.width.focused: expected a number above 0 '
            'up to 10000, since a width of 0 hides the focus ring, got -1 '
            '[expected_dimension]',
      ),
      (
        'a width past the length bound',
        'focus:\n  light:\n    inside:\n      width:\n        hovered: 10001',
        'layer1 focus.light.inside.width.hovered: expected a number above 0 '
            'up to 10000, since a width of 0 hides the focus ring, got 10001 '
            '[expected_dimension]',
      ),
      (
        'a negative gap',
        'focus:\n  light:\n    outside:\n      gap: -1',
        'layer1 focus.light.outside.gap: expected a number from 0 to 10000, '
            'got -1 [expected_dimension]',
      ),
      (
        'a fully transparent color',
        'focus:\n  light:\n    outside:\n      color: "#00000000"',
        'layer1 focus.light.outside.color: expected a color with an alpha '
            'above 0, since a fully transparent color hides the focus ring, '
            'got "#00000000" [expected_color]',
      ),
      (
        'an alias to a fully transparent step',
        'focus:\n  dark:\n    inside:\n      color: "{transparent.black.0}"',
        'layer1 focus.dark.inside.color: expected a color with an alpha above '
            '0, since a fully transparent color hides the focus ring, got '
            '"#00000000" (from "{transparent.black.0}") [expected_color]',
      ),
      (
        'a number for a color',
        'focus:\n  light:\n    inside:\n      color: 12',
        'layer1 focus.light.inside.color: $_hex 12 [expected_color]',
      ),
    ];
    for (final (name, body, problem) in cases) {
      test(name, () {
        expect(_problems(body), [problem]);
      });
    }

    test('a gap of 0 loads', () {
      final (plain, errors) = _plain([
        layer('focus:\n  light:\n    outside:\n      gap: 0'),
      ]);

      expect(problems(errors), isEmpty);
      expect(plain.focus['light']!['outside.gap'], 0.0);
    });
  });
  group('readThemeValues component', () {
    test('a default-size map loads with both '
        'window sizes', () {
      final (config, errors) = _read([
        layer('component:\n  default-size: { mobile: medium, desktop: large }'),
      ], base: componentBaseYaml);

      expect(problems(errors), isEmpty);
      expect(
        config.defaultWidgetSize.valueFor(WindowSize.mobile),
        WidgetSize.medium,
      );
      expect(
        config.defaultWidgetSize.valueFor(WindowSize.desktop),
        WidgetSize.large,
      );
    });

    test('a scalar default-size gives that '
        'size on all five window sizes', () {
      final (config, errors) = _read([
        layer('component:\n  default-size: small'),
      ], base: componentBaseYaml);

      expect(problems(errors), isEmpty);
      for (final size in WindowSize.values) {
        expect(config.defaultWidgetSize.valueFor(size), WidgetSize.small);
      }
    });

    test('the base default-size gives medium on all five '
        'window sizes', () {
      final (config, errors) = _read([], base: componentBaseYaml);

      expect(problems(errors), isEmpty);
      for (final size in WindowSize.values) {
        expect(config.defaultWidgetSize.valueFor(size), WidgetSize.medium);
      }
    });

    test('a layer map replaces the base default-size whole', () {
      final (config, _) = _read([
        layer('component:\n  default-size: { desktop: large }'),
      ], base: componentBaseYaml);

      expect(
        config.defaultWidgetSize.valueFor(WindowSize.watch),
        WidgetSize.large,
      );
      expect(
        config.defaultWidgetSize.valueFor(WindowSize.desktop),
        WidgetSize.large,
      );
    });

    final defaultSizeCases = <(String, String, String)>[
      (
        'a window size outside the five',
        'component:\n  default-size: { laptop: large }',
        'layer1 component.default-size.laptop: unknown window size "laptop" '
            '[unknown_key]',
      ),
      (
        'an empty map',
        'component:\n  default-size: {}',
        'layer1 component.default-size: required [required]',
      ),
      (
        'a widget size as a key',
        'component:\n  default-size: { large: medium }',
        'layer1 component.default-size.large: unknown window size "large" '
            '[unknown_key]',
      ),
      (
        'a name that is no widget size',
        'component:\n  default-size: giant',
        'layer1 component.default-size: $_widgetSizes "giant" '
            '[expected_widget_size]',
      ),
      (
        'a name that is no widget size at desktop',
        'component:\n  default-size: { desktop: giant }',
        'layer1 component.default-size.desktop: $_widgetSizes "giant" '
            '[expected_widget_size]',
      ),
    ];
    for (final (name, body, problem) in defaultSizeCases) {
      test(name, () {
        expect(_componentProblems(body), [problem]);
      });
    }

    test('a scalar component duration reads in milliseconds apart from the '
        'percents and a layer replaces it', () {
      final (base, baseErrors) = _read(const [], base: _durationBase);
      final (config, errors) = _read([
        layer('component:\n  skeleton:\n    shimmer-duration: 900'),
      ], base: _durationBase);

      expect(problems(baseErrors), isEmpty);
      expect(base.componentDurations, {
        'skeleton.shimmer-duration': const Duration(milliseconds: 1500),
      });
      expect(problems(errors), isEmpty);
      expect(config.componentDurations, {
        'skeleton.shimmer-duration': const Duration(milliseconds: 900),
      });
    });

    test('a scalar component duration refuses a negative number and a '
        'string', () {
      for (final value in ['-5', '"slow"']) {
        final (_, errors) = _read([
          layer('component:\n  skeleton:\n    shimmer-duration: $value'),
        ], base: _durationBase);

        const row = 'layer1 component.skeleton.shimmer-duration';
        const expected = 'expected a number of milliseconds of 0 or more';
        expect(problems(errors), [
          '$row: $expected, got $value [expected_duration]',
        ], reason: value);
      }
    });

    test('a scalar component duration and percent refuse a map', () {
      const duration = 'layer1 component.skeleton.shimmer-duration';
      const percent = 'layer1 component.skeleton.shimmer-band';
      const durationRule = 'expected a number of milliseconds of 0 or more';
      const percentRule = 'expected "N%" from 10% to 100%';

      expect(
        _problemsOn(
          _durationBase,
          'component:\n  skeleton:\n    shimmer-duration: { a: 1 }',
        ),
        ['$duration: $durationRule, got {a: 1} [expected_duration]'],
      );
      expect(
        _problemsOn(
          _percentBase,
          'component:\n  skeleton:\n    shimmer-band: { a: 1 }',
        ),
        ['$percent: $percentRule, got {a: 1} [expected_percent]'],
      );
    });

    test('a scalar component percent reads as a fraction apart from the '
        'durations and a layer replaces it', () {
      final (base, baseErrors) = _read(const [], base: _percentBase);
      final (config, errors) = _read([
        layer('component:\n  skeleton:\n    shimmer-band: 80%'),
      ], base: _percentBase);

      expect(problems(baseErrors), isEmpty);
      expect(base.componentFractions, {'skeleton.shimmer-band': 0.5});
      expect(problems(errors), isEmpty);
      expect(config.componentFractions, {'skeleton.shimmer-band': 0.8});
      expect(config.componentDurations, isEmpty);
    });

    test(
      'a scalar component percent reads at its 10% floor and 100% ceiling',
      () {
        for (final (value, expected) in [('10%', 0.1), ('100%', 1.0)]) {
          final (config, errors) = _read([
            layer('component:\n  skeleton:\n    shimmer-band: $value'),
          ], base: _percentBase);

          expect(problems(errors), isEmpty, reason: value);
          expect(config.componentFractions['skeleton.shimmer-band'], expected);
        }
      },
    );

    test('a scalar component percent refuses 0%, 0.0001%, under 10%, over '
        '100%, a plain number, '
        'and a word', () {
      for (final (value, shown) in [
        ('0%', '"0%"'),
        ('0.0001%', '"0.0001%"'),
        ('9.9%', '"9.9%"'),
        ('101%', '"101%"'),
        ('50', '50'),
        ('"wide"', '"wide"'),
      ]) {
        final (config, errors) = _read([
          layer('component:\n  skeleton:\n    shimmer-band: $value'),
        ], base: _percentBase);

        const row = 'layer1 component.skeleton.shimmer-band';
        const expected = 'expected "N%" from 10% to 100%';
        expect(problems(errors), [
          '$row: $expected, got $shown [expected_percent]',
        ], reason: value);
        expect(config.componentFractions, isEmpty, reason: value);
      }
    });

    group('a millisecond value outside the theme bounds', () {
      const shimmer = (
        'layer1 component.skeleton.shimmer-duration',
        'component:\n  skeleton:\n    shimmer-duration: ',
      );
      const level = (
        'layer1 animation.duration.fast',
        'animation:\n  duration:\n    fast: ',
      );

      for (final value in [
        '1e306',
        '9223372036854775807',
        '1000000000',
        '60001',
      ]) {
        for (final (path, yaml) in [shimmer, level]) {
          test('$value is an expected_duration error at $path', () {
            final (_, errors) = _read([
              layer('$yaml$value'),
            ], base: path == level.$1 ? baseYaml : _durationBase);

            expect(problems(errors), hasLength(1));
            expect(problems(errors).single, startsWith('$path: expected '));
            expect(problems(errors).single, endsWith('[expected_duration]'));
          });
        }
      }

      for (final value in ['0.5', '0.001', '299']) {
        test('$value is refused below the shimmer floor', () {
          final (config, errors) = _read([
            layer('${shimmer.$2}$value'),
          ], base: _durationBase);

          expect(problems(errors), hasLength(1));
          expect(
            problems(errors).single,
            startsWith('${shimmer.$1}: expected 0 or a number'),
          );
          expect(config.componentDurations, isEmpty);
        });
      }

      test('0 and the bounds read: the shimmer takes 0, 300, and 60000', () {
        for (final (value, expected) in [
          ('0', Duration.zero),
          ('300', const Duration(milliseconds: 300)),
          ('60000', const Duration(minutes: 1)),
        ]) {
          final (config, errors) = _read([
            layer('${shimmer.$2}$value'),
          ], base: _durationBase);

          expect(problems(errors), isEmpty, reason: value);
          expect(
            config.componentDurations['skeleton.shimmer-duration'],
            expected,
          );
        }
      });

      test('0, a short value, and 60000 read as an animation level', () {
        for (final (value, expected) in [
          ('0', Duration.zero),
          ('0.5', const Duration(microseconds: 500)),
          ('60000', const Duration(minutes: 1)),
        ]) {
          final (config, errors) = _read([
            layer('${level.$2}$value'),
          ], base: baseYaml);

          expect(problems(errors), isEmpty, reason: value);
          expect(config.animation.durations['fast'], expected);
        }
      });
    });

    test('a size group in a v2.5 file is an unknown key', () {
      final (_, errors) = _read([
        layerV25('component:\n  badge:\n    height: { small: 1 }'),
      ], base: componentBaseYaml);

      expect(problems(errors), [
        'layer1 component.badge: unknown key "badge" [unknown_key]',
      ]);
    });

    test('a size group in a v2.4 file loads and reads nothing', () {
      final (config, errors) = _read([
        layerV24('component:\n  badge:\n    height: { small: 1 }'),
      ], base: componentBaseYaml);

      expect(problems(errors), isEmpty);
      expect(config.componentDurations, isEmpty);
      expect(config.componentFractions, isEmpty);
    });

    test('a v2.4 file keeps its default size and four timing values', () {
      final (config, errors) = _read([
        layerV24(
          'component:\n'
          '  default-size: large\n'
          '  skeleton:\n    shimmer-duration: 900\n    shimmer-band: 80%\n'
          '  indeterminate-progress-bar:\n    cycle: 1900\n'
          '  buffering-bar:\n    cycle: 450\n'
          '  caret:\n    side: { large: 20 }',
        ),
      ], base: componentTimingBaseYaml);

      expect(problems(errors), isEmpty);
      expect(
        config.defaultWidgetSize.valueFor(WindowSize.mobile),
        WidgetSize.large,
      );
      expect(config.componentDurations, {
        'skeleton.shimmer-duration': const Duration(milliseconds: 900),
        'indeterminate-progress-bar.cycle': const Duration(milliseconds: 1900),
        'buffering-bar.cycle': const Duration(milliseconds: 450),
      });
      expect(config.componentFractions, {'skeleton.shimmer-band': 0.8});
    });

    test('a v2.5 file reads its default size and four timing values', () {
      final (config, errors) = _read([
        layerV25(
          'component:\n'
          '  default-size: small\n'
          '  skeleton:\n    shimmer-duration: 900\n    shimmer-band: 80%\n'
          '  indeterminate-progress-bar:\n    cycle: 1900\n'
          '  buffering-bar:\n    cycle: 450',
        ),
      ], base: componentTimingBaseYaml);

      expect(problems(errors), isEmpty);
      expect(
        config.defaultWidgetSize.valueFor(WindowSize.mobile),
        WidgetSize.small,
      );
      expect(config.componentDurations, {
        'skeleton.shimmer-duration': const Duration(milliseconds: 900),
        'indeterminate-progress-bar.cycle': const Duration(milliseconds: 1900),
        'buffering-bar.cycle': const Duration(milliseconds: 450),
      });
      expect(config.componentFractions, {'skeleton.shimmer-band': 0.8});
    });

    test('a v2.6 file reads component.disabled-grayscale true and false', () {
      for (final value in [true, false]) {
        final (config, errors) = _read([
          layerV26('component:\n  disabled-grayscale: $value'),
        ], base: componentBaseYaml);

        expect(problems(errors), isEmpty, reason: '$value');
        expect(config.disabledGrayscale, value);
      }
    });

    test('component.disabled-grayscale set to nothing is refused with '
        'expected_boolean', () {
      final (_, errors) = _read([
        layerV26('component:\n  disabled-grayscale:'),
      ], base: componentBaseYaml);

      const refused =
          'layer1 component.disabled-grayscale: expected true or false, got '
          'null [expected_boolean]';
      expect(problems(errors), [refused]);
    });

    test('a file without component.disabled-grayscale reads false', () {
      final (config, errors) = _read([
        layerV26('component:\n  default-size: small'),
      ], base: componentBaseYaml);

      expect(problems(errors), isEmpty);
      expect(config.disabledGrayscale, isFalse);
    });

    test('component.disabled-grayscale refuses a number and a word with '
        'expected_boolean', () {
      const refused =
          'layer1 component.disabled-grayscale: expected true or false, got ';
      for (final (value, shown) in [('1', '1'), ('"yes"', '"yes"')]) {
        final (_, errors) = _read([
          layerV26('component:\n  disabled-grayscale: $value'),
        ], base: componentBaseYaml);

        expect(problems(errors), [
          '$refused$shown [expected_boolean]',
        ], reason: value);
      }
    });

    test('component.disabled-grayscale refuses a map with '
        'expected_boolean', () {
      final (_, errors) = _read([
        layerV26('component:\n  disabled-grayscale: { on: true }'),
      ], base: componentBaseYaml);

      expect(problems(errors), [
        allOf(
          startsWith(
            'layer1 component.disabled-grayscale: expected true or false',
          ),
          endsWith('[expected_boolean]'),
        ),
      ]);
    });

    test('a theme without a component group still loads', () {
      final (config, errors) = _read([]);

      expect(problems(errors), isEmpty);
      expect(config.componentDurations, isEmpty);
    });

    test(
      'widgetSizeNames equals WidgetSize.values in kebab-case, in order',
      () {
        expect(widgetSizeNames, [
          for (final size in WidgetSize.values)
            size.name.replaceAllMapped(
              RegExp('[A-Z]'),
              (match) => '-${match[0]!.toLowerCase()}',
            ),
        ]);
        expect(widgetSizeOfName('extra-huge'), WidgetSize.extraHuge);
        expect(widgetSizeOfName('giant'), isNull);
      },
    );
  });

  group('readThemeValues the media-plate opacity', () {
    test('a v2.11 layer sets media-plate per set, and a file without it keeps '
        'the base value', () {
      final (config, errors) = _read([
        layerV211(
          'opacity:\n'
          '  light: { media-plate: 0.7 }\n'
          '  highContrastDark: { media-plate: 0.9 }',
        ),
      ], base: mediaPlateBaseYaml);
      final (defaults, _) = _read([], base: mediaPlateBaseYaml);

      expect(problems(errors), isEmpty);
      expect(config.opacity['light']!['media-plate'], 0.7);
      expect(config.opacity['dark']!['media-plate'], 0.6);
      expect(config.opacity['highContrastLight']!['media-plate'], 0.7);
      expect(config.opacity['highContrastDark']!['media-plate'], 0.9);
      for (final set in defaults.opacity.values) {
        expect(set['media-plate'], 0.6);
      }
    });
  });
}
