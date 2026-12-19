/// The source rules of the icon generator: the checks every Figma glyph file
/// passes before any font work starts.
library;

import 'duotone.dart';

/// The six weights of a glyph set, in the order of its holders.
enum Weight {
  /// The thin weight.
  thin,

  /// The light weight.
  light,

  /// The regular weight.
  regular,

  /// The bold weight.
  bold,

  /// The fill weight.
  fill,

  /// The duotone weight: a back layer and a front layer.
  duotone,
}

/// The rule names of a [SourceProblem].
abstract final class SourceRule {
  /// A file name outside
  /// `<kebab-name>-(thin|light|regular|bold|fill|duotone).svg`.
  static const fileName = 'file-name';

  /// A file name whose first character is not a letter `a`-`z`.
  static const letterFirst = 'letter-first';

  /// A glyph name missing one of the six weights.
  static const missingWeight = 'missing-weight';

  /// Two files that give one Dart name in one weight.
  static const duplicateName = 'duplicate-name';

  /// A regular name that is a Dart reserved word.
  static const reservedWord = 'reserved-word';

  /// An SVG that draws in more than one color.
  static const multipleColors = 'multiple-colors';

  /// An SVG whose frame is unreadable or not 24 by 24.
  static const frameSize = 'frame-size';

  /// A duotone SVG with no element at `opacity` 0.2 and a name off the
  /// front-only list.
  static const noBackLayer = 'no-back-layer';

  /// A flag or bank SVG that embeds a raster image.
  static const rasterImage = 'raster-image';

  /// An artwork SVG holding an element `vector_graphics` cannot compile.
  static const unsupportedElement = 'unsupported-element';

  /// A social, wallet, or store file whose name ends in an unknown layer.
  static const layerSuffix = 'layer-suffix';

  /// A `primary` or `plate` layer that holds an opacity below 1: its tint
  /// token already holds the alpha.
  static const layerOpacity = 'layer-opacity';

  /// A flag or bank file that has no code and is not on the code-less list.
  static const unknownCode = 'unknown-code';

  /// A flag that exists in the circle shape or the rectangle shape alone.
  static const oneShape = 'one-shape';

  /// A flag or bank with no Thai or no English name.
  static const missingName = 'missing-name';
}

/// One file that breaks one source rule.
final class SourceProblem {
  /// Creates a problem of [rule] on [file].
  const SourceProblem(this.file, this.rule);

  /// The offending file name, or `<set>/<file>` for artwork; for a missing
  /// weight, the file that is missing.
  final String file;

  /// The broken rule, one of the [SourceRule] names.
  final String rule;

  @override
  String toString() => '$file: $rule';
}

// Copy of the `_reserved` set of tools/gen_theme_tokens.dart: a second copy,
// below the third-occurrence bar of the coding-style rule.
const _reserved = {
  'assert', 'break', 'case', 'catch', 'class', 'const', 'continue', //
  'default', 'do', 'else', 'enum', 'extends', 'false', 'final', //
  'finally', 'for', 'if', 'in', 'is', 'new', 'null', 'rethrow', //
  'return', 'super', 'switch', 'this', 'throw', 'true', 'try', 'var', //
  'void', 'while', 'with',
};

final _fileName = RegExp(
  r'^([a-z0-9]+(?:-[a-z0-9]+)*)-(thin|light|regular|bold|fill|duotone)\.svg$',
);
final _startsWithLetter = RegExp(r'^[a-z]');
final _attributeColor = RegExp(
  '(?<![\\w-])(?:fill|stroke|stop-color)\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\')',
);
final _declarationColor = RegExp(
  '(?<![\\w-])(?:fill|stroke|stop-color)\\s*:\\s*([^;"\'}]+)',
);
final _shortHex = RegExp(r'^#([0-9a-f])([0-9a-f])([0-9a-f])$');
final _rootTag = RegExp(r'<svg\b[^>]*>');
final _attribute = RegExp('\\s([\\w:-]+)\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\')');

/// The side of the square frame every glyph, flag, and bank SVG draws in.
const frameSide = 24.0;

/// Checks every file of [fileNames] against every source rule in one pass.
///
/// [readSvg] returns the text of the file with the given name. A duotone file
/// of a glyph in [frontOnly] may hold no back layer. Returns every
/// problem of the run, sorted by file then rule; an empty list means the set
/// is clean. A file that breaks two rules is listed once for each.
List<SourceProblem> checkSources(
  Iterable<String> fileNames,
  String Function(String name) readSvg, {
  Set<String> frontOnly = const {},
}) {
  final listed = fileNames.toList();
  final files = listed.toSet();
  final problems = <SourceProblem>[];
  final weightsOfGlyph = <String, Set<Weight>>{};
  final filesOfDartName = <String, List<String>>{};
  final duotoneGlyphs = <String, String>{};

  for (final file in listed) {
    if (!_startsWithLetter.hasMatch(file)) {
      problems.add(SourceProblem(file, SourceRule.letterFirst));
    }
    final glyphFile = _GlyphFile.parse(file);
    if (glyphFile == null) {
      problems.add(SourceProblem(file, SourceRule.fileName));
      continue;
    }
    weightsOfGlyph.putIfAbsent(glyphFile.glyph, () => {}).add(glyphFile.weight);
    filesOfDartName
        .putIfAbsent('${glyphFile.dartName}/${glyphFile.weight.name}', () => [])
        .add(file);
    if (glyphFile.weight == Weight.duotone)
      duotoneGlyphs[file] = glyphFile.glyph;
    if (glyphFile.hasReservedName) {
      problems.add(SourceProblem(file, SourceRule.reservedWord));
    }
  }

  problems
    ..addAll(_missingWeights(weightsOfGlyph))
    ..addAll(_duplicateNames(filesOfDartName))
    ..addAll([for (final file in files) ..._svgProblems(file, readSvg(file))])
    ..addAll([
      for (final MapEntry(key: file, value: glyph) in duotoneGlyphs.entries)
        if (!frontOnly.contains(glyph) && !hasBackLayer(readSvg(file)))
          SourceProblem(file, SourceRule.noBackLayer),
    ]);

  return _distinctSorted(problems);
}

/// A file name read as `<kebab-name>-<weight>.svg`.
final class _GlyphFile {
  const _GlyphFile(this.glyph, this.weight);

  /// Reads [file], or returns null when it is outside the pattern.
  static _GlyphFile? parse(String file) {
    final match = _fileName.firstMatch(file);
    if (match == null) return null;
    // Both groups take part in every match of `_fileName`.
    return _GlyphFile(match.group(1)!, Weight.values.byName(match.group(2)!));
  }

  final String glyph;
  final Weight weight;

  String get dartName {
    final words = glyph.split('-');
    return words.first +
        words
            .skip(1)
            .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
            .join();
  }

  // One weight reports the name, so a reserved set is listed once.
  bool get hasReservedName =>
      weight == Weight.regular && _reserved.contains(dartName);
}

List<SourceProblem> _missingWeights(
  Map<String, Set<Weight>> weightsOfGlyph,
) => [
  for (final MapEntry(key: glyph, value: present) in weightsOfGlyph.entries)
    for (final weight in Weight.values)
      if (!present.contains(weight))
        SourceProblem('$glyph-${weight.name}.svg', SourceRule.missingWeight),
];

List<SourceProblem> _duplicateNames(
  Map<String, List<String>> filesOfDartName,
) => [
  for (final files in filesOfDartName.values)
    if (files.length > 1)
      for (final file in files.toSet())
        SourceProblem(file, SourceRule.duplicateName),
];

List<SourceProblem> _distinctSorted(List<SourceProblem> problems) {
  final byKey = {for (final p in problems) '${p.file}\n${p.rule}': p};
  final keys = byKey.keys.toList()..sort();
  return [for (final key in keys) ?byKey[key]];
}

List<SourceProblem> _svgProblems(String file, String svg) {
  final frame = svgFrame(svg);
  return [
    if (_colors(svg).length > 1) SourceProblem(file, SourceRule.multipleColors),
    if (frame == null || frame.width != frameSide || frame.height != frameSide)
      SourceProblem(file, SourceRule.frameSize),
  ];
}

/// The frame of the root tag of [svg]: the `viewBox` width and height when it
/// holds four numbers, else `width` and `height`, else null.
SvgFrame? svgFrame(String svg) {
  final tag = _rootTag.firstMatch(svg)?.group(0);
  if (tag == null) return null;
  final attributes = {
    for (final match in _attribute.allMatches(tag))
      match[1]!: match[2] ?? match[3] ?? '',
  };
  final viewBox = attributes['viewBox']
      ?.split(RegExp(r'[\s,]+'))
      .where((part) => part.isNotEmpty)
      .map(double.tryParse)
      .toList();
  if (viewBox != null && viewBox.length == 4 && !viewBox.contains(null)) {
    return SvgFrame(viewBox[2]!, viewBox[3]!);
  }
  final width = double.tryParse(attributes['width'] ?? '');
  final height = double.tryParse(attributes['height'] ?? '');
  if (width == null || height == null) return null;
  return SvgFrame(width, height);
}

/// The drawn size of an SVG.
final class SvgFrame {
  /// Creates a frame of [width] by [height].
  const SvgFrame(this.width, this.height);

  /// The frame width.
  final double width;

  /// The frame height.
  final double height;
}

/// The distinct `fill`, `stroke`, and gradient `stop-color` values of [svg],
/// `none` and `url(...)` paint references excluded; a gradient counts by its
/// stops.
Set<String> _colors(String svg) => {
  for (final match in _attributeColor.allMatches(svg))
    _normalize(match.group(1) ?? match.group(2) ?? ''),
  for (final match in _declarationColor.allMatches(svg))
    _normalize(match.group(1) ?? ''),
}..removeWhere((value) => value == 'none' || value.startsWith('url('));

String _normalize(String color) {
  final value = color.trim().toLowerCase();
  final short = _shortHex.firstMatch(value);
  if (short == null) return value;
  return '#${short[1]}${short[1]}${short[2]}${short[2]}${short[3]}${short[3]}';
}
