import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_alert_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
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
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'alert_knobs.dart';
import 'message_knobs.dart';

part 'alert.stories.g.dart';
part 'alert.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumAlert(
  feedbackState: FeedbackState.negative,
  title: 'Sync stopped',
  description: 'Your accounts have not updated since 09:40.',
  primaryButton: StratumButton(label: 'Retry', onPressed: () {}),
);

@UsageExample.show()
Widget _closable(BuildContext context) => StratumAlert(
  feedbackState: FeedbackState.positive,
  description: 'The backup finished.',
  onClose: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55936-96720',
  ),
  usage: _$usage,
  dos: [
    'Use it for a standing status of a whole page or section, such as a '
        'stopped sync, until it is resolved or dismissed.',
    'Label each action with one to three words that start with a verb, '
        'such as "Retry".',
    'Pass `onClose` only when the status can safely be ignored, and remove '
        'the alert in that callback.',
  ],
  donts: [
    'Stack several alerts on one page; combine them or show the most '
        'urgent.',
    'Use it for the status of one row, record, or field; use the inline '
        'alert.',
    'Use it for brief feedback on an event that just happened; use a toast.',
  ],
  accessibility: [
    'A screen reader reads the kind word, the title, then the description '
        'as one group; the icon is decorative.',
    'An alert that appears after its screen opened is announced once; set '
        '`announce` to false on a screen opened with no transition.',
    'Tab reaches the primary action, the secondary action, the link, then '
        'the close button, in that order.',
    'Each kind differs by icon shape and kind word as well as color.',
    'After `onClose`, focus has already moved to the next control outside '
        'the alert.',
  ],
);

const meta = Meta(StratumAlert.new, argsType: AlertKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Alert',
  path: CatalogFolder.alert,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _customStyles = <Preset<StratumAlertCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumAlertCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      textColor: context.theme.color.text.color.brand,
      iconColor: context.theme.color.icon.color.brand,
    ),
  ),
  Preset(
    'Primary text',
    (context) => StratumAlertCustomStyle(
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
AlertKnobsArgs _knobs() => AlertKnobsArgs(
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
AlertKnobsArgs _fixedKnobs() => AlertKnobsArgs.fixed(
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
StratumAlert _frameChild(BuildContext context, AlertKnobsArgs args) =>
    const StratumAlert(description: 'Sync stopped', announce: false);

/// An alert with the texts the stories share; every call sets `announce` to
/// false, so the page never speaks.
StratumAlert _alert(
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
}) => StratumAlert(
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
StratumAlert _figmaAlert(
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
}) => StratumAlert(
  title: title ? blockFigmaText.title.of(context) : null,
  description: blockFigmaText.description.of(context),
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

VariantCell _cell(String caption, Widget alert) => VariantCell(
  caption: caption,
  child: SizedBox(width: _figmaFrameWidth, child: alert),
);

/// Every kind, accent, and size, then the parts an alert can hold, one
/// section per group.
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
  ],
);

const _bankScenario = 'Banking - account sync stopped';
const _foodScenario = 'Food delivery - restaurant closes soon';
const _storageScenario = 'Cloud storage - backup finished';

const _accountsHeading = SampleText(th: 'บัญชีของฉัน', en: 'My accounts');
const _savings = SampleText(th: 'ออมทรัพย์ ฿48,250', en: 'Savings ฿48,250');
const _current = SampleText(th: 'กระแสรายวัน ฿12,900', en: 'Current ฿12,900');
const _syncTitle = SampleText(th: 'ซิงก์บัญชีไม่สำเร็จ', en: 'Sync stopped');
const _syncBody = SampleText(
  th: 'ยอดเงินยังไม่อัปเดตตั้งแต่ 09:40 ลองอีกครั้งในอีกสักครู่',
  en: 'Balances have not updated since 09:40. Try again in a moment.',
);
const _retry = SampleText(th: 'ลองอีกครั้ง', en: 'Retry');

const _shopHeading = SampleText(
  th: 'ร้านข้าวมันไก่ป้าแดง',
  en: 'Pa Daeng Chicken Rice',
);
const _menuItem = SampleText(th: 'ข้าวมันไก่ ฿55', en: 'Chicken rice ฿55');
const _menuItemTwo = SampleText(th: 'น้ำซุปหมูสับ ฿40', en: 'Pork soup ฿40');
const _closingTitle = SampleText(th: 'ร้านใกล้ปิดแล้ว', en: 'Closing soon');
const _closingBody = SampleText(
  th: 'ร้านปิดรับออเดอร์เวลา 20:30 สั่งภายใน 15 นาที',
  en: 'The shop stops taking orders at 20:30. Order within 15 minutes.',
);
const _orderNow = SampleText(th: 'สั่งเลย', en: 'Order now');

const _storageHeading = SampleText(th: 'ไฟล์ของฉัน', en: 'My files');
const _fileOne = SampleText(
  th: 'รูปทริปเชียงใหม่.zip',
  en: 'chiang-mai-trip.zip',
);
const _fileTwo = SampleText(th: 'สัญญาเช่า.pdf', en: 'lease-agreement.pdf');
const _backupBody = SampleText(
  th: 'สำรองข้อมูล 2 ไฟล์เรียบร้อยแล้ว',
  en: 'Two files are backed up.',
);

/// A screen of [heading] and [lines] under [alert], the way a page shows one.
Widget _screen(
  BuildContext context, {
  required SampleText heading,
  required Widget alert,
  required List<SampleText> lines,
}) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(heading.of(context)),
    alert,
    for (final line in lines) Text(line.of(context)),
  ],
);

Widget _bankScene(BuildContext context) => _screen(
  context,
  heading: _accountsHeading,
  lines: const [_savings, _current],
  alert: StratumAlert(
    feedbackState: FeedbackState.negative,
    title: _syncTitle.of(context),
    description: _syncBody.of(context),
    announce: false,
    primaryButton: quietButton(_retry, context),
  ),
);

Widget _foodScene(BuildContext context) => _screen(
  context,
  heading: _shopHeading,
  lines: const [_menuItem, _menuItemTwo],
  alert: StratumAlert(
    feedbackState: FeedbackState.warning,
    title: _closingTitle.of(context),
    description: _closingBody.of(context),
    announce: false,
    accent: StratumFeedbackAccent.medium,
    primaryButton: quietButton(_orderNow, context),
  ),
);

Widget _storageScene(BuildContext context) => _screen(
  context,
  heading: _storageHeading,
  lines: const [_fileOne, _fileTwo],
  alert: StratumAlert(
    feedbackState: FeedbackState.positive,
    description: _backupBody.of(context),
    announce: false,
    onClose: () {},
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumAlert(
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
  scenarios: exampleScenarios([
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ExampleScenario(name: _storageScenario, scene: _storageScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
