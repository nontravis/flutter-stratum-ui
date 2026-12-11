/// The duotone split of the icon generator: one Figma duotone SVG becomes the
/// SVG of its back layer and the SVG of its front layer.
library;

// A tag of the file: its slash, name, attributes, and self-closing slash.
final _tag = RegExp(r'<(/?)([a-zA-Z][\w:-]*)([^>]*?)(/?)>');
final _rootTag = RegExp(r'<svg\b[^>]*>');
// Whitespace first keeps `fill-opacity` out of the match.
final _opacity = RegExp('\\sopacity\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\')');
final _fillOpacity = RegExp('\\sfill-opacity\\s*=\\s*(?:"[^"]*"|\'[^\']*\')');

/// The `opacity` Figma gives a duotone back layer, a 20 % layer.
const _backOpacity = 0.2;

/// Returns the SVG of the back layer and of the front layer of [svg].
///
/// The back layer holds every top-level element at `opacity` 0.2, a path or a
/// group, merged into one SVG; the front layer holds the others. Both keep the
/// root tag of [svg]. `fill-opacity` plays no part: it is dropped everywhere,
/// and the marker `opacity` is dropped from the back layer. A file with no
/// element at 0.2 gives a back layer with no element.
({String back, String front}) splitDuotone(String svg) {
  final root = _rootTag.firstMatch(svg);
  if (root == null) {
    throw const FormatException('The SVG holds no root tag.');
  }
  final back = <String>[];
  final front = <String>[];
  for (final element in _topLevelElements(svg, root.end)) {
    if (_isBack(element)) {
      back.add(_stripFirstOpacity(element));
    } else {
      front.add(element);
    }
  }
  String join(List<String> elements) =>
      '${root[0]}\n${elements.map(_stripFillOpacity).join('\n')}\n</svg>';
  return (back: join(back), front: join(front));
}

/// Whether [svg] holds a top-level element at `opacity` 0.2: the marker of a
/// duotone back layer.
bool hasBackLayer(String svg) {
  final root = _rootTag.firstMatch(svg);
  if (root == null) return false;
  return _topLevelElements(svg, root.end).any(_isBack);
}

/// The text of each element directly under the root tag, from [from] on.
List<String> _topLevelElements(String svg, int from) {
  final elements = <String>[];
  var depth = 0;
  int? start;
  for (final tag in _tag.allMatches(svg, from)) {
    final closing = tag[1]!.isNotEmpty;
    final selfClosing = tag[4]!.isNotEmpty;
    if (depth == 0 && closing) break;
    if (depth == 0) start = tag.start;
    if (closing) {
      depth--;
    } else if (!selfClosing) {
      depth++;
    }
    if (depth == 0) elements.add(svg.substring(start!, tag.end));
  }
  return elements;
}

bool _isBack(String element) {
  final open = _tag.firstMatch(element)![0]!;
  final match = _opacity.firstMatch(open);
  if (match == null) return false;
  return double.tryParse((match[1] ?? match[2])!.trim()) == _backOpacity;
}

String _stripFirstOpacity(String element) {
  final open = _tag.firstMatch(element)![0]!;
  return element.replaceFirst(open, open.replaceFirst(_opacity, ''));
}

String _stripFillOpacity(String element) =>
    element.replaceAll(_fillOpacity, '');
