/// Rewrites the Notice string of a CFF table, the copy of the copyright that
/// an OpenType font keeps beside the `name` table.
library;

import 'dart:convert';
import 'dart:typed_data';

// Strings below this id are the 391 standard strings that no font holds.
const _firstCustomStringId = 391;
const _noticeOperator = 1;
const _twoByteOperatorEscape = 12;
const _longIntegerOperand = 29;
const _shortIntegerOperand = 28;
const _realOperand = 30;
const _lastOperatorByte = 21;

// charset, Encoding, CharStrings, Private (its last operand), FDArray, and
// FDSelect: the Top DICT operators whose last operand is a table offset.
const _offsetOperators = {15, 16, 17, 18, 0x0C24, 0x0C25};

/// Returns [cff] with its Notice string replaced by [notice].
///
/// The String INDEX and the Top DICT INDEX change size, so every table offset
/// the Top DICT holds moves by the difference, as the CFF spec requires. The
/// offsets of the predefined charset and Encoding, which sit before the
/// String INDEX, stay.
Uint8List replaceCffNotice(Uint8List cff, String notice) {
  final names = _Index.read(cff, cff[2]);
  final dicts = _Index.read(cff, names.end);
  final strings = _Index.read(cff, dicts.end);
  if (dicts.items.length != 1) {
    throw const FormatException('A CFF font holds one Top DICT.');
  }
  final dict = _readDict(dicts.items.single);
  final slot = _noticeSlot(dict, strings.items.length);

  final newStrings = _encodeIndex([...strings.items]..[slot] = _bytes(notice));
  // Each shifted operand is rewritten to five bytes, so the size of the
  // dictionary does not depend on the shift and one trial pass learns it.
  final trial = _encodeIndex([_encodeDict(dict, pivot: strings.end, shift: 0)]);
  // The Top DICT INDEX and the String INDEX run side by side, so the table
  // behind them moves by the change of their joint size.
  final shift = trial.length + newStrings.length - (strings.end - dicts.start);
  final newDicts = _encodeIndex([
    _encodeDict(dict, pivot: strings.end, shift: shift),
  ]);

  return (BytesBuilder(copy: false)
        ..add(cff.sublist(0, dicts.start))
        ..add(newDicts)
        ..add(newStrings)
        ..add(cff.sublist(strings.end)))
      .toBytes();
}

int _noticeSlot(List<_DictEntry> dict, int stringCount) {
  final entry = dict.where((e) => e.operator == _noticeOperator).firstOrNull;
  final id = entry?.operands.lastOrNull?.value;
  if (id == null) throw const FormatException('The Top DICT has no Notice.');
  final slot = id - _firstCustomStringId;
  if (slot < 0 || slot >= stringCount) {
    throw FormatException('Notice string id $id is not in the String INDEX.');
  }
  return slot;
}

Uint8List _bytes(String text) => Uint8List.fromList(ascii.encode(text));

/// A CFF INDEX: a count, an offset array, and the items.
final class _Index {
  const _Index(this.start, this.end, this.items);

  factory _Index.read(Uint8List cff, int start) {
    final count = ByteData.sublistView(cff).getUint16(start);
    if (count == 0) return _Index(start, start + 2, const []);
    final offsetSize = cff[start + 2];
    final base = start + 3 + (count + 1) * offsetSize - 1;
    int offset(int i) {
      var value = 0;
      for (var j = 0; j < offsetSize; j++) {
        value = (value << 8) | cff[start + 3 + i * offsetSize + j];
      }
      return base + value;
    }

    return _Index(start, offset(count), [
      for (var i = 0; i < count; i++)
        Uint8List.sublistView(cff, offset(i), offset(i + 1)),
    ]);
  }

  final int start;
  final int end;
  final List<Uint8List> items;
}

Uint8List _encodeIndex(List<Uint8List> items) {
  final total = items.fold(0, (sum, item) => sum + item.length);
  final lastOffset = total + 1;
  final offsetSize = [1, 2, 3, 4].firstWhere((n) => lastOffset < 1 << (8 * n));
  final out = BytesBuilder(copy: false)
    ..add(_unsigned(items.length, 2))
    ..addByte(offsetSize);
  var offset = 1;
  out.add(_unsigned(offset, offsetSize));
  for (final item in items) {
    offset += item.length;
    out.add(_unsigned(offset, offsetSize));
  }
  items.forEach(out.add);
  return out.toBytes();
}

Uint8List _unsigned(int value, int size) => Uint8List.fromList([
  for (var i = size - 1; i >= 0; i--) (value >> (8 * i)) & 0xFF,
]);

/// One DICT operator with the operands in front of it.
final class _DictEntry {
  const _DictEntry(this.operator, this.operands);

  final int operator;
  final List<_Operand> operands;
}

/// One DICT operand: its bytes, and its value when it is an integer.
final class _Operand {
  const _Operand(this.bytes, this.value);

  final Uint8List bytes;
  final int? value;
}

List<_DictEntry> _readDict(Uint8List dict) {
  final entries = <_DictEntry>[];
  var operands = <_Operand>[];
  var at = 0;
  while (at < dict.length) {
    final first = dict[at];
    if (first <= _lastOperatorByte) {
      final escaped = first == _twoByteOperatorEscape;
      final operator = escaped ? 0x0C00 | dict[at + 1] : first;
      entries.add(_DictEntry(operator, operands));
      operands = [];
      at += escaped ? 2 : 1;
    } else {
      final operand = _readOperand(dict, at);
      operands.add(operand);
      at += operand.bytes.length;
    }
  }
  return entries;
}

_Operand _readOperand(Uint8List dict, int at) {
  final data = ByteData.sublistView(dict);
  final first = dict[at];
  final (int length, int? value) = switch (first) {
    _shortIntegerOperand => (3, data.getInt16(at + 1)),
    _longIntegerOperand => (5, data.getInt32(at + 1)),
    _realOperand => (_realLength(dict, at), null),
    >= 32 && <= 246 => (1, first - 139),
    >= 247 && <= 250 => (2, (first - 247) * 256 + dict[at + 1] + 108),
    >= 251 && <= 254 => (2, -(first - 251) * 256 - dict[at + 1] - 108),
    _ => throw FormatException('Bad DICT operand byte $first.'),
  };
  return _Operand(Uint8List.sublistView(dict, at, at + length), value);
}

/// The bytes of the real number at [at]: the lead byte and the nibbles up to
/// the one holding the end marker `0xF`.
int _realLength(Uint8List dict, int at) {
  var end = at + 1;
  while ((dict[end] >> 4) != 0xF && (dict[end] & 0xF) != 0xF) {
    end++;
  }
  return end + 1 - at;
}

/// Encodes [dict], moving each offset operand at or after [pivot] by [shift].
Uint8List _encodeDict(
  List<_DictEntry> dict, {
  required int pivot,
  required int shift,
}) {
  final out = BytesBuilder(copy: false);
  for (final entry in dict) {
    final isOffset = _offsetOperators.contains(entry.operator);
    for (var i = 0; i < entry.operands.length; i++) {
      final operand = entry.operands[i];
      final value = operand.value;
      final moves =
          isOffset && i == entry.operands.length - 1 && (value ?? 0) >= pivot;
      out.add(
        moves
            ? Uint8List.fromList([
                _longIntegerOperand,
                ..._unsigned(value! + shift, 4),
              ])
            : operand.bytes,
      );
    }
    if (entry.operator > 0xFF) {
      out.add([_twoByteOperatorEscape, entry.operator & 0xFF]);
    } else {
      out.addByte(entry.operator);
    }
  }
  return out.toBytes();
}
