import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/docs/accessibility_notes_doc_block.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/figma_link_doc_block.dart';
import '../kit/docs/usage_doc_block.dart';
import '../kit/preset.dart';
import '../shell/catalog_section.dart';
import 'flags_knobs.dart';
import 'flags_page.dart';
import 'icons_knobs.dart';

part 'flags.stories.g.dart';

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=56182-120549',
  ),
  usage: '''
StratumArtworkImage(StratumCircleFlags.thailand)

StratumArtworkImage(StratumRectangleFlags.thailand)''',
  dos: [],
  donts: [],
  accessibility: [
    'A flag draws silent unless you pass a semanticLabel; give it the name a '
        'screen reader reads.',
  ],
);

const meta = Meta(FlagsPage.new, argsType: FlagsKnobs.new);

/// The country flags page lists its docs without a prop table, and
/// holds its tile grid in place of the story set.
final componentMeta = ComponentMeta(
  name: 'Country flags',
  path: CatalogFolder.iconsAndLogos,
  docsBuilder: _flagsDocs,
);

List<DocBlock> _flagsDocs(List<DocBlock> _) => [
  const ComponentNameDocBlock(),
  FigmaLinkDocBlock(_docs.figma),
  const DartCommentDocBlock(),
  UsageDocBlock(_docs),
  AccessibilityNotesDocBlock(_docs.accessibility),
];

/// The one story of the page: the tile grid, restyled by the knobs.
final $Grid = _Story(
  args: _Args(size: presetKnob('size', iconSizePresets)),
  builder: (context, args) =>
      FlagsPage(shape: args.shape, size: args.size.build(context)),
);
