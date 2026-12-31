import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_inline_alert_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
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
import 'message_knobs.dart';
import 'inline_alert_knobs.dart';
import 'alert_figma_examples.dart';

part 'inline_alert.stories.g.dart';
part 'inline_alert.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumInlineAlert(
  feedbackState: FeedbackState.negative,
  description: 'Amount is over your daily limit.',
  primaryButton: StratumButton(label: 'Use limit', onPressed: () {}),
);

@UsageExample.show()
Widget _closable(BuildContext context) => StratumInlineAlert(
  feedbackState: FeedbackState.warning,
  title: 'Out of stock',
  description: 'Only 1 left. Reduce the quantity to continue.',
  onClose: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55948-93992',
  ),
  usage: _$usage,
  dos: [
    'Use it for the status of one row, record, or field, beside or under '
        'what it reports on.',
    'Keep the message to a line or two; it reflows to two rows, the actions '
        'under the text and the close button at the end of the first row, '
        'when the row is too narrow.',
    'Label each action with one to three words that start with a verb, '
        'such as "Retry".',
  ],
  donts: [
    'Use it for the status of a whole page or section; use the alert.',
    'Use it as a form field or give it a label; it joins the focus order '
        'only through its actions.',
    'Use it for brief feedback on an event that just happened; use a toast.',
  ],
  accessibility: [
    'A screen reader reads the kind word, the title, then the description '
        'as one group; the icon is decorative.',
    'An alert that appears after its screen opened is announced once; set '
        '`announce` to false on a screen opened with no transition.',
    'Tab reaches the link, the secondary action, the primary action, then '
        'the close button, in the order the row draws them.',
    'Each kind differs by icon shape and kind word as well as color.',
    'After `onClose`, focus has already moved to the next control outside '
        'the alert.',
  ],
);

const meta = Meta(StratumInlineAlert.new, argsType: InlineAlertKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Inline alert',
  path: CatalogFolder.alert,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _customStyles = <Preset<StratumInlineAlertCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumInlineAlertCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      textColor: context.theme.color.text.color.brand,
      iconColor: context.theme.color.icon.color.brand,
    ),
  ),
  Preset(
    'Primary text',
    (context) => StratumInlineAlertCustomStyle(
      textColor: context.theme.color.text.defaults.primary,
    ),
  ),
];

/// `None` keeps the kind's glyph, then a heart drawn at the icon's size.
final _icons = <Preset<Widget>>[
  const Preset.none(),
  Preset('Heart', (context) => const Icon(PhosphorIconsRegular.heart)),
];

/// A fresh set of knobs: one per constructor param, in constructor order,
/// then the helper knob.
InlineAlertKnobsArgs _knobs() => InlineAlertKnobsArgs(
  description: requiredPresetKnob('description', messageDescriptions),
  title: presetKnob('title', messageTitles),
  closeLabel: presetKnob('closeLabel', messageCloseLabels),
  kindLabel: presetKnob('kindLabel', messageKindLabels),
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
InlineAlertKnobsArgs _fixedKnobs() => InlineAlertKnobsArgs.fixed(
  description: messageDescriptions.first,
  title: messageTitles.first,
  closeLabel: messageCloseLabels.first,
  kindLabel: messageKindLabels.first,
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
StratumInlineAlert _frameChild(
  BuildContext context,
  InlineAlertKnobsArgs args,
) => const StratumInlineAlert(description: 'Sync stopped', announce: false);

/// An alert with the texts the stories share; every call sets `announce` to
/// false, so the page never speaks.
StratumInlineAlert _alert(
  BuildContext context, {
  FeedbackState? feedbackState,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize? size,
  bool showIcon = true,
  bool title = true,
  SampleText description = SampleTexts.message,
  bool primary = false,
  bool secondary = false,
  bool link = false,
  bool closable = false,
}) => StratumInlineAlert(
  title: title ? SampleTexts.title.of(context) : null,
  description: description.of(context),
  announce: false,
  showIcon: showIcon,
  primaryButton: primary
      ? quietButton(MessageTexts.viewDetails, context)
      : null,
  secondaryButton: secondary
      ? quietButton(MessageTexts.dismiss, context)
      : null,
  link: link ? quietLinkText(MessageTexts.learnMore, context) : null,
  accent: accent,
  feedbackState: feedbackState,
  size: size,
  onClose: closable ? () {} : null,
);

/// A message with every part on and the default texts of the Figma frame;
/// each flag turns one part off.
StratumInlineAlert _figmaAlert(
  BuildContext context, {
  FeedbackState? feedbackState,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize? size,
  bool showIcon = true,
  bool title = true,
  bool primary = true,
  bool secondary = true,
  bool link = true,
  bool closable = true,
}) => StratumInlineAlert(
  title: title ? inlineFigmaText.title.of(context) : null,
  description: inlineFigmaText.description.of(context),
  announce: false,
  showIcon: showIcon,
  primaryButton: primary
      ? quietButton(MessageTexts.viewDetails, context)
      : null,
  secondaryButton: secondary
      ? quietButton(MessageTexts.dismiss, context)
      : null,
  link: link ? quietLinkText(MessageTexts.learnMore, context) : null,
  accent: accent,
  feedbackState: feedbackState,
  size: size,
  onClose: closable ? () {} : null,
);

/// The alert of the Accessibility scenarios: a short message with the link,
/// the action, and the close button, so it fits a stage at 200% text.
Widget _full(BuildContext context) => _alert(
  context,
  description: MessageTexts.short,
  primary: true,
  link: true,
  closable: true,
);

const _kindCues = {
  FeedbackState.info: SampleText(
    th: 'ตัวอักษร i ในวงกลม',
    en: 'A letter i in a circle',
  ),
  FeedbackState.negative: SampleText(
    th: 'เครื่องหมายตกใจในสามเหลี่ยม',
    en: 'An exclamation mark in a triangle',
  ),
  FeedbackState.warning: SampleText(
    th: 'เครื่องหมายตกใจในสี่เหลี่ยมข้าวหลามตัด',
    en: 'An exclamation mark in a diamond',
  ),
  FeedbackState.positive: SampleText(
    th: 'เครื่องหมายถูกในวงกลม',
    en: 'A check mark in a circle',
  ),
};

const _kindNames = {
  FeedbackState.info: SampleText(th: 'ข้อมูล', en: 'Info'),
  FeedbackState.negative: SampleText(th: 'ผิดพลาด', en: 'Error'),
  FeedbackState.warning: SampleText(th: 'คำเตือน', en: 'Warning'),
  FeedbackState.positive: SampleText(th: 'สำเร็จ', en: 'Success'),
};

/// One state per kind, each with the icon shape that tells it apart without
/// color.
final _kindStates = [
  for (final kind in FeedbackState.values)
    AccessibilityState(
      name: _kindNames[kind]!,
      cue: _kindCues[kind]!,
      build: (context) => _alert(context, feedbackState: kind),
    ),
];

/// The width of the Figma message frame, which each cell draws at.
const _figmaFrameWidth = 560.0;

/// The width that is too narrow for one row, so the alert reflows to two:
/// the Figma frame of the two-row alert.
const _narrowWidth = 320.0;

VariantCell _cell(
  String caption,
  Widget alert, {
  double width = _figmaFrameWidth,
}) => VariantCell(
  caption: caption,
  child: SizedBox(width: width, child: alert),
);

/// Every kind, accent, and size, the parts an alert can hold, and the two
/// widths it draws in, one section per group.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'feedbackState',
      cells: [
        for (final kind in FeedbackState.values)
          _cell(kind.name, _figmaAlert(context, feedbackState: kind)),
      ],
    ),
    VariantSection(
      title: 'accent',
      cells: [
        for (final accent in StratumFeedbackAccent.values)
          _cell(accent.name, _figmaAlert(context, accent: accent)),
      ],
    ),
    VariantSection(
      title: 'size',
      cells: [
        for (final size in messageSizes)
          _cell(size.name, _figmaAlert(context, size: size)),
      ],
    ),
    VariantSection(
      title: 'parts',
      cells: [
        _cell('no title', _figmaAlert(context, title: false)),
        _cell('no icon', _figmaAlert(context, showIcon: false)),
        _cell('no primary action', _figmaAlert(context, primary: false)),
        _cell('no secondary action', _figmaAlert(context, secondary: false)),
        _cell('no link', _figmaAlert(context, link: false)),
        _cell('not closable', _figmaAlert(context, closable: false)),
      ],
    ),
    VariantSection(
      title: 'width',
      cells: [
        _cell('one row', _figmaAlert(context)),
        _cell('two rows', _figmaAlert(context), width: _narrowWidth),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumInlineAlert(
    description: args.description.valueOf(context),
    title: args.title.build(context),
    closeLabel: args.closeLabel.build(context),
    kindLabel: args.kindLabel.build(context),
    announce: args.announce,
    showIcon: args.showIcon,
    icon: args.icon.build(context),
    primaryButton: args.primaryButton.build(context),
    secondaryButton: args.secondaryButton.build(context),
    link: args.link.build(context),
    accent: args.accent,
    feedbackState: args.feedbackState,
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
  scenarios: accessibilityScenarios(build: _full, states: _kindStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [
    ExampleGalleryScenario(
      examples: inlineAlertExamples,
      scrollsSideways: false,
    ),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
