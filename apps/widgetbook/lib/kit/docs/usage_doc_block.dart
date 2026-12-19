import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/section_heading.dart';
import 'package:stratum_ui_widgetbook/kit/docs/toolbar_locale.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// The gap between two usage examples.
const _boxGap = 8.0;

/// Lists the page's usage examples under a heading.
class UsageDocBlock extends DocBlock {
  const UsageDocBlock(this.docs, {super.key});

  final CatalogDocs docs;

  @override
  Widget build(BuildContext context) {
    if (docs.usage.isEmpty) return const SizedBox.shrink();
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(CatalogText.usage.resolve(toolbarLocale(context))),
        ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: _boxGap,
          children: [
            for (final (index, usage) in docs.usage.indexed)
              UsageBox(usage, number: docs.usage.length > 1 ? index + 1 : null),
          ],
        ),
      ],
    );
  }
}
