/// Replaces each markdown image and HTML `<img>` in [source] with its alt
/// text, so the renderer never sees an image URL.
///
/// The alt text comes out escaped, so it reads literally and cannot rebuild
/// an image, a tag, or a block. A fenced code block and an inline code span
/// keep their text verbatim. Each line costs one linear scan, whatever its
/// content; a line with no `!` or `<` is copied as is.
String replaceImagesWithAltText(String source) {
  final lines = source.split('\n');
  final definitions = _definedLabels(lines);
  final out = StringBuffer();
  String? fence;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (i > 0) out.write('\n');
    final marker = _fenceMarker(line);
    if (fence != null) {
      if (marker != null && marker.startsWith(fence) && _isBare(line)) {
        fence = null;
      }
      out.write(line);
    } else if (marker != null) {
      fence = marker;
      out.write(line);
    } else if (!line.contains('!') && !line.contains('<')) {
      out.write(line);
    } else {
      out.write(_LineScan(line, definitions).replaced());
    }
  }
  return out.toString();
}

/// The longest label a reference definition can carry.
const int _labelCap = 200;

final RegExp _fenceStart = RegExp('^ {0,3}(`{3,}|~{3,})');
final RegExp _definition = RegExp('^ {0,3}\\[([^\\]\\\\]{1,$_labelCap})\\]:');
final RegExp _htmlAlt = RegExp(
  r'''\balt\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  caseSensitive: false,
);
final RegExp _wordCharacter = RegExp(r'\w');
final RegExp _asciiPunctuation = RegExp(
  r'[\x21-\x2F\x3A-\x40\x5B-\x60\x7B-\x7E]',
);

String? _fenceMarker(String line) => _fenceStart.firstMatch(line)?.group(1);

bool _isBare(String line) => line.trim().replaceAll(RegExp('[`~]'), '').isEmpty;

final RegExp _whitespaceRun = RegExp(r'\s+');

/// The code units a `\s` in [_whitespaceRun] matches, tested without a
/// regex so the per-character cap check stays cheap.
bool _isWhitespace(int unit) =>
    (unit >= 0x09 && unit <= 0x0D) ||
    unit == 0x20 ||
    unit == 0xA0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200A) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202F ||
    unit == 0x205F ||
    unit == 0x3000 ||
    unit == 0xFEFF;

String _normalizeLabel(String label) =>
    label.trim().replaceAll(_whitespaceRun, ' ').toLowerCase();

/// The reference labels the document defines, outside code fences.
Set<String> _definedLabels(List<String> lines) {
  final labels = <String>{};
  String? fence;
  for (final line in lines) {
    final marker = _fenceMarker(line);
    if (fence != null) {
      if (marker != null && marker.startsWith(fence) && _isBare(line)) {
        fence = null;
      }
    } else if (marker != null) {
      fence = marker;
    } else {
      final label = _definition.firstMatch(line)?.group(1);
      if (label != null) labels.add(_normalizeLabel(label));
    }
  }
  return labels;
}

/// [alt] with every ASCII punctuation character written as a character
/// reference, so it reads literally wherever it lands: it starts no inline
/// mark, tag, or formula, and at a line start no list, heading, quote, or
/// formula block. A backslash escape would not do: the renderer reads `\(`
/// and `\[` as the start of a formula.
String _escaped(String alt) =>
    alt.replaceAllMapped(_asciiPunctuation, (m) => _reference(m[0]!));

String _reference(String character) => '&#${character.codeUnitAt(0)};';

/// One pass over a line: the matching bracket of each opener and the
/// closing backtick run of each opening run are found up front, and an image
/// check that fails reads no further than [_labelCap] label characters, so
/// the cost is linear in the line's length.
class _LineScan {
  new(this._line, this._definitions)
    : _square = List.filled(_line.length, -1),
      _paren = List.filled(_line.length, -1),
      _codeEnd = List.filled(_line.length, -1) {
    _matchBrackets();
    _matchBackticks();
  }

  final String _line;
  final Set<String> _definitions;
  final List<int> _square;
  final List<int> _paren;

  /// For the first backtick of a run: the index after the closing run.
  final List<int> _codeEnd;

  /// The first `>` at or after the last `<img` looked at, -1 when the rest
  /// of the line holds none, or null before the first `<img`.
  int? _tagClose;

  void _matchBrackets() {
    final squares = <int>[];
    final parens = <int>[];
    for (var i = 0; i < _line.length; i++) {
      switch (_line[i]) {
        case r'\':
          i++;
        case '[':
          squares.add(i);
        case ']':
          if (squares.isNotEmpty) _square[squares.removeLast()] = i;
        case '(':
          parens.add(i);
        case ')':
          if (parens.isNotEmpty) _paren[parens.removeLast()] = i;
      }
    }
  }

  void _matchBackticks() {
    final runs = <(int, int)>[];
    for (var i = 0; i < _line.length; i++) {
      if (_line[i] == r'\') {
        i++;
      } else if (_line[i] == '`') {
        var end = i;
        while (end < _line.length && _line[end] == '`') {
          end++;
        }
        runs.add((i, end - i));
        i = end - 1;
      }
    }
    final nextOfLength = <int, int>{};
    for (var r = runs.length - 1; r >= 0; r--) {
      final (start, length) = runs[r];
      final close = nextOfLength[length];
      _codeEnd[start] = close == null ? start + length : close + length;
      nextOfLength[length] = start;
    }
  }

  /// The line with each image written as its alt text. A `!` right before
  /// an image is written as a reference, so an image with empty alt text
  /// cannot join it to a `[` after the image.
  String replaced() {
    final out = StringBuffer();
    var i = 0;
    while (i < _line.length) {
      final char = _line[i];
      if (char == r'\' && i + 1 < _line.length) {
        out.write(_line.substring(i, i + 2));
        i += 2;
      } else if (char == '`') {
        out.write(_line.substring(i, _codeEnd[i]));
        i = _codeEnd[i];
      } else if (_imageEnd(i) case final end?) {
        out.write(_escaped(_altText(i, end)));
        i = end;
      } else {
        final isBeforeImage = char == '!' && _imageEnd(i + 1) != null;
        out.write(isBeforeImage ? _reference(char) : char);
        i++;
      }
    }
    return out.toString();
  }

  /// The index after the image that starts at [start], or null when none
  /// does. Copies at most [_labelCap] characters.
  int? _imageEnd(int start) {
    if (start >= _line.length) return null;
    return switch (_line[start]) {
      '!' => _markdownImageEnd(start),
      '<' => _htmlImageEnd(start),
      _ => null,
    };
  }

  int? _markdownImageEnd(int start) {
    if (start + 1 >= _line.length || _line[start + 1] != '[') return null;
    final altEnd = _square[start + 1];
    if (altEnd == -1) return null;
    final next = altEnd + 1;
    if (next < _line.length) {
      if (_line[next] == '(' && _paren[next] != -1) return _paren[next] + 1;
      if (_line[next] == '[' && _square[next] != -1) return _square[next] + 1;
    }
    final altStart = start + 2;
    if (_definitions.isEmpty || _isOverLabelCap(altStart, altEnd)) return null;
    final label = _normalizeLabel(_line.substring(altStart, altEnd));
    return _definitions.contains(label) ? next : null;
  }

  /// Whether the text from [from] to [to], once normalized as a label, is
  /// longer than [_labelCap]; stops reading as soon as it is.
  bool _isOverLabelCap(int from, int to) {
    var length = 0;
    var isAfterWhitespace = false;
    for (var i = from; i < to; i++) {
      if (_isWhitespace(_line.codeUnitAt(i))) {
        isAfterWhitespace = length > 0;
        continue;
      }
      length += isAfterWhitespace ? 2 : 1;
      isAfterWhitespace = false;
      if (length > _labelCap) return true;
    }
    return false;
  }

  /// An `<img` tag with no `>` after it on the line is text.
  int? _htmlImageEnd(int start) {
    if (!_isImgTag(start)) return null;
    var close = _tagClose;
    if (close == null || (close != -1 && close < start)) {
      close = _line.indexOf('>', start);
      _tagClose = close;
    }
    return close == -1 ? null : close + 1;
  }

  bool _isImgTag(int i) {
    if (i + 4 > _line.length) return false;
    if (_line.substring(i, i + 4).toLowerCase() != '<img') return false;
    return i + 4 == _line.length || !_wordCharacter.hasMatch(_line[i + 4]);
  }

  /// The alt text of the image from [start] to [end].
  String _altText(int start, int end) {
    if (_line[start] == '!') {
      return _line.substring(start + 2, _square[start + 1]);
    }
    final alt = _htmlAlt.firstMatch(_line.substring(start, end));
    return alt?.group(1) ?? alt?.group(2) ?? '';
  }
}
