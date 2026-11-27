import 'package:flutter/widgets.dart';

/// The three weights of a glyph set.
enum IconWeight {
  /// The regular weight, named by the set name alone.
  regular(''),

  /// The light weight, named by the set name followed by `Light`.
  light('Light'),

  /// The fill weight, named by the set name followed by `Fill`.
  fill('Fill');

  const IconWeight(this.suffix);

  /// The text a weight adds to the regular Dart name of a set.
  final String suffix;
}

/// One glyph set of the icon set, with its name, keywords, and three glyphs.
class IconsCatalogEntry {
  /// Creates the entry of one glyph set.
  const IconsCatalogEntry({
    required this.kebabName,
    required this.dartName,
    required this.keywords,
    required this.regular,
    required this.light,
    required this.fill,
  });

  /// The kebab-case name of the set, as in its Figma file names.
  final String kebabName;

  /// The `StratumIcons` member name of the regular weight.
  final String dartName;

  /// The Figma keywords of the set.
  final List<String> keywords;

  /// The regular weight glyph.
  final IconData regular;

  /// The light weight glyph.
  final IconData light;

  /// The fill weight glyph.
  final IconData fill;

  /// Returns the glyph of [weight].
  IconData glyph(IconWeight weight) => switch (weight) {
    IconWeight.regular => regular,
    IconWeight.light => light,
    IconWeight.fill => fill,
  };
}
