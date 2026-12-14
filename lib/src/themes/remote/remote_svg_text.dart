import 'dart:collection';
import 'dart:math';

import 'package:meta/meta.dart';

/// The longest `transform` or `gradientTransform` value an svg file of an
/// installed zip may hold, in UTF-16 code units.
const int maxSvgTransformLength = 1024;

/// The modulus of [SvgKeyHash]: the largest prime below 2^26, so a product of
/// two residues plus a code unit stays exact in a web double.
const int _keyHashPrime = 67108859;

/// The longest number, and the longest whitespace run, an `rgb` or `hsl` color
/// value of an svg file of an installed zip may hold, in UTF-16 code units.
const int maxSvgColorPart = 16;

const int _colorNameLength = 3;
const int _openParen = 0x28;
const int _closeParen = 0x29;
const int _percent = 0x25;
const int _comma = 0x2C;
const int _minus = 0x2D;
const int _dot = 0x2E;
const int _slash = 0x2F;
const int _zero = 0x30;
const int _nine = 0x39;
const int _upperA = 0x41;
const int _upperZ = 0x5A;
const int _toLowerCase = 0x20;
const int _lowerA = 0x61;
const int _space = 0x20;
const int _tab = 0x09;
const int _carriageReturn = 0x0D;
const int _noBreakSpace = 0xA0;
const int _enQuad = 0x2000;
const int _hairSpace = 0x200A;

/// The whitespace above [_noBreakSpace] that a regular expression's `\s`
/// matches, besides the run from [_enQuad] to [_hairSpace].
const Set<int> _wideSpaces = {
  0x1680,
  0x2028,
  0x2029,
  0x202F,
  0x205F,
  0x3000,
  0xFEFF,
};

/// Whether [unit] is whitespace as a regular expression's `\s` reads it.
bool isSvgRegexSpace(int unit) {
  if (unit <= _space) {
    return unit == _space || (unit >= _tab && unit <= _carriageReturn);
  }
  return unit == _noBreakSpace ||
      (unit >= _enQuad && unit <= _hairSpace) ||
      _wideSpaces.contains(unit);
}

/// Hashes the text an svg file names things by, such as ids and attribute
/// names, as a polynomial in a base drawn at random per instance.
///
/// Keys built offline to share the platform's string hash spread out as other
/// keys do, on every platform alike: two distinct keys of at most n code units
/// share a hash for at most n of the bases.
final class SvgKeyHash {
  new({@visibleForTesting SvgEqualsTally? tally}) : _tally = tally;

  static final Random _random = Random.secure();

  final int _base = 1 + _random.nextInt(_keyHashPrime - 1);
  final SvgEqualsTally? _tally;

  /// An empty map keyed by text, in insertion order.
  LinkedHashMap<String, V> map<V>() => switch (_tally) {
    null => LinkedHashMap(hashCode: _hash),
    final tally => LinkedHashMap(equals: tally._equals, hashCode: _hash),
  };

  /// An empty set of text, in insertion order.
  LinkedHashSet<String> set() => switch (_tally) {
    null => LinkedHashSet(hashCode: _hash),
    final tally => LinkedHashSet(equals: tally._equals, hashCode: _hash),
  };

  /// The seeded hash of [key], as the maps and sets of this instance read it.
  /// Exposed for tests.
  int hashOf(String key) => _hash(key);

  int _hash(String key) {
    var hash = 0;
    for (var at = 0; at < key.length; at++) {
      // Plus one, so a leading NUL still changes the hash.
      hash = (hash * _base + key.codeUnitAt(at) + 1) % _keyHashPrime;
    }
    return hash;
  }
}

/// Counts the key comparisons the maps and sets of one [SvgKeyHash] make, so a
/// test proves keys that share a hash spread out by a count, never a clock.
@visibleForTesting
final class SvgEqualsTally {
  int calls = 0;

  bool _equals(String a, String b) {
    calls++;
    return a == b;
  }
}

/// Why the install refuses a `transform` or `gradientTransform` value.
enum SvgTransformFault {
  /// Longer than [maxSvgTransformLength], whether the renderer reads it or not.
  tooLong,

  /// Not a whole match of the renderer's transform pattern, which backtracks
  /// without end on such a value.
  unreadable,
}

/// The fault of the trimmed transform [value], or null when it takes no rule.
///
/// Accepts exactly the renderer's pattern: zero or more items, each a name
/// holding no `(`, then `(`, then parameters holding no `)`, then `)`. Reads
/// [value] once, and not at all past the length cap; an empty value, which the
/// renderer never parses, takes no rule.
SvgTransformFault? svgTransformFault(String value) {
  if (value.isEmpty) return null;
  if (value.length > maxSvgTransformLength) return SvgTransformFault.tooLong;
  var at = 0;
  while (at < value.length) {
    if (value.codeUnitAt(at) == _openParen) return SvgTransformFault.unreadable;
    final open = value.indexOf('(', at);
    if (open < 0) return SvgTransformFault.unreadable;
    final close = value.indexOf(')', open + 1);
    if (close < 0) return SvgTransformFault.unreadable;
    at = close + 1;
  }
  return null;
}

/// Whether the install refuses the trimmed color [value]: it starts with `rgb`
/// or `hsl` in either ASCII case and is not exactly one call the renderer
/// reads, with every number and whitespace run at most [maxSvgColorPart] code
/// units and no number ending in `.`. Reads [value] once, forward, and stops
/// at the first violation.
bool isSvgColorRefused(String value) =>
    _namesColorFunction(value) && !_SvgColorCall(value).isBounded();

bool _namesColorFunction(String value) {
  if (value.length < _colorNameLength) return false;
  final name = String.fromCharCodes([
    for (var at = 0; at < _colorNameLength; at++)
      _lowerAscii(value.codeUnitAt(at)),
  ]);
  return name == 'rgb' || name == 'hsl';
}

int _lowerAscii(int unit) =>
    unit >= _upperA && unit <= _upperZ ? unit + _toLowerCase : unit;

/// One forward read of a color value whose first three code units name an
/// `rgb` or `hsl` call, as the renderer's color pattern reads it: three or
/// four comma-separated numbers, or three whitespace-separated numbers with an
/// optional `/` and a fourth.
final class _SvgColorCall {
  new(this._value);

  final String _value;
  int _at = _colorNameLength;

  /// Whether the value is exactly one call with every part in bounds.
  bool isBounded() {
    if (_at < _value.length && _lowerAscii(_value.codeUnitAt(_at)) == _lowerA) {
      _at++;
    }
    if (!_take(_openParen) || !_skipSpace() || !_readNumber()) return false;
    final afterFirst = _at;
    if (!_skipSpace()) return false;
    if (_take(_comma)) return _readCommaRest();
    return _at > afterFirst && _readSpaceRest();
  }

  /// Reads the comma syntax after its first comma.
  bool _readCommaRest() {
    if (!_readSpacedNumber()) return false;
    if (!_take(_comma) || !_readSpacedNumber()) return false;
    if (_take(_comma) && !_readSpacedNumber()) return false;
    return _closes();
  }

  /// Reads the space syntax after the whitespace that follows its first
  /// number.
  bool _readSpaceRest() {
    if (!_readNumber()) return false;
    final afterSecond = _at;
    if (!_skipSpace() || _at == afterSecond) return false;
    if (!_readNumber() || !_skipSpace()) return false;
    if (_take(_slash) && !_readSpacedNumber()) return false;
    return _closes();
  }

  bool _readSpacedNumber() => _skipSpace() && _readNumber() && _skipSpace();

  bool _closes() => _take(_closeParen) && _at == _value.length;

  bool _take(int unit) {
    if (_at >= _value.length || _value.codeUnitAt(_at) != unit) return false;
    _at++;
    return true;
  }

  /// Skips a whitespace run; false once it passes [maxSvgColorPart].
  bool _skipSpace() {
    final start = _at;
    while (_at < _value.length && isSvgRegexSpace(_value.codeUnitAt(_at))) {
      _at++;
      if (_at - start > maxSvgColorPart) return false;
    }
    return true;
  }

  /// Reads an optional `-`, a run of digits and at most one `.` that holds a
  /// digit and does not end in `.`, then an optional `%`; false once the
  /// number passes [maxSvgColorPart] or breaks that form.
  bool _readNumber() {
    final start = _at;
    _take(_minus);
    var digits = 0;
    var dots = 0;
    var last = 0;
    while (_at < _value.length) {
      final unit = _value.codeUnitAt(_at);
      if (unit == _dot) {
        dots++;
      } else if (unit >= _zero && unit <= _nine) {
        digits++;
      } else {
        break;
      }
      last = unit;
      _at++;
      if (_at - start > maxSvgColorPart || dots > 1) return false;
    }
    if (digits == 0 || last == _dot) return false;
    _take(_percent);
    return _at - start <= maxSvgColorPart;
  }
}
