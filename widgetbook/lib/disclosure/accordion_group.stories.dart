import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_group.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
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
import 'accordion_group_knobs.dart';

part 'accordion_group.stories.g.dart';
part 'accordion_group.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumAccordionGroup(
  children: [
    StratumAccordion.text(
      label: 'Can I change my address?',
      content: 'Yes, until the parcel leaves the warehouse.',
      initiallyExpanded: true,
    ),
    StratumAccordion.text(
      label: 'How long do I have to return an item?',
      content: 'You can return it within 7 days of delivery.',
    ),
  ],
);

@UsageExample.show()
Widget _outlineExample(BuildContext context) => const StratumAccordionGroup(
  style: StratumAccordionStyle.outline,
  size: WidgetSize.medium,
  children: [
    StratumAccordion.text(
      label: 'Notifications',
      content: 'Choose which updates reach your phone.',
    ),
    StratumAccordion.text(
      label: 'Privacy',
      content: 'Choose who sees your activity.',
    ),
  ],
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55795-82688',
  ),
  usage: _$usage,
  dos: [
    'Keep the header labels parallel in form, such as all questions or all '
        'nouns.',
    'Put a heading above the group, such as "Frequently asked questions", so '
        'the list has a name.',
    'Set `style` and `size` on the group, not on each row: the group wins '
        'over a row.',
    'Use the outline style to read the rows as one bordered list.',
  ],
  donts: [
    'Use it for one section that collapses; place a single accordion '
        'instead.',
    'Expect one row to close another: every row opens and closes on its own.',
    'Nest a group in a row to build a hierarchy; use a tree view instead.',
  ],
  accessibility: [
    'The group has no role of its own; each header is a button that reads its '
        'open or closed state, so a heading above the group names the list.',
    'Tab reaches each header in row order and enters an open row\'s body '
        'before the next header; Enter and Space toggle the focused row.',
    'A closed body takes no Tab stop and is hidden from the screen reader.',
    'The outline style joins the rows in one box, and each caret and body '
        'still shows the open state.',
    'The size change and the caret turn jump when the user reduces motion; '
        'the fades stay.',
  ],
);

const meta = Meta(StratumAccordionGroup.new, argsType: AccordionGroupKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Accordion group',
  path: CatalogFolder.accordion,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width every group of the stories draws at.
const _stageWidth = 320.0;

/// The sizes the Figma Accordion group set draws; the group has no other step.
const _groupSizes = [WidgetSize.large, WidgetSize.medium, WidgetSize.small];

/// One question and its answer.
typedef _Faq = ({SampleText question, SampleText answer});

const _faqs = <_Faq>[
  (
    question: SampleText(
      th: 'เปลี่ยนที่อยู่จัดส่งได้ไหม',
      en: 'Can I change my delivery address?',
    ),
    answer: SampleText(
      th: 'ได้ จนกว่าพัสดุจะออกจากคลังสินค้า',
      en: 'Yes, until the parcel leaves the warehouse.',
    ),
  ),
  (
    question: SampleText(
      th: 'คืนสินค้าภายในกี่วัน',
      en: 'How many days do I have to return an item?',
    ),
    answer: SampleText(
      th: 'คืนได้ภายใน 7 วันหลังได้รับสินค้า',
      en: 'You can return it within 7 days of delivery.',
    ),
  ),
  (
    question: SampleText(
      th: 'ชำระเงินปลายทางได้ไหม',
      en: 'Can I pay on delivery?',
    ),
    answer: SampleText(
      th: 'ได้ สำหรับคำสั่งซื้อไม่เกิน ฿3,000',
      en: 'Yes, for orders up to ฿3,000.',
    ),
  ),
  (
    question: SampleText(
      th: 'ติดตามพัสดุได้ที่ไหน',
      en: 'Where can I track my parcel?',
    ),
    answer: SampleText(
      th: 'ดูได้ในหน้าคำสั่งซื้อของฉัน',
      en: 'Open My orders and pick the parcel.',
    ),
  ),
  (
    question: SampleText(
      th: 'ใช้คูปองร่วมกันได้ไหม',
      en: 'Can I combine two coupons?',
    ),
    answer: SampleText(
      th: 'ใช้ได้ครั้งละหนึ่งใบต่อคำสั่งซื้อ',
      en: 'You can use one coupon per order.',
    ),
  ),
  (
    question: SampleText(
      th: 'ติดต่อฝ่ายบริการลูกค้าอย่างไร',
      en: 'How do I reach customer service?',
    ),
    answer: SampleText(
      th: 'แชตได้ทุกวัน 9:00 ถึง 21:00',
      en: 'Chat with us every day, 9:00 to 21:00.',
    ),
  ),
];

const _rowHelper = SampleText(
  th: 'ดูคำตอบของคำถามนี้',
  en: 'See the answer to this question',
);

/// The first [count] questions as text rows, the first [open] of them open;
/// [detailed] adds the check icon and helper text the Figma group set draws.
List<StratumAccordion> _faqRows(
  BuildContext context, {
  int count = 3,
  int open = 0,
  bool detailed = false,
}) => [
  for (var index = 0; index < count; index++)
    StratumAccordion.text(
      label: _faqs[index].question.of(context),
      content: _faqs[index].answer.of(context),
      helperText: detailed ? _rowHelper.of(context) : null,
      icon: detailed ? const Icon(PhosphorIconsRegular.checkCircle) : null,
      initiallyExpanded: index < open,
    ),
];

final _rowLists = <RequiredPreset<List<StratumAccordion>>>[
  RequiredPreset('Three rows', (context) => _faqRows(context, open: 1)),
  RequiredPreset('One row', (context) => _faqRows(context, count: 1)),
  RequiredPreset('Six rows', (context) => _faqRows(context, count: 6)),
  RequiredPreset('Two open', (context) => _faqRows(context, count: 4, open: 2)),
  RequiredPreset(
    'Rows of their own',
    (context) => [
      StratumAccordion.text(
        label: _faqs[0].question.of(context),
        content: _faqs[0].answer.of(context),
        style: StratumAccordionStyle.shaded,
        size: WidgetSize.large,
        initiallyExpanded: true,
      ),
      StratumAccordion.text(
        label: _faqs[1].question.of(context),
        content: _faqs[1].answer.of(context),
        style: StratumAccordionStyle.outline,
        size: WidgetSize.small,
      ),
    ],
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
AccordionGroupKnobsArgs _knobs() => AccordionGroupKnobsArgs(
  children: requiredPresetKnob('children', _rowLists),
  style: NullableEnumArg<StratumAccordionStyle>(
    null,
    name: 'style',
    values: StratumAccordionStyle.values,
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _groupSizes),
  customWidth: presetKnob('customWidth', accordionGroupCustomWidthPresets),
  customHeight: presetKnob('customHeight', accordionGroupCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
AccordionGroupKnobsArgs _fixedKnobs() => AccordionGroupKnobsArgs.fixed(
  children: _rowLists.first,
  customWidth: accordionGroupCustomWidthPresets.first,
  customHeight: accordionGroupCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumAccordionGroup _frameChild(
  BuildContext context,
  AccordionGroupKnobsArgs args,
) => const StratumAccordionGroup(children: []);

/// The group at its defaults, every row closed, the Accessibility scenarios'
/// component. It scrolls inside the stage: three large rows at twice the text
/// size are taller than the stage, as a long FAQ is in an app.
Widget _group(BuildContext context) => SingleChildScrollView(
  child: SizedBox(
    width: _stageWidth,
    child: StratumAccordionGroup(children: _faqRows(context)),
  ),
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปิดอยู่', en: 'Closed'),
    cue: const SampleText(
      th: 'ลูกศรชี้ไปทางท้ายบรรทัดและไม่เห็นคำตอบ',
      en: 'The carets point to the end and no answer shows',
    ),
    build: (context) => SizedBox(
      width: _stageWidth,
      child: StratumAccordionGroup(
        style: StratumAccordionStyle.outline,
        children: _faqRows(context),
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เปิดอยู่', en: 'Open'),
    cue: const SampleText(
      th: 'ลูกศรของแถวที่เปิดชี้ลงและเห็นคำตอบ',
      en: 'The caret of the open row points down and its answer shows',
    ),
    build: (context) => SizedBox(
      width: _stageWidth,
      child: StratumAccordionGroup(
        style: StratumAccordionStyle.outline,
        children: _faqRows(context, open: 1),
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => SizedBox(
      width: _stageWidth,
      child: StratumAccordionGroup(
        disabled: true,
        children: _faqRows(context, open: 1),
      ),
    ),
  ),
];

final _openTrigger = MotionTrigger(
  label: const SampleText(th: 'เปิดแถวแรก', en: 'Open the first row'),
  build: (context, triggered) => SizedBox(
    width: _stageWidth,
    child: StratumAccordionGroup(
      children: [
        StratumAccordion.text(
          label: _faqs[0].question.of(context),
          content: _faqs[0].answer.of(context),
          expanded: triggered,
        ),
        ..._faqRows(context, count: 2).skip(1),
      ],
    ),
  ),
);

const _gestureAlternatives = [
  GestureAlternative(
    gesture: SampleText(
      th: 'แตะหรือคลิกที่หัวข้อของแถว',
      en: 'Tap or click a row header',
    ),
    alternative: SampleText(
      th: 'กด Tab ไปที่หัวข้อ แล้วกด Enter หรือ Space',
      en: 'Tab to the header, then Enter or Space',
    ),
  ),
];

Widget _groupCell(
  BuildContext context, {
  required StratumAccordionStyle style,
  required WidgetSize size,
}) => SizedBox(
  width: _stageWidth,
  child: StratumAccordionGroup(
    style: style,
    size: size,
    children: _faqRows(context, open: 1, detailed: true),
  ),
);

/// Every style at every size, one section per style, the first row open,
/// each row with the check icon and helper text of the Figma set.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumAccordionStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          for (final size in _groupSizes)
            VariantCell(
              caption: size.name,
              child: _groupCell(context, style: style, size: size),
            ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumAccordionGroup(
    windowSize: args.windowSize,
    style: args.style,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    children: args.children.valueOf(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _group,
    motionTrigger: _openTrigger,
    states: _contrastStates,
    gestureAlternatives: _gestureAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _supportScenario = 'Support: reading frequently asked questions';
const _settingsScenario = 'Settings: browsing a category';
const _policyScenario = 'Shop: reading the delivery policy';

const _heading = SampleText(
  th: 'คำถามที่พบบ่อย',
  en: 'Frequently asked questions',
);
const _notifications = SampleText(th: 'การแจ้งเตือน', en: 'Notifications');
const _notificationsBody = SampleText(
  th: 'เลือกว่าจะรับข่าวสารช่องทางใด',
  en: 'Choose which updates reach your phone.',
);
const _privacy = SampleText(th: 'ความเป็นส่วนตัว', en: 'Privacy');
const _privacyBody = SampleText(
  th: 'เลือกว่าใครเห็นกิจกรรมของคุณ',
  en: 'Choose who sees your activity.',
);

Widget _supportScene(BuildContext context) => SingleChildScrollView(
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_heading.of(context)),
      StratumAccordionGroup(children: _faqRows(context, open: 1)),
    ],
  ),
);

Widget _settingsScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StratumAccordionGroup(
      style: StratumAccordionStyle.shaded,
      size: WidgetSize.medium,
      children: [
        StratumAccordion.text(
          label: _notifications.of(context),
          content: _notificationsBody.of(context),
          initiallyExpanded: true,
        ),
        StratumAccordion.text(
          label: _privacy.of(context),
          content: _privacyBody.of(context),
        ),
      ],
    ),
  ],
);

Widget _policyScene(BuildContext context) => SingleChildScrollView(
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      StratumAccordionGroup(
        style: StratumAccordionStyle.outline,
        children: _faqRows(context, count: 4, open: 2),
      ),
    ],
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _supportScenario, scene: _supportScene),
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
    ExampleScenario(name: _policyScenario, scene: _policyScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
