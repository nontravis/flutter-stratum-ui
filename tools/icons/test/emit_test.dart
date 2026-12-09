import 'dart:io';
import 'dart:typed_data';

import 'package:icon_font_generator/icon_font_generator.dart';
import 'package:stratum_icons_tool/emit.dart';
import 'package:stratum_icons_tool/source_rules.dart';
import 'package:test/test.dart';

import 'font_reader.dart';

const _svg =
    '<svg width="24" height="24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M2 2h20v20H2z" fill="#000"/></svg>';

const _sets = ['bell', 'cat'];
const _keywords = {
  'bell': ['alarm', 'notifications'],
};
const _codepoints = {'bell': 0xE000, 'cat': 0xE001};

void main() {
  group('emitStratumIcons', () {
    final source = emitStratumIcons(
      sets: _sets,
      keywords: _keywords,
      codepoints: _codepoints,
      mirror: const {'bell'},
    );

    test(
      'flags the three constants of a listed set to match text direction',
      () {
        for (final name in ['bell', 'bellLight', 'bellFill']) {
          final line = source
              .split('\n')
              .singleWhere(
                (l) => l.startsWith('  static const IconData $name ='),
              );
          expect(line, contains('matchTextDirection: true'), reason: name);
        }
      },
    );

    test('leaves the constants of an unlisted set unflagged', () {
      expect(
        source,
        isNot(
          contains(
            'catLight = IconData(0xE001, fontFamily: '
            "'StratumIconsLight', fontPackage: 'flutter_stratum_ui', "
            'matchTextDirection',
          ),
        ),
      );
      expect(
        source,
        contains(
          'catLight = IconData(0xE001, fontFamily: '
          "'StratumIconsLight', fontPackage: 'flutter_stratum_ui');",
        ),
      );
      final flagged = RegExp('matchTextDirection').allMatches(source);
      expect(flagged, hasLength(3));
    });

    test('gives the three weights of a set one codepoint on their own families', () {
      for (final (name, family) in [
        ('bell', 'Regular'),
        ('bellLight', 'Light'),
        ('bellFill', 'Fill'),
      ]) {
        expect(
          source,
          contains(
            "  static const IconData $name = IconData(0xE000, "
            "fontFamily: 'StratumIcons$family', "
            "fontPackage: 'flutter_stratum_ui', matchTextDirection: true);",
          ),
        );
      }
      expect(
        source,
        contains(
          "  static const IconData catFill = IconData(0xE001, "
          "fontFamily: 'StratumIconsFill', fontPackage: 'flutter_stratum_ui');",
        ),
      );
    });

    test('puts one doc line with name and keywords over each constant', () {
      expect(source, contains('  /// bell (light): alarm, notifications\n'));
      expect(source, contains('  /// cat (regular)\n'));
    });

    test('holds no list, map, or lookup of the glyphs', () {
      expect(source, isNot(contains('Map<')));
      expect(source, isNot(contains('List<')));
      expect(source, isNot(contains('static IconData')));
    });
  });

  // A non-const IconData in the package breaks a Developer's
  // release build. This reads the committed class, which the build ships; run
  // from tools/icons.
  group('the committed StratumIcons class', () {
    final lines = File('../../lib/src/themes/icons/stratum_icons.g.dart')
        .readAsLinesSync();
    final constant = RegExp(
      r"^  static const IconData [a-z][A-Za-z0-9]* = IconData\(0x[0-9A-F]{4}, "
      r"fontFamily: 'StratumIcons(Regular|Light|Fill)', "
      r"fontPackage: 'flutter_stratum_ui'(, matchTextDirection: true)?\);$",
    );

    test('is marked for the icon tree shaker', () {
      final start = lines.indexOf('abstract final class StratumIcons {');
      expect(start, greaterThan(0));
      expect(lines[start - 1], '@staticIconProvider');
    });

    test('holds static const IconData members and doc lines alone', () {
      final start = lines.indexOf('abstract final class StratumIcons {');
      final end = lines.lastIndexOf('}');
      final members = lines.sublist(start + 1, end);
      for (final line in members) {
        expect(
          line.startsWith('  /// ') || constant.hasMatch(line),
          isTrue,
          reason: line,
        );
      }
    });

    test('holds one constant per glyph file', () {
      final glyphFiles = Directory('svg')
          .listSync()
          .where((file) => file.path.endsWith('.svg'));
      expect(lines.where(constant.hasMatch), hasLength(glyphFiles.length));
      expect(
        lines.where((line) => line.contains('IconData')),
        hasLength(glyphFiles.length),
      );
    });
  });

  group('emitCatalog', () {
    test('lists each set with its three glyphs', () {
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
          "keywords: ['alarm', 'notifications'], regular: StratumIcons.bell, "
          'light: StratumIcons.bellLight, fill: StratumIcons.bellFill)',
        ),
      );
      expect(
        source,
        contains(
          "IconsCatalogEntry(kebabName: 'cat', dartName: 'cat', keywords: [], "
          'regular: StratumIcons.cat, light: StratumIcons.catLight, '
          'fill: StratumIcons.catFill)',
        ),
      );
    });

    test('imports the icon class, never the package barrel', () {
      final source = emitCatalog(
        sets: const ['bell'],
        keywords: _keywords,
        codepoints: _codepoints,
      );
      expect(
        source,
        contains(
          "import 'package:flutter_stratum_ui/src/themes/icons/"
          "stratum_icons.g.dart';",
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

    test('names one anchor per weight on its own family', () {
      expect(source, contains('const stratumIconFontAnchors = <IconData>['));
      for (final family in ['Regular', 'Light', 'Fill']) {
        expect(
          source,
          contains(
            "IconData(0xE002, fontFamily: 'StratumIcons$family', "
            "fontPackage: 'flutter_stratum_ui')",
          ),
        );
      }
    });

    test('carries the upstream issue in its workaround comment', () {
      expect(source, contains('WORKAROUND:'));
      expect(source, contains('flutter/flutter#191733'));
    });
  });

  group('buildFont', () {
    final svgs = {
      for (final set in _codepoints.keys)
        for (final weight in Weight.values) '$set-${weight.name}': _svg,
    };
    final timestamp = DateTime.utc(2026);

    Uint8List build({Map<String, int> codepoints = _codepoints}) => buildFont(
      weight: Weight.regular,
      svgs: svgs,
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
        'StratumIconsRegular',
      );
      expect(
        String.fromCharCodes(bytes),
        isNot(contains('icon_font_generator')),
      );
      expect(checksum(bytes), wholeFontChecksum);
    });

    test(
      'holds the empty anchor glyph at the anchor codepoint in each weight',
      () {
        // One glyph, .notdef, space, and the anchor one above the glyph.
        for (final weight in Weight.values) {
          final one = FontReader(
            buildFont(
              weight: weight,
              svgs: svgs,
              codepoints: const {'bell': 0xE000},
              timestamp: timestamp,
            ),
          ).glyphCount;
          expect(one, 4, reason: weight.name);
          // A set one above the anchor moves the anchor up by one glyph.
          final two = FontReader(
            buildFont(
              weight: weight,
              svgs: svgs,
              codepoints: _codepoints,
              timestamp: timestamp,
            ),
          ).glyphCount;
          expect(two, 5, reason: weight.name);
          // The anchor is the last glyph and draws nothing: its charstring is
          // shorter than a drawn glyph's and holds no path operator.
          final strings = FontReader(
            buildFont(
              weight: weight,
              svgs: svgs,
              codepoints: _codepoints,
              timestamp: timestamp,
            ),
          ).charStrings;
          expect(
            strings.last.length,
            lessThan(strings[strings.length - 2].length),
            reason: weight.name,
          );
          expect(
            strings.last.length,
            lessThanOrEqualTo(3),
            reason: weight.name,
          );
        }
      },
    );

    // The library gives a glyph the codepoint 0xE000 plus its list index, so a
    // gap in the codepoints needs a filler glyph.
    test('puts cat one glyph after bell and fills each gap per codepoint', () {
      const gapped = {'bell': 0xE000, 'cat': 0xE005};
      const bellOnly = {'bell': 0xE000};
      for (final weight in Weight.values) {
        int count(Map<String, int> codepoints) => FontReader(
          buildFont(
            weight: weight,
            svgs: svgs,
            codepoints: codepoints,
            timestamp: timestamp,
          ),
        ).glyphCount;

        // The bell glyph at 0xE000 and the cat glyph at 0xE001 sit next to each
        // other with no filler; a gap adds exactly its width in fillers.
        expect(count(_codepoints) - count(bellOnly), 1, reason: weight.name);
        expect(count(gapped) - count(_codepoints), 0xE005 - 0xE001);
      }
    });
  });
}
