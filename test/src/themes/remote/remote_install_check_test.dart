import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_color.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_install_check.dart';
import 'package:flutter_test/flutter_test.dart';

import 'remote_fakes.dart';
import 'remote_test_zip.dart';

Future<PlainThemeConfig> _inline(
  StratumThemeSource base,
  List<StratumThemeSource> layers,
) async => parseThemeValues(
  base: base,
  layers: layers,
  googleFontExists: (name) => true,
);

const _schemaV22 = r'$schema: stratum-theme/v2.2.0';
const _single = 'illustrations:\n  files:\n    mark: art/mark.svg';
const _pair =
    'illustrations:\n  files:\n    scene: '
    '{ light: art/light.svg, dark: art/dark.svg }';

List<int> _svg(String inner) => utf8.encode('<svg>$inner</svg>');

Future<RemoteInstallCheck> _check(StratumRemoteTheme theme) =>
    checkRemoteInstall(
      theme,
      packageDefault: remotePackageDefault,
      parseValues: _inline,
      nextGeneration: () => 1,
    );

Matcher _failsWith(StratumRemoteThemeErrorCode code, String path) => throwsA(
  isA<StratumRemoteThemeException>()
      .having((error) => error.code, 'code', code)
      .having((error) => error.path, 'path', path),
);

void main() {
  group('checkRemoteInstall runs install steps 1 to 10', () {
    test('a good zip gives plain values, its entries, and the files its '
        'theme names', () async {
      var generations = 0;

      final result = await checkRemoteInstall(
        remoteTheme(
          'brand',
          body: 'assets:\n  loading: images/a.svg',
          files: {
            'images/a.svg': [1],
            'notes.txt': [2],
          },
        ),
        packageDefault: remotePackageDefault,
        parseValues: _inline,
        nextGeneration: () => ++generations,
      );

      expect(generations, 1);
      expect(result.folder, 'stratum-remote/brand/1');
      expect(result.sourceId, 'brand@1');
      expect(
        result.entries.keys,
        unorderedEquals(['theme.yaml', 'images/a.svg', 'notes.txt']),
      );
      expect(result.namedFiles, {'images/a.svg'});
      expect(result.values.palette.values.first, isA<PlainColor>());
    });

    test('a checksum mismatch throws before a generation is '
        'taken', () async {
      var generations = 0;
      final good = remoteTheme('brand');

      await expectLater(
        checkRemoteInstall(
          StratumRemoteTheme(
            id: 'brand',
            bytes: good.bytes,
            checksum: checksumOf([0]),
          ),
          packageDefault: remotePackageDefault,
          parseValues: _inline,
          nextGeneration: () => ++generations,
        ),
        throwsA(
          isA<StratumRemoteThemeException>().having(
            (error) => error.code,
            'code',
            StratumRemoteThemeErrorCode.checksumMismatch,
          ),
        ),
      );
      expect(generations, 0);
    });

    test('a theme problem is theme_format with the source '
        '<id>@<generation>', () async {
      await expectLater(
        checkRemoteInstall(
          remoteTheme('brand', body: 'space:\n  nope: 4'),
          packageDefault: remotePackageDefault,
          parseValues: _inline,
          nextGeneration: () => 3,
        ),
        throwsA(
          isA<StratumRemoteThemeException>()
              .having(
                (error) => error.code,
                'code',
                StratumRemoteThemeErrorCode.themeFormat,
              )
              .having(
                (error) => error.formatException!.errors.single.source,
                'source',
                'brand@3',
              ),
        ),
      );
    });

    test('a named file the zip lacks is missing_entry with '
        'its path', () async {
      await expectLater(
        checkRemoteInstall(
          remoteTheme('brand', body: 'assets:\n  loading: images/a.svg'),
          packageDefault: remotePackageDefault,
          parseValues: _inline,
          nextGeneration: () => 1,
        ),
        throwsA(
          isA<StratumRemoteThemeException>()
              .having(
                (error) => error.code,
                'code',
                StratumRemoteThemeErrorCode.missingEntry,
              )
              .having((error) => error.path, 'path', 'images/a.svg'),
        ),
      );
    });

    test('a named illustration file the zip lacks is missing_entry with '
        'its path', () async {
      await expectLater(
        _check(remoteTheme('brand', schemaLine: _schemaV22, body: _single)),
        _failsWith(StratumRemoteThemeErrorCode.missingEntry, 'art/mark.svg'),
      );
    });

    test('a missing pair half is missing_entry', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body: _pair,
            files: {'art/light.svg': _svg('<rect/>')},
          ),
        ),
        _failsWith(StratumRemoteThemeErrorCode.missingEntry, 'art/dark.svg'),
      );
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body: _pair,
            files: {'art/dark.svg': _svg('<rect/>')},
          ),
        ),
        _failsWith(StratumRemoteThemeErrorCode.missingEntry, 'art/light.svg'),
      );
    });

    test('illustration path matches zip entries as asset slot paths '
        'do', () async {
      const body =
          'assets:\n  loading: art/mark.svg\n'
          'illustrations:\n  files:\n    mark: art/mark.svg';
      for (final folder in [null, 'brand']) {
        final good = await _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body: body,
            folder: folder,
            files: {'art/mark.svg': _svg('<rect/>')},
          ),
        );
        expect(good.namedFiles, {'art/mark.svg'});

        const variant = 'Art/Mark.svg';
        for (final slot in ['assets:\n  loading: art/mark.svg', _single]) {
          await expectLater(
            _check(
              remoteTheme(
                'brand',
                schemaLine: _schemaV22,
                body: slot,
                folder: folder,
                files: {variant: _svg('<rect/>')},
              ),
            ),
            _failsWith(
              StratumRemoteThemeErrorCode.missingEntry,
              'art/mark.svg',
            ),
          );
        }
      }
    });

    test('an illustration the app default names is not required in the '
        'zip', () async {
      const appDefault = StratumThemeSource(
        id: 'app-default',
        folder: 'assets/themes/default',
        yaml:
            '$_schemaV22\n'
            'illustrations:\n  files:\n    shared: shared/mark.svg',
      );

      final result = await checkRemoteInstall(
        remoteTheme('brand'),
        packageDefault: remotePackageDefault,
        appDefault: appDefault,
        parseValues: _inline,
        nextGeneration: () => 1,
      );

      expect(result.namedFiles, isEmpty);
    });

    test('an illustration that breaks a rule fails the install with '
        'unsafe_illustration and its path', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body: _single,
            files: {'art/mark.svg': _svg('<image href="#a"/>')},
          ),
        ),
        _failsWith(
          StratumRemoteThemeErrorCode.unsafeIllustration,
          'art/mark.svg',
        ),
      );
    });

    test('a file named by a key that is not a string is checked', () async {
      for (final key in ['1', 'true', '~', '0x10']) {
        await expectLater(
          _check(
            remoteTheme(
              'brand',
              schemaLine: _schemaV22,
              body: 'illustrations:\n  files:\n    $key: art/bad.svg',
              files: {'art/bad.svg': _svg('<image href="https://a.b/c"/>')},
            ),
          ),
          _failsWith(
            StratumRemoteThemeErrorCode.unsafeIllustration,
            'art/bad.svg',
          ),
          reason: 'key $key',
        );
      }
    });

    test('a dotted illustration name that would split an app default pair is '
        'theme_format holding reserved_char', () async {
      const appDefault = StratumThemeSource(
        id: 'app-default',
        folder: 'assets/themes/default',
        yaml:
            '$_schemaV22\n'
            'illustrations:\n  files:\n    team: '
            '{ light: a.svg, dark: b.svg }',
      );

      await expectLater(
        checkRemoteInstall(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body: 'illustrations:\n  files:\n    "team.light": x.svg',
            files: {'x.svg': _svg('<rect/>')},
          ),
          packageDefault: remotePackageDefault,
          appDefault: appDefault,
          parseValues: _inline,
          nextGeneration: () => 1,
        ),
        throwsA(
          isA<StratumRemoteThemeException>()
              .having(
                (error) => error.code,
                'code',
                StratumRemoteThemeErrorCode.themeFormat,
              )
              .having(
                (error) => [
                  for (final problem in error.formatException!.errors)
                    (problem.source, problem.path, problem.code.key),
                ],
                'problems',
                [
                  (
                    'brand@1',
                    'illustrations.files.team.light',
                    'reserved_char',
                  ),
                ],
              ),
        ),
      );
    });

    test(
      'a number key with a dot is theme_format holding reserved_char',
      () async {
        await expectLater(
          _check(
            remoteTheme(
              'brand',
              schemaLine: _schemaV22,
              body: 'illustrations:\n  files:\n    1.5: art/a.svg',
              files: {'art/a.svg': _svg('<rect/>')},
            ),
          ),
          throwsA(
            isA<StratumRemoteThemeException>()
                .having(
                  (error) => error.code,
                  'code',
                  StratumRemoteThemeErrorCode.themeFormat,
                )
                .having(
                  (error) => error.formatException!.errors.single.code.key,
                  'code key',
                  'reserved_char',
                ),
          ),
        );
      },
    );

    test('a rule-passing illustration is kept in the entries', () async {
      final result = await _check(
        remoteTheme(
          'brand',
          schemaLine: _schemaV22,
          body: _pair,
          files: {
            'art/light.svg': _svg('<rect/>'),
            'art/dark.svg': _svg('<use href="#a"/>'),
          },
        ),
      );

      expect(result.namedFiles, {'art/light.svg', 'art/dark.svg'});
    });
  });

  group('hostile theme files '
      'in a zip are theme_format', () {
    /// Anchors a0 to a[depth], each a list of the one before twice, then a
    /// mapping key built from the last.
    String aliasKey(int depth) => [
      'a0: &a0 [x, x]',
      for (var d = 1; d <= depth; d++) 'a$d: &a$d [*a${d - 1}, *a${d - 1}]',
      '? *a$depth',
      ': v',
    ].join('\n');

    for (final (label, text, at) in [
      ('flow nesting 100,000 deep', '[' * 100000, (1, 65)),
      ('a mapping key built from aliases', aliasKey(18), (1, 5)),
      ('a tag whose %-escape is not UTF-8', 'x: !<%FF> y', (1, 4)),
    ]) {
      test('$label is theme_format holding yaml_syntax at the offending '
          'character', () async {
        final bytes = buildZip([
          ZipEntryFixture('theme.yaml', utf8.encode(text)),
        ]);

        await expectLater(
          checkRemoteInstall(
            StratumRemoteTheme(
              id: 'brand',
              bytes: bytes,
              checksum: checksumOf(bytes),
            ),
            packageDefault: remotePackageDefault,
            parseValues: _inline,
            nextGeneration: () => 1,
          ),
          throwsA(
            isA<StratumRemoteThemeException>()
                .having(
                  (e) => e.code,
                  'code',
                  StratumRemoteThemeErrorCode.themeFormat,
                )
                .having(
                  (e) => e.formatException!.errors
                      .where((error) => error.source == 'brand@1')
                      .map((error) => (error.code, error.line, error.column))
                      .single,
                  'zip error',
                  (StratumThemeErrorCode.yamlSyntax, at.$1, at.$2),
                ),
          ),
        );
      });
    }
  });
}
