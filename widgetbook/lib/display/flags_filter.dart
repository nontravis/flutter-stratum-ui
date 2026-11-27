import 'artwork_catalog_entry.dart';

/// Returns the entries of [all] whose Thai name, English name, or code holds
/// [text], whatever the case.
///
/// Both names match under every locale. Empty text, or only spaces, keeps
/// every entry.
List<T> filterArtwork<T extends ArtworkCatalogEntry>(List<T> all, String text) {
  final needle = text.trim().toLowerCase();
  if (needle.isEmpty) return all;
  return [
    for (final entry in all)
      if (_holds(entry, needle)) entry,
  ];
}

bool _holds(ArtworkCatalogEntry entry, String needle) =>
    entry.names.thaiName.toLowerCase().contains(needle) ||
    entry.names.englishName.toLowerCase().contains(needle) ||
    (entry.code?.toLowerCase().contains(needle) ?? false);
