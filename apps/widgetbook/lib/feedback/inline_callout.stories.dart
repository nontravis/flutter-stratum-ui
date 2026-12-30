import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_inline_callout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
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
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'message_knobs.dart';
import 'inline_callout_knobs.dart';

part 'inline_callout.stories.g.dart';
part 'inline_callout.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumInlineCallout(
  description: 'Rates may change before the transfer.',
  link: StratumLinkText(text: 'See rates', onPressed: () {}),
);

@UsageExample.show()
Widget _closable(BuildContext context) => StratumInlineCallout(
  accent: StratumFeedbackAccent.medium,
  title: 'Contains nuts',
  description: 'Made in a kitchen that handles peanuts.',
  onClose: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55948-96542',
  ),
  usage: _$usage,
  dos: [
    'Use it for a short note beside a row, record, or field that the '
        'reader should take in.',
    'Keep the message to a line or two; it reflows to two rows, the actions '
        'under the text and the close button at the end of the first row, '
        'when the row is too narrow.',
    'Label each action with one to three words that start with a verb, '
        'such as "See rates".',
  ],
  donts: [
    'Use it for a message with several paragraphs; use the callout.',
    'Report a status or the result of an event; use the inline alert.',
    'Use it as a form field or give it a label; it joins the focus order '
        'only through its actions.',
  ],
  accessibility: [
    'A screen reader reads the title, then the description as one group; '
        'the icon is decorative and the callout is not announced.',
    'Tab reaches the link, the secondary action, the primary action, then '
        'the close button, in the order the row draws them.',
    'The title and description wrap at any text scale, and the row '
        'reflows to two rows when it does not fit.',
    'After `onClose`, focus has already moved to the next control outside '
        'the callout.',
  ],
);

const meta = Meta(StratumInlineCallout.new, argsType: InlineCalloutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Inline callout',
  path: CatalogFolder.callout,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _customStyles = <Preset<StratumInlineCalloutCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumInlineCalloutCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      textColor: context.theme.color.text.color.brand,
      iconColor: context.theme.color.icon.color.brand,
    ),
  ),
  Preset(
    'Primary text',
    (context) => StratumInlineCalloutCustomStyle(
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
InlineCalloutKnobsArgs _knobs() => InlineCalloutKnobsArgs(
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
InlineCalloutKnobsArgs _fixedKnobs() => InlineCalloutKnobsArgs.fixed(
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
StratumInlineCallout _frameChild(
  BuildContext context,
  InlineCalloutKnobsArgs args,
) => const StratumInlineCallout(description: 'Fees change');

/// A callout with the texts the stories share.
StratumInlineCallout _callout(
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
}) => StratumInlineCallout(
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
StratumInlineCallout _figmaCallout(
  BuildContext context, {
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize? size,
  bool showIcon = true,
  bool title = true,
  bool primary = true,
  bool secondary = true,
  bool link = true,
  bool closable = true,
}) => StratumInlineCallout(
  title: title ? inlineFigmaText.title.of(context) : null,
  description: inlineFigmaText.description.of(context),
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

/// The width that is too narrow for one row, so the callout reflows to two:
/// the Figma frame of the two-row callout.
const _narrowWidth = 320.0;

VariantCell _cell(
  String caption,
  Widget callout, {
  double width = _figmaFrameWidth,
}) => VariantCell(
  caption: caption,
  child: SizedBox(width: width, child: callout),
);

/// Every accent and size, the parts a callout can hold, and the two widths it
/// draws in, one section per group.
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
    VariantSection(
      title: 'width',
      cells: [
        _cell('one row', _figmaCallout(context)),
        _cell('two rows', _figmaCallout(context), width: _narrowWidth),
      ],
    ),
  ],
);

const _bankScenario = 'Banking - exchange rate beside an amount';
const _foodScenario = 'Food delivery - allergen note on a dish';
const _fitnessScenario = 'Fitness - tip beside a workout setting';

const _exchangeHeading = SampleText(th: 'แลกเงินเยน', en: 'Exchange yen');
const _exchangeAmount = SampleText(th: 'จำนวน ฿10,000', en: 'Amount ฿10,000');
const _rateBody = SampleText(
  th: 'อัตราแลกเปลี่ยนอาจเปลี่ยนก่อนโอนเสร็จ',
  en: 'The rate may change before the transfer finishes.',
);
const _seeRates = SampleText(th: 'ดูอัตรา', en: 'See rates');

const _dishName = SampleText(
  th: 'ผัดไทยกุ้งสด ฿120',
  en: 'Shrimp pad thai ฿120',
);
const _dishSide = SampleText(th: 'เพิ่มไข่ดาว ฿10', en: 'Add a fried egg ฿10');
const _nutsTitle = SampleText(th: 'มีถั่วลิสง', en: 'Contains peanuts');
const _nutsBody = SampleText(
  th: 'ปรุงในครัวที่ใช้ถั่วลิสงร่วมกัน',
  en: 'Cooked in a kitchen that handles peanuts.',
);

const _workoutHeading = SampleText(th: 'ตั้งค่าการวิ่ง', en: 'Run settings');
const _workoutPace = SampleText(
  th: 'ความเร็ว 6:00 นาที/กม.',
  en: 'Pace 6:00 /km',
);
const _paceBody = SampleText(
  th: 'เริ่มช้า ๆ 5 นาทีแรกเพื่ออบอุ่นร่างกาย',
  en: 'Start slowly for the first 5 minutes to warm up.',
);
const _gotIt = SampleText(th: 'เข้าใจแล้ว', en: 'Got it');

/// A screen of [heading] and [lines] around [callout], the way a page shows
/// one.
Widget _screen(
  BuildContext context, {
  required SampleText heading,
  required List<SampleText> lines,
  required Widget callout,
}) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(heading.of(context)),
    for (final line in lines) Text(line.of(context)),
    callout,
  ],
);

Widget _bankScene(BuildContext context) => _screen(
  context,
  heading: _exchangeHeading,
  lines: const [_exchangeAmount],
  callout: StratumInlineCallout(
    description: _rateBody.of(context),
    link: quietLinkText(_seeRates, context),
  ),
);

Widget _foodScene(BuildContext context) => _screen(
  context,
  heading: _dishName,
  lines: const [_dishSide],
  callout: StratumInlineCallout(
    title: _nutsTitle.of(context),
    description: _nutsBody.of(context),
    accent: StratumFeedbackAccent.medium,
    size: WidgetSize.medium,
  ),
);

Widget _fitnessScene(BuildContext context) => _screen(
  context,
  heading: _workoutHeading,
  lines: const [_workoutPace],
  callout: StratumInlineCallout(
    description: _paceBody.of(context),
    primaryButton: quietButton(_gotIt, context),
    onClose: () {},
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumInlineCallout(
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
  scenarios: exampleScenarios([
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ExampleScenario(name: _fitnessScenario, scene: _fitnessScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
