/// Counts the glyphs of an OpenType font, to inspect what a release build ships.
library;

import 'dart:typed_data';

import 'package:stratum_icons_tool/sfnt.dart';

const _maxpTag = 'maxp';
const _numGlyphsOffset = 4;
const _numGlyphsSize = 2;

/// Returns `numGlyphs` of [font]'s `maxp` table.
///
/// A subset font holds the kept glyphs plus `.notdef`.
/// Throws a [FormatException] when [font] is not an sfnt font or holds no
/// `maxp` table.
int countGlyphs(Uint8List font) {
  final maxp = SfntFont.parse(font).tables[_maxpTag];
  if (maxp == null || maxp.length < _numGlyphsOffset + _numGlyphsSize) {
    throw const FormatException('The font holds no maxp table.');
  }
  return ByteData.sublistView(maxp).getUint16(_numGlyphsOffset);
}
