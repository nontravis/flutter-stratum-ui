import 'package:flutter_stratum_ui/src/themes/config/escape_text.dart';
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/check_keys.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/load.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme_fixtures.dart';

/// [baseYaml] with the default `illustrations` group: no files, three roles.
final String _base = baseYaml.replaceFirst(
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

/// Each error stages 1 to 5 report for [base] and [layers], as
/// `<source> <path>: <message> [<code>]`.
List<String> _problems(List<String> layers, {String? base}) {
  final all = sources(layers, base: base ?? _base);
  try {
    parseThemeValues(
      base: all.first,
      layers: all.sublist(1),
      googleFontExists: (name) => true,
    );
  } on StratumThemeFormatException catch (failure) {
    return [
      for (final error in failure.errors)
        '${error.source} ${error.path}: ${error.message} [${error.code.key}]',
    ];
  }
  return const [];
}

/// The reserved-character line for [key] and [char] at [path] of [source].
String _refused(String source, String path, String key, String char) =>
    '$source $path: key "$key" holds the reserved character "$char" '
    '[reserved_char]';

typedef _Spot = ({
  String label,
  String Function(String key) body,
  String Function(String key) path,
  String goodKey,
});

final _spots = <_Spot>[
  (
    label: 'an illustration name',
    body: (key) =>
        _layerV22('illustrations:\n  files:\n    "$key": images/a.svg'),
    path: (key) => 'illustrations.files.$key',
    goodKey: 'team-light',
  ),
  (
    label: 'a palette ramp name',
    body: (key) => layer('palette:\n  app:\n    "$key": { 500: "#FFAA00" }'),
    path: (key) => 'palette.app.$key',
    goodKey: 'mango-red',
  ),
  (
    label: 'a palette shade key',
    body: (key) =>
        layer('palette:\n  app:\n    mango:\n      "$key": "#FFAA00"'),
    path: (key) => 'palette.app.mango.$key',
    goodKey: '5-5',
  ),
  (
    label: 'a typography font key',
    body: (key) =>
        layer('typography:\n  fonts:\n    "$key": { family: Inter }'),
    path: (key) => 'typography.fonts.$key',
    goodKey: 'inter-bold',
  ),
  (
    label: 'a typography family tag',
    body: (key) =>
        layer('typography:\n  families:\n    "$key": { header: inter }'),
    path: (key) => 'typography.families.$key',
    goodKey: 'th_TH',
  ),
  (
    label: 'an extensions key at depth 1',
    body: (key) => layer('extensions:\n  "$key": 1'),
    path: (key) => 'extensions.$key',
    goodKey: 'brand-x',
  ),
  (
    label: 'an extensions key at depth 2',
    body: (key) => layer('extensions:\n  brand:\n    "$key": 1'),
    path: (key) => 'extensions.brand.$key',
    goodKey: 'brand-x',
  ),
  (
    label: 'an extensions key inside a list item',
    body: (key) => layer('extensions:\n  brand:\n    - { "$key": 1 }'),
    path: (key) => 'extensions.brand.0.$key',
    goodKey: 'brand-x',
  ),
];

void main() {
  group('a key that holds . { or } in an open map', () {
    for (final spot in _spots) {
      test('${spot.label} is reserved_char at its path, and only that', () {
        expect(_problems([spot.body(spot.goodKey)]), isEmpty);
        expect(_problems([spot.body('team.light')]), [
          _refused('layer1', spot.path('team.light'), 'team.light', '.'),
        ]);
      });
    }

    for (final set in [
      'light',
      'dark',
      'highContrastLight',
      'highContrastDark',
    ]) {
      test('an app color name of color.$set.app is reserved_char and gets no '
          'pairing or unknown_key error', () {
        expect(
          _problems([
            layer('color:\n  $set:\n    app: { "my.brand": "#FFAA00" }'),
          ]),
          [_refused('layer1', 'color.$set.app.my.brand', 'my.brand', '.')],
        );
      });
    }

    for (final (key, char) in [
      ('a{b', '{'),
      ('a}b', '}'),
      ('{a}', '{'),
      ('a.b{', '.'),
    ]) {
      test('the key "$key" names the character "$char"', () {
        expect(_problems([layer('extensions:\n  "$key": 1')]), [
          _refused('layer1', 'extensions.$key', key, char),
        ]);
      });
    }

    test('the error sits at the key, and the message escapes the key', () {
      final all = sources([layer('extensions:\n  "a.é": 1')], base: _base);
      final errors = errorsFor(all);
      checkThemeKeys(loadThemes(all, errors), errors);

      expect(errors.sorted.single.line, 3);
      expect(errors.sorted.single.column, 3);
      final message = errors.sorted.single.message;
      expect(message, isNot(contains('é')));
      expect(
        message,
        'key "${escapeZipText('a.é')}" holds the reserved character "."',
      );
    });

    test('a YAML number key is checked by its text form', () {
      expect(
        _problems([
          _layerV22('illustrations:\n  files:\n    1.5: images/a.svg'),
        ]),
        [_refused('layer1', 'illustrations.files.1.5', '1.5', '.')],
      );
      expect(_problems([layer('extensions:\n  0.5: x')]), [
        _refused('layer1', 'extensions.0.5', '0.5', '.'),
      ]);
      expect(_problems([layer('extensions:\n  15: x')]), isEmpty);
    });
  });

  group('a refused key and its value', () {
    test('the value is not read: no other error comes from it', () {
      expect(
        _problems([
          _layerV22(
            'illustrations:\n  files:\n    "team.light": { light: 12 }',
          ),
          layer('typography:\n  fonts:\n    "a.b": 12'),
          layer('palette:\n  app:\n    "m.n": { 500: nope }'),
        ]),
        [
          _refused(
            'layer1',
            'illustrations.files.team.light',
            'team.light',
            '.',
          ),
          _refused('layer2', 'typography.fonts.a.b', 'a.b', '.'),
          _refused('layer3', 'palette.app.m.n', 'm.n', '.'),
        ],
      );
    });

    test('the refused key leaves the tree; its siblings stay', () {
      final all = sources([
        _layerV22(
          'illustrations:\n'
          '  files:\n'
          '    team.light: images/x.svg\n'
          '    team: { light: images/a.svg, dark: images/b.svg }',
        ),
      ], base: _base);
      final errors = errorsFor(all);
      final checked = checkThemeKeys(loadThemes(all, errors), errors);

      final files = checked.files.last;
      expect(files.tree['illustrations'], {
        'files': {
          'team': {'light': 'images/a.svg', 'dark': 'images/b.svg'},
        },
      });
      expect(
        files.origins['illustrations.files.team.light']?.key?.line,
        5,
        reason: 'the origin is the pair half, not the refused key',
      );
    });

    test('every other error of the file and of the other files still comes '
        'in the same report', () {
      expect(
        _problems([
          layer('extensions:\n  "a.b": 1\nspace:\n  nope: 4'),
          layer('radius:\n  nope: 4\nextensions:\n  c: { "d{e": 2 }'),
          layer('space:\n  "a.b": 4\nextensions:\n  "f}g": 3'),
        ]),
        [
          _refused('layer1', 'extensions.a.b', 'a.b', '.'),
          'layer1 space.nope: unknown key "nope" [unknown_key]',
          'layer2 radius.nope: unknown key "nope" [unknown_key]',
          _refused('layer2', 'extensions.c.d{e', 'd{e', '{'),
          'layer3 space.a.b: unknown key "a.b" [unknown_key]',
          _refused('layer3', 'extensions.f}g', 'f}g', '}'),
        ],
      );
    });
  });

  group('a file is refused before the merge', () {
    test('the pair of one file: team.light beside team is one error', () {
      expect(
        _problems([
          _layerV22(
            'illustrations:\n'
            '  files:\n'
            '    team.light: images/x.svg\n'
            '    team: { light: images/a.svg, dark: images/b.svg }',
          ),
        ]),
        [
          _refused(
            'layer1',
            'illustrations.files.team.light',
            'team.light',
            '.',
          ),
        ],
      );
    });

    test('the pair of two layers: the dotted key of the later layer is '
        'refused', () {
      expect(
        _problems([
          _layerV22(
            'illustrations:\n  files:\n    team: '
            '{ light: images/a.svg, dark: images/b.svg }',
          ),
          _layerV22('illustrations:\n  files:\n    "team.light": images/x.svg'),
        ]),
        [
          _refused(
            'layer2',
            'illustrations.files.team.light',
            'team.light',
            '.',
          ),
        ],
      );
    });

    test('the pair of two layers: the dotted key of the earlier layer is '
        'refused', () {
      expect(
        _problems([
          _layerV22('illustrations:\n  files:\n    "team.light": images/x.svg'),
          _layerV22(
            'illustrations:\n  files:\n    team: '
            '{ light: images/a.svg, dark: images/b.svg }',
          ),
        ]),
        [
          _refused(
            'layer1',
            'illustrations.files.team.light',
            'team.light',
            '.',
          ),
        ],
      );
    });

    test('the package default is refused too', () {
      final base = _base.replaceFirst(
        'extensions: {}',
        'extensions:\n  "a.b": 1',
      );

      expect(_problems(const [], base: base), [
        _refused('base', 'extensions.a.b', 'a.b', '.'),
      ]);
    });

    for (final (version, line) in [('v2.0', layer), ('v2.5', layerV25)]) {
      test('a $version file is refused the same way', () {
        expect(
          _problems([line('palette:\n  app:\n    "a.b": { 500: "#FFAA00" }')]),
          [_refused('layer1', 'palette.app.a.b', 'a.b', '.')],
        );
      });
    }
  });
}
