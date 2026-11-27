/// The names of the icon generator: the Dart name of each glyph and the font
/// family of each weight.
library;

import 'source_rules.dart';

/// Returns the Dart name of the glyph [kebab] in [weight].
///
/// The name is the lowerCamelCase of the kebab words, followed by `Light` or
/// `Fill` for those weights.
String dartName(String kebab, Weight weight) {
  final words = kebab.split('-');
  final regular =
      words.first +
      words
          .skip(1)
          .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
          .join();
  return switch (weight) {
    Weight.regular => regular,
    Weight.light => '${regular}Light',
    Weight.fill => '${regular}Fill',
  };
}

/// Returns the font family of [weight], such as `StratumIconsLight`.
String fontFamily(Weight weight) =>
    'StratumIcons${weight.name[0].toUpperCase()}${weight.name.substring(1)}';

/// Returns the names a rebuild removes, three per set, sets sorted.
///
/// A set of [shippedSets] missing from [sets] counts only while
/// [committedClass] still declares its regular constant, so a later rebuild
/// does not list it again.
List<String> removedNames({
  required Iterable<String> shippedSets,
  required Iterable<String> sets,
  required String committedClass,
}) {
  final kept = sets.toSet();
  final dropped = shippedSets.toSet().difference(kept).toList()..sort();
  return [
    for (final set in dropped)
      if (committedClass.contains(
        'static const IconData ${dartName(set, Weight.regular)} =',
      ))
        for (final weight in Weight.values) dartName(set, weight),
  ];
}

// A word starts after a lowercase letter or digit, or before the last capital
// of a capital run that a lowercase letter ends (`XSquare` splits into `X`
// and `Square`).
final _wordStart = RegExp(r'(?<=[a-z0-9])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])');

/// Returns the kebab name of the PascalCase Figma set [setName].
String kebabName(String setName) =>
    setName.split(_wordStart).map((word) => word.toLowerCase()).join('-');
