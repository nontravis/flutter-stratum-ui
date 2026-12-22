import 'dart:io';
import 'dart:typed_data';

import 'package:icon_font_generator/icon_font_generator.dart';
import 'package:stratum_icons_tool/emit.dart';
import 'package:stratum_icons_tool/names.dart';
import 'package:stratum_icons_tool/source_rules.dart';
import 'package:test/test.dart';

import 'font_reader.dart';

const _svg =
    '<svg width="24" height="24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M2 2h20v20H2z" fill="#000"/></svg>';
const _otherSvg =
    '<svg width="24" height="24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M6 6h12v12H6z" fill="#000"/></svg>';

const _sets = ['bell', 'cat'];
const _keywords = {
  'bell': ['alarm', 'notifications'],
};
const _codepoints = {'bell': 0xE000, 'cat': 0xE001};

/// The seven font families of the icon set.
final _families = [
  for (final weight in Weight.values) fontFamily(weight),
  duotoneBackFamily,
];

/// The line of [source] that declares the constant [name] of [holder].
String _line(String source, String holder, String name) {
  final lines = source.split('\n');
  final start = lines.indexOf('abstract final class $holder {');
  expect(start, greaterThan(0), reason: holder);
  return lines
      .skip(start)
      .takeWhile((line) => line != '}')
      .singleWhere(
        (line) => RegExp('^  static const \\w+ $name =').hasMatch(line),
      );
}

void main() {
  group('emitPhosphorIcons', () {
    final source = emitPhosphorIcons(
      sets: _sets,
      keywords: _keywords,
      codepoints: _codepoints,
      mirror: const {'bell'},
    );

    test(
      'holds the six holder classes in one file, each marked for the shaker',
      () {
        final lines = source.split('\n');
        for (final weight in Weight.values) {
          final start = lines.indexOf(
            'abstract final class ${holderName(weight)} {',
          );
          expect(start, greaterThan(0), reason: weight.name);
          expect(lines[start - 1], '@staticIconProvider', reason: weight.name);
        }
        expect('abstract final class'.allMatches(source), hasLength(6));
      },
    );

    test('gives a mono weight of a set one codepoint on its own family', () {
      for (final weight in Weight.values.where((w) => w != Weight.duotone)) {
        expect(
          _line(source, holderName(weight), 'bell'),
          '  static const IconData bell = IconData(0xE000, '
          "fontFamily: '${fontFamily(weight)}', "
          "fontPackage: 'flutter_stratum_ui', matchTextDirection: true);",
          reason: weight.name,
        );
        expect(
          _line(source, holderName(weight), 'cat'),
          '  static const IconData cat = IconData(0xE001, '
          "fontFamily: '${fontFamily(weight)}', "
          "fontPackage: 'flutter_stratum_ui');",
          reason: weight.name,
        );
      }
    });

    test('names the duotone type once and holds both layers at one codepoint', () {
      expect('final class $duotoneTypeName'.allMatches(source), hasLength(1));
      expect(
        _line(source, holderName(Weight.duotone), 'cat'),
        '  static const $duotoneTypeName cat = $duotoneTypeName('
        "back: IconData(0xE001, fontFamily: '$duotoneBackFamily', "
        "fontPackage: 'flutter_stratum_ui'), "
        "front: IconData(0xE001, fontFamily: '${fontFamily(Weight.duotone)}', "
        "fontPackage: 'flutter_stratum_ui'));",
      );
    });

    test('flags both duotone layers of a listed set to match text direction', () {
      expect(
        _line(source, holderName(Weight.duotone), 'bell'),
        '  static const $duotoneTypeName bell = $duotoneTypeName('
        "back: IconData(0xE000, fontFamily: '$duotoneBackFamily', "
        "fontPackage: 'flutter_stratum_ui', matchTextDirection: true), "
        "front: IconData(0xE000, fontFamily: '${fontFamily(Weight.duotone)}', "
        "fontPackage: 'flutter_stratum_ui', matchTextDirection: true));",
      );
    });

    test('flags only the listed set: five mono constants and two layers', () {
      expect('matchTextDirection'.allMatches(source), hasLength(5 + 2));
    });

    test('puts one doc line with name and keywords over each constant', () {
      expect(source, contains('  /// bell (thin): alarm, notifications\n'));
      expect(source, contains('  /// bell (duotone): alarm, notifications\n'));
      expect(source, contains('  /// cat (regular)\n'));
    });

    test('joins the lines of a keyword with one space on one doc line', () {
      final joined = emitPhosphorIcons(
        sets: const ['bell'],
        keywords: const {
          'bell': ['Purpose\nA keyboard key', 'Use when\n\nAn overlay'],
        },
        codepoints: _codepoints,
        mirror: const {},
      );

      expect(
        joined,
        contains(
          '  /// bell (thin): Purpose A keyboard key, Use when An overlay\n',
        ),
      );
    });

    test('holds no list, map, or lookup of the glyphs', () {
      expect(source, isNot(contains('Map<')));
      expect(source, isNot(contains('List<')));
      expect(source, isNot(contains('static IconData')));
    });
  });

  // A non-const IconData in the package breaks a Developer's
  // release build. This reads the committed file, which the build ships; run
  // from tools/icons.
  group('the committed Phosphor holders', () {
    final lines = File('../../lib/src/themes/icons/phosphor_icons.g.dart')
        .readAsLinesSync();
    final mono = RegExp(
      r"^  static const IconData [a-z][A-Za-z0-9]* = IconData\(0x[0-9A-F]{4}, "
      r"fontFamily: 'Phosphor(Thin|Light|Regular|Bold|Fill)', "
      r"fontPackage: 'flutter_stratum_ui'(, matchTextDirection: true)?\);$",
    );
    final duotone = RegExp(
      r'^  static const PhosphorDuotoneIconData [a-z][A-Za-z0-9]* = '
      r'PhosphorDuotoneIconData\('
      r"back: IconData\(0x[0-9A-F]{4}, fontFamily: 'PhosphorDuotoneBack', "
      r"fontPackage: 'flutter_stratum_ui'(, matchTextDirection: true)?\), "
      r"front: IconData\(0x[0-9A-F]{4}, fontFamily: 'PhosphorDuotone', "
      r"fontPackage: 'flutter_stratum_ui'(, matchTextDirection: true)?\)\);$",
    );

    /// The member lines of the holder [holder].
    List<String> membersOf(String holder) {
      final start = lines.indexOf('abstract final class $holder {');
      expect(start, greaterThan(0), reason: holder);
      return lines.sublist(start + 1, lines.indexOf('}', start));
    }

    test('marks each holder for the icon tree shaker', () {
      for (final weight in Weight.values) {
        final start = lines.indexOf(
          'abstract final class ${holderName(weight)} {',
        );
        expect(start, greaterThan(0), reason: weight.name);
        expect(lines[start - 1], '@staticIconProvider', reason: weight.name);
      }
    });

    test('holds static const members and doc lines alone', () {
      for (final weight in Weight.values) {
        final shape = weight == Weight.duotone ? duotone : mono;
        for (final line in membersOf(holderName(weight))) {
          expect(
            line.startsWith('  /// ') || shape.hasMatch(line),
            isTrue,
            reason: line,
          );
        }
      }
    });

    test('holds one constant per glyph file in each weight', () {
      final sets = Directory('svg')
          .listSync()
          .where((file) => file.path.endsWith('-regular.svg'))
          .length;
      for (final weight in Weight.values) {
        final shape = weight == Weight.duotone ? duotone : mono;
        expect(
          membersOf(holderName(weight)).where(shape.hasMatch),
          hasLength(sets),
          reason: weight.name,
        );
      }
    });

    test('names the same sets in the same order in every weight', () {
      final name = RegExp(r'^  static const \w+ (\w+) =');
      List<String?> namesOf(Weight weight) => [
        for (final line in membersOf(holderName(weight)))
          name.firstMatch(line)?[1],
      ];
      for (final weight in Weight.values.skip(1)) {
        expect(namesOf(weight), namesOf(Weight.thin), reason: weight.name);
      }
    });
  });

  group('emitCatalog', () {
    test('lists each set with its six weights, duotone last', () {
      final source = emitCatalog(
        sets: _sets,
        keywords: _keywords,
        codepoints: _codepoints,
      );
      expect(source, contains('const iconsCatalog = <IconsCatalogEntry>['));
      expect(
        source,
        contains(
          "IconsCatalogEntry(kebabName: 'bell', dartName: 'bell', "
          "keywords: ['alarm', 'notifications'], "
          'thin: PhosphorIconsThin.bell, light: PhosphorIconsLight.bell, '
          'regular: PhosphorIconsRegular.bell, bold: PhosphorIconsBold.bell, '
          'fill: PhosphorIconsFill.bell, duotone: PhosphorIconsDuotone.bell)',
        ),
      );
      expect(
        source,
        contains(
          "IconsCatalogEntry(kebabName: 'cat', dartName: 'cat', keywords: [], "
          'thin: PhosphorIconsThin.cat, light: PhosphorIconsLight.cat, '
          'regular: PhosphorIconsRegular.cat, bold: PhosphorIconsBold.cat, '
          'fill: PhosphorIconsFill.cat, duotone: PhosphorIconsDuotone.cat)',
        ),
      );
    });

    test('imports the holder file, never the package barrel', () {
      final source = emitCatalog(
        sets: const ['bell'],
        keywords: _keywords,
        codepoints: _codepoints,
      );
      expect(
        source,
        contains(
          "import 'package:flutter_stratum_ui/src/themes/icons/"
          "phosphor_icons.g.dart';",
        ),
      );
      expect(source, isNot(contains('flutter_stratum_ui.dart')));
    });

    test('escapes a quote and a dollar sign in a keyword', () {
      final source = emitCatalog(
        sets: const ['bell'],
        keywords: const {
          'bell': [r"children's", r'$5'],
        },
        codepoints: _codepoints,
      );
      expect(source, contains(r"keywords: ['children\'s', '\$5']"));
    });
  });

  group('emitAnchors', () {
    final source = emitAnchors(codepoints: _codepoints);

    test('names one anchor per font family, the duotone back included', () {
      expect(source, contains('const stratumIconFontAnchors = <IconData>['));
      expect(_families, hasLength(7));
      for (final family in _families) {
        expect(
          source,
          contains(
            "IconData(0xE002, fontFamily: '$family', "
            "fontPackage: 'flutter_stratum_ui')",
          ),
        );
      }
      expect('IconData(0xE002'.allMatches(source), hasLength(7));
    });

    test('carries the upstream issue in its workaround comment', () {
      expect(source, contains('WORKAROUND:'));
      expect(source, contains('flutter/flutter#191733'));
    });
  });

  group('buildFont', () {
    final svgs = {for (final set in _codepoints.keys) set: _svg};
    final timestamp = DateTime.utc(2026);

    Uint8List build({
      String family = 'PhosphorRegular',
      Map<String, String>? glyphs,
      Map<String, int> codepoints = _codepoints,
    }) => buildFont(
      family: family,
      svgs: glyphs ?? svgs,
      codepoints: codepoints,
      timestamp: timestamp,
    );

    // The encoder stamps the clock into head; a byte compare needs it pinned.
    // head dates have one-second resolution, so wait past one second.
    test('gives identical bytes whatever the clock reads', () async {
      final first = build();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(build(), first);
    });

    test('names Stratum UI as the author, never the library', () {
      final bytes = build();
      final reader = FontReader(bytes);
      expect(
        reader.names.firstWhere((n) => n.nameId == 0).text,
        'Copyright Stratum UI 2026',
      );
      expect(
        OpenTypeFont.fromByteData(ByteData.sublistView(bytes)).familyName,
        'PhosphorRegular',
      );
      expect(
        String.fromCharCodes(bytes),
        isNot(contains('icon_font_generator')),
      );
      expect(checksum(bytes), wholeFontChecksum);
    });

    test(
      'holds the empty anchor glyph at the anchor codepoint in each family',
      () {
        // One glyph, .notdef, space, and the anchor one above the glyph.
        for (final family in _families) {
          final one = FontReader(
            build(family: family, codepoints: const {'bell': 0xE000}),
          ).glyphCount;
          expect(one, 4, reason: family);
          // A set one above the anchor moves the anchor up by one glyph.
          final reader = FontReader(build(family: family));
          expect(reader.glyphCount, 5, reason: family);
          // The anchor is the last glyph and draws nothing: its charstring is
          // shorter than a drawn glyph's and holds no path operator.
          final strings = reader.charStrings;
          expect(
            strings.last.length,
            lessThan(strings[strings.length - 2].length),
            reason: family,
          );
          expect(strings.last.length, lessThanOrEqualTo(3), reason: family);
        }
      },
    );

    // The library gives a glyph the codepoint 0xE000 plus its list index, so a
    // gap in the codepoints needs a filler glyph.
    test('puts cat one glyph after bell and fills each gap per codepoint', () {
      const gapped = {'bell': 0xE000, 'cat': 0xE005};
      const bellOnly = {'bell': 0xE000};
      for (final family in _families) {
        int count(Map<String, int> codepoints) =>
            FontReader(build(family: family, codepoints: codepoints))
                .glyphCount;

        // The bell glyph at 0xE000 and the cat glyph at 0xE001 sit next to each
        // other with no filler; a gap adds exactly its width in fillers.
        expect(count(_codepoints) - count(bellOnly), 1, reason: family);
        expect(count(gapped) - count(_codepoints), 0xE005 - 0xE001);
      }
    });

    test('keeps the codepoint of a set the family holds no glyph for', () {
      final withoutCat = FontReader(build(glyphs: const {'bell': _svg}));
      final withCat = FontReader(build());

      expect(withoutCat.glyphCount, withCat.glyphCount);
      expect(withoutCat.charStrings[2], withCat.charStrings[2]);
      // The set with no glyph draws nothing at its codepoint.
      expect(
        withoutCat.charStrings[3].length,
        lessThan(withCat.charStrings[3].length),
      );
    });

    test('a reshaped shipped set holds its old codepoint', () {
      final before = FontReader(build());
      final after = FontReader(
        build(glyphs: const {'bell': _otherSvg, 'cat': _svg}),
      );

      expect(after.glyphCount, before.glyphCount);
      expect(after.charStrings[2], isNot(before.charStrings[2]));
      expect(after.charStrings[3], before.charStrings[3]);
    });

    test('puts the back and front of a duotone set at one codepoint', () {
      final back = FontReader(
        build(
          family: duotoneBackFamily,
          glyphs: const {'bell': _otherSvg, 'cat': _otherSvg},
        ),
      );
      final front = FontReader(build(family: fontFamily(Weight.duotone)));

      expect(back.glyphCount, front.glyphCount);
      expect(back.charStrings[2], isNot(front.charStrings[2]));
      expect(back.charStrings[2].length, greaterThan(3));
      expect(front.charStrings[2].length, greaterThan(3));
    });
  });
}
