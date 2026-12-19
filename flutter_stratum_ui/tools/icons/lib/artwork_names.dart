/// The Thai and English names of the flags and banks, read from `names.json`.
library;

import 'dart:convert';
import 'dart:io';

/// The names of `names.json`, keyed by kebab name.
final class ArtworkNames {
  const ArtworkNames._(this._entries);

  /// Reads [file]; a missing file reads as empty.
  static ArtworkNames read(File file) {
    if (!file.existsSync()) return const ArtworkNames._({});
    return ArtworkNames.fromJson(
      jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
    );
  }

  /// Reads the decoded `names.json` [json]: `{"<kebab-name>": {"th", "en"}}`.
  ///
  /// A name missing its `th` or `en` key reads as an empty string.
  factory ArtworkNames.fromJson(Map<String, Object?> json) => ArtworkNames._({
    for (final MapEntry(:key, :value) in json.entries)
      key: _read(value as Map<String, Object?>),
  });

  static ({String th, String en}) _read(Map<String, Object?> entry) =>
      (th: entry['th'] as String? ?? '', en: entry['en'] as String? ?? '');

  final Map<String, ({String th, String en})> _entries;

  /// The Thai and English name of [name], or null when it has no entry.
  ({String th, String en})? of(String name) => _entries[name];
}

/// Merges the CLDR territory names with the hand-written names.
///
/// [flagCodes] maps a flag name to its region code and never holds a bank, so a
/// bank code never meets a CLDR region code. [cldrTh] and [cldrEn] map a region
/// code to its name. A CLDR name wins; a [byHand] name fills only the language
/// CLDR lacks. Every [byHand] name outside [flagCodes] is a bank and is kept.
/// A flag with no name in either source is left out.
Map<String, ({String th, String en})> mergeNames({
  required Map<String, String> flagCodes,
  required Map<String, String> cldrTh,
  required Map<String, String> cldrEn,
  required Map<String, ({String th, String en})> byHand,
}) {
  final merged = <String, ({String th, String en})>{};
  for (final MapEntry(key: name, value: code) in flagCodes.entries) {
    final th = cldrTh[code] ?? byHand[name]?.th;
    final en = cldrEn[code] ?? byHand[name]?.en;
    if (th != null && en != null) merged[name] = (th: th, en: en);
  }
  for (final MapEntry(key: name, value: names) in byHand.entries) {
    if (!flagCodes.containsKey(name)) merged[name] = names;
  }
  return merged;
}
