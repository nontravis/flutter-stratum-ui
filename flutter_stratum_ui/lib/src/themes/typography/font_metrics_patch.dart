import 'dart:typed_data';

/// The outcome of [patchFontMetrics].
sealed class FontMetricsPatch {
  const new();
}

/// A font file whose line box now centers the cap and x bands.
final class Patched extends FontMetricsPatch {
  const new(this.bytes, this.shift, this.metrics);

  /// The patched font file, a copy of the source.
  final Uint8List bytes;

  /// Font units the glyphs moved up inside the line box, in the `hhea` set.
  final int shift;

  /// The patched file's `hhea` metrics, the set the engine lays lines out by.
  final FontVerticalMetrics metrics;
}

/// The vertical metrics of a font file, in font units.
final class FontVerticalMetrics {
  const new({
    required this.ascender,
    required this.descender,
    required this.unitsPerEm,
  });

  final int ascender;

  /// Negative below the baseline.
  final int descender;

  final int unitsPerEm;
}

/// A font file left as it was.
final class Unpatched extends FontMetricsPatch {
  const new(this.reason);

  final String reason;
}

/// Moves each vertical metric set of an sfnt font so the mean of the cap band
/// and x band centers sits at the line box center, keeping each set's total.
///
/// Rewrites `hhea`, `OS/2` typo and win ascent and descent, the checksums of
/// `hhea` and `OS/2`, and `head.checksumAdjustment`; every other table,
/// `MVAR` included, stays byte for byte.
FontMetricsPatch patchFontMetrics(Uint8List source) {
  final tables = _readTables(source);
  if (tables == null) return const Unpatched('not an sfnt font');
  final head = tables['head'];
  final hhea = tables['hhea'];
  final os2 = tables['OS/2'];
  if (head == null || hhea == null || os2 == null) {
    return const Unpatched('head, hhea, or OS/2 table missing');
  }
  if (head.length < _headMinLength || hhea.length < _hheaMinLength) {
    return const Unpatched('head or hhea table truncated');
  }
  final input = ByteData.sublistView(source);
  if (os2.length < _os2V2Length || input.getUint16(os2.offset) < 2) {
    return const Unpatched('OS/2 table older than version 2');
  }
  final capHeight = input.getInt16(os2.offset + _sCapHeight);
  final xHeight = input.getInt16(os2.offset + _sxHeight);
  if (capHeight <= 0 || xHeight <= 0) {
    return const Unpatched('cap height or x height not positive');
  }

  final bandSum = capHeight + xHeight;
  int shiftOf(int ascent, int descent) =>
      ((2 * (ascent + descent) - bandSum) / 4).round();

  final hheaAscent = input.getInt16(hhea.offset + _hheaAscender);
  final hheaDescent = input.getInt16(hhea.offset + _hheaDescender);
  final typoAscent = input.getInt16(os2.offset + _sTypoAscender);
  final typoDescent = input.getInt16(os2.offset + _sTypoDescender);
  final winAscent = input.getUint16(os2.offset + _usWinAscent);
  final winDescent = input.getUint16(os2.offset + _usWinDescent);
  final hheaShift = shiftOf(hheaAscent, hheaDescent);
  final typoShift = shiftOf(typoAscent, typoDescent);
  final winShift = shiftOf(winAscent, -winDescent);
  final signed = [
    hheaAscent - hheaShift,
    hheaDescent - hheaShift,
    typoAscent - typoShift,
    typoDescent - typoShift,
  ];
  final unsigned = [winAscent - winShift, winDescent + winShift];
  if (signed.any((v) => v < _int16Min || v > _int16Max) ||
      unsigned.any((v) => v < 0 || v > _uint16Max)) {
    return const Unpatched('shifted metric leaves its field range');
  }

  final bytes = Uint8List.fromList(source);
  final out = ByteData.sublistView(bytes)
    ..setInt16(hhea.offset + _hheaAscender, signed[0])
    ..setInt16(hhea.offset + _hheaDescender, signed[1])
    ..setInt16(os2.offset + _sTypoAscender, signed[2])
    ..setInt16(os2.offset + _sTypoDescender, signed[3])
    ..setUint16(os2.offset + _usWinAscent, unsigned[0])
    ..setUint16(os2.offset + _usWinDescent, unsigned[1]);

  for (final table in [hhea, os2]) {
    out.setUint32(
      table.recordOffset + _recordChecksum,
      _checksum(out, table.offset, table.length),
    );
  }
  final delta = _fileSumChange(input, out, [
    (hhea.offset + _hheaAscender, 4),
    (os2.offset + _sTypoAscender, 4),
    (os2.offset + _usWinAscent, 4),
    (hhea.recordOffset + _recordChecksum, 4),
    (os2.recordOffset + _recordChecksum, 4),
  ]);
  out.setUint32(
    head.offset + _checksumAdjustment,
    (input.getUint32(head.offset + _checksumAdjustment) - delta) & _uint32Mask,
  );
  return Patched(
    bytes,
    hheaShift,
    FontVerticalMetrics(
      ascender: signed[0],
      descender: signed[1],
      unitsPerEm: input.getUint16(head.offset + _unitsPerEm),
    ),
  );
}

// MARK: Offsets (OpenType spec: otff, head, hhea, OS/2)

const _sfntTrueType = 0x00010000;
const _sfntCff = 0x4F54544F;
const _sfntApple = 0x74727565;
const _directoryHeaderSize = 12;
const _recordSize = 16;
const _recordChecksum = 4;
const _recordOffset = 8;
const _recordLength = 12;
const _checksumAdjustment = 8;
const _hheaAscender = 4;
const _hheaDescender = 6;
const _sTypoAscender = 68;
const _sTypoDescender = 70;
const _usWinAscent = 74;
const _usWinDescent = 76;
const _sxHeight = 86;
const _sCapHeight = 88;
const _os2V2Length = 96;
const _unitsPerEm = 18;
const _headMinLength = 20;
const _hheaMinLength = 8;
const _int16Min = -0x8000;
const _int16Max = 0x7FFF;
const _uint16Max = 0xFFFF;
const _uint32Mask = 0xFFFFFFFF;

/// The OpenType checksum: the uint32 sum of the range, zero-padded to a
/// multiple of four bytes.
int _checksum(ByteData data, int offset, int length) {
  var sum = 0;
  for (var i = 0; i < length; i += 4) {
    var word = 0;
    for (var b = 0; b < 4; b++) {
      word = (word << 8) | (i + b < length ? data.getUint8(offset + i + b) : 0);
    }
    sum = (sum + word) & _uint32Mask;
  }
  return sum;
}

/// How far the file's uint32 sum moved between [before] and [after], read
/// only over the words that hold the byte ranges `(offset, length)` in
/// [changes]; a word two ranges share counts once.
///
/// A file whose sum was valid stays valid when its `head.checksumAdjustment`
/// moves by the opposite amount, so the patch never scans the whole file.
int _fileSumChange(ByteData before, ByteData after, List<(int, int)> changes) {
  final words = <int>{
    for (final (offset, length) in changes)
      for (var at = offset - offset % 4; at < offset + length; at += 4) at,
  };
  var delta = 0;
  for (final at in words) {
    delta += _word(after, at) - _word(before, at);
  }
  return delta;
}

/// The big-endian uint32 at [at], zero-padded past the end of [data].
int _word(ByteData data, int at) {
  var word = 0;
  for (var b = 0; b < 4; b++) {
    word =
        (word << 8) | (at + b < data.lengthInBytes ? data.getUint8(at + b) : 0);
  }
  return word;
}

class _Table {
  const new(this.recordOffset, this.offset, this.length);

  final int recordOffset;
  final int offset;
  final int length;
}

/// The table records of [font] keyed by tag, or null when it is not an sfnt.
Map<String, _Table>? _readTables(Uint8List font) {
  if (font.length < _directoryHeaderSize) return null;
  final data = ByteData.sublistView(font);
  final version = data.getUint32(0);
  if (version != _sfntTrueType &&
      version != _sfntCff &&
      version != _sfntApple) {
    return null;
  }
  final count = data.getUint16(4);
  if (font.length < _directoryHeaderSize + count * _recordSize) return null;
  final tables = <String, _Table>{};
  for (var i = 0; i < count; i++) {
    final at = _directoryHeaderSize + i * _recordSize;
    final offset = data.getUint32(at + _recordOffset);
    final length = data.getUint32(at + _recordLength);
    if (offset + length > font.length) return null;
    tables[String.fromCharCodes(font.sublist(at, at + 4))] = _Table(
      at,
      offset,
      length,
    );
  }
  return tables;
}
