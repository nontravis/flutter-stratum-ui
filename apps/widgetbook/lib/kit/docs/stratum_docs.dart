import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// Returns the docs node of a component page, its blocks in a fixed order.
///
/// A section with nothing to show gets no block: Widgetbook spaces every
/// block of the page 16 px apart, even one that draws nothing, so a hidden
/// block would push the next heading further down than the others.
///
/// Pass the page's Playground args as [args].
DocsBuilderFunction stratumDocs(
  CatalogDocs docs, {
  List<Arg<dynamic>> args = const [],
}) =>
    (_) => [
      const ComponentNameDocBlock(),
      FigmaLinkDocBlock(docs.figma),
      const DescriptionDocBlock(),
      if (docs.usage.isNotEmpty) UsageDocBlock(docs),
      if (docs.dos.isNotEmpty || docs.donts.isNotEmpty)
        DoDontDocBlock(dos: docs.dos, donts: docs.donts),
      if (docs.accessibility.isNotEmpty)
        AccessibilityNotesDocBlock(docs.accessibility),
      if (args.isNotEmpty) PropsDocBlock(args: args),
    ];
