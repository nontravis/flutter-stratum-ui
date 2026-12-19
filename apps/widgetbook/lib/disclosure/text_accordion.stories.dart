import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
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
import '../kit/example_scenario.dart' show exampleSetup;
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'accordion_knobs.dart'
    show accordionCustomHeightPresets, accordionCustomWidthPresets;
import 'text_accordion_knobs.dart';
import 'text_accordion_page.dart';

part 'text_accordion.stories.g.dart';
part 'text_accordion.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumAccordion.text(
  label: 'Can I change my address?',
  content: 'Yes, until the parcel leaves the warehouse.',
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55781-78539',
  ),
  usage: _$usage,
  dos: [
    'Name the question or topic in the label, such as "Can I change my '
        'address?".',
    'Keep the content to a few lines of plain text; it wraps inside the '
        'section.',
    'Pass `expanded` and `onExpansionChanged` when the page needs to know or '
        'set the state; leave `expanded` null and the section keeps its own.',
    'Set a `helperColor` that passes 4.5:1 on your surface when the section '
        'shows helper text.',
  ],
  donts: [
    'Put widgets, links, or images in the body; use the Accordion with a '
        '`body` instead.',
    'Hide a required field or the only way to finish a task inside a closed '
        'section.',
    'Nest one accordion in another to build a hierarchy; use a tree view '
        'instead.',
  ],
  accessibility: [
    'A screen reader announces the header as a button named by the label, '
        'with the helper texts as its hint and "Expanded" or "Collapsed" as '
        'its value.',
    'Tab reaches the header; Enter and Space toggle it and focus stays on '
        'the header.',
    'A closed body takes no Tab stop and is hidden from the screen reader.',
    'While loading, the header still toggles and a screen reader hears the '
        'loading label.',
    'A disabled section is no Tab stop, keeps its state, and reads disabled.',
    'The caret turns a quarter and the text is visible or not, so the state '
        'never rests on color alone; the caret turn and the size change jump '
        'when motion is reduced, while the fades stay.',
    'The header grows to the platform tap target and wraps its texts at a '
        'larger text scale.',
  ],
);

const meta = Meta(TextAccordionPage.new, argsType: TextAccordionKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Text accordion',
  path: CatalogFolder.accordion,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width every section of the stories draws at.
const _stageWidth = 320.0;

/// The sizes the Figma Text accordion set draws; the section has no other
/// step.
const _accordionSizes = [WidgetSize.large, WidgetSize.medium, WidgetSize.small];

const _questionLabel = SampleText(
  th: 'เปลี่ยนที่อยู่จัดส่งได้ไหม',
  en: 'Can I change my delivery address?',
);
const _returnLabel = SampleText(
  th: 'คืนสินค้าภายในกี่วัน',
  en: 'How many days do I have to return an item?',
);
const _helper = SampleText(th: 'คำถามที่พบบ่อย', en: 'Frequently asked');
const _helperEnd = SampleText(th: 'อัปเดตวันนี้', en: 'Updated today');
const _answer = SampleText(
  th: 'ได้ จนกว่าพัสดุจะออกจากคลังสินค้า',
  en: 'Yes, until the parcel leaves the warehouse.',
);
const _returnAnswer = SampleText(
  th: 'คืนได้ภายใน 7 วันหลังได้รับสินค้า',
  en: 'You can return it within 7 days of delivery.',
);
const _opensLabel = SampleText(th: 'เปิดอยู่', en: 'Open now');
const _closedLabel = SampleText(th: 'ปิดอยู่', en: 'Closed now');
const _busyLabel = SampleText(th: 'กำลังโหลดคำตอบ', en: 'Loading the answer');

final _labels = <RequiredPreset<String>>[
  RequiredPreset('Question', (context) => _questionLabel.of(context)),
  RequiredPreset('Return', (context) => _returnLabel.of(context)),
  RequiredPreset('Long', (context) => SampleTexts.message.of(context)),
];

final _contents = <RequiredPreset<String>>[
  RequiredPreset('Answer', (context) => _answer.of(context)),
  RequiredPreset('Return', (context) => _returnAnswer.of(context)),
  RequiredPreset('Long', (context) => SampleTexts.message.of(context)),
];

final _helperTexts = <Preset<String>>[
  const Preset.none(),
  Preset('Helper', (context) => _helper.of(context)),
  Preset('Long', (context) => SampleTexts.message.of(context)),
];

final _helperEnds = <Preset<String>>[
  const Preset.none(),
  Preset('Updated', (context) => _helperEnd.of(context)),
];

final _icons = <Preset<Widget>>[
  const Preset.none(),
  Preset('Check', (context) => const Icon(PhosphorIconsRegular.checkCircle)),
  Preset('Slot', (context) => const StratumSlot(name: 'Icon')),
];

final _expandedStates = <Preset<bool>>[
  const Preset.none(),
  Preset('Open', (context) => true),
  Preset('Closed', (context) => false),
];

final _stateLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _opensLabel.of(context)),
];

final _closedStateLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _closedLabel.of(context)),
];

final _busyLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _busyLabel.of(context)),
];

final _customStyles = <Preset<StratumAccordionCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumAccordionCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      foreground: context.theme.color.text.color.brand,
    ),
  ),
  Preset(
    'Accessible helper',
    (context) => StratumAccordionCustomStyle(
      helperColor: context.theme.color.text.defaults.primary,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
TextAccordionKnobsArgs _knobs() => TextAccordionKnobsArgs(
  label: requiredPresetKnob('label', _labels),
  content: requiredPresetKnob('content', _contents),
  helperText: presetKnob('helperText', _helperTexts),
  helperEndText: presetKnob('helperEndText', _helperEnds),
  icon: presetKnob('icon', _icons),
  expanded: presetKnob('expanded', _expandedStates),
  expandedLabel: presetKnob('expandedLabel', _stateLabels),
  collapsedLabel: presetKnob('collapsedLabel', _closedStateLabels),
  loadingLabel: presetKnob('loadingLabel', _busyLabels),
  style: NullableEnumArg<StratumAccordionStyle>(
    null,
    name: 'style',
    values: StratumAccordionStyle.values,
  ),
  size: NullableEnumArg<WidgetSize>(
    null,
    name: 'size',
    values: _accordionSizes,
  ),
  customWidth: presetKnob('customWidth', accordionCustomWidthPresets),
  customHeight: presetKnob('customHeight', accordionCustomHeightPresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TextAccordionKnobsArgs _fixedKnobs() => TextAccordionKnobsArgs.fixed(
  label: _labels.first,
  content: _contents.first,
  helperText: _helperTexts.first,
  helperEndText: _helperEnds.first,
  icon: _icons.first,
  expanded: _expandedStates.first,
  expandedLabel: _stateLabels.first,
  collapsedLabel: _closedStateLabels.first,
  loadingLabel: _busyLabels.first,
  customWidth: accordionCustomWidthPresets.first,
  customHeight: accordionCustomHeightPresets.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
TextAccordionPage _frameChild(
  BuildContext context,
  TextAccordionKnobsArgs args,
) => const TextAccordionPage(label: 'Question', content: 'Answer');

/// The section at its defaults, closed, the Accessibility scenarios'
/// component.
Widget _accordion(BuildContext context) => SizedBox(
  width: _stageWidth,
  child: StratumAccordion.text(
    label: _questionLabel.of(context),
    helperText: _helper.of(context),
    icon: const Icon(PhosphorIconsRegular.checkCircle),
    content: _answer.of(context),
  ),
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปิดอยู่', en: 'Closed'),
    cue: const SampleText(
      th: 'ลูกศรชี้ไปทางท้ายบรรทัดและไม่เห็นข้อความ',
      en: 'The caret points to the end and the text is hidden',
    ),
    build: _accordion,
  ),
  AccessibilityState(
    name: const SampleText(th: 'เปิดอยู่', en: 'Open'),
    cue: const SampleText(
      th: 'ลูกศรชี้ลงและเห็นข้อความ',
      en: 'The caret points down and the text shows',
    ),
    build: (context) => SizedBox(
      width: _stageWidth,
      child: StratumAccordion.text(
        label: _questionLabel.of(context),
        initiallyExpanded: true,
        content: _answer.of(context),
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
      child: StratumAccordion.text(
        label: _questionLabel.of(context),
        disabled: true,
        content: _answer.of(context),
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนที่ท้ายหัวข้อ',
      en: 'The spinner shape at the header end',
    ),
    build: (context) => SizedBox(
      width: _stageWidth,
      child: StratumAccordion.text(
        label: _questionLabel.of(context),
        loading: true,
        content: _answer.of(context),
      ),
    ),
  ),
];

final _openTrigger = MotionTrigger(
  label: const SampleText(th: 'เปิดหัวข้อ', en: 'Open the section'),
  build: (context, triggered) => SizedBox(
    width: _stageWidth,
    child: StratumAccordion.text(
      label: _questionLabel.of(context),
      expanded: triggered,
      content: _answer.of(context),
    ),
  ),
);

const _gestureAlternatives = [
  GestureAlternative(
    gesture: SampleText(
      th: 'แตะหรือคลิกที่หัวข้อ',
      en: 'Tap or click the header',
    ),
    alternative: SampleText(
      th: 'กด Enter หรือ Space เมื่อโฟกัสอยู่ที่หัวข้อ',
      en: 'Enter or Space on the focused header',
    ),
  ),
];

/// The states one Variants row draws: the open state, and whether the
/// section is disabled or loading.
typedef _VariantState = ({
  String name,
  bool open,
  bool disabled,
  bool loading,
  FullWidgetState forced,
});

const _variantStates = <_VariantState>[
  (
    name: 'closed',
    open: false,
    disabled: false,
    loading: false,
    forced: FullWidgetState.normal,
  ),
  (
    name: 'open',
    open: true,
    disabled: false,
    loading: false,
    forced: FullWidgetState.normal,
  ),
  (
    name: 'disabled open',
    open: true,
    disabled: true,
    loading: false,
    forced: FullWidgetState.normal,
  ),
  (
    name: 'loading',
    open: false,
    disabled: false,
    loading: true,
    forced: FullWidgetState.normal,
  ),
  (
    name: 'hovered',
    open: false,
    disabled: false,
    loading: false,
    forced: FullWidgetState.hovered,
  ),
  (
    name: 'pressed',
    open: false,
    disabled: false,
    loading: false,
    forced: FullWidgetState.pressed,
  ),
];

Widget _variantCell(
  BuildContext context, {
  required StratumAccordionStyle style,
  required WidgetSize size,
  required _VariantState state,
  StratumAccordionCaretSide caretSide = StratumAccordionCaretSide.start,
}) => SizedBox(
  width: _stageWidth,
  child: StratumAccordion.text(
    label: _questionLabel.of(context),
    helperText: _helper.of(context),
    helperEndText: _helperEnd.of(context),
    icon: const Icon(PhosphorIconsRegular.checkCircle),
    content: _answer.of(context),
    style: style,
    size: size,
    caretSide: caretSide,
    disabled: state.disabled,
    loading: state.loading,
    state: state.forced,
    initiallyExpanded: state.open,
  ),
);

/// Every style at every size and state, one section per style and state,
/// then the caret at the end.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumAccordionStyle.values)
      for (final state in _variantStates)
        VariantSection(
          title: '${style.name} ${state.name}',
          cells: [
            for (final size in _accordionSizes)
              VariantCell(
                caption: size.name,
                child: _variantCell(
                  context,
                  style: style,
                  size: size,
                  state: state,
                ),
              ),
          ],
        ),
    for (final style in StratumAccordionStyle.values)
      VariantSection(
        title: '${style.name} caret at the end',
        cells: [
          for (final open in [false, true])
            VariantCell(
              caption: open ? 'open' : 'closed',
              child: _variantCell(
                context,
                style: style,
                size: WidgetSize.medium,
                state: _variantStates[open ? 1 : 0],
                caretSide: StratumAccordionCaretSide.end,
              ),
            ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => TextAccordionPage(
    label: args.label.valueOf(context),
    content: args.content.valueOf(context),
    helperText: args.helperText.build(context),
    helperEndText: args.helperEndText.build(context),
    icon: args.icon.build(context),
    caretSide: args.caretSide,
    expanded: args.expanded.build(context),
    onExpansionChanged: reportValue<bool>(context, 'onExpansionChanged'),
    initiallyExpanded: args.initiallyExpanded,
    expandedLabel: args.expandedLabel.build(context),
    collapsedLabel: args.collapsedLabel.build(context),
    loadingLabel: args.loadingLabel.build(context),
    windowSize: args.windowSize,
    style: args.style,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    state: args.state,
    disabled: args.disabled,
    loading: args.loading,
    themeMode: args.themeMode,
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _accordion,
    motionTrigger: _openTrigger,
    states: _contrastStates,
    gestureAlternatives: _gestureAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _transportLabel = SampleText(
  th: 'จักรยาน สามล้อ และจักรยานไฟฟ้า',
  en: 'Bicycles, tricycles, and e-bikes',
);
const _transportHelper = SampleText(
  th: 'คุ้มครองพาหนะที่คุณเลือกใช้เดินทาง',
  en: 'Cover for your preferred method of transport',
);
const _transportContent = SampleText(
  th:
      'คุ้มครองการโจรกรรมและความเสียหายจากอุบัติเหตุของจักรยาน สามล้อ '
      'และจักรยานไฟฟ้า สูงสุด ฿20,000',
  en:
      'Covers theft and accident damage for bicycles, tricycles, and '
      'e-bikes up to ฿20,000.',
);
const _devicesLabel = SampleText(
  th: 'อุปกรณ์ที่เชื่อมต่อ',
  en: 'Connected Devices',
);
const _devicesHelper = SampleText(
  th: 'อุปกรณ์ของคุณมี 2 เรื่องที่ต้องแก้ตอนนี้',
  en: '2 issues with your gadgets to fix now',
);
const _devicesContent = SampleText(
  th: 'นาฬิกาของคุณต้องอัปเดตซอฟต์แวร์ และแบตเตอรี่หูฟังเหลือต่ำกว่า 20%',
  en:
      'Your watch needs a software update, and your earbuds battery is '
      'below 20%.',
);
const _paymentLabel = SampleText(
  th: 'การชำระเงินปลอดภัยไหม',
  en: 'Is the payment secure?',
);
const _paymentContent = SampleText(
  th:
      'ปลอดภัย การชำระเงินผ่านผู้ให้บริการที่ได้รับการรับรอง '
      'และได้มาตรฐานความปลอดภัยล่าสุดในการจัดการข้อมูลบัตร',
  en:
      'Yes. Payments go through a certified provider that meets current '
      'security standards for handling card data.',
);
const _onboardingLabel = SampleText(
  th: 'ทำความรู้จักเรา',
  en: 'Get to know us',
);
const _onboardingHelperEnd = SampleText(
  th: 'เหลืออีก 7 ขั้นตอน',
  en: '7 steps left',
);
const _onboardingContent = SampleText(
  th: 'เพิ่มรูปโปรไฟล์ เลือกสิ่งที่สนใจ และเปิดการแจ้งเตือนเพื่อตั้งค่าให้เสร็จ',
  en:
      'Add a profile photo, pick your interests, and turn on notifications '
      'to finish setting up.',
);

/// A gallery item at the stage width: the section fills the width it gets.
Widget _stage(Widget child) => SizedBox(width: _stageWidth, child: child);

/// The four Figma examples, in Figma order.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'A transport choice with its cover note',
    build: (context) => _stage(
      StratumAccordion.text(
        label: _transportLabel.of(context),
        helperText: _transportHelper.of(context),
        icon: const Icon(PhosphorIconsRegular.checkCircle),
        content: _transportContent.of(context),
        style: StratumAccordionStyle.outline,
        size: WidgetSize.large,
        caretSide: StratumAccordionCaretSide.end,
      ),
    ),
  ),
  (
    caption: 'A device check with issues to fix',
    build: (context) => _stage(
      StratumAccordion.text(
        label: _devicesLabel.of(context),
        helperText: _devicesHelper.of(context),
        icon: const Icon(PhosphorIconsRegular.devices),
        content: _devicesContent.of(context),
        style: StratumAccordionStyle.simple,
        size: WidgetSize.large,
      ),
    ),
  ),
  (
    caption: 'A payment answer, open',
    build: (context) => _stage(
      StratumAccordion.text(
        label: _paymentLabel.of(context),
        content: _paymentContent.of(context),
        style: StratumAccordionStyle.outline,
        size: WidgetSize.large,
        caretSide: StratumAccordionCaretSide.end,
        initiallyExpanded: true,
      ),
    ),
  ),
  (
    caption: 'A checklist with steps left',
    build: (context) => _stage(
      StratumAccordion.text(
        label: _onboardingLabel.of(context),
        helperEndText: _onboardingHelperEnd.of(context),
        icon: const Icon(PhosphorIconsRegular.chats),
        content: _onboardingContent.of(context),
        style: StratumAccordionStyle.shaded,
        size: WidgetSize.large,
      ),
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
