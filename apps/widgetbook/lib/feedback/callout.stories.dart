import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_callout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'callout_knobs.dart';
import 'message_knobs.dart';
import 'callout_figma_examples.dart';

part 'callout.stories.g.dart';
part 'callout.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCallout(
  title: 'Fees change on 1 March',
  description: 'Transfers to other banks cost ฿10 from that date.',
  link: StratumLinkText(text: 'Read the policy', onPressed: () {}),
  primaryButton: StratumButton(label: 'Got it', onPressed: () {}),
);

@UsageExample.show()
Widget _closable(BuildContext context) => StratumCallout(
  accent: StratumFeedbackAccent.medium,
  description: 'Prices on this page include VAT.',
  onClose: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55936-96509',
  ),
  usage: _$usage,
  dos: [
    'Use it for context the reader must take in before going on, such as a '
        'policy change.',
    'State the condition in the title in one short sentence and explain it '
        'in one or two in the description.',
    'Label each action with one to three words that start with a verb, '
        'such as "Got it".',
  ],
  donts: [
    'Report a status or the result of an event; use the alert.',
    'Use it for a message that fits one line with no body text; use the '
        'inline callout.',
    'Stack several callouts on one page; combine them or show the most '
        'important.',
  ],
  accessibility: [
    'A screen reader reads the title, then the description as one group; '
        'the icon is decorative and the callout is not announced.',
    'Tab reaches the primary action, the secondary action, the link, then '
        'the close button, in that order.',
    'The title and description wrap at any text scale, and the callout '
        'grows taller to hold them.',
    'After `onClose`, focus has already moved to the next control outside '
        'the callout.',
  ],
);

const meta = Meta(StratumCallout.new, argsType: CalloutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Callout',
  path: CatalogFolder.callout,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _customStyles = <Preset<StratumCalloutCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumCalloutCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      textColor: context.theme.color.text.color.brand,
      iconColor: context.theme.color.icon.color.brand,
    ),
  ),
  Preset(
    'Primary text',
    (context) => StratumCalloutCustomStyle(
      textColor: context.theme.color.text.defaults.primary,
    ),
  ),
];

/// `None` keeps the info glyph, then a heart drawn at the icon's size.
final _icons = <Preset<Widget>>[
  const Preset.none(),
  Preset('Heart', (context) => const Icon(PhosphorIconsRegular.heart)),
];

/// A fresh set of knobs: one per constructor param, in constructor order,
/// then the helper knob.
CalloutKnobsArgs _knobs() => CalloutKnobsArgs(
  description: requiredPresetKnob('description', messageDescriptions),
  title: presetKnob('title', messageTitles),
  closeLabel: presetKnob('closeLabel', messageCloseLabels),
  icon: presetKnob('icon', _icons),
  primaryButton: presetKnob('primaryButton', messagePrimaryButtons),
  secondaryButton: presetKnob('secondaryButton', messageSecondaryButtons),
  link: presetKnob('link', messageLinkTexts),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: messageSizes),
  customWidth: presetKnob('customWidth', messageCustomWidths),
  customHeight: presetKnob('customHeight', messageCustomHeights),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CalloutKnobsArgs _fixedKnobs() => CalloutKnobsArgs.fixed(
  description: messageDescriptions.first,
  title: messageTitles.first,
  closeLabel: messageCloseLabels.first,
  icon: _icons.first,
  primaryButton: messagePrimaryButtons.first,
  secondaryButton: messageSecondaryButtons.first,
  link: messageLinkTexts.first,
  customWidth: messageCustomWidths.first,
  customHeight: messageCustomHeights.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCallout _frameChild(BuildContext context, CalloutKnobsArgs args) =>
    const StratumCallout(description: 'Fees change');

/// A callout with the texts the stories share.
StratumCallout _callout(
  BuildContext context, {
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize? size,
  bool showIcon = true,
  bool title = true,
  SampleText description = SampleTexts.message,
  bool primary = false,
  bool secondary = false,
  bool link = false,
  bool closable = false,
}) => StratumCallout(
  title: title ? SampleTexts.title.of(context) : null,
  description: description.of(context),
  showIcon: showIcon,
  primaryButton: primary
      ? quietButton(MessageTexts.viewDetails, context)
      : null,
  secondaryButton: secondary
      ? quietButton(MessageTexts.dismiss, context)
      : null,
  link: link ? quietLinkText(MessageTexts.learnMore, context) : null,
  accent: accent,
  size: size,
  onClose: closable ? () {} : null,
);

/// A message with every part on and the default texts of the Figma frame;
/// each flag turns one part off.
StratumCallout _figmaCallout(
  BuildContext context, {
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize? size,
  bool showIcon = true,
  bool title = true,
  bool primary = true,
  bool secondary = true,
  bool link = true,
  bool closable = true,
}) => StratumCallout(
  title: title ? blockFigmaText.title.of(context) : null,
  description: blockFigmaText.description.of(context),
  showIcon: showIcon,
  primaryButton: primary
      ? quietButton(MessageTexts.viewDetails, context)
      : null,
  secondaryButton: secondary
      ? quietButton(MessageTexts.dismiss, context)
      : null,
  link: link ? quietLinkText(MessageTexts.learnMore, context) : null,
  accent: accent,
  size: size,
  onClose: closable ? () {} : null,
);

/// The callout of the Accessibility scenarios: a short message with the link,
/// the action, and the close button, so it fits a stage at 200% text.
Widget _full(BuildContext context) => _callout(
  context,
  description: MessageTexts.short,
  primary: true,
  link: true,
  closable: true,
);

/// The width of the Figma message frame, which each cell draws at.
const _figmaFrameWidth = 560.0;

VariantCell _cell(String caption, Widget callout) => VariantCell(
  caption: caption,
  child: SizedBox(width: _figmaFrameWidth, child: callout),
);

/// Every accent and size, then the parts a callout can hold, one section per
/// group.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'accent',
      cells: [
        for (final accent in StratumFeedbackAccent.values)
          _cell(accent.name, _figmaCallout(context, accent: accent)),
      ],
    ),
    VariantSection(
      title: 'size',
      cells: [
        for (final size in messageSizes)
          _cell(size.name, _figmaCallout(context, size: size)),
      ],
    ),
    VariantSection(
      title: 'parts',
      cells: [
        _cell('no title', _figmaCallout(context, title: false)),
        _cell('no icon', _figmaCallout(context, showIcon: false)),
        _cell('no primary action', _figmaCallout(context, primary: false)),
        _cell('no secondary action', _figmaCallout(context, secondary: false)),
        _cell('no link', _figmaCallout(context, link: false)),
        _cell('not closable', _figmaCallout(context, closable: false)),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumCallout(
    description: args.description.valueOf(context),
    title: args.title.build(context),
    closeLabel: args.closeLabel.build(context),
    showIcon: args.showIcon,
    icon: args.icon.build(context),
    primaryButton: args.primaryButton.build(context),
    secondaryButton: args.secondaryButton.build(context),
    link: args.link.build(context),
    accent: args.accent,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    themeMode: args.themeMode,
    onClose: args.closable ? reportCallback(context, 'onClose') : null,
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _full),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [
    ExampleGalleryScenario(examples: calloutExamples, scrollsSideways: false),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
