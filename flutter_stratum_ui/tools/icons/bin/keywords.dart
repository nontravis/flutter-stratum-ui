/// Writes `keywords.json` from a Figma read of the Icons & Logos page.
///
/// Usage: `dart run bin/keywords.dart <read dir>`, from `tools/icons`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:stratum_icons_tool/names.dart';

// The key of the weight property that marks a mono glyph set.
const _weightProperty = '\u{1F3CB}\u{FE0F} weight';

/// Reads the keywords of every glyph set under [dir].
///
/// A glyph set is a unit file of level `set` whose properties hold the weight
/// property; its keywords are its description, its lines joined with one
/// space, split on `, `. Returns the
/// keywords by kebab set name, an empty list for a set with no description.
Map<String, List<String>> readKeywords(Directory dir) {
  final result = <String, List<String>>{};
  for (final file in dir.listSync().whereType<File>()) {
    final path = file.path;
    if (!path.endsWith('.json') || path.endsWith('.ids.json')) continue;
    final unit = jsonDecode(file.readAsStringSync());
    if (unit is! Map<String, Object?> || unit['level'] != 'set') continue;
    final properties = unit['properties'];
    if (properties is! Map<String, Object?> ||
        !properties.containsKey(_weightProperty)) {
      continue;
    }
    final description = unit['description'];
    result[kebabName(unit['name']! as String)] = [
      if (description is String)
        for (final word
            in description.replaceAll(RegExp(r'\s*[\r\n]\s*'), ' ').split(', '))
          if (word.trim().isNotEmpty) word.trim(),
    ];
  }
  return result;
}

/// Writes [keywords] to [file] as one JSON object with sorted keys.
void writeKeywords(File file, Map<String, List<String>> keywords) {
  final sorted = {
    for (final key in keywords.keys.toList()..sort()) key: keywords[key],
  };
  file.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(sorted)}\n',
  );
}

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run bin/keywords.dart <read dir>');
    exit(64);
  }
  final keywords = readKeywords(Directory(args.single));
  final out = File.fromUri(Platform.script.resolve('../keywords.json'));
  writeKeywords(out, keywords);
  stdout.writeln('Wrote ${keywords.length} sets to ${out.path}.');
}
