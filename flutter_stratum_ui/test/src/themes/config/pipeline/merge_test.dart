import 'dart:io';

import 'package:flutter_stratum_ui/src/themes/config/pipeline/check_keys.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/load.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/merge.dart';
import 'package:flutter_stratum_ui/src/themes/config/reader.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme_fixtures.dart';

/// Runs stages 1 to 3 on the base fixture and [layers].
(MergedTheme, ThemeErrors) _merge(List<String> layers) {
  final all = sources(layers);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  return (mergeThemes(checkThemeKeys(roots, errors), errors), errors);
}

/// The value at the dotted [path] of [tree].
Object? _at(Map<String, Object?> tree, String path) {
  Object? node = tree;
  for (final key in path.split('.')) {
    node = (node! as Map<String, Object?>)[key];
  }
  return node;
}

/// [baseYaml] with the default `illustrations` group: one single file, one
/// pair, and three roles.
final String _illustrationBase = baseYaml.replaceFirst(
  'extensions: {}',
  'illustrations:\n'
      '  files:\n'
      '    hero: hero.svg\n'
      '    team: { light: team.svg, dark: team-dark.svg }\n'
      '  roles:\n'
      '    ink: "#111111"\n'
      '    accent: "#2563EB"\n'
      '    fill: "#F5F6F7"\n'
      'extensions: {}',
);

/// A layer file with the `v2.2` `$schema` line.
String _layerV22(String body) => '\$schema: stratum-theme/v2.2.0\n$body';

/// A layer file with the `v2.8` `$schema` line, the first that takes a pair in
/// an asset slot.
String _layerV28(String body) => '\$schema: stratum-theme/v2.8.0\n$body';

/// A layer file with the `v2.9` `$schema` line, the first that takes the
/// `light`, `dark`, and high-contrast sets of the `opacity` group.
String _layerV29(String body) => '\$schema: stratum-theme/v2.9.0\n$body';

/// Runs stages 1 to 3 on the illustration base and [layers].
MergedTheme _mergeIllustrations(List<String> layers) {
  final all = sources(layers, base: _illustrationBase);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  final merged = mergeThemes(checkThemeKeys(roots, errors), errors);
  expect(problems(errors), isEmpty, reason: 'stages 2 and 3');
  return merged;
}

/// Runs stages 1 to 3 on the component base and [layers].
MergedTheme _mergeComponent(List<String> layers) {
  final all = sources(layers, base: componentTimingBaseYaml);
  final errors = errorsFor(all);
  final roots = loadThemes(all, errors);
  expect(problems(errors), isEmpty, reason: 'stage 1');
  final merged = mergeThemes(checkThemeKeys(roots, errors), errors);
  expect(problems(errors), isEmpty, reason: 'stages 2 and 3');
  return merged;
}

void main() {
  group('mergeThemes layers', () {
    test('maps merge by key and values replace', () {
      final (merged, errors) = _merge([
        layer('color:\n  light:\n    brand:\n      normal: "#000000"'),
      ]);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'color.light.brand.normal'), '#000000');
      expect(
        _at(merged.tree, 'color.light.brand.hover'),
        '{palette.brand.600}',
      );
    });

    test('three files merge in order and each path keeps the origin of the '
        'last file that wrote it', () {
      final (merged, _) = _merge([
        layer('space:\n  md: 12\n  lg: 22'),
        layer('space:\n  md: 10'),
      ]);

      expect(_at(merged.tree, 'space.md'), 10);
      expect(_at(merged.tree, 'space.lg'), 22);
      expect(merged.origins['space.md']?.source, 2);
      expect(merged.origins['space.lg']?.source, 1);
      expect(merged.origins['radius.sm']?.source, 0);
    });

    test('a window-size token is one leaf: a map replaces the whole token', () {
      final (merged, _) = _merge([layer('space:\n  gutter: { mobile: 12 }')]);

      expect(_at(merged.tree, 'space.gutter'), {'mobile': 12});
    });

    test('a layer that omits macro and the transition level reads them from '
        'the package default with no error', () {
      final (merged, errors) = _merge([
        layer('animation:\n  duration:\n    fast: 90'),
      ]);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'animation.duration.fast'), 90);
      expect(_at(merged.tree, 'animation.duration.macro'), 600);
      expect(_at(merged.tree, 'animation.duration.transition'), 'verySlow');
    });

    test(r'$schema does not merge', () {
      final (merged, _) = _merge([layer('name: x')]);

      expect(merged.tree.containsKey(r'$schema'), isFalse);
      expect(merged.tree['name'], 'x');
    });
  });

  group('mergeThemes package default roles', () {
    test('an app theme with no scrollbar role reads each macOS and Windows '
        'scrollbar role from the package default in both modes', () {
      final all = sources([
        layer('color:\n  light:\n    misc:\n      highlight: "#112233"'),
      ], base: File('assets/themes/default/theme.yaml').readAsStringSync());
      final errors = errorsFor(all);
      final merged = mergeThemes(
        checkThemeKeys(loadThemes(all, errors), errors),
        errors,
      );

      expect(problems(errors), isEmpty);
      const roles = {
        'scrollbar-macos-thumb': ('#0000003D', '#6B6B6B'),
        'scrollbar-macos-border': ('#DEDEDE', '#3D3D3D'),
        'scrollbar-windows-track': ('#F1F1F1', '#424242'),
        'scrollbar-windows-thumb': ('#C1C1C1', '#686868'),
        'scrollbar-windows-arrow': ('#505050', '#FFFFFF'),
      };
      for (final MapEntry(key: role, value: (light, dark)) in roles.entries) {
        expect(_at(merged.tree, 'color.light.misc.$role'), light, reason: role);
        expect(_at(merged.tree, 'color.dark.misc.$role'), dark, reason: role);
      }
    });
  });

  group('mergeThemes app colors', () {
    test('a name in only one of light.app and dark.app is required at the '
        'other, at the position of the entry that exists', () {
      final (_, errors) = _merge([
        layer('''
color:
  light:
    app:
      mango: "#FFAA00"
  dark:
    app:
      kiwi: "#00FF00"'''),
      ]);

      const mangoRequired =
          'layer1 color.dark.app.mango: '
          'required; color.light.app.mango has no dark value [required]';
      const kiwiRequired =
          'layer1 color.light.app.kiwi: '
          'required; color.dark.app.kiwi has no light value [required]';
      expect(problems(errors), [mangoRequired, kiwiRequired]);
      expect(
        [for (final error in errors.sorted) (error.line, error.column)],
        [(5, 7), (8, 7)],
      );
    });

    test('a high-contrast app name that light.app lacks is unknown_key and '
        'leaves the overlay', () {
      final (merged, errors) = _merge([
        layer('color:\n  highContrastLight:\n    app:\n      mango: "#000000"'),
      ]);

      const mangoUnknown =
          'layer1 color.highContrastLight.app.mango: '
          'no color "mango" in color.light.app [unknown_key]';
      expect(problems(errors), [mangoUnknown]);
      expect(_at(merged.tree, 'color.highContrastLight.app'), isEmpty);
    });
  });

  group('mergeThemes high-contrast sets', () {
    test('come out full, inherited leaves keeping their base-set origin', () {
      final (merged, _) = _merge([]);

      expect(
        _at(merged.tree, 'color.highContrastLight.brand.hover'),
        '{palette.brand.600}',
      );
      expect(_at(merged.tree, 'color.highContrastDark.background.control'), {
        'input-disabled': '{transparent.white.3}',
      });
      expect(
        merged.origins['color.highContrastLight.brand.hover'],
        merged.origins['color.light.brand.hover'],
      );
      expect(merged.inherited, contains('color.highContrastLight.brand.hover'));
    });

    test('an inherited alias into the base set points into the overlay', () {
      final (merged, _) = _merge([]);

      expect(
        _at(merged.tree, 'color.highContrastLight.button.primary.normal'),
        '{color.highContrastLight.brand.normal}',
      );
      expect(
        _at(merged.tree, 'color.highContrastDark.button.primary.normal'),
        '{color.highContrastDark.brand.normal}',
      );
    });

    test('an explicit overlay value stays as written and is not inherited', () {
      final (merged, _) = _merge([
        layer('''
color:
  highContrastLight:
    button:
      primary:
        normal: "{color.light.brand.hover}"'''),
      ]);

      const path = 'color.highContrastLight.button.primary.normal';
      expect(_at(merged.tree, path), '{color.light.brand.hover}');
      expect(merged.inherited, isNot(contains(path)));
      expect(merged.origins[path]?.source, 1);
    });

    test("the overlay wins over a higher layer's change to the base set", () {
      final (merged, _) = _merge([
        layer(
          'color:\n  highContrastLight:\n    brand:\n'
          '      normal: "{palette.brand.700}"',
        ),
        layer('color:\n  light:\n    brand:\n      normal: "#000000"'),
      ]);

      expect(_at(merged.tree, 'color.light.brand.normal'), '#000000');
      expect(
        _at(merged.tree, 'color.highContrastLight.brand.normal'),
        '{palette.brand.700}',
      );
    });
  });
  group('mergeThemes opacity sets', () {
    test('lay each high-contrast overlay over its base set, so a key it '
        'leaves out takes the merged base value', () {
      final (merged, errors) = _merge([
        _layerV29(
          'opacity:\n'
          '  light: { disabled: 0.3 }\n'
          '  dark: { disabled: 0.4, scrim: 0.6 }\n'
          '  highContrastLight: { scrim: 0.7 }',
        ),
      ]);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'opacity.highContrastLight'), {
        'disabled': 0.3,
        'scrim': 0.7,
      });
      expect(_at(merged.tree, 'opacity.highContrastDark'), {
        'disabled': 0.4,
        'scrim': 0.6,
      });
    });

    test('media-plate: a high-contrast set that leaves it out takes the '
        'merged base value', () {
      final all = sources([
        layerV211('opacity:\n  light: { media-plate: 0.7 }'),
      ], base: mediaPlateBaseYaml);
      final errors = errorsFor(all);
      final roots = loadThemes(all, errors);
      final merged = mergeThemes(checkThemeKeys(roots, errors), errors);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'opacity.highContrastLight.media-plate'), 0.7);
      expect(
        merged.inherited,
        contains('opacity.highContrastLight.media-plate'),
      );
    });

    test('keep the overlay value an app wrote and inherit the one it did '
        'not', () {
      final (merged, _) = _merge([
        _layerV29('opacity:\n  highContrastLight:\n    disabled: 0.8'),
      ]);

      expect(_at(merged.tree, 'opacity.highContrastLight'), {
        'disabled': 0.8,
        'scrim': 0.5,
      });
      expect(
        merged.inherited,
        isNot(contains('opacity.highContrastLight.disabled')),
      );
      expect(merged.inherited, contains('opacity.highContrastLight.scrim'));
      expect(merged.origins['opacity.highContrastLight.disabled']?.source, 1);
      expect(
        merged.origins['opacity.highContrastLight.scrim'],
        merged.origins['opacity.light.scrim'],
      );
    });

    test('a file below v2.9 writes flat keys that set both the light and '
        'the dark set, and the high-contrast sets inherit what they omit', () {
      final (merged, errors) = _merge([
        layer('opacity:\n  disabled: 0.3\n  scrim: 0.4'),
      ]);

      expect(problems(errors), isEmpty);
      for (final set in ['light', 'dark']) {
        expect(_at(merged.tree, 'opacity.$set'), {
          'disabled': 0.3,
          'scrim': 0.4,
        });
      }
      expect(_at(merged.tree, 'opacity.highContrastDark'), {
        'disabled': 0.3,
        'scrim': 0.4,
      });
      expect(merged.origins['opacity.dark.scrim']?.source, 1);
      expect(merged.inherited, contains('opacity.dark.scrim'));
      expect(merged.inherited, isNot(contains('opacity.light.scrim')));
    });

    test('a later file that sets only the light set leaves the dark copy of '
        'the older flat key to report for itself', () {
      final (merged, _) = _merge([
        layer('opacity:\n  scrim: 0.4'),
        _layerV29('opacity:\n  light: { scrim: 0.9 }'),
      ]);

      expect(_at(merged.tree, 'opacity.light.scrim'), 0.9);
      expect(_at(merged.tree, 'opacity.dark.scrim'), 0.4);
      expect(merged.inherited, isNot(contains('opacity.dark.scrim')));
      expect(merged.origins['opacity.dark.scrim']?.source, 1);
    });

    test('a later v2.9 file that sets the dark set takes the dark value back '
        'from an older file', () {
      final (merged, _) = _merge([
        layer('opacity:\n  scrim: 0.4'),
        _layerV29('opacity:\n  dark: { scrim: 0.9 }'),
      ]);

      expect(_at(merged.tree, 'opacity.light.scrim'), 0.4);
      expect(_at(merged.tree, 'opacity.dark.scrim'), 0.9);
      expect(merged.inherited, isNot(contains('opacity.dark.scrim')));
      expect(merged.origins['opacity.dark.scrim']?.source, 2);
    });
  });

  group('mergeThemes component', () {
    test('a layer default-size map replaces the base value '
        'whole', () {
      final merged = _mergeComponent([
        layer('component:\n  default-size: { desktop: large }'),
      ]);

      expect(_at(merged.tree, 'component.default-size'), {'desktop': 'large'});
      expect(merged.origins['component.default-size']?.source, 1);
    });

    test('a layer map replaces a base default-size map whole, '
        'not key by key', () {
      final all = sources(
        [layer('component:\n  default-size: { tablet: small }')],
        base: componentBaseYaml.replaceFirst(
          'default-size: medium',
          'default-size: { mobile: large, desktop: huge }',
        ),
      );
      final errors = errorsFor(all);
      final roots = loadThemes(all, errors);
      final merged = mergeThemes(checkThemeKeys(roots, errors), errors);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'component.default-size'), {'tablet': 'small'});
    });

    test('a layer scalar replaces a base default-size map '
        'whole, dropping its per-size entries', () {
      final all = sources(
        [layer('component:\n  default-size: large')],
        base: componentBaseYaml.replaceFirst(
          'default-size: medium',
          'default-size: { mobile: large, desktop: huge }',
        ),
      );
      final errors = errorsFor(all);
      final roots = loadThemes(all, errors);
      final merged = mergeThemes(checkThemeKeys(roots, errors), errors);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'component.default-size'), 'large');
      expect(merged.origins['component.default-size']?.source, 1);
    });

    test('a timing value merges key by key over the base', () {
      final merged = _mergeComponent([
        layer('component:\n  skeleton:\n    shimmer-duration: 900'),
      ]);

      expect(_at(merged.tree, 'component.skeleton'), {
        'shimmer-duration': 900,
        'shimmer-band': '80%',
      });
      expect(merged.origins['component.skeleton.shimmer-duration']?.source, 1);
      expect(merged.origins['component.skeleton.shimmer-band']?.source, 0);
    });
  });

  group('mergeThemes illustrations', () {
    test('an app pair overrides a default single file as one value', () {
      final merged = _mergeIllustrations([
        _layerV22(
          'illustrations:\n  files:\n'
          '    hero: { light: a.svg, dark: b.svg }',
        ),
      ]);

      expect(_at(merged.tree, 'illustrations.files.hero'), {
        'light': 'a.svg',
        'dark': 'b.svg',
      });
      expect(merged.origins['illustrations.files.hero']?.source, 1);
    });

    test('an app pair overrides a default pair as one value', () {
      final merged = _mergeIllustrations([
        _layerV22('illustrations:\n  files:\n    team: { light: a.svg }'),
      ]);

      expect(_at(merged.tree, 'illustrations.files.team'), {'light': 'a.svg'});
    });

    test('an app single file overrides a default pair as one value', () {
      final merged = _mergeIllustrations([
        _layerV22('illustrations:\n  files:\n    team: a.svg'),
      ]);

      expect(_at(merged.tree, 'illustrations.files.team'), 'a.svg');
    });

    test('a name only the default theme sets stays beside an app name', () {
      final merged = _mergeIllustrations([
        _layerV22('illustrations:\n  files:\n    other: o.svg'),
      ]);

      expect(_at(merged.tree, 'illustrations.files'), {
        'hero': 'hero.svg',
        'team': {'light': 'team.svg', 'dark': 'team-dark.svg'},
        'other': 'o.svg',
      });
    });

    test('illustrations.roles merges per role key', () {
      final merged = _mergeIllustrations([
        _layerV22('illustrations:\n  roles:\n    ink: "#000000"'),
      ]);

      expect(_at(merged.tree, 'illustrations.roles'), {
        'ink': '#000000',
        'accent': '#2563EB',
        'fill': '#F5F6F7',
      });
    });
  });

  group('mergeThemes asset slots', () {
    const lowerPair = 'assets:\n  loading: { light: a.svg, dark: b.svg }';

    test("an app layer's slot pair replaces a lower layer's pair whole, "
        'never key by key', () {
      final (merged, errors) = _merge([
        _layerV28(lowerPair),
        _layerV28('assets:\n  loading: { light: c.svg }'),
      ]);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'assets.loading'), {'light': 'c.svg'});
      expect(merged.origins['assets.loading']?.source, 2);
      expect(merged.origins['assets.loading.light']?.source, 2);
      expect(merged.origins['assets.loading.dark'], isNull);
    });

    test('a slot stays one value when the package default holds a pair '
        'there', () {
      final base = baseYaml
          .replaceFirst('v2.1.0', 'v2.8.0')
          .replaceFirst(
            '  loading:\n',
            '  loading: { light: a.svg, dark: b.svg }\n',
          );
      MergedTheme mergeOverBase(String slot) {
        final all = sources([
          _layerV28('assets:\n  loading: $slot'),
        ], base: base);
        final errors = errorsFor(all);
        final merged = mergeThemes(
          checkThemeKeys(loadThemes(all, errors), errors),
          errors,
        );
        expect(problems(errors), isEmpty);
        return merged;
      }

      expect(_at(mergeOverBase('e.svg').tree, 'assets.loading'), 'e.svg');
      expect(_at(mergeOverBase('{ light: c.svg }').tree, 'assets.loading'), {
        'light': 'c.svg',
      });
    });

    test("an app layer's slot path replaces a lower layer's pair", () {
      final (merged, errors) = _merge([
        _layerV28(lowerPair),
        _layerV28('assets:\n  loading: e.svg'),
      ]);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'assets.loading'), 'e.svg');
    });

    test('an empty slot over a lower pair leaves the slot empty', () {
      final (merged, errors) = _merge([
        _layerV28(lowerPair),
        _layerV28('assets:\n  loading: ""'),
      ]);

      expect(problems(errors), isEmpty);
      expect(_at(merged.tree, 'assets.loading'), '');
    });
  });
}
