import 'icons_catalog_entry.dart';

/// Returns the sets of [all] whose names or Figma keywords hold [text],
/// whatever the case.
///
/// Both names of a set match, the kebab-case name of Figma and the Dart
/// member name. Empty text, or only spaces, keeps every set.
List<IconsCatalogEntry> filterIcons(List<IconsCatalogEntry> all, String text) {
  final needle = text.trim().toLowerCase();
  if (needle.isEmpty) return all;
  return [
    for (final entry in all)
      if (_holds(entry, needle)) entry,
  ];
}

bool _holds(IconsCatalogEntry entry, String needle) =>
    entry.kebabName.toLowerCase().contains(needle) ||
    entry.dartName.toLowerCase().contains(needle) ||
    entry.keywords.any((word) => word.toLowerCase().contains(needle));
