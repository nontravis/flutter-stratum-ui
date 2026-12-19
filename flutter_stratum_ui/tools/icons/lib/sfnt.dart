/// A minimal sfnt container: reads the table directory of an OpenType font and
/// writes it back with correct offsets, checksums, and
/// `head.checkSumAdjustment`.
library;

import 'dart:convert';
import 'dart:typed_data';

const _headerSize = 12;
const _entrySize = 16;
const _wordMask = 0xFFFFFFFF;
const _checksumMagic = 0xB1B0AFBA;
const _headTag = 'head';
const _adjustmentOffset = 8;
const _adjustmentSize = 4;

/// The tables of an OpenType font in file order, keyed by four-letter tag.
final class SfntFont {
  /// Creates a font of sfnt [version] holding [tables].
  SfntFont(this.version, this.tables);

  /// Reads the table directory of [bytes].
  factory SfntFont.parse(Uint8List bytes) {
    if (bytes.length < _headerSize) {
      throw const FormatException('Not an sfnt font: shorter than a header.');
    }
    final data = ByteData.sublistView(bytes);
    final count = data.getUint16(4);
    if (bytes.length < _headerSize + count * _entrySize) {
      throw const FormatException(
        'Not an sfnt font: cut inside the directory.',
      );
    }
    final entries = [
      for (var i = 0; i < count; i++)
        _DirectoryEntry.read(bytes, data, _headerSize + i * _entrySize),
    ]..sort((a, b) => a.offset.compareTo(b.offset));
    final tables = <String, Uint8List>{};
    for (final entry in entries) {
      final end = entry.offset + entry.length;
      if (end > bytes.length) {
        throw FormatException('Table ${entry.tag} runs past the font.');
      }
      tables[entry.tag] = Uint8List.fromList(bytes.sublist(entry.offset, end));
    }
    return SfntFont(data.getUint32(0), tables);
  }

  /// The sfnt version, `0x4F54544F` (`OTTO`) for a CFF font.
  final int version;

  /// The table bytes by tag; replace an entry to change a table.
  final Map<String, Uint8List> tables;

  /// Returns the font file: tables four-byte aligned, the directory sorted by
  /// tag, every checksum set, and `head.checkSumAdjustment` set so the whole
  /// font sums to the checksum magic of the OpenType spec.
  Uint8List toBytes() {
    final head = tables[_headTag];
    if (head == null || head.length < _adjustmentOffset + _adjustmentSize) {
      throw StateError('A font needs a head table of at least 12 bytes.');
    }
    // The spec states every checksum of head with the adjustment zeroed.
    final stored = {
      ...tables,
      _headTag: Uint8List.fromList(head)
        ..fillRange(_adjustmentOffset, _adjustmentOffset + _adjustmentSize, 0),
    };
    final count = stored.length;
    final offsets = <String, int>{};
    var next = _headerSize + count * _entrySize;
    for (final MapEntry(:key, :value) in stored.entries) {
      offsets[key] = next;
      next += _padded(value.length);
    }

    final out = Uint8List(next);
    final data = ByteData.sublistView(out);
    final entrySelector = count.bitLength - 1;
    final searchRange = (1 << entrySelector) * _entrySize;
    data
      ..setUint32(0, version)
      ..setUint16(4, count)
      ..setUint16(6, searchRange)
      ..setUint16(8, entrySelector)
      ..setUint16(10, count * _entrySize - searchRange);
    final tags = stored.keys.toList()..sort();
    for (var i = 0; i < count; i++) {
      final table = stored[tags[i]]!;
      final at = _headerSize + i * _entrySize;
      out.setRange(at, at + 4, ascii.encode(tags[i]));
      data
        ..setUint32(at + 4, checksum(table))
        ..setUint32(at + 8, offsets[tags[i]]!)
        ..setUint32(at + 12, table.length);
      out.setRange(offsets[tags[i]]!, offsets[tags[i]]! + table.length, table);
    }
    final adjustment = (_checksumMagic - checksum(out)) & _wordMask;
    data.setUint32(offsets[_headTag]! + _adjustmentOffset, adjustment);
    return out;
  }
}

/// Returns the sum of the big-endian 32-bit words of [bytes], zero padded to a
/// whole word, modulo 2^32.
int checksum(List<int> bytes) {
  var sum = 0;
  for (var i = 0; i < bytes.length; i += 4) {
    var word = 0;
    for (var j = 0; j < 4; j++) {
      word = (word << 8) | (i + j < bytes.length ? bytes[i + j] : 0);
    }
    sum = (sum + word) & _wordMask;
  }
  return sum;
}

int _padded(int length) => (length + 3) & ~3;

final class _DirectoryEntry {
  const _DirectoryEntry(this.tag, this.offset, this.length);

  factory _DirectoryEntry.read(Uint8List bytes, ByteData data, int at) =>
      _DirectoryEntry(
        String.fromCharCodes(bytes.sublist(at, at + 4)),
        data.getUint32(at + 8),
        data.getUint32(at + 12),
      );

  final String tag;
  final int offset;
  final int length;
}
