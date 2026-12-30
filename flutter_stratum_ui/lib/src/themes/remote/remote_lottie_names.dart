import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

/// The most lists and objects a lottie animation may nest: the depth at which
/// the player itself gives up, so no animation that draws nests more.
const int maxLottieDepth = 255;

/// The picture one asset of a lottie animation names, [file] under [folder],
/// both as the player reads them.
final class LottiePictureName {
  const new(this.folder, this.file);

  final String folder;
  final String file;
}

/// Why [LottieNameReader] cannot read a file, as the end of a sentence about
/// it.
final class UnreadableLottie implements Exception {
  const new(this.why);

  final String why;
}

/// What the grammar allows next, outside a string.
enum _Expects { value, valueOrEnd, key, keyOrEnd, colon, commaOrEnd, nothing }

/// The key a value stands under, where the player reads it for a picture.
enum _Key { assets, file, folder, other }

/// Reads the picture names of a lottie animation from its [_bytes] in small
/// steps, and builds nothing of the rest.
///
/// It finds what the player finds: every `assets` list of the root object, each
/// key and name with its escapes resolved, and the last `p` and `u` of each
/// asset. It holds every byte outside a name to plain JSON, which is narrower
/// than what the player takes, so both end each value at the same place.
///
/// ```dart
/// while (!reader.isDone) {
///   final name = reader.readOn();
/// }
/// ```
final class LottieNameReader {
  new(this._bytes) : _at = _startsWithMark(_bytes) ? _byteOrderMark.length : 0;

  /// The most bytes one [readOn] moves over, but for the token it ends in.
  static const int bytesPerStep = 4096;

  /// The depth inside one object of an `assets` list of the root object.
  static const int _assetDepth = 3;

  /// Over the 57 bytes of `assets` with each letter escaped and a byte order
  /// mark, which the player drops, around each.
  static const int _maxKeyLength = 64;

  /// Far over the digits any tool writes, so one number is one short step.
  static const int _maxDigits = 1024;

  final Uint8List _bytes;
  final Uint8List _isObjectAt = Uint8List(maxLottieDepth + 1);

  int _at;
  int _depth = 0;
  _Expects _expects = _Expects.value;
  _Key _key = _Key.other;
  int? _stringStart;
  bool _isInAssets = false;
  bool _isDone = false;
  String? _file;
  String? _folder;

  /// Whether the whole file is read.
  bool get isDone => _isDone;

  bool get _isInObject => _isObjectAt[_depth] == 1;

  /// Reads up to [bytesPerStep] bytes on, or to the end of the next asset that
  /// names a picture, and returns that name.
  ///
  /// Throws [UnreadableLottie] at a byte that is no plain JSON, past
  /// [maxLottieDepth], and at a name that is no text.
  LottiePictureName? readOn() {
    final stop = math.min(_at + bytesPerStep, _bytes.length);
    while (_at < stop) {
      if (_stringStart case final start?) {
        _readString(start, stop);
        continue;
      }
      final byte = _bytes[_at];
      if (_isSpace(byte)) {
        _at++;
        continue;
      }
      final name = _readToken(byte);
      if (name != null) return name;
    }
    if (_at < _bytes.length) return null;
    if (_expects != _Expects.nothing) throw _noJson;
    _isDone = true;
    return null;
  }

  // MARK: - Tokens

  LottiePictureName? _readToken(int byte) {
    switch (_expects) {
      case _Expects.key || _Expects.keyOrEnd when byte == _quote:
        _stringStart = ++_at;
      case _Expects.colon when byte == _colon:
        _at++;
        _expects = _Expects.value;
      case _Expects.commaOrEnd when byte == _comma:
        _at++;
        _expects = _isInObject ? _Expects.key : _Expects.value;
      case _Expects.keyOrEnd || _Expects.commaOrEnd
          when byte == _closeBrace && _isInObject:
      case _Expects.valueOrEnd || _Expects.commaOrEnd
          when byte == _closeBracket && !_isInObject:
        return _close();
      case _Expects.value || _Expects.valueOrEnd:
        _readValue(byte);
      case _:
        throw _noJson;
    }
    return null;
  }

  void _readValue(int byte) {
    switch (byte) {
      case _quote:
        _stringStart = ++_at;
      case _openBrace:
        _open(isObject: true);
      case _openBracket:
        _open(isObject: false);
      case 0x6E: // n
        _readWord('null');
        _name(null);
      case 0x74: // t
        _readWord('true');
        _refuseName();
      case 0x66: // f
        _readWord('false');
        _refuseName();
      default:
        _readNumber();
        _refuseName();
    }
  }

  void _open({required bool isObject}) {
    _refuseName();
    if (_depth == maxLottieDepth) {
      throw const UnreadableLottie('nests more than $maxLottieDepth values');
    }
    if (_key == _Key.assets && !isObject) _isInAssets = true;
    _at++;
    _depth++;
    _isObjectAt[_depth] = isObject ? 1 : 0;
    _expects = isObject ? _Expects.keyOrEnd : _Expects.valueOrEnd;
    _key = _Key.other;
    if (_isInAssets && _depth == _assetDepth) _file = _folder = null;
  }

  LottiePictureName? _close() {
    final isAsset = _isInAssets && _depth == _assetDepth && _isInObject;
    _at++;
    _depth--;
    if (_depth == 1) _isInAssets = false;
    _key = _Key.other;
    _endValue();
    final file = _file;
    if (!isAsset || file == null) return null;
    return LottiePictureName(_folder ?? '', file);
  }

  void _endValue() =>
      _expects = _depth == 0 ? _Expects.nothing : _Expects.commaOrEnd;

  void _readWord(String word) {
    for (var i = 0; i < word.length; i++) {
      if (_byteAt(_at + i) != word.codeUnitAt(i)) throw _noJson;
    }
    _at += word.length;
    _endValue();
  }

  void _readNumber() {
    if (_byteAt(_at) == _minus) _at++;
    if (_byteAt(_at) == _zero) {
      _at++;
    } else {
      _readDigits();
    }
    if (_byteAt(_at) == _dot) {
      _at++;
      _readDigits();
    }
    if (_byteAt(_at) case 0x45 || 0x65 /* E, e */ ) {
      _at++;
      if (_byteAt(_at) case _plus || _minus) _at++;
      _readDigits();
    }
    _endValue();
  }

  void _readDigits() {
    final start = _at;
    while (_byteAt(_at) >= _zero && _byteAt(_at) <= _nine) {
      _at++;
    }
    if (_at == start || _at - start > _maxDigits) throw _noJson;
  }

  /// The byte at [offset], or -1 past the end.
  int _byteAt(int offset) => offset < _bytes.length ? _bytes[offset] : -1;

  // MARK: - Strings

  /// Moves over the string that opened before [start], up to [stop].
  void _readString(int start, int stop) {
    while (_at < stop) {
      final byte = _bytes[_at];
      if (byte == _quote) {
        _endString(start, _at++);
        return;
      }
      if (byte < _space) throw _noJson;
      _at += byte == _backslash ? _escapeLength(_at) : 1;
    }
  }

  void _endString(int start, int end) {
    _stringStart = null;
    if (_expects == _Expects.key || _expects == _Expects.keyOrEnd) {
      _key = _keyOf(start, end);
      _expects = _Expects.colon;
      return;
    }
    if (_key == _Key.file || _key == _Key.folder) _name(_textOf(start, end));
    _endValue();
  }

  _Key _keyOf(int start, int end) {
    if (end - start > _maxKeyLength) return _Key.other;
    if (_depth == 1) {
      return _textOf(start, end) == 'assets' ? _Key.assets : _Key.other;
    }
    if (!_isInAssets || _depth != _assetDepth) return _Key.other;
    return switch (_textOf(start, end)) {
      'p' => _Key.file,
      'u' => _Key.folder,
      _ => _Key.other,
    };
  }

  /// Takes [text] as what the asset holds under the key it is at.
  void _name(String? text) {
    if (_key == _Key.file) _file = text;
    if (_key == _Key.folder) _folder = text;
  }

  /// Refuses a value of another type where a name belongs: the player takes a
  /// number as a name.
  void _refuseName() {
    if (_key == _Key.file || _key == _Key.folder) {
      throw const UnreadableLottie('names a picture with something but text');
    }
  }

  int _escapeLength(int offset) {
    switch (_byteAt(offset + 1)) {
      case 0x75: // u
        for (var i = 2; i < _codeEscapeLength; i++) {
          if (!_isHexDigit(_byteAt(offset + i))) throw _noJson;
        }
        return _codeEscapeLength;
      case final byte when _escapes.containsKey(byte):
        return 2;
      default:
        throw _noJson;
    }
  }

  /// The text of the string from [start] to [end], decoded as the player does:
  /// each run between two escapes apart, so a byte order mark that opens a run
  /// is dropped.
  String _textOf(int start, int end) {
    final text = StringBuffer();
    var runStart = start;
    var at = start;
    try {
      while (at < end) {
        if (_bytes[at] != _backslash) {
          at++;
          continue;
        }
        text
          ..write(utf8.decoder.convert(_bytes, runStart, at))
          ..writeCharCode(_escapedAt(at));
        at += _escapeLength(at);
        runStart = at;
      }
      text.write(utf8.decoder.convert(_bytes, runStart, end));
    } on FormatException {
      throw _noJson;
    }
    return text.toString();
  }

  int _escapedAt(int offset) {
    final escaped = _escapes[_bytes[offset + 1]];
    if (escaped != null) return escaped;
    return int.parse(
      String.fromCharCodes(_bytes, offset + 2, offset + _codeEscapeLength),
      radix: 16,
    );
  }
}

const _noJson = UnreadableLottie('is no JSON the install can read');

const _byteOrderMark = [0xEF, 0xBB, 0xBF];

const _space = 0x20;
const _quote = 0x22;
const _plus = 0x2B;
const _comma = 0x2C;
const _minus = 0x2D;
const _dot = 0x2E;
const _zero = 0x30;
const _nine = 0x39;
const _colon = 0x3A;
const _openBracket = 0x5B;
const _backslash = 0x5C;
const _closeBracket = 0x5D;
const _openBrace = 0x7B;
const _closeBrace = 0x7D;

/// The length of a `\u` escape and its four digits.
const _codeEscapeLength = 6;

/// The character each one-letter escape stands for, by the byte after `\`.
const Map<int, int> _escapes = {
  _quote: _quote,
  _backslash: _backslash,
  0x2F: 0x2F, // /
  0x62: 0x08, // b
  0x66: 0x0C, // f
  0x6E: 0x0A, // n
  0x72: 0x0D, // r
  0x74: 0x09, // t
};

bool _startsWithMark(Uint8List bytes) {
  if (bytes.length < _byteOrderMark.length) return false;
  for (var i = 0; i < _byteOrderMark.length; i++) {
    if (bytes[i] != _byteOrderMark[i]) return false;
  }
  return true;
}

bool _isSpace(int byte) =>
    byte == _space || byte == 0x0A || byte == 0x0D || byte == 0x09;

bool _isHexDigit(int byte) =>
    (byte >= _zero && byte <= _nine) ||
    (byte >= 0x41 && byte <= 0x46) || // A to F
    (byte >= 0x61 && byte <= 0x66); // a to f
