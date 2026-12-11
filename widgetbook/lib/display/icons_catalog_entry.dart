import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

/// The six weights of a glyph set.
enum IconWeight {
  /// The thin weight, held by `PhosphorIconsThin`.
  thin('PhosphorIconsThin'),

  /// The light weight, held by `PhosphorIconsLight`.
  light('PhosphorIconsLight'),

  /// The regular weight, held by `PhosphorIconsRegular`.
  regular('PhosphorIconsRegular'),

  /// The bold weight, held by `PhosphorIconsBold`.
  bold('PhosphorIconsBold'),

  /// The fill weight, held by `PhosphorIconsFill`.
  fill('PhosphorIconsFill'),

  /// The duotone weight, held by `PhosphorIconsDuotone`.
  duotone('PhosphorIconsDuotone');

  const IconWeight(this.holder);

  /// The class that holds the glyph of a set in this weight.
  final String holder;
}

/// One glyph set of the icon set, with its name, keywords, and six glyphs.
class IconsCatalogEntry {
  /// Creates the entry of one glyph set.
  const IconsCatalogEntry({
    required this.kebabName,
    required this.dartName,
    required this.keywords,
    required this.thin,
    required this.light,
    required this.regular,
    required this.bold,
    required this.fill,
    required this.duotone,
  });

  /// The kebab-case name of the set, as in its Figma file names.
  final String kebabName;

  /// The member name of the set on each `PhosphorIcons<Weight>` holder.
  final String dartName;

  /// The Figma keywords of the set.
  final List<String> keywords;

  /// The thin weight glyph.
  final IconData thin;

  /// The light weight glyph.
  final IconData light;

  /// The regular weight glyph.
  final IconData regular;

  /// The bold weight glyph.
  final IconData bold;

  /// The fill weight glyph.
  final IconData fill;

  /// The duotone weight glyph, a back and a front layer.
  final PhosphorDuotoneIconData duotone;

  /// Returns the glyph of a mono [weight].
  ///
  /// Throws an [ArgumentError] for [IconWeight.duotone], which has two layers:
  /// read [duotone] for it.
  IconData glyph(IconWeight weight) => switch (weight) {
    IconWeight.thin => thin,
    IconWeight.light => light,
    IconWeight.regular => regular,
    IconWeight.bold => bold,
    IconWeight.fill => fill,
    IconWeight.duotone => throw ArgumentError.value(
      weight,
      'weight',
      'A duotone glyph has two layers; read duotone.',
    ),
  };
}
