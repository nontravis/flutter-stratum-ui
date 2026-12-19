import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle_group.dart';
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
import 'accordion_knobs.dart';

part 'accordion.stories.g.dart';
part 'accordion.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumAccordion(
  label: 'Shipping options',
  helperText: 'Choose how it arrives',
  body: Text('Standard delivery, 3 to 5 days'),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=941-505',
  ),
  usage: _$usage,
  dos: [
    'Name what the body holds in the label, such as "Shipping options".',
    'Pass `expanded` and `onExpansionChanged` when the page needs to know or '
        'set the state; leave `expanded` null and the section keeps its own.',
    'Put a `PageStorageKey` on a section inside a long list so it stays open '
        'after it scrolls away and back.',
    'Set a `helperColor` that passes 4.5:1 on your surface when the section '
        'shows helper text.',
  ],
  donts: [
    'Use it for plain text alone; the Text accordion takes a string instead '
        'of a widget.',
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
    'The caret turns a quarter and the body is visible or not, so the state '
        'never rests on color alone; the caret turn and the size change jump '
        'when motion is reduced, while the fades stay.',
    'The header grows to the platform tap target and wraps its texts at a '
        'larger text scale.',
  ],
);

const meta = Meta(StratumAccordion.new, argsType: AccordionKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Accordion',
  path: CatalogFolder.accordion,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width every section of the stories draws at.
const _stageWidth = 320.0;

/// The sizes the Figma Accordion set draws; the section has no other step.
const _accordionSizes = [WidgetSize.large, WidgetSize.medium, WidgetSize.small];

const _shippingLabel = SampleText(
  th: 'ตัวเลือกการจัดส่ง',
  en: 'Shipping options',
);
const _paymentLabel = SampleText(th: 'วิธีชำระเงิน', en: 'Payment method');
const _helper = SampleText(
  th: 'เลือกวิธีรับพัสดุที่สะดวก',
  en: 'Choose how it arrives',
);
const _helperEnd = SampleText(th: 'เลือกแล้ว 3', en: '3 selected');
const _bodyLine = SampleText(
  th: 'จัดส่งปกติ ใช้เวลา 3 ถึง 5 วัน ค่าส่ง ฿40',
  en: 'Standard delivery, 3 to 5 days, ฿40',
);
const _bodyLineTwo = SampleText(
  th: 'จัดส่งด่วน ถึงภายในวันถัดไป ค่าส่ง ฿90',
  en: 'Express delivery, next day, ฿90',
);
const _opensLabel = SampleText(th: 'เปิดอยู่', en: 'Open now');
const _closedLabel = SampleText(th: 'ปิดอยู่', en: 'Closed now');
const _busyLabel = SampleText(th: 'กำลังโหลดตัวเลือก', en: 'Loading options');

final _labels = <RequiredPreset<String>>[
  RequiredPreset('Shipping', (context) => _shippingLabel.of(context)),
  RequiredPreset('Payment', (context) => _paymentLabel.of(context)),
  RequiredPreset('Long', (context) => SampleTexts.message.of(context)),
];

/// The sample body, padded as an app pads its own content: the accordion
/// draws no inset around a body widget.
Widget _bodyLines(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.sm),
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.xs,
    children: [Text(_bodyLine.of(context)), Text(_bodyLineTwo.of(context))],
  ),
);

final _bodies = <RequiredPreset<Widget>>[
  RequiredPreset('Lines', _bodyLines),
  RequiredPreset('Slot', (context) => const StratumSlot(name: 'Body')),
];

final _helperTexts = <Preset<String>>[
  const Preset.none(),
  Preset('Helper', (context) => _helper.of(context)),
  Preset('Long', (context) => SampleTexts.message.of(context)),
];

final _helperEnds = <Preset<String>>[
  const Preset.none(),
  Preset('Count', (context) => _helperEnd.of(context)),
];

final _icons = <Preset<Widget>>[
  const Preset.none(),
  Preset('Truck', (context) => const Icon(PhosphorIconsRegular.truck)),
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
AccordionKnobsArgs _knobs() => AccordionKnobsArgs(
  label: requiredPresetKnob('label', _labels),
  body: requiredPresetKnob('body', _bodies),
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
AccordionKnobsArgs _fixedKnobs() => AccordionKnobsArgs.fixed(
  label: _labels.first,
  body: _bodies.first,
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
StratumAccordion _frameChild(BuildContext context, AccordionKnobsArgs args) =>
    const StratumAccordion(label: 'Shipping options', body: SizedBox());

/// The section at its defaults, closed, the Accessibility scenarios'
/// component.
Widget _accordion(BuildContext context) => SizedBox(
  width: _stageWidth,
  child: StratumAccordion(
    label: _shippingLabel.of(context),
    helperText: _helper.of(context),
    icon: const Icon(PhosphorIconsRegular.truck),
    body: _bodyLines(context),
  ),
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปิดอยู่', en: 'Closed'),
    cue: const SampleText(
      th: 'ลูกศรชี้ไปทางท้ายบรรทัดและไม่เห็นเนื้อหา',
      en: 'The caret points to the end and the body is hidden',
    ),
    build: _accordion,
  ),
  AccessibilityState(
    name: const SampleText(th: 'เปิดอยู่', en: 'Open'),
    cue: const SampleText(
      th: 'ลูกศรชี้ลงและเห็นเนื้อหา',
      en: 'The caret points down and the body shows',
    ),
    build: (context) => SizedBox(
      width: _stageWidth,
      child: StratumAccordion(
        label: _shippingLabel.of(context),
        initiallyExpanded: true,
        body: _bodyLines(context),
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
      child: StratumAccordion(
        label: _shippingLabel.of(context),
        disabled: true,
        body: _bodyLines(context),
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
      child: StratumAccordion(
        label: _shippingLabel.of(context),
        loading: true,
        body: _bodyLines(context),
      ),
    ),
  ),
];

final _openTrigger = MotionTrigger(
  label: const SampleText(th: 'เปิดหัวข้อ', en: 'Open the section'),
  build: (context, triggered) => SizedBox(
    width: _stageWidth,
    child: StratumAccordion(
      label: _shippingLabel.of(context),
      expanded: triggered,
      body: _bodyLines(context),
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
  child: StratumAccordion(
    label: _shippingLabel.of(context),
    helperText: _helper.of(context),
    helperEndText: _helperEnd.of(context),
    icon: const Icon(PhosphorIconsRegular.truck),
    body: _bodyLines(context),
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
  builder: (context, args) => StratumAccordion(
    label: args.label.valueOf(context),
    body: args.body.valueOf(context),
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

const _deliveryHelper = SampleText(
  th: 'เลือกวิธีส่งคำสั่งซื้อของคุณ',
  en: 'Choose how your order is sent',
);
const _deliveryGroup = SampleText(th: 'วิธีจัดส่ง', en: 'Delivery method');
const _standardOption = SampleText(
  th: 'จัดส่งปกติ 2–4 วัน · ฿40',
  en: 'Standard, 2–4 days · ฿40',
);
const _expressOption = SampleText(
  th: 'จัดส่งด่วน วันถัดไป · ฿90',
  en: 'Express, next day · ฿90',
);
const _pickUpOption = SampleText(
  th: 'รับที่ร้าน · ฟรี',
  en: 'Pick up at the store · Free',
);
const _filtersLabel = SampleText(th: 'ตัวกรอง', en: 'Filters');
const _filtersGroup = SampleText(th: 'แสดงเฉพาะ', en: 'Show only');
const _inStockOption = SampleText(th: 'มีสินค้า', en: 'In stock');
const _onSaleOption = SampleText(th: 'ลดราคา', en: 'On sale');
const _freeDeliveryOption = SampleText(th: 'ส่งฟรี', en: 'Free delivery');
const _ratedOption = SampleText(
  th: 'คะแนน 4 ดาวขึ้นไป',
  en: 'Rated 4 stars and up',
);
const _advancedLabel = SampleText(
  th: 'ตั้งค่าขั้นสูง',
  en: 'Advanced settings',
);
const _preferencesGroup = SampleText(th: 'การตั้งค่า', en: 'Preferences');
const _saveDraftsOption = SampleText(
  th: 'บันทึกฉบับร่างอัตโนมัติ',
  en: 'Save drafts automatically',
);
const _readReceiptsOption = SampleText(
  th: 'ส่งการแจ้งว่าอ่านแล้ว',
  en: 'Send read receipts',
);
const _historyLabel = SampleText(th: 'ประวัติคำสั่งซื้อ', en: 'Order history');
const _historyHelper = SampleText(
  th: 'กำลังโหลดคำสั่งซื้อล่าสุด',
  en: 'Loading your recent orders',
);
const _orderRow = SampleText(
  th: 'คำสั่งซื้อ #1042 · 2 รายการ',
  en: 'Order #1042 · 2 items',
);
const _orderPlaced = SampleText(
  th: 'สั่งเมื่อ 12 ธ.ค. · ฿1,280',
  en: 'Placed 12 Dec · ฿1,280',
);

/// The light check icon every Figma example draws.
const _checkIcon = Icon(PhosphorIconsLight.checkCircle);

/// The radio group example's body inset: none on top, the small step on the other sides.
EdgeInsets _radioBodyPadding(BuildContext context) {
  final sm = context.theme.space.sm;
  return EdgeInsets.fromLTRB(sm, 0, sm, sm);
}

/// The checkbox group example's body inset: the 2xs step above and below, the small step at the sides.
EdgeInsets _checkboxBodyPadding(BuildContext context) {
  final space = context.theme.space;
  return EdgeInsets.symmetric(vertical: space.xs2, horizontal: space.sm);
}

/// One Figma example at the stage width.
Widget _figmaAccordion(Widget accordion) =>
    SizedBox(width: _stageWidth, child: accordion);

/// The four Figma examples, in Figma order; each body is a real component.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'Shipping options in a checkout',
    build: (context) => _figmaAccordion(
      StratumAccordion(
        label: _shippingLabel.of(context),
        helperText: _deliveryHelper.of(context),
        icon: _checkIcon,
        style: StratumAccordionStyle.outline,
        size: WidgetSize.large,
        initiallyExpanded: true,
        body: ContainerLayout(
          style: WidgetStyle(padding: _radioBodyPadding(context)),
          child: StratumRadioGroup<String>(
            groupValue: 'standard',
            onChanged: (_) {},
            groupLabel: _deliveryGroup.of(context),
            children: [
              StratumLeftRadio<String>(
                value: 'standard',
                label: _standardOption.of(context),
              ),
              StratumLeftRadio<String>(
                value: 'express',
                label: _expressOption.of(context),
              ),
              StratumLeftRadio<String>(
                value: 'pickUp',
                label: _pickUpOption.of(context),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
  (
    caption: 'A filter list, three selected',
    build: (context) => _figmaAccordion(
      StratumAccordion(
        label: _filtersLabel.of(context),
        helperEndText: _helperEnd.of(context),
        icon: _checkIcon,
        style: StratumAccordionStyle.shaded,
        size: WidgetSize.medium,
        caretSide: StratumAccordionCaretSide.end,
        initiallyExpanded: true,
        body: ContainerLayout(
          style: WidgetStyle(padding: _checkboxBodyPadding(context)),
          child: StratumCheckboxGroup(
            groupLabel: _filtersGroup.of(context),
            style: StratumFieldStyle.shaded,
            size: WidgetSize.medium,
            children: [
              StratumLeftCheckbox(
                value: true,
                label: _inStockOption.of(context),
                onChanged: (_) {},
              ),
              StratumLeftCheckbox(
                value: true,
                label: _onSaleOption.of(context),
                onChanged: (_) {},
              ),
              StratumLeftCheckbox(
                value: true,
                label: _freeDeliveryOption.of(context),
                onChanged: (_) {},
              ),
              StratumLeftCheckbox(
                value: false,
                label: _ratedOption.of(context),
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    ),
  ),
  (
    caption: 'Advanced settings, closed',
    build: (context) => _figmaAccordion(
      StratumAccordion(
        label: _advancedLabel.of(context),
        style: StratumAccordionStyle.simple,
        size: WidgetSize.medium,
        body: StratumToggleGroup(
          groupLabel: _preferencesGroup.of(context),
          size: WidgetSize.medium,
          children: [
            StratumLeftToggle(
              value: true,
              label: _saveDraftsOption.of(context),
              onChanged: (_) {},
            ),
            StratumLeftToggle(
              value: false,
              label: _readReceiptsOption.of(context),
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    ),
  ),
  (
    caption: 'A section still loading',
    build: (context) => _figmaAccordion(
      StratumAccordion(
        label: _historyLabel.of(context),
        helperText: _historyHelper.of(context),
        icon: _checkIcon,
        style: StratumAccordionStyle.outline,
        size: WidgetSize.medium,
        loading: true,
        body: MenuItemRow(
          item: StratumMenuItem.action(
            label: _orderRow.of(context),
            description: _orderPlaced.of(context),
          ),
          size: WidgetSize.medium,
        ),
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
