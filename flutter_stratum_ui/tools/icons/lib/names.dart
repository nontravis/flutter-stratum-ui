/// The names of the icon generator: the Dart name of each glyph, the holder
/// class and the font family of each weight.
library;

import 'source_rules.dart';

/// The font family of the duotone back layer.
const duotoneBackFamily = 'PhosphorDuotoneBack';

/// The type of a duotone constant: the back and front `IconData` of one set.
const duotoneTypeName = 'PhosphorDuotoneIconData';

/// Returns the Dart name of the glyph set [kebab]: its lowerCamelCase words,
/// the same in every weight.
String dartName(String kebab) {
  final words = kebab.split('-');
  return words.first +
      words
          .skip(1)
          .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
          .join();
}

String _capitalized(Weight weight) =>
    '${weight.name[0].toUpperCase()}${weight.name.substring(1)}';

/// Returns the holder class of [weight], such as `PhosphorIconsLight`.
String holderName(Weight weight) => 'PhosphorIcons${_capitalized(weight)}';

/// Returns the font family of [weight], such as `PhosphorLight`.
String fontFamily(Weight weight) => 'Phosphor${_capitalized(weight)}';

/// Returns the names a rebuild removes, six per set, sets sorted.
///
/// A set of [shippedSets] missing from [sets] counts while any text of
/// [committedClasses] still declares its constant, so a later rebuild does not
/// list it again. The old regular constant and the new one share that line.
List<String> removedNames({
  required Iterable<String> shippedSets,
  required Iterable<String> sets,
  required List<String> committedClasses,
}) {
  final kept = sets.toSet();
  final dropped = shippedSets.toSet().difference(kept).toList()..sort();
  return [
    for (final set in dropped)
      if (committedClasses.any(
        (text) => text.contains('static const IconData ${dartName(set)} ='),
      ))
        for (final weight in Weight.values)
          '${holderName(weight)}.${dartName(set)}',
  ];
}

// A word starts after a lowercase letter or digit, or before the last capital
// of a capital run that a lowercase letter ends (`XSquare` splits into `X`
// and `Square`).
final _wordStart = RegExp(r'(?<=[a-z0-9])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])');

/// Returns the kebab name of the PascalCase Figma set [setName].
String kebabName(String setName) =>
    setName.split(_wordStart).map((word) => word.toLowerCase()).join('-');
