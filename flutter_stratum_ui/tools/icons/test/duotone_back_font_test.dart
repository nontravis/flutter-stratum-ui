import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';

import 'font_reader.dart';

const _fontFolder = '../../assets/fonts/icons';

/// The Type 2 charstring operators that move the pen or draw a line or curve.
const _pathOperators = {4, 5, 6, 7, 8, 21, 22, 24, 25, 26, 27, 30, 31};

/// The Type 2 operators that declare stem hints.
const _stemOperators = {1, 3, 18, 23};

const _hintMask = 19;
const _counterMask = 20;
const _escape = 12;

/// Whether the Type 2 [charString] moves the pen or draws, so the glyph paints.
bool _draws(Uint8List charString) {
  var operands = 0;
  var stems = 0;
  var i = 0;
  while (i < charString.length) {
    final b = charString[i];
    if (b == 28) {
      operands++;
      i += 3;
    } else if (b == 255) {
      operands++;
      i += 5;
    } else if (b >= 247) {
      operands++;
      i += 2;
    } else if (b >= 32) {
      operands++;
      i++;
    } else if (b == _escape) {
      operands = 0;
      i += 2;
    } else if (b == _hintMask || b == _counterMask) {
      stems += operands ~/ 2;
      operands = 0;
      i += 1 + (stems + 7) ~/ 8;
    } else if (_stemOperators.contains(b)) {
      stems += operands ~/ 2;
      operands = 0;
      i++;
    } else if (_pathOperators.contains(b)) {
      return true;
    } else {
      operands = 0;
      i++;
    }
  }
  return false;
}

/// The glyph index [codepoint] maps to in the format 12 `cmap` subtable of
/// platform 3, encoding 10, or null when the font maps none.
int? _glyphOf(FontReader font, int codepoint) {
  final cmap = font.table('cmap');
  final data = ByteData.sublistView(cmap);
  for (var i = 0; i < data.getUint16(2); i++) {
    if (data.getUint16(4 + i * 8) != 3 || data.getUint16(6 + i * 8) != 10) {
      continue;
    }
    final start = data.getUint32(8 + i * 8);
    for (var g = 0; g < data.getUint32(start + 12); g++) {
      final group = start + 16 + g * 12;
      final first = data.getUint32(group);
      final last = data.getUint32(group + 4);
      if (codepoint >= first && codepoint <= last) {
        return data.getUint32(group + 8) + codepoint - first;
      }
    }
  }
  return null;
}

Map<String, int> _codepoints() => (jsonDecode(
  File('codepoints.json').readAsStringSync(),
) as Map<String, Object?>).cast<String, int>();

FontReader _font(String name) =>
    FontReader(File('$_fontFolder/$name.otf').readAsBytesSync());

void main() {
  final codepoints = _codepoints();
  final frontOnly = File('front_only.txt')
      .readAsLinesSync()
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toSet();
  final back = _font('PhosphorDuotoneBack');
  final front = _font('PhosphorDuotone');

  bool backDraws(String name) =>
      _draws(back.charStrings[_glyphOf(back, codepoints[name]!)!]);
  bool frontDraws(String name) =>
      _draws(front.charStrings[_glyphOf(front, codepoints[name]!)!]);

  test('the back glyph of cell-signal-none and wifi-none draws nothing', () {
    expect(frontOnly, {'cell-signal-none', 'wifi-none'});
    for (final name in frontOnly) {
      expect(backDraws(name), isFalse, reason: name);
    }
  });

  test('the back glyph of a normal duotone set draws something', () {
    expect(backDraws('acorn'), isTrue);
  });

  test('every shipped duotone set has a front glyph that draws, and a back '
      'glyph that draws unless the set is front-only', () {
    // codepoints.json also reserves the codepoints of removed sets, which
    // have no glyph file.
    final shipped = codepoints.keys.where(
      (name) => File('svg/$name-duotone.svg').existsSync(),
    );
    expect(shipped.length, greaterThan(1500));
    for (final name in shipped) {
      expect(frontDraws(name), isTrue, reason: 'front of $name');
      expect(
        backDraws(name),
        !frontOnly.contains(name),
        reason: 'back of $name',
      );
    }
  });
}
