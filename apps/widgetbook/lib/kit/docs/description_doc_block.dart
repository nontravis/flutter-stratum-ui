import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/markdown_text.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// Shows `Component.docComment` as markdown.
class DescriptionDocBlock extends DocBlock {
  const DescriptionDocBlock({super.key});

  /// What the block shows for a component with no dartdoc.
  static const fallback = 'No documentation available.';

  @override
  Widget build(BuildContext context) {
    final comment = WidgetbookState.of(context).component!.docComment;
    return MarkdownText(
      comment == null ? fallback : markdownFromDartdoc(comment),
    );
  }
}
