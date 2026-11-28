const _displayLabel = '─── Display ─────────────────';

/// The path of a catalog folder that lists its pages in a set order.
abstract final class CatalogFolder {
  /// The Display folder holding the icon, country flag, and payment pages.
  static const iconsAndLogos = '$_displayLabel/Icons & Logos';
}

/// One top-level section of the catalog tree, in the fixed display order
/// Foundation to Overlay.
///
/// The seven Figma-category sections carry a Figma-style separator label,
/// padded with dashes to one length so their trailing rules end near one edge.
enum CatalogSection {
  foundation('Foundation'),
  layout('Layout'),
  utility('Utility'),
  control('─── Control ─────────────────'),
  disclosure('─── Disclosure ──────────────'),
  display(_displayLabel),
  feedback('─── Feedback ────────────────'),
  form('─── Form ────────────────────'),
  navigation('─── Navigation ──────────────'),
  overlay('─── Overlay ─────────────────');

  const CatalogSection(this.label);

  /// The section's tree-folder name, equal to the first path segment every
  /// page under it carries.
  final String label;

  /// The section whose [label] equals [segment], or null when the segment is
  /// no section label.
  static CatalogSection? fromLabel(String segment) {
    for (final section in values) {
      if (section.label == segment) return section;
    }
    return null;
  }
}
