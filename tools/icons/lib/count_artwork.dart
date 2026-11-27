/// Counts the artwork of each set in compiled output, to inspect what a release
/// build ships.
library;

import 'dart:io';

import 'package:stratum_icons_tool/artwork_rules.dart';

const _fileOfSet = {
  ArtworkSet.circle: 'stratum_circle_flags.g.dart',
  ArtworkSet.rectangle: 'stratum_rectangle_flags.g.dart',
  ArtworkSet.bank: 'stratum_bank_logos.g.dart',
};

final _dataLine = RegExp(r"^\s*data: '([^']*)',$", multiLine: true);
final _declaration = RegExp(
  r'^\s*static const StratumArtwork \w+ = ',
  multiLine: true,
);

/// Returns, per set, how many distinct texts of its [dataMarkers] appear in
/// [compiledJs].
///
/// A marker is one constant's base64 data text; the compiler prints a constant
/// that survives tree shaking with that text, and drops the others. Constants
/// that share a text are one marker, since the compiler prints the text once.
Map<ArtworkSet, int> countArtwork({
  required String compiledJs,
  required Map<ArtworkSet, List<String>> dataMarkers,
}) => {
  for (final MapEntry(:key, :value) in dataMarkers.entries)
    key: value.toSet().where(compiledJs.contains).length,
};

/// Reads each set's constants from its generated file in [generated] and
/// returns the distinct `data: ` texts of each, in file order.
///
/// Throws a [FormatException] naming the file when it yields fewer markers
/// than it holds `static const StratumArtwork` declarations, or none: a count
/// of 0 would then pass a check that no artwork ships.
Map<ArtworkSet, List<String>> readDataMarkers(Directory generated) => {
  for (final MapEntry(:key, :value) in _fileOfSet.entries)
    key: _readFile(File('${generated.path}/$value')),
};

List<String> _readFile(File file) {
  final text = file.readAsStringSync();
  final markers = [
    for (final match in _dataLine.allMatches(text)) match.group(1)!,
  ];
  final declarations = _declaration.allMatches(text).length;
  if (markers.isEmpty || markers.length < declarations) {
    throw FormatException(
      '${file.path} holds ${markers.length} data lines for $declarations '
      'StratumArtwork declarations; the generated shape changed.',
    );
  }
  return markers.toSet().toList();
}
