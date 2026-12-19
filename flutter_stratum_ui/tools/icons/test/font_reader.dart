/// A reader of OpenType bytes for the tests, written from the OpenType spec so
/// it shares no code with the library under test.
library;

import 'dart:typed_data';

/// Seconds from 1904-01-01 to 1970-01-01, the span of a `LONGDATETIME` epoch.
const secondsFrom1904To1970 = 2082844800;

/// The value the whole font sums to once `head.checkSumAdjustment` is set.
const wholeFontChecksum = 0xB1B0AFBA;

/// The sum of the big-endian 32-bit words of [bytes], zero padded to a word.
int checksum(List<int> bytes) {
  var sum = 0;
  for (var i = 0; i < bytes.length; i += 4) {
    var word = 0;
    for (var j = 0; j < 4; j++) {
      word = (word << 8) | (i + j < bytes.length ? bytes[i + j] : 0);
    }
    sum = (sum + word) & 0xFFFFFFFF;
  }
  return sum;
}

/// One row of the table directory.
class TableEntry {
  /// Creates a directory row.
  const TableEntry(this.tag, this.checksum, this.offset, this.length);

  /// The four-letter table tag.
  final String tag;

  /// The checksum the directory states.
  final int checksum;

  /// The byte offset of the table from the start of the font.
  final int offset;

  /// The length of the table in bytes, without padding.
  final int length;
}

/// One record of the `name` table with its decoded string.
class NameEntry {
  /// Creates a name record.
  const NameEntry(
    this.platform,
    this.encoding,
    this.language,
    this.nameId,
    this.text,
  );

  /// The platform id.
  final int platform;

  /// The encoding id.
  final int encoding;

  /// The language id.
  final int language;

  /// The name id.
  final int nameId;

  /// The decoded string.
  final String text;
}

/// Reads the structure of an OpenType font.
class FontReader {
  /// Reads [bytes].
  FontReader(this.bytes) : _data = ByteData.sublistView(bytes);

  /// The font file.
  final Uint8List bytes;
  final ByteData _data;

  /// The table directory in file order.
  List<TableEntry> get entries {
    final count = _data.getUint16(4);
    return [
      for (var i = 0; i < count; i++)
        TableEntry(
          String.fromCharCodes(bytes.sublist(12 + i * 16, 16 + i * 16)),
          _data.getUint32(16 + i * 16),
          _data.getUint32(20 + i * 16),
          _data.getUint32(24 + i * 16),
        ),
    ];
  }

  /// The bytes of the table [tag].
  Uint8List table(String tag) {
    final entry = entries.singleWhere((e) => e.tag == tag);
    return bytes.sublist(entry.offset, entry.offset + entry.length);
  }

  /// `head.created` in seconds since 1904-01-01.
  int get created => ByteData.sublistView(table('head')).getInt64(20);

  /// `head.modified` in seconds since 1904-01-01.
  int get modified => ByteData.sublistView(table('head')).getInt64(28);

  /// `head.checkSumAdjustment`.
  int get checkSumAdjustment =>
      ByteData.sublistView(table('head')).getUint32(8);

  /// Every record of the `name` table, in table order.
  List<NameEntry> get names {
    final name = table('name');
    final data = ByteData.sublistView(name);
    final count = data.getUint16(2);
    final storage = data.getUint16(4);
    return [
      for (var i = 0; i < count; i++)
        _nameEntry(name, data, storage, 6 + i * 12),
    ];
  }

  /// The strings of the CFF String INDEX.
  List<String> get cffStrings {
    final cff = table('CFF ');
    final start = _skipIndex(cff, _skipIndex(cff, cff[2]));
    // The String INDEX follows the Name INDEX and the Top DICT INDEX.
    return [for (final item in _indexItems(cff, start)) _ascii(item)];
  }

  /// The number of entries of the CharStrings INDEX that the CFF Top DICT
  /// points at.
  int get charStringCount {
    final cff = table('CFF ');
    final offset = _topDictOperands(cff, 17).last;
    return ByteData.sublistView(cff).getUint16(offset);
  }

  /// The charstrings of the CharStrings INDEX, one per glyph in glyph order.
  List<Uint8List> get charStrings {
    final cff = table('CFF ');
    return _indexItems(cff, _topDictOperands(cff, 17).last);
  }

  /// The format byte of the charset the CFF Top DICT points at.
  int get charsetFormat {
    final cff = table('CFF ');
    return cff[_topDictOperands(cff, 15).last];
  }

  /// The Private DICT the CFF Top DICT points at, cut to its stated size.
  Uint8List get privateDict {
    final cff = table('CFF ');
    final [size, offset] = _topDictOperands(cff, 18);
    return cff.sublist(offset, offset + size);
  }

  /// The length of the CFF table.
  int get cffLength => table('CFF ').length;

  /// The offset of the Private DICT within the CFF table.
  int get privateOffset => _topDictOperands(table('CFF '), 18).last;

  /// The glyph count `maxp` states.
  int get glyphCount => ByteData.sublistView(table('maxp')).getUint16(4);
}

NameEntry _nameEntry(Uint8List name, ByteData data, int storage, int at) {
  final platform = data.getUint16(at);
  final length = data.getUint16(at + 8);
  final start = storage + data.getUint16(at + 10);
  final raw = name.sublist(start, start + length);
  final text = platform == 1
      ? _ascii(raw)
      : String.fromCharCodes([
          for (var i = 0; i < raw.length; i += 2) (raw[i] << 8) | raw[i + 1],
        ]);
  return NameEntry(
    platform,
    data.getUint16(at + 2),
    data.getUint16(at + 4),
    data.getUint16(at + 6),
    text,
  );
}

String _ascii(List<int> bytes) => String.fromCharCodes(bytes);

int _offsetAt(Uint8List bytes, int at, int size) {
  var value = 0;
  for (var i = 0; i < size; i++) {
    value = (value << 8) | bytes[at + i];
  }
  return value;
}

/// The position after the CFF INDEX that starts at [start].
int _skipIndex(Uint8List cff, int start) {
  final count = ByteData.sublistView(cff).getUint16(start);
  if (count == 0) return start + 2;
  final size = cff[start + 2];
  final base = start + 3 + (count + 1) * size - 1;
  return base + _offsetAt(cff, start + 3 + count * size, size);
}

List<Uint8List> _indexItems(Uint8List cff, int start) {
  final count = ByteData.sublistView(cff).getUint16(start);
  if (count == 0) return const [];
  final size = cff[start + 2];
  final base = start + 3 + (count + 1) * size - 1;
  int at(int i) => base + _offsetAt(cff, start + 3 + i * size, size);
  return [for (var i = 0; i < count; i++) cff.sublist(at(i), at(i + 1))];
}

List<int> _topDictOperands(Uint8List cff, int operator) {
  final dictIndex = _skipIndex(cff, cff[2]);
  return _operandsOf(_indexItems(cff, dictIndex).single, operator);
}

/// The integer operands in front of [operator] in a CFF DICT.
List<int> _operandsOf(Uint8List dict, int operator) {
  var operands = <int>[];
  var i = 0;
  while (i < dict.length) {
    final b = dict[i];
    if (b <= 21) {
      if (b == operator) return operands;
      i += b == 12 ? 2 : 1;
      operands = [];
    } else if (b == 28) {
      operands.add(ByteData.sublistView(dict).getInt16(i + 1));
      i += 3;
    } else if (b == 29) {
      operands.add(ByteData.sublistView(dict).getInt32(i + 1));
      i += 5;
    } else if (b == 30) {
      i++;
      while ((dict[i] >> 4) != 0xF && (dict[i] & 0xF) != 0xF) {
        i++;
      }
      i++;
      operands.add(0);
    } else if (b <= 246) {
      operands.add(b - 139);
      i++;
    } else if (b <= 250) {
      operands.add((b - 247) * 256 + dict[i + 1] + 108);
      i += 2;
    } else {
      operands.add(-(b - 251) * 256 - dict[i + 1] - 108);
      i += 2;
    }
  }
  throw StateError('Operator $operator not in the Top DICT.');
}
