import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';

/// The hand-written docs of one component page.
final class CatalogDocs {
  const CatalogDocs({
    required this.figma,
    required this.usage,
    required this.dos,
    required this.donts,
    required this.accessibility,
  });

  /// The component's Figma page, or null exactly when it has no Figma node.
  final Uri? figma;

  /// The page's usage examples, in the order the Usage section lists them.
  final List<CatalogUsage> usage;

  final List<String> dos;
  final List<String> donts;

  /// One line per accessibility note.
  final List<String> accessibility;
}
