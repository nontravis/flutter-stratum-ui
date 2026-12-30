import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_color.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_install_check.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_lottie_check.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_lottie_names.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' show LottieComposition;

import '../guarded_picture_fixtures.dart';
import 'remote_fakes.dart';
import 'remote_test_zip.dart';
import 'support/svg_dash_variants.dart';
import 'support/svg_hang_variants.dart';
import 'support/svg_reference_variants.dart';

Future<PlainThemeConfig> _inline(
  StratumThemeSource base,
  List<StratumThemeSource> layers,
) async => parseThemeValues(
  base: base,
  layers: layers,
  googleFontExists: (name) => true,
);

const _schemaV22 = r'$schema: stratum-theme/v2.2.0';
const _schemaV28 = r'$schema: stratum-theme/v2.8.0';
const _slotPair =
    'assets:\n  loading: { light: images/light.svg, dark: images/dark.svg }';
const _single = 'illustrations:\n  files:\n    mark: art/mark.svg';
const _pair =
    'illustrations:\n  files:\n    scene: '
    '{ light: art/light.svg, dark: art/dark.svg }';

/// The svg of the shared fan-out variant whose reference expansion passes the
/// cap, though its size and every older rule pass.
String _expandingSvg() => svgReferenceVariants()
    .firstWhere((variant) => variant.name == 'fan-out 100 x 999')
    .svg;

/// The svg of the shared dash variant called [name].
String _dashSvg(String name) =>
    svgDashVariants().firstWhere((variant) => variant.name == name).svg;

/// The shared hostile variant called [name].
SvgHangVariant _hang(String name) =>
    svgHangVariants().firstWhere((variant) => variant.name == name);

List<int> _svg(String inner) => utf8.encode('<svg>$inner</svg>');

Future<RemoteInstallCheck> _check(StratumRemoteTheme theme) =>
    checkRemoteInstall(
      theme,
      packageDefault: remotePackageDefault,
      parseValues: _inline,
      nextGeneration: () => 1,
    );

List<int> _lottie(List<Map<String, Object>> assets) => utf8.encode(
  jsonEncode({
    'v': '5.7.4',
    'fr': 30,
    'ip': 0,
    'op': 1,
    'w': 4,
    'h': 4,
    'assets': assets,
    'layers': <Object>[],
  }),
);

/// An image asset of a lottie animation, the file [name] under [folder].
Map<String, Object> _image(String name, {String folder = ''}) => {
  'id': 'i0',
  'w': 4,
  'h': 4,
  'u': folder,
  'p': name,
};

String _dataUri(List<int> bytes, {String type = 'image/png'}) =>
    'data:$type;base64,${base64Encode(bytes)}';

/// A real MP3 of three silent frames after its tag.
final Uint8List _silentMp3 = base64Decode(
  'SUQzBAAAAAAAIlRTU0UAAAAOAAADTGF2ZjYzLjEuMTAyAAAAAAAAAAAAAAD/4xjEAAAAA0gAAA'
  'AATEFNRTQuMFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV'
  'VVVVVVX/4xjEOwAAA0gAAAAAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV'
  'VVVVVVVVVVVVVVVVVVVVVVVVVVVVX/4xjEdgAAA0gAAAAAVVVVVVVVVVVVVVVVVVVVVVVVVVVV'
  'VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVU=',
);

/// A PICT of [side] by [side] pixels, which macOS draws. No reader looks at its
/// first 512 bytes, so they start with [signature].
Uint8List _pict(int side, List<int> signature) {
  final sides = [side >> 8, side & 0xFF, side >> 8, side & 0xFF];
  return Uint8List.fromList([
    ...signature, ...List.filled(512 - signature.length, 0), //
    0, 0, 0, 0, 0, 0, ...sides, // length, then the frame
    0, 0x11, 2, 0xFF, 0x0C, 0, 0xFF, 0xFE, 0, 0, // version 2 and its header
    0, 72, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, ...sides, 0, 0, 0, 0, //
    0, 0x31, 0, 0, 0, 0, ...sides, // a painted rectangle
    0, 0xFF, // the end
  ]);
}

/// A `.lottie` zip of [files].
List<int> _dotLottie(Map<String, List<int>> files) => buildZip([
  for (final MapEntry(:key, :value) in files.entries)
    ZipEntryFixture(key, value),
]);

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

    for (final (name, body) in [
      ('has no logo key', 'assets:\n  loading: images/a.svg'),
      ('has an empty logo', 'assets:\n  loading: images/a.svg\n  logo:'),
    ]) {
      test('a zip theme that $name still installs', () async {
        final result = await _check(
          remoteTheme(
            'brand',
            body: body,
            schemaLine: r'$schema: stratum-theme/v2.6.0',
            files: {
              'images/a.svg': [1],
            },
          ),
        );

        expect(result.namedFiles, {'images/a.svg'});
      });
    }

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

    test('an svg entry the theme never names is not checked and '
        'installs', () async {
      final result = await _check(
        remoteTheme(
          'brand',
          schemaLine: _schemaV22,
          files: {'images/extra.svg': utf8.encode('<svg><script/></svg>')},
        ),
      );

      expect(result.namedFiles, isNot(contains('images/extra.svg')));
    });

    test('a named svg path that resolves outside the theme root is not '
        'checked', () async {
      const appDefault = StratumThemeSource(
        id: 'app-default',
        folder: 'assets/themes/default',
        yaml: '$_schemaV22\nassets:\n  loading: x.svg',
      );

      final result = await checkRemoteInstall(
        remoteTheme('brand', schemaLine: _schemaV22),
        packageDefault: remotePackageDefault,
        appDefault: appDefault,
        parseValues: _inline,
        nextGeneration: () => 1,
      );

      expect(
        result.values.assets['loading']?.files.single.path,
        'assets/themes/default/x.svg',
      );
      expect(result.namedFiles, isEmpty);
    });

    test('an illustration that breaks a rule fails the install with '
        'unsafe_svg and its path', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body: _single,
            files: {'art/mark.svg': _svg('<image href="#a"/>')},
          ),
        ),
        _failsWith(StratumRemoteThemeErrorCode.unsafeSvg, 'art/mark.svg'),
      );
    });

    test('a named svg whose references expand past the cap fails the install '
        'with unsafe_svg, its path, and no measured size', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body: _single,
            files: {'art/mark.svg': utf8.encode(_expandingSvg())},
          ),
        ),
        throwsA(
          isA<StratumRemoteThemeException>()
              .having(
                (error) => error.code,
                'code',
                StratumRemoteThemeErrorCode.unsafeSvg,
              )
              .having((error) => error.path, 'path', 'art/mark.svg')
              .having((error) => error.measured, 'measured', isNull),
        ),
      );
    });

    test('a named svg that holds a negative or font-relative dash value, or '
        'an unreferenced filter of more than 5,800 layers, fails the install '
        'with unsafe_svg, its path, and no measured size', () async {
      final svgs = {
        'a negative dash': _dashSvg('dash 1 -1 on a line'),
        'a font-relative dash':
            '<svg viewBox="0 0 100 100"><path fill="none" stroke="#000" '
            'stroke-dasharray="2em" d="M0 0h10"/></svg>',
        'an unreferenced doubling filter': _dashSvg(
          'a filter that merges its own result twice 22 times, unreferenced',
        ),
      };

      for (final MapEntry(:key, :value) in svgs.entries) {
        await expectLater(
          _check(
            remoteTheme(
              'brand',
              schemaLine: _schemaV22,
              body: _single,
              files: {'art/mark.svg': utf8.encode(value)},
            ),
          ),
          throwsA(
            isA<StratumRemoteThemeException>()
                .having(
                  (error) => error.code,
                  'code',
                  StratumRemoteThemeErrorCode.unsafeSvg,
                )
                .having((error) => error.path, 'path', 'art/mark.svg')
                .having((error) => error.measured, 'measured', isNull),
          ),
          reason: key,
        );
      }
    });

    test('a named svg that holds a filter past the primitive or work cap, a '
        'transform the renderer cannot read or one past 1,024 characters, or '
        'a color function it cannot read safely fails the install with '
        'unsafe_svg, its path, its rule, and no measured size', () async {
      final variants = [
        _hang('a filter of 257 offsets'),
        _hang('a filter of 1,024 layers and 8 primitives'),
        _hang('a group transform of 24 spaced items and a stray name'),
        _hang('one matching transform value filling the file to the size cap'),
        _hang('a fill of four 40-digit numbers and a stray name in 291 bytes'),
      ];

      for (final variant in variants) {
        expect(variant.rule, isNotNull, reason: variant.name);
        await expectLater(
          _check(
            remoteTheme(
              'brand',
              schemaLine: _schemaV22,
              body: _single,
              files: {'art/mark.svg': utf8.encode(variant.svg)},
            ),
          ),
          throwsA(
            isA<StratumRemoteThemeException>()
                .having(
                  (error) => error.code,
                  'code',
                  StratumRemoteThemeErrorCode.unsafeSvg,
                )
                .having((error) => error.path, 'path', 'art/mark.svg')
                .having((error) => error.measured, 'measured', isNull)
                .having(
                  (error) => error.message,
                  'message',
                  contains(variant.rule),
                ),
          ),
          reason: variant.name,
        );
      }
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
          _failsWith(StratumRemoteThemeErrorCode.unsafeSvg, 'art/bad.svg'),
          reason: 'key $key',
        );
      }
    });

    test('a splash-screen slot svg that breaks a rule fails the install with '
        'unsafe_svg and its path', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            body: 'assets:\n  splash-screen: images/splash.svg',
            files: {'images/splash.svg': _svg('<script/>')},
          ),
        ),
        _failsWith(StratumRemoteThemeErrorCode.unsafeSvg, 'images/splash.svg'),
      );
    });

    test('a loading slot svg named in upper case is checked', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            body: 'assets:\n  loading: images/LOAD.SVG',
            files: {'images/LOAD.SVG': _svg('<image href="#a"/>')},
          ),
        ),
        _failsWith(StratumRemoteThemeErrorCode.unsafeSvg, 'images/LOAD.SVG'),
      );
    });

    test('a slot svg that passes the rules but does not parse still '
        'installs', () async {
      final result = await _check(
        remoteTheme(
          'brand',
          body: 'assets:\n  loading: images/bad.svg',
          files: {'images/bad.svg': utf8.encode('<svg <')},
        ),
      );

      expect(result.namedFiles, {'images/bad.svg'});
    });

    test('a raster or lottie slot is never read by the svg rules', () async {
      final big = [
        ...utf8.encode('<script>'),
        ...List.filled(200 * 1024, 0x20),
      ];

      final animation = utf8.encode('{"x":"<script>"${' ' * 200 * 1024}}');

      final result = await _check(
        remoteTheme(
          'brand',
          body:
              'assets:\n  loading: images/big.png\n'
              '  splash-screen: images/s.json',
          files: {'images/big.png': big, 'images/s.json': animation},
        ),
      );

      expect(result.namedFiles, {'images/big.png', 'images/s.json'});
    });

    test('a failing illustration whose path sorts first is reported before a '
        'failing slot', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body:
                'assets:\n  loading: a/z.svg\n'
                'illustrations:\n  files:\n    mark: a/b.svg',
            files: {'a/z.svg': _svg('<style/>'), 'a/b.svg': _svg('<script/>')},
          ),
        ),
        _failsWith(StratumRemoteThemeErrorCode.unsafeSvg, 'a/b.svg'),
      );
    });

    test('two failing slot svgs report the one whose path sorts first, '
        'whatever the key order', () async {
      final files = {
        'images/a.svg': _svg('<script/>'),
        'images/b.svg': _svg('<script/>'),
      };

      for (final body in [
        'assets:\n  loading: images/a.svg\n  splash-screen: images/b.svg',
        'assets:\n  loading: images/b.svg\n  splash-screen: images/a.svg',
      ]) {
        await expectLater(
          _check(remoteTheme('brand', body: body, files: files)),
          _failsWith(StratumRemoteThemeErrorCode.unsafeSvg, 'images/a.svg'),
          reason: body,
        );
      }
    });

    test('a path named as a slot and as an illustration fails once with that '
        'path', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body:
                'assets:\n  loading: art/a.svg\n'
                'illustrations:\n  files:\n    mark: art/a.svg',
            files: {'art/a.svg': _svg('<script/>')},
          ),
        ),
        _failsWith(StratumRemoteThemeErrorCode.unsafeSvg, 'art/a.svg'),
      );
    });

    test('a missing named svg is missing_entry before any svg rule '
        'runs', () async {
      await expectLater(
        _check(
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body:
                'assets:\n  loading: images/a.svg\n'
                'illustrations:\n  files:\n    mark: art/gone.svg',
            files: {'images/a.svg': _svg('<script/>')},
          ),
        ),
        _failsWith(StratumRemoteThemeErrorCode.missingEntry, 'art/gone.svg'),
      );
    });

    for (final (half, other) in [('light', 'dark'), ('dark', 'light')]) {
      test('a zip that lacks the $half half of a slot pair is refused as '
          'missing_entry naming that half', () async {
        await expectLater(
          _check(
            remoteTheme(
              'brand',
              schemaLine: _schemaV28,
              body: _slotPair,
              files: {'images/$other.svg': _svg('<rect/>')},
            ),
          ),
          _failsWith(
            StratumRemoteThemeErrorCode.missingEntry,
            'images/$half.svg',
          ),
        );
      });

      test('an svg $half half of a slot pair that holds a script element is '
          'refused as unsafe_svg naming that half', () async {
        await expectLater(
          _check(
            remoteTheme(
              'brand',
              schemaLine: _schemaV28,
              body: _slotPair,
              files: {
                'images/$other.svg': _svg('<rect/>'),
                'images/$half.svg': _svg('<script/>'),
              },
            ),
          ),
          _failsWith(StratumRemoteThemeErrorCode.unsafeSvg, 'images/$half.svg'),
        );
      });
    }

    test('a slot pair whose halves are both in the zip and safe '
        'passes', () async {
      final result = await _check(
        remoteTheme(
          'brand',
          schemaLine: _schemaV28,
          body: _slotPair,
          files: {
            'images/light.svg': _svg('<rect/>'),
            'images/dark.svg': _svg('<circle/>'),
          },
        ),
      );
      expect(result.namedFiles, {'images/light.svg', 'images/dark.svg'});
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

  group('a lottie slot', () {
    final huge = hostilePng(10000, 10000);
    final small = hostilePng(64, 48);
    const path = 'anim/a.json';

    Future<RemoteInstallCheck> install(
      List<int> animation, {
      Map<String, List<int>> files = const {},
      int? maxBytes,
      int? maxEntries,
    }) => _check(
      remoteTheme(
        'brand',
        body: 'assets:\n  loading: $path',
        files: {path: animation, ...files},
        maxBytes: maxBytes,
        maxEntries: maxEntries,
      ),
    );

    Future<void> expectRefused(Future<RemoteInstallCheck> result, String why) =>
        expectLater(
          result,
          _failsWith(StratumRemoteThemeErrorCode.unsafeLottie, path),
          reason: why,
        );

    test('with pictures within the budget installs', () async {
      final packed = _dotLottie({
        'manifest.json': utf8.encode('{"animations":[{"id":"a"}]}'),
        'animations/a.json': _lottie([_image('a.png', folder: 'images/')]),
        'images/a.png': small,
      });

      await install(_lottie([_image(_dataUri(small))]));
      await install(
        _lottie([_image('a.png', folder: 'images/')]),
        files: {'anim/images/a.png': small},
      );
      await install(packed);
      await install(_lottie([_image('missing.png')]));
    });

    test('whose embedded picture is over the budget or cannot be read is '
        'refused', () async {
      final pictures = <String, String>{
        'over the budget': _dataUri(huge),
        'cut short': _dataUri(huge.sublist(0, 20)),
        'a format the reader does not know': _dataUri(plainAvif(64, 48)),
        'bad base64': 'data:image/png;base64,@@@',
        'a bad percent escape': 'data:image/png,%zz',
        'an animation over the budget': _dataUri(
          animatedPng(
            List.filled(13, (width: 4000, height: 4000, x: 0, y: 0)),
            canvas: (width: 4000, height: 4000, x: 0, y: 0),
          ),
        ),
      };
      for (final MapEntry(:key, :value) in pictures.entries) {
        await expectRefused(install(_lottie([_image(value)])), key);
      }
    });

    test('that declares its assets twice is checked in both, as the player '
        'reads both', () async {
      final first = jsonEncode([_image(_dataUri(huge))]);
      final animation = utf8.encode('{"assets":$first,"assets":[]}');

      await expectRefused(install(animation), 'the first list');
    });

    test(
      'whose key or picture name starts with a byte order mark is refused '
      'for a picture over the budget, since the player drops the mark',
      () async {
        final picture = _dataUri(huge);

        await expectRefused(
          install(utf8.encode('{"\uFEFFassets":[{"id":"i0","p":"$picture"}]}')),
          'the key',
        );
        await expectRefused(
          install(utf8.encode('{"assets":[{"id":"i0","p":"\uFEFF$picture"}]}')),
          'the name',
        );
      },
    );

    test('whose pictures together pass the budget is refused, since the player '
        'keeps each, one that many assets name too', () async {
      const quarter = (width: 4096, height: 4096, x: 0, y: 0);
      final still = hostilePng(4096, 4096);
      final moving = animatedPng([quarter, quarter], canvas: quarter);
      for (final (key, picture, fits) in [
        ('stills', still, 4),
        ('the frames of moving pictures', moving, 2),
      ]) {
        List<int> named(String name, int count) => _lottie([
          for (var i = 0; i < count; i++) {..._image(name), 'id': 'i$i'},
        ]);
        Future<RemoteInstallCheck> embedded(int count) =>
            install(named(_dataUri(picture), count));
        Future<RemoteInstallCheck> beside(int count) =>
            install(named('a.png', count), files: {'anim/a.png': picture});
        Future<RemoteInstallCheck> packed(int count) => install(
          _dotLottie({
            'animations/a.json': named('a.png', count),
            'a.png': picture,
          }),
        );

        for (final place in [embedded, beside, packed]) {
          await place(fits);
          await expectRefused(place(fits + 1), key);
        }
      }
    });

    test('with a file that is no picture the package reads is refused, though '
        'it starts like a sound, and the message says what to do', () async {
      final files = {
        'an MP3': _silentMp3,
        'a PICT that starts like one': _pict(16384, 'ID3'.codeUnits),
      };
      for (final MapEntry(:key, :value) in files.entries) {
        for (final installs in [
          () => install(_lottie([_image(_dataUri(value, type: 'audio/mpeg'))])),
          () => install(
            _dotLottie({
              'animations/a.json': _lottie([_image('a.mp3')]),
              'a.mp3': value,
            }),
          ),
          () =>
              install(_lottie([_image('a.mp3')]), files: {'anim/a.mp3': value}),
        ]) {
          await expectLater(
            installs(),
            throwsA(
              isA<StratumRemoteThemeException>()
                  .having(
                    (error) => error.code,
                    'code',
                    StratumRemoteThemeErrorCode.unsafeLottie,
                  )
                  .having(
                    (error) => error.message,
                    'message',
                    'lottie file "$path" holds a file that is no picture the '
                        'package reads, such as a sound; remove it from the '
                        'animation',
                  ),
            ),
            reason: key,
          );
        }
      }
    });

    test('that nests past the depth the player reads is refused', () async {
      List<int> nested(int depth) => utf8.encode(
        '{"assets":[],"x":${'[' * (depth - 1)}${']' * (depth - 1)}}',
      );

      await install(nested(maxLottieDepth));
      await expectRefused(install(nested(maxLottieDepth + 1)), 'one deeper');
    });

    test('gives the event loop back while it is read', () async {
      var timerFired = false;
      Timer.run(() => timerFired = true);
      var firedBeforeDone = false;

      final check = checkLottieFiles(
        [path],
        {path: utf8.encode('{"assets":[]}')},
        folder: 'stratum-remote/brand/1',
        maxBytes: 1024,
        maxEntries: 1,
        sliceBudget: Duration.zero,
      );
      unawaited(check.then((_) => firedBeforeDone = timerFired));

      expect(await check, isNull);
      expect(firedBeforeDone, isTrue);
    });

    test('that is no JSON the check can read is refused, since the player '
        'reads past the end of its object', () async {
      final animation = [
        ..._lottie([_image(_dataUri(huge))]),
        ...utf8.encode(' trailing'),
      ];

      await expectRefused(install(animation), 'bytes after the object');
    });

    test('whose picture is a theme file over the budget is refused', () async {
      for (final (folder, file, entry) in [
        ('images/', 'big.png', 'anim/images/big.png'),
        ('', 'big.png', 'anim/big.png'),
        ('images', 'big.png', 'anim/images/big.png'),
      ]) {
        await expectRefused(
          install(
            _lottie([_image(file, folder: folder)]),
            files: {entry: huge},
          ),
          entry,
        );
      }
    });

    test('that is a zip is refused for a packed picture over the budget, '
        'found by the name the player matches', () async {
      for (final (folder, file, entry) in [
        ('images/', 'big.png', 'images/big.png'),
        ('images/', 'BIG.png', 'Images/big.PNG'),
        ('/images/x/../', 'big.png', 'images/big.png'),
      ]) {
        await expectRefused(
          install(
            _dotLottie({
              'animations/a.json': _lottie([_image(file, folder: folder)]),
              entry: huge,
            }),
          ),
          entry,
        );
      }
    });

    test('that is a zip is read from the animation the player picks', () async {
      final clean = _lottie(const []);
      final dirty = _lottie([_image(_dataUri(huge))]);

      for (final files in <Map<String, List<int>>>[
        {'first.json': clean, 'animations/a.json': dirty},
        {'manifest.json': clean, 'data.json': dirty},
        {'__MACOSX/data.json': dirty},
      ]) {
        await expectRefused(install(_dotLottie(files)), '${files.keys}');
      }
      await install(_dotLottie({'animations/a.json': clean, 'b.json': dirty}));
      await install(_dotLottie({'images/big.png': huge}));
    });

    test('that is a zip past the install caps, or no zip the install reads, '
        'is refused', () async {
      final packed = _dotLottie({
        'animations/a.json': _lottie(const []),
        'filler': List.filled(64 * 1024, 0),
      });

      await expectRefused(install(packed, maxBytes: 32 * 1024), 'bytes');
      await expectRefused(
        install(
          _dotLottie({
            'animations/a.json': _lottie(const []),
            for (var i = 0; i < 5; i++) 'f$i': const [0],
          }),
          maxEntries: 4,
        ),
        'entries',
      );
      await expectRefused(install([...packed, 0]), 'bytes after the zip');
    });

    test(
      'whose picture is named by a number is refused, since the player reads '
      'the number as written',
      () async {
        await expectRefused(
          install(
            utf8.encode('{"assets":[{"id":"i0","p":1.50}]}'),
            files: {'anim/1.50': huge},
          ),
          'a file name',
        );
        await expectRefused(
          install(
            utf8.encode('{"assets":[{"id":"i0","u":1.50,"p":"a.png"}]}'),
            files: {'anim/1.50/a.png': huge},
          ),
          'a folder name',
        );
      },
    );

    test(
      'with a number under the same key outside its assets installs',
      () async {
        final gradient = utf8.encode('{"assets":[],"layers":[{"g":{"p":3}}]}');

        await install(gradient, files: {'anim/3': huge});
      },
    );

    test('the player reads a number name as it is written', () async {
      final composition = await LottieComposition.fromBytes(
        utf8.encode(
          '{"v":"5.7.4","fr":30,"ip":0,"op":1,"w":4,"h":4,"layers":[],'
          '"assets":[{"id":"i0","w":4,"h":4,"p":1.50}]}',
        ),
      );

      expect(composition.images.values.single.fileName, '1.50');
    });

    /// A `data:` name that holds [picture] and normalizes to `big.png`, the
    /// form the player matches a packed file by.
    String traversing(List<int> picture) {
      final bytes = [
        for (final byte in picture)
          '%${byte.toRadixString(16).padLeft(2, '0')}',
      ].join();
      return 'data:,$bytes/../big.png';
    }

    test('whose data: name also matches a packed picture over the budget is '
        'refused', () async {
      final packed = _dotLottie({
        'animations/a.json': _lottie([_image(traversing(small))]),
        'big.png': huge,
      });

      await expectRefused(install(packed), 'the packed file');
    });

    testWidgets('the player draws the packed file a data: name normalizes to', (
      tester,
    ) async {
      final width = await tester.runAsync(() async {
        final composition = await LottieComposition.fromBytes(
          _dotLottie({
            'animations/a.json': _lottie([
              _image(traversing(await realPng(3, 3))),
            ]),
            'big.png': await realPng(7, 5),
          }),
        );
        return composition.images.values.single.loadedImage?.width;
      });

      expect(width, 7);
    });

    test('the player reads the pictures these fixtures declare', () async {
      final doubled = utf8.encode(
        '{"v":"5.7.4","fr":30,"ip":0,"op":1,"w":4,"h":4,"layers":[],'
        '"assets":${jsonEncode([_image('a.png')])},'
        '"assets":[]} trailing',
      );

      final composition = await LottieComposition.fromBytes(doubled);

      expect(composition.images.values.single.fileName, 'a.png');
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
