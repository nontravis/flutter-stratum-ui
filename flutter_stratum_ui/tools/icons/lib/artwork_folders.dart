/// Lists the files of the three artwork set folders.
library;

import 'dart:io';

import 'artwork_rules.dart';

/// The `.svg` file names of each set folder under [dir], sorted, and a problem
/// line for each set folder that does not exist (its file list is empty).
({Map<ArtworkSet, List<String>> files, List<String> problems}) readArtworkFiles(
  String dir,
) {
  final files = <ArtworkSet, List<String>>{};
  final problems = <String>[];
  for (final set in ArtworkSet.values) {
    final folder = Directory('$dir/${set.name}');
    if (!folder.existsSync()) {
      files[set] = [];
      problems.add('artwork/${set.name}: folder missing');
      continue;
    }
    files[set] = [
      for (final file in folder.listSync())
        if (file is File && file.path.endsWith('.svg'))
          file.uri.pathSegments.last,
    ]..sort();
  }
  return (files: files, problems: problems);
}
