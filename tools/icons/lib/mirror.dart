/// The mirror list of the icon generator: the glyph sets that flip under
/// right-to-left text.
library;

import 'dart:io';

/// Reads the set names of [file], one per line; names are trimmed and blank
/// lines are skipped.
Set<String> readMirror(File file) => {
  for (final line in file.readAsLinesSync())
    if (line.trim().isNotEmpty) line.trim(),
};

/// Returns each name of [mirror] that matches no glyph set of [sets], sorted.
List<String> unknownMirrorNames(Set<String> mirror, Iterable<String> sets) =>
    mirror.difference(sets.toSet()).toList()..sort();
