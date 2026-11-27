/// The path of a catalog folder that lists its pages in a set order.
abstract final class CatalogFolder {
  /// The Display folder holding the icon, country flag, and payment pages.
  static const iconsAndLogos = 'Display/Icons & Logos';
}

/// One top-level section of the catalog tree, in the fixed display order
/// Foundation to Overlay.
enum CatalogSection {
  foundation('Foundation'),
  layout('Layout'),
  utility('Utility'),
  control('Control'),
  disclosure('Disclosure'),
  display('Display'),
  feedback('Feedback'),
  form('Form'),
  navigation('Navigation'),
  overlay('Overlay');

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
