import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/load.dart';
import 'package:flutter_stratum_ui/src/themes/config/reader.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import '../theme_fixtures.dart';

/// Runs stage 1 on the base fixture and [layers].
(List<YamlMap>, ThemeErrors) _load(List<String> layers) {
  final all = sources(layers);
  final errors = errorsFor(all);
  return (loadThemes(all, errors), errors);
}

void main() {
  test('returns the root map of every file when all of them load', () {
    final (roots, errors) = _load([layer('name: ocean')]);

    expect(problems(errors), isEmpty);
    expect(roots, hasLength(2));
    expect(roots.last['name'], 'ocean');
  });

  test('reports a syntax error in each of two files, a duplicate key '
      'included, with the position of each', () {
    final (_, errors) = _load([
      layer('space:\n\tmd: 16'),
      layer('name: a\nname: b'),
    ]);

    expect(errors.sorted, const [
      StratumThemeFormatError(
        code: StratumThemeErrorCode.yamlSyntax,
        source: 'layer1',
        path: '',
        message: 'Tab characters are not allowed as indentation.',
        line: 3,
        column: 1,
      ),
      StratumThemeFormatError(
        code: StratumThemeErrorCode.yamlSyntax,
        source: 'layer2',
        path: '',
        message: 'Duplicate mapping key.',
        line: 3,
        column: 1,
      ),
    ]);
  });

  group('two mapping keys that read as one name', () {
    const cases = [
      ('an int and its string', '1', '"1"'),
      ('a null and its string', '~', '"null"'),
      ('a boolean and its string', 'true', '"true"'),
    ];
    for (final (name, first, second) in cases) {
      test('$name are a duplicate mapping key at the second key', () {
        final (_, errors) = _load([layer('space:\n  $first: 1\n  $second: 2')]);

        expect(errors.sorted, const [
          StratumThemeFormatError(
            code: StratumThemeErrorCode.yamlSyntax,
            source: 'layer1',
            path: '',
            message: 'Duplicate mapping key.',
            line: 4,
            column: 3,
          ),
        ]);
      });
    }

    test('colliding illustration names throw a format exception, not a '
        'TypeError', () {
      final yaml = layer('''
illustrations:
  files:
    1: { light: a.svg, dark: b.svg }
    "1": c.svg''').replaceFirst('v2.0.0', 'v2.2.0');

      expect(
        () => StratumThemeConfig.parse(
          base: sources(
            const [],
            base: baseYaml.replaceFirst(
              'extensions: {}',
              'illustrations:\n  files: {}\nextensions: {}',
            ),
          ).single,
          layers: [
            StratumThemeSource(
              id: 'layer1',
              folder: 'themes/layer1',
              yaml: yaml,
            ),
          ],
        ),
        throwsA(isA<StratumThemeFormatException>()),
      );
    });
  });

  test('reports a list root and an empty file as expected_map at the root; '
      'the empty file has no position', () {
    final (_, errors) = _load(['- a\n- b', '']);

    expect(errors.sorted, const [
      StratumThemeFormatError(
        code: StratumThemeErrorCode.expectedMap,
        source: 'layer1',
        path: '',
        message: 'expected a map, got [a, b]',
        line: 1,
        column: 1,
      ),
      StratumThemeFormatError(
        code: StratumThemeErrorCode.expectedMap,
        source: 'layer2',
        path: '',
        message: 'expected a map, got null',
      ),
    ]);
  });

  group(r'$schema', () {
    final cases = <(String, String, StratumThemeErrorCode, String, int?)>[
      (
        'absent',
        'name: ocean',
        StratumThemeErrorCode.required,
        'required',
        null,
      ),
      (
        'a number',
        r'$schema: 1',
        StratumThemeErrorCode.expectedString,
        'expected a string, got 1',
        10,
      ),
      (
        'without the v',
        r'$schema: stratum-theme/1.0.0',
        StratumThemeErrorCode.unsupportedSchema,
        'expected "stratum-theme/v<major>.<minor>.<patch>", '
            'got "stratum-theme/1.0.0"',
        10,
      ),
      (
        'without the name',
        r'$schema: v1.0',
        StratumThemeErrorCode.unsupportedSchema,
        'expected "stratum-theme/v<major>.<minor>.<patch>", got "v1.0"',
        10,
      ),
      (
        'a newer minor',
        r'$schema: stratum-theme/v2.11.0',
        StratumThemeErrorCode.unsupportedSchema,
        'theme needs stratum-theme v2.11; this app reads up to v2.10',
        10,
      ),
      (
        'another major',
        r'$schema: stratum-theme/v3.0.0',
        StratumThemeErrorCode.unsupportedSchema,
        'theme needs stratum-theme v3.0; this app reads up to v2.10',
        10,
      ),
    ];
    for (final (name, yaml, code, message, column) in cases) {
      test('reports $name', () {
        final (_, errors) = _load([yaml]);

        expect(errors.sorted, [
          StratumThemeFormatError(
            code: code,
            source: 'layer1',
            path: r'$schema',
            message: message,
            line: column == null ? null : 1,
            column: column,
          ),
        ]);
      });
    }

    test('accepts a newer patch', () {
      final (roots, errors) = _load([r'$schema: stratum-theme/v2.0.7']);

      expect(problems(errors), isEmpty);
      expect(roots, hasLength(2));
    });

    test('a v1.5.0 file is unsupported_schema and the '
        'parse stops', () {
      final (_, errors) = _load([r'$schema: stratum-theme/v1.5.0']);

      expect(errors.sorted, hasLength(1));
      expect(
        errors.sorted.single.code,
        StratumThemeErrorCode.unsupportedSchema,
      );
      expect(errors.sorted.single.path, r'$schema');
    });
  });
}
