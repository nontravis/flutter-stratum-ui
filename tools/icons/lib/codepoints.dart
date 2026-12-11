/// The codepoint map of the icon generator: each glyph set keeps the codepoint
/// it first shipped at, shared by its six weights and the duotone back font.
library;

import 'dart:convert';
import 'dart:io';

/// The first codepoint of the Private Use Area, where the first glyph lands.
const firstCodepoint = 0xE000;

/// Returns [shipped] plus a free codepoint for each name of [sets] it lacks.
///
/// A set name is the kebab name shared by the six weights and the duotone back
/// font of a glyph. A new set takes the next codepoint above the highest
/// shipped one, in sorted name order. A shipped set missing from [sets] keeps its entry, so no later set
/// reuses its codepoint.
Map<String, int> assignCodepoints({
  required Map<String, int> shipped,
  required Iterable<String> sets,
}) {
  final result = {...shipped};
  var next = shipped.isEmpty
      ? firstCodepoint
      : shipped.values.reduce((a, b) => a > b ? a : b) + 1;
  final added = sets.toSet().difference(shipped.keys.toSet()).toList()..sort();
  for (final set in added) {
    result[set] = next++;
  }
  return result;
}

/// Returns the codepoint of the anchor glyph: one above the highest of
/// [codepoints], or [firstCodepoint] for an empty map.
///
/// No set holds it, so the map check and codepoint keeping never see it.
int anchorCodepoint(Map<String, int> codepoints) => codepoints.isEmpty
    ? firstCodepoint
    : codepoints.values.reduce((a, b) => a > b ? a : b) + 1;

/// The codepoint rules a shipped map must keep.
abstract final class CodepointRule {
  /// Two keys sit on one codepoint.
  static const shared = 'shared-codepoint';

  /// A codepoint lies below [firstCodepoint].
  static const belowPrivateUse = 'below-private-use';
}

/// One key of the shipped map that breaks a [CodepointRule].
final class CodepointProblem {
  /// Creates a problem of [rule] for [key] at [codepoint].
  const CodepointProblem(this.key, this.codepoint, this.rule);

  /// The set name that broke the rule.
  final String key;

  /// The codepoint the key holds.
  final int codepoint;

  /// The broken [CodepointRule].
  final String rule;

  @override
  String toString() =>
      '$key: 0x${codepoint.toRadixString(16).toUpperCase()} $rule';
}

/// Returns every key of [shipped] that shares a codepoint or lies below
/// [firstCodepoint], sorted by key then rule; empty means the map is sound.
List<CodepointProblem> checkCodepoints(Map<String, int> shipped) {
  final keysByCodepoint = <int, List<String>>{};
  for (final MapEntry(:key, :value) in shipped.entries) {
    (keysByCodepoint[value] ??= []).add(key);
  }
  final problems = <CodepointProblem>[
    for (final MapEntry(:key, :value) in shipped.entries) ...[
      if (value < firstCodepoint)
        CodepointProblem(key, value, CodepointRule.belowPrivateUse),
      if (keysByCodepoint[value]!.length > 1)
        CodepointProblem(key, value, CodepointRule.shared),
    ],
  ];
  return problems..sort((a, b) {
    final byKey = a.key.compareTo(b.key);
    return byKey != 0 ? byKey : a.rule.compareTo(b.rule);
  });
}

/// Reads the codepoint map of [file]; a missing file is an empty map.
Map<String, int> readCodepoints(File file) {
  if (!file.existsSync()) return {};
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return {
    for (final MapEntry(:key, :value) in json.entries) key: value! as int,
  };
}

/// Writes [codepoints] to [file] as one JSON object with sorted keys.
void writeCodepoints(File file, Map<String, int> codepoints) {
  final sorted = {
    for (final key in codepoints.keys.toList()..sort()) key: codepoints[key],
  };
  file.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(sorted)}\n',
  );
}
