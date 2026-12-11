import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/docs/accessibility_notes_doc_block.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/figma_link_doc_block.dart';
import '../kit/docs/usage_doc_block.dart';
import '../kit/docs/usage_example.dart';
import '../kit/preset.dart';
import '../shell/catalog_section.dart';
import 'icons_catalog_entry.dart';
import 'icons_knobs.dart';
import 'icons_page.dart';

part 'icons.stories.g.dart';
part 'icons.stories.usage.g.dart';

@UsageExample.show()
Widget _regular(BuildContext context) => Icon(PhosphorIconsRegular.addressBook);

@UsageExample.show()
Widget _fill(BuildContext context) => Icon(PhosphorIconsFill.addressBook);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=884-195',
  ),
  usage: _$usage,
  dos: [],
  donts: [],
  accessibility: [
    'A glyph carries no label of its own; give the control that holds it a '
        'name a screen reader reads.',
  ],
);

const meta = Meta(IconsPage.new, argsType: IconsKnobs.new);

/// The Icons page lists its docs without a prop table, and holds its glyph
/// grid in place of the story set.
final componentMeta = ComponentMeta(
  name: 'Icons',
  path: CatalogFolder.iconsAndLogos,
  docsBuilder: _iconsDocs,
);

List<DocBlock> _iconsDocs(List<DocBlock> _) => [
  const ComponentNameDocBlock(),
  FigmaLinkDocBlock(_docs.figma),
  const DartCommentDocBlock(),
  UsageDocBlock(_docs),
  AccessibilityNotesDocBlock(_docs.accessibility),
];

/// The one story of the page: the glyph grid, restyled by the knobs.
final $Grid = _Story(
  args: _Args(
    size: presetKnob('size', iconSizePresets),
    color: presetKnob('color', iconColorPresets),
  ),
  builder: (context, args) => IconsPage(
    weight: args.weight,
    size: args.size.build(context),
    color: args.color.build(context),
  ),
);
