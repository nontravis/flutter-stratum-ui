/// The shipped flag and bank names: which names a rebuild must keep, and the
/// `shipped.json` file that records them.
library;

import 'dart:convert';
import 'dart:io';

import 'artwork_emit.dart';
import 'artwork_rules.dart';
import 'names.dart';
import 'source_rules.dart';

/// Returns the names a rebuild removes as `<Class>.<name>` lines.
///
/// [shipped] and [built] map each set to its kebab names. Sets sort in
/// [ArtworkSet] order, names within a set alphabetically. A name added by the
/// rebuild, or a name whose art changed, is not removed.
List<String> removedArtworkNames({
  required Map<ArtworkSet, Set<String>> shipped,
  required Map<ArtworkSet, Set<String>> built,
}) {
  final removed = <String>[];
  for (final set in ArtworkSet.values) {
    final gone =
        (shipped[set] ?? const <String>{})
            .difference(built[set] ?? const <String>{})
            .toList()
          ..sort();
    for (final name in gone) {
      removed.add('${artworkClassName(set)}.${dartName(name, Weight.regular)}');
    }
  }
  return removed;
}

/// Reads [file], `{"circle": [...], "rectangle": [...], "bank": [...]}`; a
/// missing file reads as nothing shipped.
Map<ArtworkSet, Set<String>> readShippedArtwork(File file) {
  if (!file.existsSync()) return {};
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return {
    for (final set in ArtworkSet.values)
      if (json[set.name] case final List<Object?> names)
        set: names.cast<String>().toSet(),
  };
}

/// Writes [shipped] to [file], each set's names sorted.
void writeShippedArtwork(File file, Map<ArtworkSet, Set<String>> shipped) {
  final json = {
    for (final set in ArtworkSet.values)
      set.name: (shipped[set] ?? const <String>{}).toList()..sort(),
  };
  file.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(json)}\n',
  );
}
