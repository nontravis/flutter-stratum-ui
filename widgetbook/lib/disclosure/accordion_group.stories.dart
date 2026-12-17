import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_group.dart';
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
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart' show exampleSetup;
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

/// One row a Figma example draws: its header, its body, and its helper text.
typedef _FigmaRow = ({
  SampleText label,
  SampleText content,
  SampleText? helper,
});

const _deliveryHelper = SampleText(th: 'การจัดส่ง', en: 'Delivery');
const _ordersHelper = SampleText(th: 'คำสั่งซื้อ', en: 'Orders');

const _deliveryRows = <_FigmaRow>[
  (
    label: SampleText(
      th: 'จัดส่งใช้เวลากี่วัน',
      en: 'How long does delivery take?',
    ),
    content: SampleText(
      th: 'จัดส่งปกติใช้เวลา 2–4 วัน ส่งด่วนถึงภายในวันถัดไปในกรุงเทพฯ',
      en:
          'Standard delivery takes 2–4 days. Express arrives the next day in '
          'Bangkok.',
    ),
    helper: _deliveryHelper,
  ),
  (
    label: SampleText(
      th: 'เปลี่ยนที่อยู่จัดส่งได้ไหม',
      en: 'Can I change my delivery address?',
    ),
    content: SampleText(
      th: 'ได้ จนกว่าสินค้าจะถูกส่ง เปิดคำสั่งซื้อแล้วกดเปลี่ยนที่อยู่',
      en: 'Yes, until the order ships. Open the order and tap Change address.',
    ),
    helper: _ordersHelper,
  ),
  (
    label: SampleText(th: 'คืนสินค้าอย่างไร', en: 'How do I return an item?'),
    content: SampleText(
      th: 'คืนได้ภายใน 7 วันในกล่องเดิม เราจะคืนเงินเข้าช่องทางที่คุณชำระ',
      en:
          'Return it within 7 days in its original box. We refund your '
          'original payment method.',
    ),
    helper: SampleText(th: 'การคืนสินค้า', en: 'Returns'),
  ),
];

const _faqRowsData = <_FigmaRow>[
  (
    label: SampleText(
      th: 'ชำระเงินได้ทางไหนบ้าง',
      en: 'What payment methods can I use?',
    ),
    content: SampleText(
      th:
          'บัตร โมบายแบงก์กิ้ง และพร้อมเพย์ '
          'เก็บเงินปลายทางได้สำหรับคำสั่งซื้อไม่เกิน ฿3,000',
      en:
          'Cards, mobile banking, and PromptPay. Cash on delivery is open for '
          'orders under ฿3,000.',
    ),
    helper: SampleText(th: 'การชำระเงิน', en: 'Payments'),
  ),
  (
    label: SampleText(
      th: 'ยกเลิกคำสั่งซื้อได้ไหม',
      en: 'Can I cancel my order?',
    ),
    content: SampleText(
      th: 'ได้ ภายใน 1 ชั่วโมงหลังสั่ง จากหน้าคำสั่งซื้อ',
      en: 'Yes, within 1 hour of placing it, from the order page.',
    ),
    helper: _ordersHelper,
  ),
  (
    label: SampleText(
      th: 'จัดส่งวันหยุดสุดสัปดาห์ไหม',
      en: 'Do you deliver on weekends?',
    ),
    content: SampleText(
      th: 'ส่งวันเสาร์และอาทิตย์ ในกรุงเทพฯ และจังหวัดใกล้เคียง',
      en: 'Yes, on Saturday and Sunday in Bangkok and nearby provinces.',
    ),
    helper: _deliveryHelper,
  ),
];

const _settingsRows = <_FigmaRow>[
  (
    label: SampleText(th: 'บัญชี', en: 'Account'),
    content: SampleText(
      th: 'ชื่อ อีเมล และเบอร์โทรศัพท์',
      en: 'Name, email, and phone number.',
    ),
    helper: null,
  ),
  (
    label: SampleText(th: 'การแจ้งเตือน', en: 'Notifications'),
    content: SampleText(
      th: 'เลือกการแจ้งเตือนที่จะส่งถึงคุณ',
      en: 'Choose which alerts reach you.',
    ),
    helper: null,
  ),
  (
    label: SampleText(th: 'ความเป็นส่วนตัว', en: 'Privacy'),
    content: SampleText(
      th: 'ควบคุมว่าใครเห็นโปรไฟล์ของคุณ',
      en: 'Control who sees your profile.',
    ),
    helper: null,
  ),
  (
    label: SampleText(th: 'การเรียกเก็บเงิน', en: 'Billing'),
    content: SampleText(
      th: 'บัตร ใบแจ้งหนี้ และแผนของคุณ',
      en: 'Cards, invoices, and your plan.',
    ),
    helper: null,
  ),
];

/// One group of the Figma Examples frame at the stage width; the row at
/// [openIndex] is open, and none is when it is null. Every row draws the
/// light check icon.
Widget _figmaGroup(
  BuildContext context, {
  required StratumAccordionStyle style,
  required WidgetSize size,
  required List<_FigmaRow> rows,
  int? openIndex,
}) => SizedBox(
  width: _stageWidth,
  child: StratumAccordionGroup(
    style: style,
    size: size,
    children: [
      for (final (index, row) in rows.indexed)
        StratumAccordion.text(
          label: row.label.of(context),
          helperText: row.helper?.of(context),
          icon: const Icon(PhosphorIconsLight.checkCircle),
          content: row.content.of(context),
          initiallyExpanded: index == openIndex,
        ),
    ],
  ),
);

/// The five groups of the Figma Examples frame, in Figma order.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'Plain rows',
    build: (context) => _figmaGroup(
      context,
      style: StratumAccordionStyle.simple,
      size: WidgetSize.large,
      rows: _deliveryRows,
      openIndex: 1,
    ),
  ),
  (
    caption: 'Rows in one bordered box',
    build: (context) => _figmaGroup(
      context,
      style: StratumAccordionStyle.outline,
      size: WidgetSize.large,
      rows: _deliveryRows,
      openIndex: 1,
    ),
  ),
  (
    caption: 'Rows with shaded headers',
    build: (context) => _figmaGroup(
      context,
      style: StratumAccordionStyle.shaded,
      size: WidgetSize.large,
      rows: _deliveryRows,
      openIndex: 1,
    ),
  ),
  (
    caption: 'An FAQ, first answer open',
    build: (context) => _figmaGroup(
      context,
      style: StratumAccordionStyle.simple,
      size: WidgetSize.large,
      rows: _faqRowsData,
      openIndex: 0,
    ),
  ),
  (
    caption: 'A dense settings panel',
    build: (context) => _figmaGroup(
      context,
      style: StratumAccordionStyle.simple,
      size: WidgetSize.medium,
      rows: _settingsRows,
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
