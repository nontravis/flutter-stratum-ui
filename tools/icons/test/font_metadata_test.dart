import 'dart:typed_data';

import 'package:icon_font_generator/icon_font_generator.dart';
import 'package:stratum_icons_tool/font_metadata.dart';
import 'package:stratum_icons_tool/sfnt.dart' show SfntFont;
import 'package:test/test.dart';

import 'font_reader.dart';

const _svg =
    '<svg width="24" height="24" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M2 2h20v20H2z"/></svg>';

/// The bytes the encoder gives, before any metadata is rewritten.
Uint8List _encoded() {
  final font = svgToOtf(
    svgMap: {'bell-regular': _svg, 'cat-regular': _svg},
    normalize: false,
    fontName: 'StratumIconsRegular',
  ).font;
  return OTFWriter().write(font).buffer.asUint8List();
}

final _moment = DateTime.utc(2001, 2, 3, 4, 5, 6);

void main() {
  group('stampFontMetadata', () {
    final raw = _encoded();
    final stamped = stampFontMetadata(raw, timestamp: _moment);
    final reader = FontReader(stamped);

    test('gives the same bytes on every run', () {
      expect(stampFontMetadata(_encoded(), timestamp: _moment), stamped);
    });

    test('sets head created and modified to the given moment', () {
      final seconds =
          _moment.millisecondsSinceEpoch ~/ 1000 + secondsFrom1904To1970;
      expect(reader.created, seconds);
      expect(reader.modified, seconds);
    });

    test('moves the dates with the given moment', () {
      final later = FontReader(
        stampFontMetadata(raw, timestamp: DateTime.utc(2030, 5, 6)),
      );
      expect(later.created, greaterThan(reader.created));
    });

    test('names Stratum UI in the copyright, vendor, and description', () {
      String textOf(int id) => {
        for (final name in reader.names.where((n) => n.nameId == id)) name.text,
      }.single;
      expect(textOf(0), 'Copyright Stratum UI 2001');
      expect(textOf(8), 'Stratum UI');
      expect(textOf(10), 'Stratum UI icon font');
      expect(textOf(1), 'StratumIconsRegular');
    });

    test('keeps the Mac and Windows records of each name', () {
      for (final id in [0, 1, 8, 10]) {
        expect(
          reader.names.where((n) => n.nameId == id).map((n) => n.platform),
          [1, 3],
          reason: 'name id $id',
        );
      }
    });

    test('drops the vendor URL, which no one owns', () {
      expect(reader.names.where((n) => n.nameId == 11), isEmpty);
    });

    test('sorts the name records by platform, encoding, language, id', () {
      final keys = [
        for (final n in reader.names)
          [n.platform, n.encoding, n.language, n.nameId],
      ];
      for (var i = 1; i < keys.length; i++) {
        final (a, b) = (keys[i - 1], keys[i]);
        final order = [for (var k = 0; k < 4; k++) a[k].compareTo(b[k])]
            .firstWhere((c) => c != 0, orElse: () => 0);
        expect(order, lessThan(0), reason: '$a before $b');
      }
    });

    test('writes the copyright into the CFF notice', () {
      expect(reader.cffStrings, contains('Copyright Stratum UI 2001'));
    });

    test('leaves no mention of the encoder library anywhere', () {
      for (final name in reader.names) {
        expect(name.text, isNot(contains('icon_font_generator')));
      }
      for (final text in reader.cffStrings) {
        expect(text, isNot(contains('icon_font_generator')));
      }
      expect(
        String.fromCharCodes(stamped),
        isNot(contains('icon_font_generator')),
      );
    });

    test('keeps the glyph names of the CFF strings', () {
      expect(reader.cffStrings, containsAll(['bell-regular', 'cat-regular']));
    });

    test('writes the post table as format 3, holding no glyph names', () {
      final raw = reader.table('post');
      expect(raw.length, 32);
      expect(ByteData.sublistView(raw).getUint32(0), 0x00030000);
    });

    test('keeps the post fields other than the format and the name data', () {
      final before = ByteData.sublistView(FontReader(_encoded()).table('post'));
      final after = ByteData.sublistView(reader.table('post'));
      for (var at = 4; at < 32; at += 4) {
        expect(after.getUint32(at), before.getUint32(at), reason: 'at $at');
      }
    });

    test('moves the CFF offsets with the rewritten notice', () {
      expect(reader.charStringCount, reader.glyphCount);
      expect(reader.charsetFormat, lessThanOrEqualTo(2));
      // The encoder writes the Private DICT last, so it must end the table.
      expect(
        reader.privateOffset + reader.privateDict.length,
        reader.cffLength,
      );
      // A DICT ends in an operator byte, never in the middle of an operand.
      expect(reader.privateDict.last, lessThanOrEqualTo(21));
    });

    test('states every table checksum as the spec computes it', () {
      for (final entry in reader.entries) {
        final table = Uint8List.fromList(reader.table(entry.tag));
        // The directory states the head checksum with the adjustment zeroed.
        if (entry.tag == 'head') table.fillRange(8, 12, 0);
        expect(entry.checksum, checksum(table), reason: entry.tag);
      }
    });

    test('makes the whole font sum to the checksum magic', () {
      expect(checksum(stamped), wholeFontChecksum);
      expect(reader.checkSumAdjustment, isNot(0));
    });

    test('aligns each table to four bytes and lists tags in order', () {
      final entries = reader.entries;
      for (final entry in entries) {
        expect(entry.offset % 4, 0, reason: entry.tag);
      }
      final tags = [for (final e in entries) e.tag];
      expect(tags, [...tags]..sort());
    });

    test('reads back through the encoder library with the same family', () {
      final font = OpenTypeFont.fromByteData(ByteData.sublistView(stamped));
      expect(font.familyName, 'StratumIconsRegular');
      expect(font.maxp.numGlyphs, FontReader(raw).glyphCount);
    });

    test('refuses a post table cut before its header ends', () {
      final cut = SfntFont.parse(raw)..tables['post'] = Uint8List(20);
      expect(
        () => stampFontMetadata(cut.toBytes(), timestamp: _moment),
        throwsFormatException,
      );
    });

    test('refuses a head table cut before the dates', () {
      final cut = SfntFont.parse(raw)..tables['head'] = Uint8List(20);
      expect(
        () => stampFontMetadata(cut.toBytes(), timestamp: _moment),
        throwsFormatException,
      );
    });
  });
}
