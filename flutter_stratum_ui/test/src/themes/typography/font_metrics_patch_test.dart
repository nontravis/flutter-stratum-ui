@TestOn('vm')
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_test/flutter_test.dart';

const _fixtures = {
  'static': 'test/fixtures/fonts/Inter-Regular.ttf',
  'variable': 'test/fixtures/fonts/InterVariable.ttf',
};

const _fileSum = 0xB1B0AFBA;

/// One metric set: its ascender and descender, signed above the baseline.
typedef _Set = ({int ascent, int descent});

/// The table records of an sfnt font, keyed by tag: `(recordAt, at, length)`.
Map<String, (int, int, int)> _tables(Uint8List font) {
  final data = ByteData.sublistView(font);
  final count = data.getUint16(4);
  return {
    for (var i = 0; i < count; i++)
      String.fromCharCodes(font.sublist(12 + i * 16, 16 + i * 16)): (
        12 + i * 16,
        data.getUint32(20 + i * 16),
        data.getUint32(24 + i * 16),
      ),
  };
}

int _sum(Uint8List font, int at, int length) {
  var sum = 0;
  for (var i = 0; i < length; i += 4) {
    var word = 0;
    for (var b = 0; b < 4; b++) {
      word = (word << 8) | (i + b < length ? font[at + i + b] : 0);
    }
    sum = (sum + word) & 0xFFFFFFFF;
  }
  return sum;
}

({_Set hhea, _Set typo, _Set win, int cap, int x}) _read(Uint8List font) {
  final data = ByteData.sublistView(font);
  final tables = _tables(font);
  final hhea = tables['hhea']!.$2;
  final os2 = tables['OS/2']!.$2;
  return (
    hhea: (ascent: data.getInt16(hhea + 4), descent: data.getInt16(hhea + 6)),
    typo: (ascent: data.getInt16(os2 + 68), descent: data.getInt16(os2 + 70)),
    win: (ascent: data.getUint16(os2 + 74), descent: -data.getUint16(os2 + 76)),
    cap: data.getInt16(os2 + 88),
    x: data.getInt16(os2 + 86),
  );
}

Patched _patch(Uint8List source) {
  final result = patchFontMetrics(source);
  expect(result, isA<Patched>());
  return result as Patched;
}

void main() {
  for (final MapEntry(key: kind, value: path) in _fixtures.entries) {
    group('$kind font', () {
      late final Uint8List source;
      late final Patched patched;

      setUpAll(() {
        source = File(path).readAsBytesSync();
        patched = _patch(source);
      });

      test("keeps each metric set's total after the shift", () {
        final before = _read(source);
        final after = _read(patched.bytes);

        for (final (b, a) in [
          (before.hhea, after.hhea),
          (before.typo, after.typo),
          (before.win, after.win),
        ]) {
          expect(a.ascent - a.descent, b.ascent - b.descent);
        }
      });

      test('moves each set by the same shift', () {
        final before = _read(source);
        final after = _read(patched.bytes);
        final bandSum = before.cap + before.x;

        expect(patched.shift, isNot(0));
        for (final (b, a) in [
          (before.hhea, after.hhea),
          (before.typo, after.typo),
          (before.win, after.win),
        ]) {
          final shift = ((2 * (b.ascent + b.descent) - bandSum) / 4).round();
          expect(b.ascent - a.ascent, shift);
          expect(b.descent - a.descent, shift);
        }
        expect(before.hhea.ascent - after.hhea.ascent, patched.shift);
      });

      test("reports the patched file's hhea metrics and units per em", () {
        final after = _read(patched.bytes);
        final data = ByteData.sublistView(patched.bytes);
        final head = _tables(patched.bytes)['head']!.$2;

        expect(patched.metrics.ascender, after.hhea.ascent);
        expect(patched.metrics.descender, after.hhea.descent);
        expect(patched.metrics.unitsPerEm, data.getUint16(head + 18));
      });

      test('keeps the file checksum valid', () {
        final bytes = patched.bytes;

        expect(_sum(bytes, 0, bytes.length), _fileSum);
        final tables = _tables(bytes);
        final data = ByteData.sublistView(bytes);
        for (final tag in ['hhea', 'OS/2']) {
          final (record, at, length) = tables[tag]!;
          expect(data.getUint32(record + 4), _sum(bytes, at, length));
        }
      });

      test('places the cap and x band midpoint at the line box center '
          'within one font unit', () {
        final after = _read(patched.bytes);

        for (final set in [after.hhea, after.typo, after.win]) {
          final boxCenter = (set.ascent + set.descent) / 2;
          final bandCenter = (after.cap + after.x) / 4;
          expect((boxCenter - bandCenter).abs(), lessThanOrEqualTo(1));
        }
      });
    });
  }

  test("leaves a variable font's MVAR table byte for byte", () {
    final source = File(_fixtures['variable']!).readAsBytesSync();
    final patched = _patch(source);

    final (_, from, length) = _tables(source)['MVAR']!;
    final (_, to, patchedLength) = _tables(patched.bytes)['MVAR']!;
    expect(patchedLength, length);
    expect(
      patched.bytes.sublist(to, to + length),
      source.sublist(from, from + length),
    );
  });

  group('registers unpatched when a font lacks a needed table or metric', () {
    final source = File(_fixtures['static']!).readAsBytesSync();

    Uint8List edit(void Function(ByteData data, Map<String, int> at) change) {
      final bytes = Uint8List.fromList(source);
      final tables = _tables(bytes);
      change(ByteData.sublistView(bytes), {
        for (final MapEntry(:key, :value) in tables.entries) key: value.$2,
        for (final MapEntry(:key, :value) in tables.entries)
          '$key record': value.$1,
      });
      return bytes;
    }

    void rename(ByteData data, Map<String, int> at, String tag) {
      for (var i = 0; i < 4; i++) {
        data.setUint8(at['$tag record']! + i, 0x78);
      }
    }

    final cases = <String, Uint8List Function()>{
      'a wOF2 header': () => edit((d, _) => d.setUint32(0, 0x774F4632)),
      'a wOFF header': () => edit((d, _) => d.setUint32(0, 0x774F4646)),
      'a header under twelve bytes': () => Uint8List.fromList([1, 2, 3]),
      'no head table': () => edit((d, at) => rename(d, at, 'head')),
      'no hhea table': () => edit((d, at) => rename(d, at, 'hhea')),
      'no OS/2 table': () => edit((d, at) => rename(d, at, 'OS/2')),
      'a head table too short to hold its units per em': () =>
          edit((d, at) => d.setUint32(at['head record']! + 12, 19)),
      'an hhea table under 8 bytes': () =>
          edit((d, at) => d.setUint32(at['hhea record']! + 12, 7)),
      'an OS/2 table of version 1': () =>
          edit((d, at) => d.setUint16(at['OS/2']!, 1)),
      'an OS/2 table under 96 bytes': () =>
          edit((d, at) => d.setUint32(at['OS/2 record']! + 12, 95)),
      'a cap height of 0': () =>
          edit((d, at) => d.setInt16(at['OS/2']! + 88, 0)),
      'a negative cap height': () =>
          edit((d, at) => d.setInt16(at['OS/2']! + 88, -1)),
      'an x height of 0': () =>
          edit((d, at) => d.setInt16(at['OS/2']! + 86, 0)),
      'a negative x height': () =>
          edit((d, at) => d.setInt16(at['OS/2']! + 86, -1)),
      'an hhea set that overflows int16 when shifted': () => edit((d, at) {
        d
          ..setInt16(at['hhea']! + 4, 32767)
          ..setInt16(at['hhea']! + 6, -32767);
      }),
      'a typo set that overflows int16 when shifted': () => edit((d, at) {
        d
          ..setInt16(at['OS/2']! + 68, 32767)
          ..setInt16(at['OS/2']! + 70, -32767);
      }),
      'a win set that underflows uint16 when shifted': () => edit((d, at) {
        d
          ..setUint16(at['OS/2']! + 74, 0)
          ..setUint16(at['OS/2']! + 76, 0);
      }),
    };

    for (final MapEntry(key: name, value: build) in cases.entries) {
      test(name, () {
        final font = build();
        final copy = Uint8List.fromList(font);

        expect(patchFontMetrics(font), isA<Unpatched>());
        expect(font, copy);
      });
    }
  });

  test("reads a font tagged 'true' as an sfnt", () {
    final bytes = File(_fixtures['static']!).readAsBytesSync();
    ByteData.sublistView(bytes).setUint32(0, 0x74727565);

    expect(patchFontMetrics(bytes), isA<Patched>());
  });
}
