/// The source rules of the flag and bank artwork: the checks every exported
/// circle, rectangle, and bank file passes before any set is built.
library;

import 'dart:convert';
import 'dart:io';

import 'artwork_names.dart';
import 'source_rules.dart';

/// The three artwork sets, each a folder of `<kebab-name>.svg` files.
enum ArtworkSet {
  /// The circle flags.
  circle,

  /// The rectangle flags.
  rectangle,

  /// The Thai bank logos.
  bank,
}

/// The code of each flag and bank, read from `codes.json`.
final class ArtworkCodes {
  const ArtworkCodes._(this._flags, this._banks, this._codeless);

  /// Reads [file], which must exist.
  static ArtworkCodes read(File file) => ArtworkCodes.fromJson(
    jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
  );

  /// Reads the decoded `codes.json` [json]:
  /// `{"flags": {name: code}, "banks": {name: code}, "codeless": [name]}`.
  factory ArtworkCodes.fromJson(Map<String, Object?> json) => ArtworkCodes._(
    (json['flags'] as Map<String, Object?>? ?? {}).keys.toSet(),
    (json['banks'] as Map<String, Object?>? ?? {}).keys.toSet(),
    (json['codeless'] as List<Object?>? ?? []).cast<String>().toSet(),
  );

  final Set<String> _flags;
  final Set<String> _banks;
  final Set<String> _codeless;

  /// Whether [name] has a code in [set], or is on the code-less list.
  bool knows(ArtworkSet set, String name) =>
      _codeless.contains(name) ||
      switch (set) {
        ArtworkSet.circle || ArtworkSet.rectangle => _flags.contains(name),
        ArtworkSet.bank => _banks.contains(name),
      };
}

final _imageElement = RegExp(r'<image\b', caseSensitive: false);
final _embeddedImage = RegExp('data:image/', caseSensitive: false);

/// Checks every artwork file of [files] against every source rule in one pass.
///
/// [files] holds the file names of each set; [readSvg] returns the text of one
/// file. A problem names its file as `<set>/<file>`. Returns every problem of
/// the run, sorted by file then rule; an empty list means the export is clean.
List<SourceProblem> checkArtworkSources({
  required Map<ArtworkSet, List<String>> files,
  required String Function(ArtworkSet set, String file) readSvg,
  required ArtworkCodes codes,
  required ArtworkNames names,
}) {
  final problems = <SourceProblem>[];
  for (final MapEntry(key: set, value: setFiles) in files.entries) {
    for (final file in setFiles) {
      final label = '${set.name}/$file';
      final name = _stem(file);
      final svg = readSvg(set, file);
      if (!_hasSquareFrame(svg)) {
        problems.add(SourceProblem(label, SourceRule.frameSize));
      }
      if (_isRaster(svg)) {
        problems.add(SourceProblem(label, SourceRule.rasterImage));
      }
      if (!codes.knows(set, name)) {
        problems.add(SourceProblem(label, SourceRule.unknownCode));
      }
      if (!_isNamed(names.of(name))) {
        problems.add(SourceProblem(label, SourceRule.missingName));
      }
    }
  }
  problems.addAll(_oneShapeProblems(files));
  return _distinctSorted(problems);
}

String _stem(String file) =>
    file.endsWith('.svg') ? file.substring(0, file.length - 4) : file;

bool _hasSquareFrame(String svg) {
  final frame = svgFrame(svg);
  return frame != null && frame.width == frameSide && frame.height == frameSide;
}

bool _isRaster(String svg) =>
    _imageElement.hasMatch(svg) || _embeddedImage.hasMatch(svg);

bool _isNamed(({String th, String en})? name) =>
    name != null && name.th.isNotEmpty && name.en.isNotEmpty;

List<SourceProblem> _oneShapeProblems(Map<ArtworkSet, List<String>> files) {
  final circle = files[ArtworkSet.circle] ?? const [];
  final rectangle = files[ArtworkSet.rectangle] ?? const [];
  return [
    for (final file in circle)
      if (!rectangle.contains(file))
        SourceProblem('${ArtworkSet.circle.name}/$file', SourceRule.oneShape),
    for (final file in rectangle)
      if (!circle.contains(file))
        SourceProblem(
          '${ArtworkSet.rectangle.name}/$file',
          SourceRule.oneShape,
        ),
  ];
}

List<SourceProblem> _distinctSorted(List<SourceProblem> problems) {
  final byKey = {for (final p in problems) '${p.file}\n${p.rule}': p};
  final keys = byKey.keys.toList()..sort();
  return [for (final key in keys) byKey[key]!];
}
