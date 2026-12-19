import 'package:flutter/widgets.dart' show StringCharacters;

final _whitespace = RegExp(r'\s+');

const _thaiBlockStart = 0x0E00;
const _thaiBlockEnd = 0x0E7F;
const _thaiLeadingVowelStart = 0x0E40;
const _thaiLeadingVowelEnd = 0x0E44;

/// Builds the letters an avatar shows for [name]: the first letter of its
/// first and last words, or one letter for one word or when [single].
///
/// A letter is a whole grapheme, so an emoji or an accented letter never
/// splits. Latin letters are upper-cased; a Thai letter keeps its base
/// consonant only, and a Thai leading vowel gives way to the consonant after
/// it. Returns `''` for an empty or blank [name].
/// Internal: no barrel exports this file.
String avatarInitials(String name, {required bool single}) {
  final words = name.split(_whitespace).where((word) => word.isNotEmpty);
  if (words.isEmpty) return '';
  final first = _firstLetter(words.first);
  if (single || words.length == 1) return first;
  return '$first${_firstLetter(words.last)}';
}

String _firstLetter(String word) {
  for (final grapheme in word.characters) {
    final lead = grapheme.runes.first;
    if (_isThaiLeadingVowel(lead)) continue;
    if (_isThai(lead)) return String.fromCharCode(lead);
    return grapheme.toUpperCase();
  }
  return '';
}

bool _isThai(int rune) => rune >= _thaiBlockStart && rune <= _thaiBlockEnd;

bool _isThaiLeadingVowel(int rune) =>
    rune >= _thaiLeadingVowelStart && rune <= _thaiLeadingVowelEnd;
