import 'package:flutter_stratum_ui/src/themes/config/pipeline/check_keys.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/load.dart';
import 'package:flutter_stratum_ui/src/themes/config/reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import '../theme_fixtures.dart';

/// Runs stages 1 and 2 on the base fixture and [layers].
(CheckedThemes, ThemeErrors) _check(List<String> layers) {
  final all = sources(layers);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (checkThemeKeys(roots, errors), errors);
}

/// The errors stage 2 reports for one layer of [body].
List<String> _problems(String body) => problems(_check([layer(body)]).$2);

/// The errors stage 2 reports for one `v2.9` layer of [body].
List<String> _problems2(String body) => problems(_check([_layerV29(body)]).$2);

/// Runs stages 1 and 2 on the component base and [layers].
(CheckedThemes, ThemeErrors) _checkComponent(List<String> layers) {
  final all = sources(layers, base: componentTimingBaseYaml);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (checkThemeKeys(roots, errors), errors);
}

/// Runs stages 1 and 2 on the media-plate base and [layers].
(CheckedThemes, ThemeErrors) _checkMediaPlate(List<String> layers) {
  final all = sources(layers, base: mediaPlateBaseYaml);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (checkThemeKeys(roots, errors), errors);
}

/// [baseYaml] with the default `illustrations` group: no files, three roles.
final String _illustrationBase = baseYaml.replaceFirst(
  'extensions: {}',
  'illustrations:\n'
      '  files: {}\n'
      '  roles:\n'
      '    ink: "#111111"\n'
      '    accent: "#2563EB"\n'
      '    fill: "#F5F6F7"\n'
      'extensions: {}',
);

/// A layer file with the `v2.2` `$schema` line.
String _layerV22(String body) => '\$schema: stratum-theme/v2.2.0\n$body';

/// [baseYaml] with the default `shadow.text` level, two layers.
final String _shadowTextBase = baseYaml.replaceFirst(
  '  "6": []\n',
  '  "6": []\n'
      '  "text":\n'
      '    - {x: 0, y: 1, blur: 1, spread: 0, color: "#0000001F"}\n'
      '    - {x: 0, y: 0, blur: 1, spread: 0, color: "#00000026"}\n',
);

/// A layer file with the `v2.3` `$schema` line.
String _layerV23(String body) => '\$schema: stratum-theme/v2.3.0\n$body';

/// A layer file with the `v2.4` `$schema` line.
String _layerV24(String body) => '\$schema: stratum-theme/v2.4.0\n$body';

/// A layer file with the `v2.5` `$schema` line.
String _layerV25(String body) => '\$schema: stratum-theme/v2.5.0\n$body';

/// A layer file with the `v2.6` `$schema` line.
String _layerV26(String body) => '\$schema: stratum-theme/v2.6.0\n$body';

/// A layer file with the `v2.7` `$schema` line.
String _layerV27(String body) => '\$schema: stratum-theme/v2.7.0\n$body';

/// A layer file with the `v2.8` `$schema` line.
String _layerV28(String body) => '\$schema: stratum-theme/v2.8.0\n$body';

/// A layer file with the `v2.9` `$schema` line, the first that takes the
/// `light`, `dark`, and high-contrast sets of the `opacity` group.
String _layerV29(String body) => '\$schema: stratum-theme/v2.9.0\n$body';

/// A layer file with the `v2.10` `$schema` line, the first that takes the
/// `pageSnap` spring.
String _layerV210(String body) => '\$schema: stratum-theme/v2.10.0\n$body';

/// One inner layer of a hover level.
const _bevel =
    '    - {x: 0, y: -2, blur: 0, spread: 0, color: "#000000", inset: true}\n';

/// [baseYaml] with the three default hover levels, one inner layer each.
final String _hoverBase = baseYaml.replaceFirst(
  '  "6": []\n',
  '  "6": []\n'
      '  "hover":\n$_bevel'
      '  "hover-light":\n$_bevel'
      '  "hover-destructive":\n$_bevel',
);

/// Runs stages 1 and 2 on the hover base and [layers].
(CheckedThemes, ThemeErrors) _checkHover(List<String> layers) {
  final all = sources(layers, base: _hoverBase);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (checkThemeKeys(roots, errors), errors);
}

/// A `shadow.text` level of one layer.
const _shadowText =
    'shadow:\n  "text":\n    - {x: 0, y: 2, blur: 3, spread: 0, '
    'color: "#00000040"}';

/// Runs stages 1 and 2 on the shadow-text base and [layers].
(CheckedThemes, ThemeErrors) _checkShadowText(List<String> layers) {
  final all = sources(layers, base: _shadowTextBase);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (checkThemeKeys(roots, errors), errors);
}

/// Runs stages 1 and 2 on the illustration base and [layers].
(CheckedThemes, ThemeErrors) _checkIllustrations(List<String> layers) {
  final all = sources(layers, base: _illustrationBase);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (checkThemeKeys(roots, errors), errors);
}

/// [baseYaml] with the default `text` and `icon` groups of the light set.
final String _onColorBase = baseYaml.replaceFirst(
  '    button:\n',
  '    text:\n'
      '      default:\n'
      '        primary-on-color: "{transparent.white.100}"\n'
      '    icon:\n'
      '      default:\n'
      '        primary-on-color: "{transparent.white.100}"\n'
      '    button:\n',
);

/// Runs stages 1 and 2 on the on-color base and [layers].
(CheckedThemes, ThemeErrors) _checkOnColor(List<String> layers) {
  final all = sources(layers, base: _onColorBase);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (checkThemeKeys(roots, errors), errors);
}

/// [baseYaml] with one `misc` color in the light and the dark set.
final String _miscBase = baseYaml
    .replaceFirst(
      '      0: "{transparent.white.0}"\n',
      '      0: "{transparent.white.0}"\n'
          '    misc:\n'
          '      scrollbar: "{transparent.black.20}"\n',
    )
    .replaceFirst(
      '      0: "{transparent.black.0}"\n',
      '      0: "{transparent.black.0}"\n'
          '    misc:\n'
          '      scrollbar: "{transparent.white.20}"\n',
    );

/// Runs stages 1 and 2 on the misc base and [layers].
(CheckedThemes, ThemeErrors) _checkMisc(List<String> layers) {
  final all = sources(layers, base: _miscBase);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (checkThemeKeys(roots, errors), errors);
}

void main() {
  group('checkThemeKeys the disabled slider color', () {
    const versions = {'v2.0': layer, 'v2.10': _layerV210};

    for (final colorSet in ThemeSchema.colorSets.keys) {
      for (final MapEntry(key: version, value: file) in versions.entries) {
        test(
          'a $version file that sets it in $colorSet loads and drops it',
          () {
            final (checked, errors) = _checkMisc([
              file(
                'color:\n  $colorSet:\n    misc:\n'
                '      slider-disabled: "#FFFFFF"',
              ),
            ]);

            expect(problems(errors), isEmpty);
            final color =
                checked.files.last.tree['color']! as Map<String, Object?>;
            final tokens = color[colorSet]! as Map<String, Object?>;
            expect(tokens['misc'], isNot(contains('slider-disabled')));
          },
        );
      }
    }

    test('a file that leaves it empty loads, since the key is never read', () {
      final (_, errors) = _checkMisc([
        layer('color:\n  light:\n    misc:\n      slider-disabled:'),
      ]);

      expect(problems(errors), isEmpty);
    });

    test('a misspelled neighbour key in misc is unknown_key', () {
      final (_, errors) = _checkMisc([
        layer('color:\n  light:\n    misc:\n      scrolbar: "#FFFFFF"'),
      ]);

      const message = 'unknown key "scrolbar" [unknown_key]';

      expect(problems(errors), ['layer1 color.light.misc.scrolbar: $message']);
    });
  });

  group('checkThemeKeys the disabled slider color outside misc', () {
    test('a file that sets it under brand is unknown_key', () {
      final (_, errors) = _checkMisc([
        layer('color:\n  light:\n    brand:\n      slider-disabled: "#FFFFFF"'),
      ]);
      const message = 'unknown key "slider-disabled" [unknown_key]';

      expect(problems(errors), [
        'layer1 color.light.brand.slider-disabled: $message',
      ]);
    });
  });

  group('checkThemeKeys the per-hue on-color groups', () {
    for (final group in ['text', 'icon']) {
      final body =
          'color:\n  light:\n    $group:\n      on-color:\n'
          '        brand: "#FFFFFF"';

      test('a v2.2 file that sets $group.on-color loads and drops it', () {
        final (checked, errors) = _checkOnColor([_layerV22(body)]);

        expect(problems(errors), isEmpty);
        final light =
            (checked.files.last.tree['color']!
                    as Map<String, Object?>)['light']!
                as Map<String, Object?>;
        expect(light[group], isNot(contains('on-color')));
      });

      test('a v2.3 file that sets $group.on-color is unknown_key', () {
        final (_, errors) = _checkOnColor([_layerV23(body)]);
        const message = 'unknown key "on-color" [unknown_key]';

        expect(problems(errors), [
          'layer1 color.light.$group.on-color: $message',
        ]);
      });
    }
  });

  group('checkThemeKeys the v2.1 animation keys', () {
    for (final key in ['presence', 'swap']) {
      test('a v2.0 layer that sets animation.$key is refused as an unknown '
          'key', () {
        final (checked, errors) = _check([
          layer('animation:\n  $key: crossFade'),
        ]);

        expect(problems(errors), [
          'layer1 animation.$key: unknown key "$key" [unknown_key]',
        ]);
        expect(checked.files.last.tree['animation'], isNot(contains(key)));
      });

      test('a v2.1 layer that sets animation.$key '
          'passes', () {
        final (checked, errors) = _check([
          layerV21('animation:\n  $key: crossFade'),
        ]);

        expect(problems(errors), isEmpty);
        expect(
          checked.files.last.tree['animation'],
          containsPair(key, 'crossFade'),
        );
      });
    }

    test('a layer with no schema line takes neither key', () {
      final all = sources(['name: bare\nanimation:\n  presence: crossFade']);
      final errors = errorsFor(all);
      final roots = [
        for (final source in all) loadYaml(source.yaml) as YamlMap,
      ];

      checkThemeKeys(roots, errors);

      expect(problems(errors), [
        'layer1 animation.presence: unknown key "presence" [unknown_key]',
      ]);
    });

    test('a v2.0 layer without the keys passes', () {
      expect(_problems('animation:\n  reverseDuration: 50%'), isEmpty);
    });
  });

  group('checkThemeKeys the v2.2 illustrations group', () {
    test(
      'a v2.1 file setting illustrations is unknown_key at illustrations',
      () {
        final (checked, errors) = _checkIllustrations([
          layerV21('illustrations:\n  files: {}'),
        ]);

        expect(problems(errors), [
          'layer1 illustrations: unknown key "illustrations" [unknown_key]',
        ]);
        expect(checked.files.last.tree, isNot(contains('illustrations')));
      },
    );

    test('a v2.2 file takes any illustration name', () {
      final (checked, errors) = _checkIllustrations([
        _layerV22(
          'illustrations:\n'
          '  files:\n'
          '    hero: images/hero.svg\n'
          '    team: { light: images/team.svg, dark: images/team-dark.svg }',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree['illustrations'], {
        'files': {
          'hero': 'images/hero.svg',
          'team': {'light': 'images/team.svg', 'dark': 'images/team-dark.svg'},
        },
      });
    });

    test('an illustration pair key other than light and dark is unknown_key '
        'at its path', () {
      final (checked, errors) = _checkIllustrations([
        _layerV22(
          'illustrations:\n'
          '  files:\n'
          '    team: { light: a.svg, dark: b.svg, mono: c.svg }',
        ),
      ]);

      const problem =
          'layer1 illustrations.files.team.mono: unknown key "mono" '
          '[unknown_key]';
      expect(problems(errors), [problem]);
      expect(checked.files.last.tree['illustrations'], {
        'files': {
          'team': {'light': 'a.svg', 'dark': 'b.svg'},
        },
      });
    });

    test('an illustrations.roles key the default lacks is unknown_key', () {
      final (_, errors) = _checkIllustrations([
        _layerV22('illustrations:\n  roles:\n    shadow: "#000000"'),
      ]);

      expect(problems(errors), [
        'layer1 illustrations.roles.shadow: unknown key "shadow" [unknown_key]',
      ]);
    });
  });

  group('checkThemeKeys the v2.3 shadow.text level', () {
    test('a v2.2 bundled or remote file setting shadow.text is unknown_key '
        'at shadow.text', () {
      final (checked, errors) = _checkShadowText([_layerV22(_shadowText)]);

      expect(problems(errors), [
        'layer1 shadow.text: unknown key "text" [unknown_key]',
      ]);
      expect(checked.files.last.tree['shadow'], isNot(contains('text')));
    });

    test('a v2.3 file setting shadow.text passes', () {
      final (checked, errors) = _checkShadowText([_layerV23(_shadowText)]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree['shadow'], contains('text'));
    });

    test('a v2.3 file leaving shadow.text out passes and the merge keeps '
        'the default level', () {
      final (checked, errors) = _checkShadowText([
        _layerV23('shadow:\n  "1": []'),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree['shadow'], isNot(contains('text')));
      expect(checked.files.first.tree['shadow'], contains('text'));
    });
  });

  group('checkThemeKeys the v2.6 inset key and hover levels', () {
    const hoverLevel =
        '    - {x: 0, y: -2, blur: 0, spread: 0, color: "#0000001A"}';

    for (final level in const ['hover', 'hover-light', 'hover-destructive']) {
      test('a v2.5 bundled or remote file setting a hover level is '
          'unknown_key at that level: $level', () {
        final (checked, errors) = _checkHover([
          _layerV25('shadow:\n  "$level":\n$hoverLevel'),
        ]);

        expect(problems(errors), [
          'layer1 shadow.$level: unknown key "$level" [unknown_key]',
        ]);
        expect(checked.files.last.tree['shadow'], isNot(contains(level)));
      });
    }

    test('a v2.5 file setting inset on a shadow layer is unknown_key at the '
        'inset key and reads no inset', () {
      final (checked, errors) = _check([
        _layerV25(
          'shadow:\n  "2":\n'
          '    - {x: 0, y: 1, blur: 2, spread: 0, color: "#000000", '
          'inset: true}',
        ),
      ]);

      expect(problems(errors), [
        'layer1 shadow.2.0.inset: unknown key "inset" [unknown_key]',
      ]);
      final layers = (checked.files.last.tree['shadow']! as Map)['2'] as List;
      expect(layers.single as Map, isNot(contains('inset')));
    });

    test('a v2.6 file setting the hover levels and inset loads with no '
        'error', () {
      final (checked, errors) = _checkHover([
        _layerV26(
          'shadow:\n'
          '  "2":\n'
          '    - {x: 0, y: 1, blur: 2, spread: 0, color: "#000000", '
          'inset: true}\n'
          '  "hover":\n$hoverLevel',
        ),
      ]);

      expect(problems(errors), isEmpty);
      final shadow = checked.files.last.tree['shadow']! as Map;
      expect(shadow, contains('hover'));
      expect(((shadow['2']! as List).single as Map)['inset'], isTrue);
    });
  });

  group('checkThemeKeys the v2.7 chat curves and swipe springs', () {
    const keys = {
      'animation.curve.chat': 'animation:\n  curve:\n    chat: ease',
      'animation.curve.emphasizedOut':
          'animation:\n  curve:\n    emphasizedOut: easeOut',
      'animation.curve.overshoot':
          'animation:\n  curve:\n    overshoot: easeOut',
      'animation.curve.change': 'animation:\n  curve:\n    change: easeOut',
      'animation.spring':
          'animation:\n  spring:\n    swipeSnap:\n      stiffness: 900',
    };

    for (final MapEntry(key: path, value: body) in keys.entries) {
      final name = path.split('.').last;
      test('a v2.6 file setting $path is unknown_key at its path', () {
        final (checked, errors) = _check([_layerV26(body)]);

        expect(problems(errors), [
          'layer1 $path: unknown key "$name" [unknown_key]',
        ]);
        var parent = checked.files.last.tree as Map;
        for (final segment in path.split('.')..removeLast()) {
          parent = parent[segment]! as Map;
        }
        expect(parent, isNot(contains(name)));
      });

      test('a v2.7 file takes $path', () {
        final (checked, errors) = _check([_layerV27(body)]);

        expect(problems(errors), isEmpty);
        expect(
          checked.files.last.tree['animation'],
          isA<Map<String, Object?>>(),
        );
      });
    }
  });

  group('checkThemeKeys the v2.10 pageSnap spring', () {
    const body = 'animation:\n  spring:\n    pageSnap:\n      stiffness: 900';

    test('a v2.9 file setting animation.spring.pageSnap is unknown_key at '
        'its path', () {
      final (checked, errors) = _check([_layerV29(body)]);

      const path = 'animation.spring.pageSnap';
      expect(problems(errors), [
        'layer1 $path: unknown key "pageSnap" [unknown_key]',
      ]);
      final spring =
          (checked.files.last.tree['animation']! as Map)['spring']! as Map;
      expect(spring, isNot(contains('pageSnap')));
    });

    test('a v2.10 file takes animation.spring.pageSnap', () {
      final (checked, errors) = _check([_layerV210(body)]);

      expect(problems(errors), isEmpty);
      final spring =
          (checked.files.last.tree['animation']! as Map)['spring']! as Map;
      expect(spring, contains('pageSnap'));
    });
  });

  group('checkThemeKeys the v2.11 media-plate opacity', () {
    test('a v2.11 file takes media-plate in each of the four opacity sets', () {
      final (checked, errors) = _checkMediaPlate([
        layerV211(
          'opacity:\n'
          '  light: { media-plate: 0.6 }\n'
          '  dark: { media-plate: 0.7 }\n'
          '  highContrastLight: { media-plate: 0.8 }\n'
          '  highContrastDark: { media-plate: 0.9 }',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree['opacity'], {
        'light': {'media-plate': 0.6},
        'dark': {'media-plate': 0.7},
        'highContrastLight': {'media-plate': 0.8},
        'highContrastDark': {'media-plate': 0.9},
      });
    });

    for (final colorSet in ['light', 'highContrastDark']) {
      test('a v2.10 file that sets media-plate in an opacity set is '
          'unknown_key at its path: $colorSet', () {
        final (_, errors) = _checkMediaPlate([
          _layerV210('opacity:\n  $colorSet:\n    media-plate: 0.7'),
        ]);

        final path = 'opacity.$colorSet.media-plate';
        expect(problems(errors), [
          'layer1 $path: unknown key "media-plate" [unknown_key]',
        ]);
      });
    }

    test('a flat media-plate is unknown_key at its path in a v2.8 and in a '
        'v2.11 file', () {
      for (final file in [_layerV28, layerV211]) {
        final (_, errors) = _checkMediaPlate([
          file('opacity:\n  media-plate: 0.7'),
        ]);

        const path = 'opacity.media-plate';
        expect(problems(errors), [
          'layer1 $path: unknown key "media-plate" [unknown_key]',
        ]);
      }
    });
  });

  group('checkThemeKeys the v2.4 duration keys', () {
    const keys = {
      'macro': 'animation:\n  duration:\n    macro: 700',
      'transition': 'animation:\n  duration:\n    transition: slow',
    };

    for (final MapEntry(key: name, value: body) in keys.entries) {
      test('a v2.3 bundled or remote file setting animation.duration.$name '
          'is unknown_key at its path', () {
        final (checked, errors) = _check([_layerV23(body)]);

        expect(problems(errors), [
          'layer1 animation.duration.$name: unknown key "$name" [unknown_key]',
        ]);
        expect(
          (checked.files.last.tree['animation']! as Map)['duration'] as Map,
          isNot(contains(name)),
        );
      });
    }

    test('a v2.4 file takes both keys', () {
      final (checked, errors) = _check([
        _layerV24(
          'animation:\n  duration:\n    macro: 700\n    transition: slow',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree['animation'], contains('duration'));
    });
  });

  group('checkThemeKeys unknown keys', () {
    final cases = <(String, String, String)>[
      ('at the root', 'spcae:\n  md: 12', 'spcae'),
      ('in a group', 'space:\n  huge: 99', 'space.huge'),
      (
        'in a color set',
        'color:\n  light:\n    brand:\n      pressed: "#000000"',
        'color.light.brand.pressed',
      ),
      ('a ramp the default lacks', 'palette:\n  pink: {}', 'palette.pink'),
      (
        'a shade the default lacks',
        'palette:\n  brand:\n    25: "#FFFFFF"',
        'palette.brand.25',
      ),
      ('the Figma name layout', 'layout: {}', 'layout'),
      ('the Figma name theme', 'theme: {}', 'theme'),
      ('the Figma name base_color', 'base_color: {}', 'base_color'),
      ('the Figma name font', 'font: {}', 'font'),
      (
        'a root transparent',
        'transparent:\n  black:\n    3: "#00000008"',
        'transparent',
      ),
      ('an asset slot', 'assets:\n  mascot: mascot.png', 'assets.mascot'),
      ('an animation key', 'animation:\n  speed: 1', 'animation.speed'),
      (
        'an animation curve role',
        'animation:\n  curve:\n    bounce: bounceIn',
        'animation.curve.bounce',
      ),
      (
        'a high-contrast key that color.light lacks',
        'color:\n  highContrastLight:\n    brand:\n      pressed: "#000000"',
        'color.highContrastLight.brand.pressed',
      ),
      (
        'a sixth window size under animation.transition',
        'animation:\n  transition:\n    phablet: fade',
        'animation.transition.phablet',
      ),
      ('a second key under opacity', 'opacity:\n  hover: 0.4', 'opacity.hover'),
    ];
    for (final (name, body, path) in cases) {
      test('reports $name', () {
        final key = path.split('.').last;

        expect(_problems(body), [
          'layer1 $path: unknown key "$key" [unknown_key]',
        ]);
      });
    }

    test("an unknown key sits at its key's position and leaves the tree", () {
      final (checked, errors) = _check([layer('spcae:\n  md: 12\nname: x')]);

      expect(errors.sorted.single.line, 2);
      expect(errors.sorted.single.column, 1);
      expect(checked.files.last.tree, {'name': 'x'});
    });
  });

  group('checkThemeKeys maps', () {
    test('a scalar where the default holds a map is expected_map', () {
      const message =
          'layer1 color.light.brand: expected a map, got "#000000" '
          '[expected_map]';

      expect(_problems('color:\n  light:\n    brand: "#000000"'), [message]);
    });

    test('null where the default holds a map is required', () {
      expect(_problems('color:\n  light:\n    brand:'), [
        'layer1 color.light.brand: required [required]',
      ]);
    });

    test('a refused node leaves the tree', () {
      final (checked, _) = _check([layer('color:\n  light:\n    brand: 1')]);

      expect(checked.files.last.tree, {
        'color': {'light': <String, Object?>{}},
      });
    });
  });

  group('checkThemeKeys open maps and tokens', () {
    test('the open maps take any key', () {
      final (checked, errors) = _check([
        layer('''
extensions:
  anything: { deep: [1, 2] }
palette:
  app:
    mango: { 500: "#FFAA00" }
color:
  light:
    app: { mango: "#FFAA00" }
  highContrastDark:
    app: { kiwi: "#00FF00" }'''),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree, {
        'extensions': {
          'anything': {
            'deep': [1, 2],
          },
        },
        'palette': {
          'app': {
            'mango': {'500': '#FFAA00'},
          },
        },
        'color': {
          'light': {
            'app': {'mango': '#FFAA00'},
          },
          'highContrastDark': {
            'app': {'kiwi': '#00FF00'},
          },
        },
      });
    });

    test('an unquoted 500 key matches the default 500', () {
      final (checked, errors) = _check([
        layer('palette:\n  brand:\n    500: "#000000"'),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree, {
        'palette': {
          'brand': {'500': '#000000'},
        },
      });
    });

    test('a token value passes whole, a window-size map included', () {
      final (checked, errors) = _check([
        layer('space:\n  md: { mobile: 12, laptop: 20 }'),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree, {
        'space': {
          'md': {'mobile': 12, 'laptop': 20},
        },
      });
    });

    test('the typography subtree passes untouched', () {
      final (checked, errors) = _check([
        layer('typography:\n  bogus: 1\n  fonts: { x: { family: X } }'),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree, {
        'typography': {
          'bogus': 1,
          'fonts': {
            'x': {'family': 'X'},
          },
        },
      });
    });
  });

  group('checkThemeKeys trees and origins', () {
    test(r'no tree holds $schema; the base is the schema', () {
      final (checked, _) = _check([layer('name: x')]);

      expect(checked.files.first.tree.containsKey(r'$schema'), isFalse);
      expect(checked.files.last.tree, {'name': 'x'});
      expect(checked.schema.base, same(checked.files.first.tree));
    });

    test("a layer's leaf keeps its file, key, and value position", () {
      final (checked, _) = _check([layer('space:\n  md: 12')]);

      expect(checked.files.last.origins['space.md'], (
        source: 1,
        key: (line: 3, column: 3),
        value: (line: 3, column: 7),
      ));
    });
  });

  group('checkThemeKeys border, shadow, and blur', () {
    for (final (body, path) in [
      ('border:\n  xl: 2', 'border.xl'),
      ('shadow:\n  "7": []', 'shadow.7'),
      ('blur:\n  "7": 96', 'blur.7'),
    ]) {
      test('$path, a key the default lacks, is '
          'unknown_key', () {
        expect(_problems(body), [
          'layer1 $path: unknown key "${path.split('.').last}" [unknown_key]',
        ]);
      });
    }

    test('a shadow list passes whole, of any length, '
        'its layer keys unchecked', () {
      final (checked, errors) = _check([
        layer('''
shadow:
  "1":
    - {x: 0, y: 1, blur: 2, spread: 0, color: "#000000", z: 1}
    - {x: 0, y: 0, blur: 1, spread: 0, color: "#000000"}
    - {x: 1, y: 1, blur: 1, spread: 0, color: "#000000"}'''),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree, {
        'shadow': {
          '1': [
            {
              'x': 0,
              'y': 1,
              'blur': 2,
              'spread': 0,
              'color': '#000000',
              'z': 1,
            },
            {'x': 0, 'y': 0, 'blur': 1, 'spread': 0, 'color': '#000000'},
            {'x': 1, 'y': 1, 'blur': 1, 'spread': 0, 'color': '#000000'},
          ],
        },
      });
    });
  });

  group('checkThemeKeys system', () {
    for (final (body, path) in [
      ('system:\n  light:\n    barMode: immersive', 'system.light.barMode'),
      (
        'system:\n  dark:\n    orientations: [portraitUp]',
        'system.dark.orientations',
      ),
      (
        'system:\n  light:\n    appSwitcherLabel: Home',
        'system.light.appSwitcherLabel',
      ),
      (
        'system:\n  highContrastDark:\n    barMode: leanBack',
        'system.highContrastDark.barMode',
      ),
      ('system:\n  sepia: {}', 'system.sepia'),
    ]) {
      test('$path, a key the '
          'default lacks, is unknown_key', () {
        expect(_problems(body), [
          'layer1 $path: unknown key "${path.split('.').last}" [unknown_key]',
        ]);
      });
    }

    test('a high-contrast set takes the keys of its '
        'base set', () {
      final (checked, errors) = _check([
        layer('system:\n  highContrastLight:\n    statusBarIcons: dark'),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree, {
        'system': {
          'highContrastLight': {'statusBarIcons': 'dark'},
        },
      });
    });
  });

  group('checkThemeKeys focus', () {
    for (final (body, path) in [
      (
        'focus:\n  light:\n    outside:\n      dash: true',
        'focus.light.outside.dash',
      ),
      ('focus:\n  dark:\n    inside:\n      gap: 2', 'focus.dark.inside.gap'),
      ('focus:\n  light:\n    hidden: true', 'focus.light.hidden'),
      (
        'focus:\n  highContrastLight:\n    outside:\n      dash: true',
        'focus.highContrastLight.outside.dash',
      ),
    ]) {
      test('$path, a key the '
          'default lacks, is unknown_key', () {
        expect(_problems(body), [
          'layer1 $path: unknown key "${path.split('.').last}" [unknown_key]',
        ]);
      });
    }

    test('a high-contrast focus '
        'set takes the keys of its base set', () {
      final (_, errors) = _check([
        layer('focus:\n  highContrastDark:\n    outside:\n      width: 4'),
      ]);

      expect(problems(errors), isEmpty);
    });
  });
  group('checkThemeKeys component', () {
    test('default-size is one leaf, so its map passes whole '
        'for stage 5 to judge', () {
      final (checked, errors) = _checkComponent([
        layer('component:\n  default-size: { laptop: large }'),
      ]);

      expect(problems(errors), isEmpty);
      final component =
          checked.files.last.tree['component']! as Map<String, Object?>;
      expect(component['default-size'], {'laptop': 'large'});
    });

    const sizeGroup = 'component:\n  badge:\n    height: { small: 1 }';
    const timing =
        'component:\n'
        '  skeleton:\n    shimmer-duration: 900\n    shimmer-band: 80%\n'
        '  indeterminate-progress-bar:\n    cycle: 1900\n'
        '  buffering-bar:\n    cycle: 450';

    test('a size group in a v2.5 file is unknown_key at the group', () {
      expect(problems(_checkComponent([layerV25(sizeGroup)]).$2), [
        'layer1 component.badge: unknown key "badge" [unknown_key]',
      ]);
    });

    test('a group no v2.4 file had in an older file is unknown_key', () {
      final (_, errors) = _checkComponent([
        layerV24('component:\n  skelton:\n    shimmer-duration: 900'),
      ]);

      expect(problems(errors), [
        'layer1 component.skelton: unknown key "skelton" [unknown_key]',
      ]);
    });

    test('a size group in a v2.4 file loads with no error and no value', () {
      final (checked, errors) = _checkComponent([layerV24(sizeGroup)]);

      expect(problems(errors), isEmpty);
      final component =
          checked.files.last.tree['component'] as Map<String, Object?>?;
      expect(component?.containsKey('badge') ?? false, isFalse);
    });

    test('a v2.4 file keeps its default size and four timing keys', () {
      final (checked, errors) = _checkComponent([
        layerV24('$timing\n  default-size: large\n  caret:\n    side: 1'),
      ]);

      expect(problems(errors), isEmpty);
      final component =
          checked.files.last.tree['component']! as Map<String, Object?>;
      expect(component.keys, [
        'skeleton',
        'indeterminate-progress-bar',
        'buffering-bar',
        'default-size',
      ]);
    });

    test('a v2.5 file takes the four timing keys', () {
      final (checked, errors) = _checkComponent([layerV25(timing)]);

      expect(problems(errors), isEmpty);
      final component =
          checked.files.last.tree['component']! as Map<String, Object?>;
      expect(component.keys, [
        'skeleton',
        'indeterminate-progress-bar',
        'buffering-bar',
      ]);
    });

    test('a v2.5 file setting component.disabled-grayscale is unknown_key', () {
      const refused =
          'layer1 component.disabled-grayscale: unknown key '
          '"disabled-grayscale" [unknown_key]';
      expect(
        problems(
          _checkComponent([layerV25('component:\n  disabled-grayscale: true')])
              .$2,
        ),
        [refused],
      );
    });

    test('a v2.5 file setting assets.logo is unknown_key, a v2.6 file takes '
        'it', () {
      const refused = 'layer1 assets.logo: unknown key "logo" [unknown_key]';
      expect(
        problems(
          _checkComponent([layerV25('assets:\n  logo: art/logo.svg')]).$2,
        ),
        [refused],
      );
      expect(
        problems(
          _checkComponent([layerV26('assets:\n  logo: art/logo.svg')]).$2,
        ),
        isEmpty,
      );
    });

    test('a v2.6 file takes component.disabled-grayscale', () {
      final (checked, errors) = _checkComponent([
        layerV26('component:\n  disabled-grayscale: true'),
      ]);

      expect(problems(errors), isEmpty);
      final component =
          checked.files.last.tree['component']! as Map<String, Object?>;
      expect(component['disabled-grayscale'], isTrue);
    });
  });

  group('checkThemeKeys the v2.9 opacity sets', () {
    test('a v2.9 file sets each of the four sets, keeps them apart, and loads '
        'with no error', () {
      final (checked, errors) = _check([
        _layerV29(
          'opacity:\n'
          '  light: { disabled: 0.4, scrim: 0.3 }\n'
          '  dark: { scrim: 0.6 }\n'
          '  highContrastLight: { scrim: 0.7 }\n'
          '  highContrastDark: { disabled: 0.8 }',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree['opacity'], {
        'light': {'disabled': 0.4, 'scrim': 0.3},
        'dark': {'scrim': 0.6},
        'highContrastLight': {'scrim': 0.7},
        'highContrastDark': {'disabled': 0.8},
      });
    });

    test('a key other than disabled or scrim in any set is unknown_key at '
        'its path', () {
      for (final set in ['light', 'dark', 'highContrastLight']) {
        expect(_problems2('opacity:\n  $set:\n    shade: 0.2'), [
          'layer1 opacity.$set.shade: unknown key "shade" [unknown_key]',
        ]);
      }
    });

    test('a flat disabled or scrim is unknown_key at its path', () {
      expect(_problems2('opacity:\n  disabled: 0.4\n  scrim: 0.3'), [
        'layer1 opacity.disabled: unknown key "disabled" [unknown_key]',
        'layer1 opacity.scrim: unknown key "scrim" [unknown_key]',
      ]);
    });

    test('a file below v2.9 writes flat keys, which read as the value of '
        'both the light and the dark set', () {
      final (checked, errors) = _check([
        _layerV28('opacity:\n  disabled: 0.4\n  scrim: 0.3'),
      ]);

      expect(problems(errors), isEmpty);
      expect(checked.files.last.tree['opacity'], {
        'light': {'disabled': 0.4, 'scrim': 0.3},
        'dark': {'disabled': 0.4, 'scrim': 0.3},
      });
    });

    test('a file below v2.9 that writes a set map is unknown_key at that '
        'map', () {
      final (checked, errors) = _check([
        _layerV28('opacity:\n  highContrastLight:\n    scrim: 0.7'),
        layer('opacity:\n  dark: { scrim: 0.7 }'),
      ]);

      const overlay =
          'layer1 opacity.highContrastLight: unknown key "highContrastLight" '
          '[unknown_key]';
      expect(problems(errors), [
        overlay,
        'layer2 opacity.dark: unknown key "dark" [unknown_key]',
      ]);
      expect(checked.files[1].tree['opacity'], isEmpty);
    });

    test('a flat key of an older file keeps the origin of the key the author '
        'wrote on both sets', () {
      final (checked, _) = _check([layer('opacity:\n  scrim: 0.3')]);
      final origins = checked.files.last.origins;

      expect(origins['opacity.light.scrim']?.value?.line, 3);
      expect(origins['opacity.dark.scrim'], origins['opacity.light.scrim']);
      expect(origins, isNot(contains('opacity.scrim')));
    });
  });

  group('checkThemeKeys the v2.8 asset slot pair keys', () {
    const pair = 'assets:\n  logo: { light: a.svg, dark: b.svg }';

    test('a v2.7 file that sets a slot pair reports each pair key as '
        'unknown', () {
      final (checked, errors) = _check([_layerV27(pair)]);

      expect(problems(errors), [
        'layer1 assets.logo.light: unknown key "light" [unknown_key]',
        'layer1 assets.logo.dark: unknown key "dark" [unknown_key]',
      ]);
      expect((checked.files.last.tree['assets']! as Map)['logo'], isNull);
    });

    test('a v2.8 slot pair takes light and dark', () {
      final (checked, errors) = _check([_layerV28(pair)]);

      expect(problems(errors), isEmpty);
      expect((checked.files.last.tree['assets']! as Map)['logo'], {
        'light': 'a.svg',
        'dark': 'b.svg',
      });
    });

    test('a v2.8 slot pair with a third key reports that key alone', () {
      final (checked, errors) = _check([
        _layerV28('assets:\n  logo: { light: a.svg, mid: c.svg, dark: b.svg }'),
      ]);

      expect(problems(errors), [
        'layer1 assets.logo.mid: unknown key "mid" [unknown_key]',
      ]);
      expect((checked.files.last.tree['assets']! as Map)['logo'], {
        'light': 'a.svg',
        'dark': 'b.svg',
      });
    });

    for (final (version, file, expected) in [
      ('v2.0', layer, 'expected a path, got {}'),
      ('v2.7', _layerV27, 'expected a path, got {}'),
      ('v2.8', _layerV28, 'expected a path or a light and dark pair, got {}'),
    ]) {
      test('an empty map in a slot of a $version file reports invalid_asset '
          'at the slot', () {
        final (checked, errors) = _check([file('assets:\n  loading: {}')]);

        expect(problems(errors), [
          'layer1 assets.loading: $expected [invalid_asset]',
        ]);
        expect((checked.files.last.tree['assets']! as Map)['loading'], isNull);
      });
    }

    test('a slot path loads in a v2.0 file', () {
      expect(
        problems(_check([layer('assets:\n  loading: a.png')]).$2),
        isEmpty,
      );
    });
  });
}
