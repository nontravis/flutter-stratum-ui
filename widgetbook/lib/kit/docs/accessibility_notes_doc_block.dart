import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/markdown_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/section_heading.dart';
import 'package:stratum_ui_widgetbook/kit/docs/toolbar_locale.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// Lists the component's accessibility notes under a heading.
class AccessibilityNotesDocBlock extends DocBlock {
  const AccessibilityNotesDocBlock(this.notes, {super.key});

  /// One line per note.
  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          CatalogText.accessibility.resolve(toolbarLocale(context)),
        ),
        for (final note in notes) MarkdownText(note),
      ],
    );
  }
}
