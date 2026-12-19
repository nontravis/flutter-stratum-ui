import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_bank_logos.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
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
import 'icons_knobs.dart';
import 'payment_knobs.dart';
import 'payment_page.dart';

part 'payment.stories.g.dart';
part 'payment.stories.usage.g.dart';

@UsageExample.show()
Widget _bankLogo(BuildContext context) =>
    StratumArtworkImage(StratumBankLogos.bualuang);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3339-31592',
  ),
  usage: _$usage,
  dos: [],
  donts: [],
  accessibility: [
    'A bank logo draws silent unless you pass a semanticLabel; give it the '
        'name a screen reader reads.',
  ],
);

const meta = Meta(PaymentPage.new, argsType: PaymentKnobs.new);

/// The payment page lists its docs without a prop table, and holds its tile
/// grid in place of the story set.
final componentMeta = ComponentMeta(
  name: 'Payment',
  path: CatalogFolder.iconsAndLogos,
  docsBuilder: _paymentDocs,
);

List<DocBlock> _paymentDocs(List<DocBlock> _) => [
  const ComponentNameDocBlock(),
  FigmaLinkDocBlock(_docs.figma),
  const DartCommentDocBlock(),
  UsageDocBlock(_docs),
  AccessibilityNotesDocBlock(_docs.accessibility),
];

/// The one story of the page: the tile grid, restyled by the size knob.
final $Grid = _Story(
  args: _Args(size: presetKnob('size', iconSizePresets)),
  builder: (context, args) => PaymentPage(size: args.size.build(context)),
);
