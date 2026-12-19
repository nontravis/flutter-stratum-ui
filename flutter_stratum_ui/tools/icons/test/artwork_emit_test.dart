import 'dart:convert';

import 'package:stratum_icons_tool/artwork_emit.dart';
import 'package:stratum_icons_tool/artwork_rules.dart';
import 'package:stratum_icons_tool/emit.dart' show generatedHeader;
import 'package:test/test.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

const _thailand =
    '<svg width="24" height="24" viewBox="0 0 24 24" '
    'xmlns="http://www.w3.org/2000/svg">'
    '<path fill="#A51931" d="M0 0h24v24H0z"/></svg>';
const _united =
    '<svg width="24" height="24" viewBox="0 0 24 24" '
    'xmlns="http://www.w3.org/2000/svg">'
    '<path fill="#1E4598" d="M0 0h24v12H0z"/></svg>';

const _entries = [
  ArtworkEntry(
    name: 'thailand',
    code: 'TH',
    thaiName: 'ไทย',
    englishName: 'Thailand',
    svg: _thailand,
  ),
  ArtworkEntry(
    name: 'united-kingdom',
    code: 'GB',
    thaiName: 'สหราชอาณาจักร',
    englishName: "United Kingdom's",
    svg: _united,
  ),
];

void main() {
  final source = emitArtworkSet(set: ArtworkSet.circle, entries: _entries);

  test('each artwork file gives one constant named from its file name', () {
    expect(source, contains('abstract final class StratumCircleFlags {'));
    expect(
      source,
      contains('static const StratumArtwork thailand = StratumArtwork('),
    );
    expect(
      source,
      contains('static const StratumArtwork unitedKingdom = StratumArtwork('),
    );
    expect(source, contains("name: 'united-kingdom',"));
    expect(source, contains("code: 'GB',"));
    expect(source, contains("englishName: 'United Kingdom\\'s',"));
    expect(
      emitArtworkSet(set: ArtworkSet.rectangle, entries: _entries),
      contains('abstract final class StratumRectangleFlags {'),
    );
    expect(
      emitArtworkSet(set: ArtworkSet.bank, entries: _entries),
      contains('abstract final class StratumBankLogos {'),
    );
  });

  test('a social, wallet, and store set each emit their class with one '
      'constant per file and no code lookup', () {
    const marks = [
      ArtworkEntry(
        name: 'apple-filled-primary',
        thaiName: 'แอปเปิล',
        englishName: 'Apple',
        svg: _thailand,
      ),
      ArtworkEntry(
        name: 'facebook',
        thaiName: 'เฟซบุ๊ก',
        englishName: 'Facebook',
        svg: _thailand,
      ),
    ];
    for (final (set, className) in [
      (ArtworkSet.social, 'StratumSocialMarks'),
      (ArtworkSet.wallet, 'StratumWalletMarks'),
      (ArtworkSet.store, 'StratumStoreBadges'),
    ]) {
      final text = emitArtworkSet(set: set, entries: marks);

      expect(text, contains('abstract final class $className {'));
      expect(
        text,
        contains(
          'static const StratumArtwork appleFilledPrimary = StratumArtwork(',
        ),
      );
      expect(
        text,
        contains('static const StratumArtwork facebook = StratumArtwork('),
      );
      expect('= StratumArtwork('.allMatches(text), hasLength(marks.length));
      expect(text, contains('    appleFilledPrimary,\n    facebook,\n  ];'));
      expect(text, isNot(contains('byCode')));
    }
  });

  test('the logo set emits one constant under StratumLogoMarks', () {
    final text = emitArtworkSet(
      set: ArtworkSet.logo,
      entries: const [
        ArtworkEntry(
          name: 'stratum-logo',
          thaiName: 'โลโก้สตราตัม',
          englishName: 'Stratum logo',
          svg: _thailand,
        ),
      ],
    );

    expect(text, contains('abstract final class StratumLogoMarks {'));
    expect(
      text,
      contains('static const StratumArtwork stratumLogo = StratumArtwork('),
    );
    expect(text, isNot(contains('byCode')));
  });

  test('a code-less file writes no code line', () {
    final text = emitArtworkSet(
      set: ArtworkSet.bank,
      entries: const [
        ArtworkEntry(
          name: 'none',
          thaiName: 'ไม่มี',
          englishName: 'None',
          svg: _thailand,
        ),
      ],
    );

    expect(text, isNot(contains('code:')));
  });

  test('the emitted data decodes to the bytes encodeSvg gives its file', () {
    final expected = base64Encode(
      encodeSvg(
        xml: _thailand,
        debugName: 'thailand',
        enableMaskingOptimizer: false,
        enableClippingOptimizer: false,
        enableOverdrawOptimizer: false,
      ),
    );

    expect(source, contains("data: '$expected',"));
  });

  test('each data literal sits on its own line', () {
    final dataLines = [
      for (final line in source.split('\n'))
        if (line.trimLeft().startsWith('data: ')) line,
    ];

    expect(dataLines, hasLength(_entries.length));
    for (final line in dataLines) {
      expect(line.trim(), matches(RegExp(r"^data: '[A-Za-z0-9+/=]+',$")));
    }
  });

  test('a flag set looks a code up in upper case', () {
    expect(
      source,
      contains('static const Map<String, StratumArtwork> _byCode'),
    );
    expect(source, contains("'TH': thailand,"));
    expect(source, contains("'GB': unitedKingdom,"));
    expect(
      source,
      contains(
        'static StratumArtwork? byCode(String code) =>\n'
        '      _byCode[String.fromCharCodes([\n'
        '        for (final unit in code.codeUnits)\n'
        '          if (unit >= 0x61 && unit <= 0x7a) unit - 0x20 else unit,\n'
        '      ])];',
      ),
    );
    expect(source, isNot(contains('toUpperCase')));
  });

  test('a bank set matches its code exactly', () {
    final text = emitArtworkSet(set: ArtworkSet.bank, entries: _entries);

    expect(text, contains('_byCode[code];'));
    expect(text, isNot(contains('toUpperCase')));
  });

  test('a code-less file is listed but has no code entry', () {
    final text = emitArtworkSet(
      set: ArtworkSet.circle,
      entries: [
        ..._entries,
        const ArtworkEntry(
          name: 'earth',
          thaiName: 'โลก',
          englishName: 'Earth',
          svg: _thailand,
        ),
      ],
    );

    expect(text, contains('    earth,\n'));
    expect(text, isNot(contains("': earth,")));
  });

  test('all lists each constant in file order', () {
    expect(
      source,
      contains(
        'static const List<StratumArtwork> all = [\n'
        '    thailand,\n'
        '    unitedKingdom,\n'
        '  ];',
      ),
    );
  });

  test('the bank list leaves the none tile out', () {
    final text = emitArtworkSet(
      set: ArtworkSet.bank,
      entries: [
        ..._entries,
        const ArtworkEntry(
          name: 'none',
          thaiName: 'ไม่มี',
          englishName: 'None',
          svg: _thailand,
        ),
      ],
    );

    expect(text, contains('static const StratumArtwork none = '));
    expect(text, isNot(contains('    none,\n')));
    expect(text, contains('    unitedKingdom,\n  ];'));
  });

  test('the file opens with the generated header', () {
    expect(source, startsWith(generatedHeader));
  });

  group('the catalog list', () {
    const bank = [
      ArtworkEntry(
        name: 'bualuang',
        code: '003',
        thaiName: 'กรุงเทพ',
        englishName: 'Bangkok Bank',
        svg: _thailand,
      ),
      ArtworkEntry(
        name: 'none',
        thaiName: 'ไม่มี',
        englishName: 'None',
        svg: _thailand,
      ),
    ];
    final text = emitArtworkCatalog(
      circle: _entries,
      rectangle: _entries,
      bank: bank,
    );

    test(
      "emits a flag list with each flag's circle and rectangle constant",
      () {
        expect(text, contains('const flagCatalog = <FlagCatalogEntry>['));
        expect(
          text,
          contains(
            '  FlagCatalogEntry(\n'
            "    dartName: 'unitedKingdom',\n"
            "    code: 'GB',\n"
            '    circle: StratumCircleFlags.unitedKingdom,\n'
            '    rectangle: StratumRectangleFlags.unitedKingdom,\n'
            '  ),\n',
          ),
        );
        expect('FlagCatalogEntry('.allMatches(text), hasLength(2));
        expect(text, isNot(contains('bank:')));
      },
    );

    test("emits a bank logo list with each bank tile's constant", () {
      expect(text, contains('const bankLogoCatalog = <BankLogoCatalogEntry>['));
      expect(
        text,
        contains(
          '  BankLogoCatalogEntry(\n'
          "    dartName: 'bualuang',\n"
          "    code: '003',\n"
          '    logo: StratumBankLogos.bualuang,\n'
          '  ),\n',
        ),
      );
    });

    test('keeps the bank fallback tile, which has no code', () {
      expect(text, contains("    dartName: 'none',\n    code: null,\n"));
      expect(text, contains('logo: StratumBankLogos.none,'));
    });

    test('opens with the generated header and the catalog imports', () {
      expect(text, startsWith(generatedHeader));
      for (final file in [
        'stratum_bank_logos',
        'stratum_circle_flags',
        'stratum_rectangle_flags',
      ]) {
        expect(
          text,
          contains(
            "import 'package:flutter_stratum_ui/src/components/display/"
            "icon_logo/generated/$file.g.dart';",
          ),
        );
      }
      expect(text, isNot(contains('flutter_stratum_ui.dart')));
      expect(text, contains("import 'artwork_catalog_entry.dart';"));
    });

    test('throws when a circle flag lacks its rectangle twin', () {
      expect(
        () => emitArtworkCatalog(
          circle: _entries,
          rectangle: [_entries.first],
          bank: bank,
        ),
        throwsStateError,
      );
    });
  });
}
