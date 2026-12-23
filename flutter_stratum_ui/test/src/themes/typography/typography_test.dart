import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/font_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/resolver.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import '../../components/common/fakes/fake_stratum_theme.dart';

/// A valid style for each type except `table`, which takes no `types` entry;
/// a test replaces or removes entries.
const _validTypes = <String, String?>{
  'header': '{ weight: 600, sizes: { s16: { spaceHeight: 8 } } }',
  'paragraph': '{ weight: 400, sizes: { s16: { spaceHeight: 10 } } }',
  'number': '{ weight: 600, sizes: { s16: { spaceHeight: 8 } } }',
  'code': '{ weight: 400, sizes: { s16: { spaceHeight: 8 } } }',
  'body': '{ weight: 400, sizes: { s16: { spaceHeight: 8 } } }',
};

const _validFamilies =
    '{ default: { header: inter, paragraph: inter, number: inter, '
    'code: inter, body: inter, table: inter } }';

/// The `typography:` node of a small valid theme, with the sections a test
/// passes swapped in. A `null` entry in [types] removes that type.
YamlMap _typography({
  String fonts = '{ inter: { family: Inter } }',
  String families = _validFamilies,
  Map<String, String?> types = const {},
  String extra = '',
}) {
  final typeLines = [
    for (final MapEntry(:key, :value) in {..._validTypes, ...types}.entries)
      if (value != null) '    $key: $value',
  ].join('\n');
  final document = loadYaml('''
typography:
  fonts: $fonts
  families: $families
  types:
$typeLines
$extra''') as YamlMap;
  return document['typography'] as YamlMap;
}

/// The errors `fromYaml` reports for [node], as `path: message` lines.
List<String> _errors(YamlMap node) {
  try {
    StratumTypography.fromYaml(node);
  } on StratumThemeFormatException catch (exception) {
    return [for (final error in exception.errors) '$error'];
  }
  return const [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StratumTypography.fromYaml on the default theme', () {
    late StratumTypography typography;

    setUpAll(() async {
      final text = await rootBundle.loadString(
        'assets/themes/default/theme.yaml',
      );
      final document = loadYaml(text) as YamlMap;
      typography = StratumTypography.fromYaml(
        document['typography'] as YamlMap,
      );
    });

    test('reads the five Google fonts, the default family '
        'set, and Thai', () {
      expect(typography.fonts, {
        'inter': const StratumFontData(
          family: 'Inter',
          source: StratumFontSource.google,
          opticalCenter: true,
        ),
        'geist': const StratumFontData(
          family: 'Geist',
          source: StratumFontSource.google,
          opticalCenter: true,
        ),
        'geist-mono': const StratumFontData(
          family: 'Geist Mono',
          source: StratumFontSource.google,
          opticalCenter: true,
        ),
        'roboto-mono': const StratumFontData(
          family: 'Roboto Mono',
          source: StratumFontSource.google,
          opticalCenter: true,
        ),
        'kanit': const StratumFontData(
          family: 'Kanit',
          source: StratumFontSource.google,
        ),
      });
      expect(typography.families.keys, ['default', 'th']);
      expect(typography.families['th']!.types, {
        FontType.header: const StratumFontRef(font: 'kanit'),
        FontType.paragraph: const StratumFontRef(font: 'kanit'),
        FontType.body: const StratumFontRef(font: 'kanit'),
        FontType.table: const StratumFontRef(font: 'kanit'),
      });
      final defaults = typography.families['default']!;
      expect(defaults.mono, 'roboto-mono');
      expect(defaults.types, {
        FontType.header: const StratumFontRef(font: 'inter'),
        FontType.paragraph: const StratumFontRef(font: 'inter'),
        FontType.body: const StratumFontRef(font: 'inter'),
        FontType.table: const StratumFontRef(font: 'inter'),
        FontType.number: const StratumFontRef(
          font: 'geist',
          mono: 'geist-mono',
        ),
        FontType.code: const StratumFontRef(font: 'roboto-mono'),
      });
    });

    test("opts the default theme's Latin fonts into the optical center "
        'and leaves Kanit out', () {
      expect(
        {
          for (final MapEntry(:key, :value) in typography.fonts.entries)
            key: value.opticalCenter,
        },
        {
          'inter': isTrue,
          'geist': isTrue,
          'geist-mono': isTrue,
          'roboto-mono': isTrue,
          'kanit': isFalse,
        },
      );
    });

    test('the package bundles no text font file', () {
      final fontFile = RegExp(r'\.(ttf|otf)$', caseSensitive: false);
      const iconFontFolder = 'assets/fonts/icons/';

      expect(
        Directory('assets')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => fontFile.hasMatch(file.path))
            .where((file) => !file.path.startsWith(iconFontFolder)),
        isEmpty,
      );
    });

    test('reads the window scale', () {
      expect(
        typography.scaleByWindowSize,
        StratumByWindowSize(const {
          WindowSize.watch: StratumDimension.fixed(0),
          WindowSize.mobile: StratumDimension.fixed(0),
          WindowSize.tablet: StratumDimension.fixed(0.5),
          WindowSize.desktop: StratumDimension.fixed(1),
          WindowSize.bigDesktop: StratumDimension.fixed(2),
        }),
      );
    });

    test('reads the header weight and the Figma metrics of header '
        's56', () {
      final header = typography.types[FontType.header]!;
      expect(header.weight, FontWeight.w600);
      expect(header.sizes.keys, [
        FontSize.s12,
        FontSize.s14,
        FontSize.s18,
        FontSize.s20,
        FontSize.s24,
        FontSize.s36,
        FontSize.s56,
      ]);
      expect(
        header.sizes[FontSize.s56],
        StratumSizeMetrics(
          spaceHeight: const StratumDimension.fixed(16),
          letterSpacing: StratumDimension.parse('-2.4%'),
        ),
      );
    });

    test('names table in families.default with no table entry in types', () {
      expect(
        typography.families['default']!.types[FontType.table],
        const StratumFontRef(font: 'inter'),
      );
      expect(typography.types.containsKey(FontType.table), isFalse);
    });
  });

  group('StratumTypography.fromYaml errors', () {
    test('reports several problems together, each with '
        'its yaml path', () {
      final node = _typography(
        families:
            '{ default: { header: inter, paragraph: inter, number: inter, '
            'body: inter, table: inter }, th: { body: kanit } }',
        types: {
          'body':
              '{ weight: 400, sizes: { s16: { spaceHeight: 8 }, '
              's14: { spaceHeight: 8px } } }',
          'table': '{ weight: 400, sizes: { s16: { spaceHeight: 8 } } }',
        },
      );

      expect(
        () => StratumTypography.fromYaml(node),
        throwsA(
          isA<StratumThemeFormatException>().having(
            (exception) => '$exception',
            'toString',
            contains('typography.families.th.body: unknown font key "kanit"'),
          ),
        ),
      );
      const spaceHeight =
          'typography.types.body.sizes.s14.spaceHeight: '
          'expected a number or "N%", got "8px"';
      const tableBlock =
          "typography.types.table: table takes body's metrics; remove this "
          'block';
      expect(_errors(node), [
        'typography.families.th.body: unknown font key "kanit"',
        spaceHeight,
        tableBlock,
        'typography.families.default.code: no font for type "code"',
      ]);
    });

    test('an error carries its code, its source, and the position '
        'of its value, or of its key for an unknown key', () {
      expect(
        () => StratumTypography.fromYaml(
          _typography(fonts: '{ inter: { family: 12, weight: 400 } }'),
          source: 'ocean',
        ),
        throwsA(
          isA<StratumThemeFormatException>().having(
            (exception) => exception.errors,
            'errors',
            const [
              StratumThemeFormatError(
                code: StratumThemeErrorCode.expectedString,
                source: 'ocean',
                path: 'typography.fonts.inter.family',
                message: 'expected a string, got 12',
                line: 2,
                column: 29,
              ),
              StratumThemeFormatError(
                code: StratumThemeErrorCode.unknownKey,
                source: 'ocean',
                path: 'typography.fonts.inter.weight',
                message: 'unknown key "weight"',
                line: 2,
                column: 33,
              ),
            ],
          ),
        ),
      );
    });

    test('refuses a font key holding a dot, with one reserved_char error '
        'at the key', () {
      final node = _typography(
        fonts: '{ inter: { family: Inter }, "brand.bold": { family: Brand } }',
      );

      expect(
        () => StratumTypography.fromYaml(node),
        throwsA(
          isA<StratumThemeFormatException>().having(
            (exception) => [
              for (final error in exception.errors) (error.code, error.path),
            ],
            'code and path',
            [
              (
                StratumThemeErrorCode.reservedChar,
                'typography.fonts.brand.bold',
              ),
            ],
          ),
        ),
      );
      const message =
          'typography.fonts.brand.bold: key "brand.bold" holds the reserved '
          'character "."';
      expect(_errors(node), [message]);
    });

    test('refuses a families key holding a brace, with one reserved_char '
        'error at the key', () {
      final node = _typography(
        families:
            '{ default: { header: inter, paragraph: inter, number: inter, '
            'code: inter, body: inter, table: inter }, '
            '"th{TH}": { body: inter } }',
      );

      expect(
        () => StratumTypography.fromYaml(node),
        throwsA(
          isA<StratumThemeFormatException>().having(
            (exception) => [
              for (final error in exception.errors) (error.code, error.path),
            ],
            'code and path',
            [
              (
                StratumThemeErrorCode.reservedChar,
                'typography.families.th{TH}',
              ),
            ],
          ),
        ),
      );
    });

    test('reports unknown_font_key at a family entry that names a font key '
        'refused as reserved_char', () {
      final node = _typography(
        fonts: '{ inter: { family: Inter }, "brand.bold": { family: Brand } }',
        families:
            '{ default: { header: "brand.bold", paragraph: inter, '
            'number: inter, code: inter, body: inter, table: inter } }',
      );

      final errors = <(StratumThemeErrorCode, String)>[];
      try {
        StratumTypography.fromYaml(node);
      } on StratumThemeFormatException catch (exception) {
        errors.addAll([
          for (final error in exception.errors) (error.code, error.path),
        ]);
      }

      expect(errors, [
        (StratumThemeErrorCode.reservedChar, 'typography.fonts.brand.bold'),
        (
          StratumThemeErrorCode.unknownFontKey,
          'typography.families.default.header',
        ),
      ]);
    });

    test('reports empty_fonts when the refused font key was the only '
        'typography.fonts entry', () {
      final node = _typography(fonts: '{ "brand.bold": { family: Brand } }');

      final errors = <(StratumThemeErrorCode, String)>[];
      try {
        StratumTypography.fromYaml(node);
      } on StratumThemeFormatException catch (exception) {
        errors.addAll([
          for (final error in exception.errors) (error.code, error.path),
        ]);
      }

      expect(
        errors,
        contains((StratumThemeErrorCode.emptyFonts, 'typography.fonts')),
      );
    });

    final cases = <(String, YamlMap, String)>[
      (
        'reports no fonts',
        _typography(fonts: '{}'),
        'typography.fonts: expected at least one font',
      ),
      (
        'reports a font without a family',
        _typography(fonts: '{ inter: { package: flutter_stratum_ui } }'),
        'typography.fonts.inter.family: required',
      ),
      (
        'reports a font family that is not a string',
        _typography(fonts: '{ inter: { family: 12 } }'),
        'typography.fonts.inter.family: expected a string, got 12',
      ),
      (
        'reports an adjustSize that is not a dimension',
        _typography(fonts: '{ inter: { family: Inter, adjustSize: 2px } }'),
        'typography.fonts.inter.adjustSize: '
            'expected a number or "N%", got "2px"',
      ),
      (
        'reports no default family set',
        _typography(families: '{ th: { body: inter } }'),
        'typography.families.default: required',
      ),
      (
        'reports a malformed locale tag',
        _typography(
          families:
              '{ default: { header: inter, paragraph: inter, number: inter, '
              'code: inter, body: inter, table: inter }, '
              'TH: { body: inter } }',
        ),
        'typography.families.TH: expected "default", a language such as '
            '"th", or a language and country such as "th_TH"',
      ),
      (
        'reports a mono reference to an unknown font',
        _typography(
          families:
              '{ default: { header: inter, paragraph: inter, '
              'number: { font: inter, mono: geist-mono }, code: inter, '
              'body: inter, table: inter } }',
        ),
        'typography.families.default.number.mono: '
            'unknown font key "geist-mono"',
      ),
      (
        'reports a weight off the 100 grid',
        _typography(
          types: {
            'header': '{ weight: 650, sizes: { s16: { spaceHeight: 8 } } }',
          },
        ),
        'typography.types.header.weight: '
            'expected 100 to 900 in steps of 100, got 650',
      ),
      (
        'reports a type without a weight',
        _typography(
          types: {'header': '{ sizes: { s16: { spaceHeight: 8 } } }'},
        ),
        'typography.types.header.weight: required',
      ),
      (
        'reports a type without sizes',
        _typography(types: {'header': '{ weight: 600 }'}),
        'typography.types.header.sizes: expected at least one size',
      ),
      (
        'reports a size without a spaceHeight',
        _typography(
          types: {
            'header':
                '{ weight: 600, sizes: { s16: { spaceHeight: 8 }, '
                's14: { letterSpacing: 1 } } }',
          },
        ),
        'typography.types.header.sizes.s14.spaceHeight: required',
      ),
      (
        'reports a family entry with a mono but no font',
        _typography(
          families:
              '{ default: { header: inter, paragraph: inter, '
              'number: { mono: inter }, code: inter, body: inter, '
              'table: inter } }',
        ),
        'typography.families.default.number.font: required',
      ),
      (
        'reports a missing type',
        _typography(types: {'code': null}),
        'typography.types.code: required',
      ),
      (
        'reports a types.table block',
        _typography(
          types: {
            'table': '{ weight: 400, sizes: { s16: { spaceHeight: 8 } } }',
          },
        ),
        "typography.types.table: table takes body's metrics; remove this "
            'block',
      ),
      (
        'reports a default family set without table',
        _typography(
          families:
              '{ default: { header: inter, paragraph: inter, number: inter, '
              'code: inter, body: inter } }',
        ),
        'typography.families.default.table: no font for type "table"',
      ),
      (
        'reports two family tags that normalize to the same tag',
        _typography(
          families:
              '{ default: { header: inter, paragraph: inter, number: inter, '
              'code: inter, body: inter, table: inter }, '
              'th-TH: { body: inter }, th_TH: { body: inter } }',
        ),
        'typography.families.th_TH: duplicate tag "th_TH"',
      ),
      (
        'reports a default family set with an empty value',
        _typography(families: '{ default: null, th: { body: inter } }'),
        'typography.families.default: required',
      ),
      (
        'a Google font with an empty name',
        _typography(fonts: '{ inter: { family: "Google/" } }'),
        'typography.fonts.inter.family: expected a font name after "Google/"',
      ),
      (
        'a Google font with a package',
        _typography(
          fonts: '{ inter: { family: "Google/Kanit", package: flutter_stratum_ui } }',
        ),
        'typography.fonts.inter.package: '
            'package is not allowed with a Google font',
      ),
      (
        'a Google font GoogleFonts.asMap() lacks',
        _typography(
          fonts: '{ inter: { family: "Google/Not A Real Font 12345" } }',
        ),
        'typography.fonts.inter.family: '
            'unknown Google Fonts family "Not A Real Font 12345"',
      ),
    ];
    for (final (name, node, error) in cases) {
      test(name, () {
        expect(_errors(node), [error]);
      });
    }
  });

  group('big-desktop scale entry', () {
    test('scaleByWindowSize.big-desktop scales text on a '
        'big desktop window', () {
      final theme = fakeStratumTheme(
        typography: StratumTypography.fromYaml(
          _typography(
            extra: '  scaleByWindowSize: { mobile: 0, big-desktop: 2 }',
          ),
        ),
      );
      double sizeAt(WindowSize size) => TypographyResolver.resolve(
        StratumTextStyle.body,
        theme: theme,
        locale: const Locale('en'),
        windowSize: size,
        textScaler: TextScaler.noScaling,
      ).fontSize!;

      expect(sizeAt(WindowSize.bigDesktop), sizeAt(WindowSize.mobile) + 2);
    });
  });

  group('StratumTypography.fromYaml length bound', () {
    const bound = 'expected a number or "N%" from -10000 to 10000, got';
    final cases = <(String, YamlMap, String)>[
      (
        'an adjustSize past the bound',
        _typography(fonts: '{ inter: { family: Inter, adjustSize: 20000 } }'),
        'typography.fonts.inter.adjustSize: $bound 20000',
      ),
      (
        'an adjustSize percent below the bound',
        _typography(
          fonts: '{ inter: { family: Inter, adjustSize: "-20000%" } }',
        ),
        'typography.fonts.inter.adjustSize: $bound "-20000%"',
      ),
      (
        'an infinite theme-wide scaleByWindowSize entry',
        _typography(extra: '  scaleByWindowSize: { desktop: .inf }'),
        'typography.scaleByWindowSize.desktop: $bound Infinity',
      ),
      (
        'a negative-infinite theme-wide scaleByWindowSize entry',
        _typography(extra: '  scaleByWindowSize: { desktop: -.inf }'),
        'typography.scaleByWindowSize.desktop: $bound -Infinity',
      ),
      (
        "a NaN entry of a type's own scaleByWindowSize",
        _typography(
          types: {
            'header':
                '{ weight: 600, sizes: { s16: { spaceHeight: 8 } }, '
                'scaleByWindowSize: { mobile: .nan } }',
          },
        ),
        'typography.types.header.scaleByWindowSize.mobile: $bound NaN',
      ),
      (
        'a spaceHeight below the bound',
        _typography(
          types: {
            'body':
                '{ weight: 400, sizes: { s16: { spaceHeight: 8 }, '
                's14: { spaceHeight: -10001 } } }',
          },
        ),
        'typography.types.body.sizes.s14.spaceHeight: $bound -10001',
      ),
      (
        'a letterSpacing percent past the bound',
        _typography(
          types: {
            'body':
                '{ weight: 400, sizes: { s16: { spaceHeight: 8, '
                'letterSpacing: "10001%" } } }',
          },
        ),
        'typography.types.body.sizes.s16.letterSpacing: $bound "10001%"',
      ),
    ];
    for (final (name, node, error) in cases) {
      test('reports $name', () {
        expect(_errors(node), [error]);
      });
    }

    test('the four lengths read a number or a percent at the '
        'bound, negatives included', () {
      final typography = StratumTypography.fromYaml(
        _typography(
          fonts: '{ inter: { family: Inter, adjustSize: "10000%" } }',
          types: {
            'body':
                '{ weight: 400, sizes: { s16: { spaceHeight: "10000%", '
                'letterSpacing: -10000 } }, '
                'scaleByWindowSize: { mobile: 10000 } }',
          },
          extra: '  scaleByWindowSize: { desktop: "-50%" }',
        ),
      );

      expect(
        typography.fonts['inter']!.adjustSize,
        const StratumDimension.percent(100),
      );
      final body = typography.types[FontType.body]!;
      expect(
        body.sizes[FontSize.s16],
        const StratumSizeMetrics(
          spaceHeight: StratumDimension.percent(100),
          letterSpacing: StratumDimension.fixed(-10000),
        ),
      );
      expect(body.scaleByWindowSize, {
        WindowSize.mobile: const StratumDimension.fixed(10000),
      });
      expect(
        typography.scaleByWindowSize!.valueFor(WindowSize.desktop),
        const StratumDimension.percent(-0.5),
      );
    });
  });

  group('StratumTypography.fromYaml draw size', () {
    test('an adjustSize that draws s10 and s12 '
        'at 0 px or less is one error, named by s10', () {
      const expected =
          'typography.fonts.inter.adjustSize: expected an adjustSize that '
          'keeps s10 above 0 px, got -12 (s10 draws at -2 px)';
      expect(
        _errors(
          _typography(fonts: '{ inter: { family: Inter, adjustSize: -12 } }'),
        ),
        [expected],
      );
    });

    test('a percent adjustSize of "-100%" draws every size at '
        '0 px', () {
      const expected =
          'typography.fonts.inter.adjustSize: expected an adjustSize that '
          'keeps s10 above 0 px, got "-100%" (s10 draws at 0 px)';
      expect(
        _errors(
          _typography(
            fonts: '{ inter: { family: Inter, adjustSize: "-100%" } }',
          ),
        ),
        [expected],
      );
    });

    test('a theme-wide window scale entry is '
        'blamed once, at the entry every larger window size reads, named by '
        'its smallest window size', () {
      const expected =
          'typography.scaleByWindowSize.watch: expected a scaleByWindowSize '
          'that keeps s10 above 0 px, got -14 (s10 draws at -4 px)';
      expect(
        _errors(_typography(extra: '  scaleByWindowSize: { watch: -14 }')),
        [expected],
      );
    });

    test("a type's own window scale entry is blamed at the "
        "type's path", () {
      const expected =
          'typography.types.header.scaleByWindowSize.desktop: expected a '
          'scaleByWindowSize that keeps s10 above 0 px, got -11 (s10 '
          'draws at -1 px)';
      expect(
        _errors(
          _typography(
            types: {
              'header':
                  '{ weight: 600, sizes: { s16: { spaceHeight: 8 } }, '
                  'scaleByWindowSize: { desktop: -11 } }',
            },
          ),
        ),
        [expected],
      );
    });

    test('a refused own scaleByWindowSize entry blames no '
        'theme-wide entry it would fall through to', () {
      const expected =
          'typography.types.header.scaleByWindowSize.watch: expected a '
          'number or "N%" from -10000 to 10000, got 20000';
      expect(
        _errors(
          _typography(
            fonts:
                '{ small: { family: Small }, '
                'big: { family: Big, adjustSize: 10 } }',
            families:
                '{ default: { header: small, paragraph: big, number: big, '
                'code: big, body: big, table: big } }',
            types: {
              'header':
                  '{ weight: 600, sizes: { s16: { spaceHeight: 8 } }, '
                  'scaleByWindowSize: { watch: 20000 } }',
            },
            extra:
                '  scaleByWindowSize: { watch: -14, mobile: 0, tablet: 0, '
                'desktop: 0, big-desktop: 0 }',
          ),
        ),
        [expected],
      );
    });

    test('a refused own entry at a smaller window size '
        'shadows a larger window that falls back to it too', () {
      const expected =
          'typography.types.header.scaleByWindowSize.mobile: expected a '
          'number or "N%" from -10000 to 10000, got 20000';
      expect(
        _errors(
          _typography(
            types: {
              'header':
                  '{ weight: 600, sizes: { s16: { spaceHeight: 8 } }, '
                  'scaleByWindowSize: { mobile: 20000 } }',
            },
          ),
        ),
        [expected],
      );
    });

    test('an own scaleByWindowSize refused as a whole '
        'blames no theme-wide entry it would fall through to', () {
      const expected =
          'typography.types.header.scaleByWindowSize: expected a map, '
          'got 5';
      expect(
        _errors(
          _typography(
            fonts:
                '{ inter: { family: Inter }, '
                'big: { family: Big, adjustSize: -6 } }',
            families:
                '{ default: { header: big, paragraph: inter, number: inter, '
                'code: inter, body: inter, table: inter } }',
            types: {
              'header':
                  '{ weight: 600, sizes: { s16: { spaceHeight: 8 } }, '
                  'scaleByWindowSize: 5 }',
            },
            extra: '  scaleByWindowSize: { watch: -5 }',
          ),
        ),
        [expected],
      );
    });

    test('a spaceHeight is blamed at the '
        'defined size whose metrics fail, once for body and table', () {
      const expected =
          'typography.types.body.sizes.s10.spaceHeight: expected a '
          'spaceHeight that keeps s10 above 0 px, got -12 (line box -2 '
          'px)';
      expect(
        _errors(
          _typography(
            types: {
              'body':
                  '{ weight: 400, sizes: { s16: { spaceHeight: 8 }, '
                  's10: { spaceHeight: -12 } } }',
            },
          ),
        ),
        [expected],
      );
    });

    test('a size the type lacks is checked against the '
        'nearest defined size', () {
      const expected =
          'typography.types.body.sizes.s14.spaceHeight: expected a '
          'spaceHeight that keeps s10 above 0 px, got -11 (line box -1 '
          'px)';
      expect(
        _errors(
          _typography(
            types: {
              'body': '{ weight: 400, sizes: { s14: { spaceHeight: -11 } } }',
            },
          ),
        ),
        [expected],
      );
    });

    test('a spaceHeight the length bound refuses blames no '
        'other declared size that falls back to it', () {
      const expected =
          'typography.types.body.sizes.s10.spaceHeight: expected a number '
          'or "N%" from -10000 to 10000, got 99999';
      expect(
        _errors(
          _typography(
            types: {
              'body':
                  '{ weight: 400, sizes: { s10: { spaceHeight: 99999 }, '
                  's16: { spaceHeight: -12 } } }',
            },
          ),
        ),
        [expected],
      );
    });

    test('a refused nearest size blames no '
        'line box, but still checks the font size at that size', () {
      const e16 =
          'typography.types.body.sizes.s10.spaceHeight: expected a number '
          'or "N%" from -10000 to 10000, got 99999';
      const e17 =
          'typography.fonts.tiny.adjustSize: expected an adjustSize that '
          'keeps s10 above 0 px, got -11 (s10 draws at -1 px)';
      expect(
        _errors(
          _typography(
            fonts:
                '{ inter: { family: Inter }, '
                'tiny: { family: Tiny, adjustSize: -11 } }',
            families:
                '{ default: { header: inter, paragraph: inter, '
                'number: inter, code: inter, body: tiny, table: inter } }',
            types: {
              'body':
                  '{ weight: 400, sizes: { s10: { spaceHeight: 99999 }, '
                  's16: { spaceHeight: 8 } } }',
            },
          ),
        ),
        [e17, e16],
      );
    });

    test('two scale entries failing independently report '
        'two errors in one load', () {
      const watch =
          'typography.scaleByWindowSize.watch: expected a scaleByWindowSize '
          'that keeps s10 above 0 px, got -14 (s10 draws at -4 px)';
      const bigDesktop =
          'typography.scaleByWindowSize.big-desktop: expected a '
          'scaleByWindowSize that keeps s10 above 0 px, got -50 (s10 draws '
          'at -40 px)';
      expect(
        _errors(
          _typography(
            extra: '  scaleByWindowSize: { watch: -14, big-desktop: -50 }',
          ),
        ),
        [watch, bigDesktop],
      );
    });

    test('a theme-wide mono font is checked for every type '
        'but code, and a code mono is not checked', () {
      const expected =
          'typography.fonts.tiny.adjustSize: expected an adjustSize that '
          'keeps s10 above 0 px, got -11 (s10 draws at -1 px)';
      expect(
        _errors(
          _typography(
            fonts:
                '{ inter: { family: Inter }, '
                'tiny: { family: Tiny, adjustSize: -11 } }',
            families:
                '{ default: { header: inter, paragraph: inter, '
                'number: inter, code: { font: inter, mono: tiny }, '
                'body: inter, table: inter, mono: tiny } }',
          ),
        ),
        [expected],
      );
      expect(
        _errors(
          _typography(
            fonts:
                '{ inter: { family: Inter }, '
                'tiny: { family: Tiny, adjustSize: -11 } }',
            families:
                '{ default: { header: inter, paragraph: inter, '
                'number: inter, code: { font: inter, mono: tiny }, '
                'body: inter, table: inter } }',
          ),
        ),
        isEmpty,
      );
    });

    test('at one size and window size, the first type in '
        'FontType order, then the first font in tag order, names the '
        'message', () {
      const firstType =
          'typography.scaleByWindowSize.watch: expected a scaleByWindowSize '
          'that keeps s10 above 0 px, got -13 (s10 draws at -1 px)';
      expect(
        _errors(
          _typography(
            fonts:
                '{ inter: { family: Inter }, '
                'big: { family: Big, adjustSize: 2 } }',
            families:
                '{ default: { header: big, paragraph: inter, number: inter, '
                'code: inter, body: inter, table: inter }, '
                'th: { paragraph: big } }',
            extra: '  scaleByWindowSize: { watch: -13 }',
          ),
        ),
        [firstType],
      );
      const firstFont =
          'typography.scaleByWindowSize.watch: expected a scaleByWindowSize '
          'that keeps s10 above 0 px, got -13 (s10 draws at -3 px)';
      expect(
        _errors(
          _typography(
            fonts:
                '{ inter: { family: Inter }, '
                'big: { family: Big, adjustSize: 2 } }',
            families:
                '{ default: { header: inter, paragraph: inter, '
                'number: inter, code: inter, body: inter, table: inter }, '
                'th: { header: big } }',
            extra: '  scaleByWindowSize: { watch: -13 }',
          ),
        ),
        [firstFont],
      );
    });

    test('a value the length bound refuses draws no second '
        'error at its path', () {
      const expected =
          'typography.fonts.inter.adjustSize: expected a number or "N%" '
          'from -10000 to 10000, got -20000';
      expect(
        _errors(
          _typography(
            fonts: '{ inter: { family: Inter, adjustSize: -20000 } }',
          ),
        ),
        [expected],
      );
    });

    test('a font, a type, or a size that did '
        'not parse is left out of the check, with no crash and no second '
        'error', () {
      const weight =
          'typography.types.header.weight: expected 100 to 900 in steps of '
          '100, got 650';
      const spaceHeight =
          'typography.types.paragraph.sizes.s10.spaceHeight: expected a '
          'number or "N%", got "x"';

      expect(
        _errors(
          _typography(
            fonts: '{ inter: { family: Inter }, tiny: { adjustSize: -12 } }',
            families:
                '{ default: { header: inter, paragraph: inter, '
                'number: inter, code: inter, body: tiny, table: inter } }',
            types: {
              'header': '{ weight: 650, sizes: { s16: { spaceHeight: -20 } } }',
              'paragraph':
                  '{ weight: 400, sizes: { s10: { spaceHeight: x } } }',
            },
          ),
        ),
        [
          weight,
          'typography.types.paragraph.sizes: expected at least one size',
          spaceHeight,
          'typography.fonts.tiny.family: required',
        ],
      );
    });

    test('a fractional size shows rounded to '
        'two decimals', () {
      const expected =
          'typography.fonts.inter.adjustSize: expected an adjustSize that '
          'keeps s10 above 0 px, got "-104.5%" (s10 draws at -0.45 px)';

      expect(
        _errors(
          _typography(
            fonts: '{ inter: { family: Inter, adjustSize: "-104.5%" } }',
          ),
        ),
        [expected],
      );
    });

    test('the package default theme passes', () {
      final node = loadYaml(
        File('assets/themes/default/theme.yaml').readAsStringSync(),
      ) as YamlMap;

      expect(_errors(node['typography'] as YamlMap), isEmpty);
    });

    test('the draw-size check reads the either-map fill, so '
        'a theme-wide entry no text reads draws no error', () {
      const ownMobile = 'scaleByWindowSize: { mobile: 0 }';
      expect(
        _errors(
          _typography(
            types: {
              'header':
                  '{ weight: 600, sizes: { s16: { spaceHeight: 8 } }, '
                  '$ownMobile }',
              'paragraph':
                  '{ weight: 400, sizes: { s16: { spaceHeight: 10 } }, '
                  '$ownMobile }',
              'number':
                  '{ weight: 600, sizes: { s16: { spaceHeight: 8 } }, '
                  '$ownMobile }',
              'code':
                  '{ weight: 400, sizes: { s16: { spaceHeight: 8 } }, '
                  '$ownMobile }',
              'body':
                  '{ weight: 400, sizes: { s16: { spaceHeight: 8 } }, '
                  '$ownMobile }',
            },
            extra: '  scaleByWindowSize: { mobile: -14 }',
          ),
        ),
        isEmpty,
      );
    });
  });

  group('StratumTypography.fromYaml Google Fonts', () {
    test('a "Google/<Name>" family parses with source google '
        'and the bare name', () {
      final typography = StratumTypography.fromYaml(
        _typography(fonts: '{ inter: { family: "Google/Kanit" } }'),
      );

      expect(
        typography.fonts['inter'],
        const StratumFontData(
          family: 'Kanit',
          source: StratumFontSource.google,
        ),
      );
    });
  });

  group('StratumTypography.fromYaml font files', () {
    test('files read into a theme font under the folder and '
        'the id of the file', () {
      final typography = StratumTypography.fromYaml(
        _typography(
          fonts:
              '{ inter: { family: Inter }, brand: { family: Brand, '
              'files: [fonts/Brand-Regular.ttf, fonts/Brand-Bold.OTF] } }',
        ),
        source: 'brand',
        folder: 'assets/themes/brand/',
      );

      expect(
        typography.fonts['brand'],
        const StratumFontData(
          family: 'brand/Brand',
          source: StratumFontSource.theme,
          files: [
            'assets/themes/brand/fonts/Brand-Regular.ttf',
            'assets/themes/brand/fonts/Brand-Bold.OTF',
          ],
        ),
      );
      expect(
        () => typography.fonts['brand']!.files.add('fonts/More.ttf'),
        throwsUnsupportedError,
      );
    });

    test('ttf and otf pass in any case', () {
      expect(
        _errors(
          _typography(
            fonts:
                '{ inter: { family: Inter, '
                'files: [fonts/A.TTF, fonts/B.Otf, fonts/C.ttf] } }',
          ),
        ),
        isEmpty,
      );
    });

    const invalid =
        'expected a path inside the theme folder ending in .ttf or .otf, got';
    final cases = <(String, String, String)>[
      (
        'a .. segment',
        '{ inter: { family: Inter, files: [../Brand.woff] } }',
        'typography.fonts.inter.files: $invalid "../Brand.woff"',
      ),
      (
        'a .. segment with an accepted extension, apart '
            'from the extension rule',
        '{ inter: { family: Inter, files: [fonts/../../Brand.ttf] } }',
        'typography.fonts.inter.files: $invalid "fonts/../../Brand.ttf"',
      ),
      (
        'a leading /',
        '{ inter: { family: Inter, files: [/fonts/Brand.ttf] } }',
        'typography.fonts.inter.files: $invalid "/fonts/Brand.ttf"',
      ),
      (
        'another extension',
        '{ inter: { family: Inter, files: [fonts/Brand.woff2] } }',
        'typography.fonts.inter.files: $invalid "fonts/Brand.woff2"',
      ),
      (
        'an entry that is not a string',
        '{ inter: { family: Inter, files: [5] } }',
        'typography.fonts.inter.files: $invalid 5',
      ),
      (
        'a files value that is not a list',
        '{ inter: { family: Inter, files: fonts/Brand.ttf } }',
        'typography.fonts.inter.files: $invalid "fonts/Brand.ttf"',
      ),
      (
        'an empty files list',
        '{ inter: { family: Inter, files: [] } }',
        'typography.fonts.inter.files: expected at least one font file',
      ),
      (
        'files on a Google font',
        '{ inter: { family: "Google/Kanit", files: [fonts/Kanit.ttf] } }',
        'typography.fonts.inter.files: '
            'files are not allowed with a Google font',
      ),
      (
        'files with a package',
        '{ inter: { family: Inter, package: brand_fonts, '
            'files: [fonts/Inter.ttf] } }',
        'typography.fonts.inter.package: package is not allowed with files',
      ),
    ];
    for (final (name, fonts, error) in cases) {
      test('reports $name', () {
        expect(_errors(_typography(fonts: fonts)), [error]);
      });
    }

    test('files on a Google font with an empty or unknown '
        'name reports that error and google_font_files, not one alone', () {
      const filesError =
          'typography.fonts.inter.files: files are not allowed with a '
          'Google font';
      const unknownError =
          'typography.fonts.inter.family: unknown Google Fonts family '
          '"Nope"';
      const emptyError =
          'typography.fonts.inter.family: expected a font name after '
          '"Google/"';
      expect(
        _errors(
          _typography(
            fonts: '{ inter: { family: "Google/Nope", files: [fonts/A.ttf] } }',
          ),
        ),
        const [unknownError, filesError],
      );
      expect(
        _errors(
          _typography(
            fonts: '{ inter: { family: "Google/", files: [fonts/A.ttf] } }',
          ),
        ),
        const [emptyError, filesError],
      );
    });
  });

  group('StratumTypography.fromYaml opticalCenter', () {
    test('reads opticalCenter true and false on a font', () {
      final typography = StratumTypography.fromYaml(
        _typography(
          fonts:
              '{ inter: { family: "Google/Inter", opticalCenter: true }, '
              'mono: { family: Mono, opticalCenter: false } }',
        ),
      );

      expect(typography.fonts['inter']!.opticalCenter, isTrue);
      expect(typography.fonts['mono']!.opticalCenter, isFalse);
    });

    test('defaults opticalCenter to false', () {
      final typography = StratumTypography.fromYaml(_typography());

      expect(typography.fonts['inter']!.opticalCenter, isFalse);
    });

    final cases = <(String, String, String)>[
      ('a string', '"yes"', 'got "yes"'),
      ('a number', '1', 'got 1'),
      ('a map', '{ a: 1 }', 'got {a: 1}'),
    ];
    for (final (name, value, got) in cases) {
      test('refuses an opticalCenter that is not true or false: $name', () {
        final node = _typography(
          fonts:
              '{ inter: { family: Inter, opticalCenter: $value }, '
              'mono: { family: Mono, files: [] } }',
        );
        final expected = 'expected true or false, $got';

        expect(_errors(node), [
          'typography.fonts.inter.opticalCenter: $expected',
          'typography.fonts.mono.files: expected at least one font file',
        ]);

        final codes = <(StratumThemeErrorCode, String)>[];
        try {
          StratumTypography.fromYaml(node);
        } on StratumThemeFormatException catch (exception) {
          codes.addAll([
            for (final error in exception.errors) (error.code, error.path),
          ]);
        }
        expect(
          codes,
          contains((
            StratumThemeErrorCode.expectedBoolean,
            'typography.fonts.inter.opticalCenter',
          )),
        );
      });
    }

    const refusedName =
        'refuses opticalCenter on a font with no Google name and no files';
    test(refusedName, () {
      final node = _typography(
        fonts: '{ inter: { family: Inter, opticalCenter: true } }',
      );

      const message = 'opticalCenter needs a Google font or font files';
      expect(_errors(node), ['typography.fonts.inter.opticalCenter: $message']);

      final codes = <(StratumThemeErrorCode, String)>[];
      try {
        StratumTypography.fromYaml(node);
      } on StratumThemeFormatException catch (exception) {
        codes.addAll([
          for (final error in exception.errors) (error.code, error.path),
        ]);
      }
      expect(codes, [
        (
          StratumThemeErrorCode.opticalCenterSource,
          'typography.fonts.inter.opticalCenter',
        ),
      ]);
    });

    test('loads opticalCenter on a font with files', () {
      final typography = StratumTypography.fromYaml(
        _typography(
          fonts:
              '{ inter: { family: Inter, opticalCenter: true, '
              'files: [fonts/Inter.ttf] } }',
        ),
      );

      expect(typography.fonts['inter']!.opticalCenter, isTrue);
    });

    test('names a patched files font apart from its unpatched family', () {
      final typography = StratumTypography.fromYaml(
        _typography(
          fonts:
              '{ inter: { family: Inter }, '
              'plain: { family: Brand, files: [fonts/Brand.ttf] }, '
              'patched: { family: Brand, opticalCenter: true, '
              'files: [fonts/Brand.ttf] } }',
        ),
        source: 'brand',
        folder: 'assets/themes/brand/',
      );

      expect(typography.fonts['plain']!.family, 'brand/Brand');
      expect(typography.fonts['patched']!.family, 'brand/Brand_oc');
    });
  });

  group('StratumTypography.fromYaml table', () {
    test('parses with table named only in families.default, not types', () {
      expect(_errors(_typography()), isEmpty);
      final typography = StratumTypography.fromYaml(_typography());

      expect(typography.types.containsKey(FontType.table), isFalse);
      expect(
        typography.families['default']!.types[FontType.table],
        const StratumFontRef(font: 'inter'),
      );
    });

    test('a tag without table falls through the chain to default.table', () {
      final typography = StratumTypography.fromYaml(
        _typography(
          families:
              '{ default: { header: inter, paragraph: inter, number: inter, '
              'code: inter, body: inter, table: inter }, '
              'th: { body: inter } }',
        ),
      );

      expect(
        typography.families['th']!.types.containsKey(FontType.table),
        isFalse,
      );
      expect(
        typography.families['default']!.types[FontType.table],
        const StratumFontRef(font: 'inter'),
      );
    });
  });

  group('StratumTypography.fromYaml tags and keys', () {
    test('normalizes th-TH to th_TH and keeps yaml order', () {
      final typography = StratumTypography.fromYaml(
        _typography(
          families:
              '{ th-TH: { body: inter }, default: { header: inter, '
              'paragraph: inter, number: inter, code: inter, body: inter, '
              'table: inter }, th: { body: inter } }',
        ),
      );

      expect(typography.families.keys, ['th_TH', 'default', 'th']);
    });

    test('reports each unknown key as unknown_key, '
        'by position', () {
      final node = _typography(
        fonts: '{ inter: { family: Inter, weight: 400 } }',
        types: {
          'header':
              '{ weight: 600, sizes: { s16: { spaceHeight: 8 }, '
              's15: { spaceHeight: 8 } } }',
        },
        extra: '  colors: {}',
      );

      expect(_errors(node), [
        'typography.fonts.inter.weight: unknown key "weight"',
        'typography.types.header.sizes.s15: unknown key "s15"',
        'typography.colors: unknown key "colors"',
      ]);
    });

    test('parsing the same yaml twice gives equal values', () {
      final a = StratumTypography.fromYaml(_typography());
      final b = StratumTypography.fromYaml(_typography());

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('every map the parser builds rejects mutation', () {
      final typography = StratumTypography.fromYaml(_typography());

      expect(
        () =>
            typography.fonts['extra'] = const StratumFontData(family: 'Extra'),
        throwsUnsupportedError,
      );
      expect(
        () => typography.families['extra'] = const StratumFamilySet(types: {}),
        throwsUnsupportedError,
      );
      expect(
        () => typography.families['default']!.types[FontType.body] =
            const StratumFontRef(font: 'inter'),
        throwsUnsupportedError,
      );
      expect(
        () => typography.types[FontType.body]!.sizes[FontSize.s10] =
            const StratumSizeMetrics(spaceHeight: StratumDimension.fixed(1)),
        throwsUnsupportedError,
      );
    });
  });
}
