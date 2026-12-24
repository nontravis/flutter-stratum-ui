import 'package:flutter/widgets.dart' show StringCharacters;

/// The most of a name that is read, in UTF-16 units, so that a name of any
/// length costs the same small time.
const int _maxReadLength = 1024;

/// The longest name shown, in UTF-16 units. Most file systems hold at most 255
/// bytes, so the name of a real file is never cut.
const int _maxShownLength = 255;

/// What a cut name keeps of its end, in UTF-16 units: room for the extension.
const int _shownEndLength = 64;

const String _ellipsis = '…';

/// Half of a character, which nothing can draw: the text painter would show one
/// replacement sign in place of the whole name.
final RegExp _halfCharacters = RegExp(r'[\uD800-\uDFFF]', unicode: true);

/// Tabs and every kind of line break.
final RegExp _lineBreaks = RegExp(r'[\t-\r\x85\u2028\u2029]');

/// Control characters, characters nobody sees, and the marks that reorder
/// text, which can show `gpj.exe` as `exe.jpg`.
final RegExp _hiddenCharacters = RegExp(
  r'[\x00-\x1F\x7F-\x9F\u00AD\u061C\u115F\u1160\u180E\u200B\u200E\u200F'
  r'\u202A-\u202E\u2060-\u206F\u2800\u3164\uFEFF\uFFA0\uFFF9-\uFFFB]',
);

/// A long run of spaces pushes the extension out of view.
final RegExp _spaceRun = RegExp(r'\s+');

/// The joiners, selectors, and tags that scripts, emoji, and flags need, which
/// alone show nothing.
final RegExp _onlyJoiners = RegExp(
  r'^[\s\u034F\u17B4\u17B5\u180B-\u180D\u180F\u200C\u200D\uFE00-\uFE0F'
  r'\u{E0000}-\u{E0FFF}]*$',
  unicode: true,
);

/// Cleans a stranger's file [name] of what could fool a reader: control,
/// hidden, and text-direction characters go, a line break or a run of spaces
/// becomes one space, and half of a character the replacement sign.
///
/// Reads the last 1,024 UTF-16 units only. Empty when nothing visible is left.
String cleanFileName(String name) {
  final cleaned = _endOf(name)
      .replaceAll(_halfCharacters, '\uFFFD')
      .replaceAll(_lineBreaks, ' ')
      .replaceAll(_hiddenCharacters, '')
      .replaceAll(_spaceRun, ' ')
      .trim();
  return _onlyJoiners.hasMatch(cleaned) ? '' : cleaned;
}

/// The [cleanFileName] of [name] at a length fit for a screen: a longer one
/// loses its middle, so the extension still shows.
String shownFileName(String name) {
  final cleaned = cleanFileName(name);
  if (cleaned.length <= _maxShownLength) return cleaned;
  final characters = cleaned.characters.toList();
  final start = _within(
    characters,
    _maxShownLength - _shownEndLength - _ellipsis.length,
  );
  final end = _within(characters.reversed, _shownEndLength);
  return '${start.join()}$_ellipsis${end.reversed.join()}';
}

String _endOf(String name) {
  if (name.length <= _maxReadLength) return name;
  final start = name.length - _maxReadLength;
  final isSecondHalf = (name.codeUnitAt(start) & 0xFC00) == 0xDC00;
  return name.substring(isSecondHalf ? start + 1 : start);
}

/// The first of [characters] that together hold at most [maxLength] units.
List<String> _within(Iterable<String> characters, int maxLength) {
  final kept = <String>[];
  var length = 0;
  for (final character in characters) {
    length += character.length;
    if (length > maxLength) break;
    kept.add(character);
  }
  return kept;
}
