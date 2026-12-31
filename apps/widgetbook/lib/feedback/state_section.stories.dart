import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'state_section_knobs.dart';
import 'state_knobs.dart';

part 'state_section.stories.g.dart';
part 'state_section.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumStateSection(
  title: 'Your cart is empty',
  description: 'Add something you like and it shows up here.',
  center: true,
  illustration: StratumIllustration.decorative(
    StratumIllustrationName.listIsEmpty,
  ),
  actions: StratumStateActions.buttons(
    primary: StratumFeedbackAction(label: 'Start shopping', onPressed: () {}),
  ),
);

@UsageExample.show()
Widget _failed(BuildContext context) => StratumStateSection(
  title: 'Could not load transactions',
  description: 'Check your connection and try again.',
  type: StratumStateSectionType.icon,
  stateKind: StratumStateKind.negative,
  actions: StratumStateActions.buttons(
    primary: StratumFeedbackAction(label: 'Retry', onPressed: () {}),
    secondary: StratumFeedbackAction(label: 'Get help', onPressed: () {}),
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55982-98855',
  ),
  usage: _$usage,
  dos: [
    'Use it when a page or main area has no results, failed to load, or has '
        'no content before first use.',
    'Write the title in active voice, naming the situation, such as '
        '"Nothing here yet".',
    'Offer at most two actions: the way forward first, the lesser one '
        'second.',
  ],
  donts: [
    'Use it in a small panel, list, sidebar, or modal; use the empty state '
        'section.',
    'Use it while content is loading; use a list skeleton.',
    'Put the message only in the illustration; the title carries it.',
  ],
  accessibility: [
    'A screen reader reads the title as a heading, then the description; '
        'the illustration, the state icon, and an icon you pass are '
        'decorative.',
    'At the start or full width stacked, Tab reaches the primary, '
        'secondary, then tertiary action; centered, at the end, or full '
        'width, it reaches tertiary, secondary, then primary; a slot you '
        'pass keeps its own focus.',
    'The title and description wrap at any text scale, and the section grows '
        'taller to hold them.',
    'Each state kind differs by icon shape as well as color.',
  ],
);

const meta = Meta(StratumStateSection.new, argsType: StateSectionKnobs.new);

final componentMeta = ComponentMeta(
  name: 'State section',
  path: CatalogFolder.state,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _customStyles = <Preset<StratumStateSectionCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumStateSectionCustomStyle(
      titleColor: context.theme.color.text.color.brand,
      descriptionColor: context.theme.color.text.defaults.primary,
      iconColor: context.theme.color.icon.color.brand,
    ),
  ),
  Preset(
    'Primary description',
    (context) => StratumStateSectionCustomStyle(
      descriptionColor: context.theme.color.text.defaults.primary,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
StateSectionKnobsArgs _knobs() => StateSectionKnobsArgs(
  title: RequiredPresetArg(
    nothingFoundTitle,
    name: 'title',
    values: stateTitles,
  ),
  description: RequiredPresetArg(
    perfectWorldDescription,
    name: 'description',
    values: stateDescriptions,
  ),
  illustration: PresetArg(
    noMessagesIllustration,
    name: 'illustration',
    values: stateIllustrations,
  ),
  icon: presetKnob('icon', stateIcons),
  brandMark: EnumArg<SlotPreset>(
    SlotPreset.none,
    name: 'brandMark',
    values: SlotPreset.values,
  ),
  stateIconColor: presetKnob('stateIconColor', stateIconColors),
  actions: PresetArg(
    shortButtonsAction,
    name: 'actions',
    values: stateActionPresets,
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: stateSizes),
  customWidth: presetKnob('customWidth', stateCustomWidths),
  customHeight: presetKnob('customHeight', stateCustomHeights),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
StateSectionKnobsArgs _fixedKnobs() => StateSectionKnobsArgs.fixed(
  title: stateTitles.first,
  description: stateDescriptions.first,
  illustration: stateIllustrations.first,
  icon: stateIcons.first,
  stateIconColor: stateIconColors.first,
  actions: stateActionPresets.first,
  customWidth: stateCustomWidths.first,
  customHeight: stateCustomHeights.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumStateSection _frameChild(
  BuildContext context,
  StateSectionKnobsArgs args,
) => const StratumStateSection(
  title: 'Nothing here yet',
  description: 'Add one',
);

const _illustration = StratumIllustration.decorative(
  StratumIllustrationName.listIsEmpty,
);

/// A state section with the texts the stories share; the icon type unless
/// [type] says otherwise.
StratumStateSection _state(
  BuildContext context, {
  StratumStateSectionType type = StratumStateSectionType.icon,
  StratumStateSectionAccent accent = StratumStateSectionAccent.strong,
  StratumStateKind stateKind = StratumStateKind.positive,
  WidgetSize? size,
  bool center = false,
  SampleText title = SampleTexts.title,
  SampleText description = SampleTexts.message,
  StratumStateActions? actions,
}) => StratumStateSection(
  title: title.of(context),
  description: description.of(context),
  illustration: type == StratumStateSectionType.illustration
      ? _illustration
      : null,
  center: center,
  type: type,
  accent: accent,
  stateKind: stateKind,
  size: size,
  actions: actions,
);

StratumStateActions _quiet(
  BuildContext context, {
  bool secondary = false,
  StratumBottomActionsPosition? position,
}) => quietButtons(
  context: context,
  primary: StateTexts.addItem,
  secondary: secondary ? StateTexts.learnMore : null,
  position: position,
);

/// The state section of the Accessibility scenarios: a short message with
/// two actions, so it fits a stage at 200% text.
Widget _full(BuildContext context) => _state(
  context,
  title: StateTexts.nothingHere,
  description: StateTexts.addFirst,
  size: WidgetSize.small,
  actions: _quiet(context, secondary: true),
);

const _kindNames = {
  StratumStateKind.positive: SampleText(th: 'สำเร็จ', en: 'Positive'),
  StratumStateKind.info: SampleText(th: 'ข้อมูล', en: 'Info'),
  StratumStateKind.warning: SampleText(th: 'คำเตือน', en: 'Warning'),
  StratumStateKind.negative: SampleText(th: 'ผิดพลาด', en: 'Negative'),
  StratumStateKind.search: SampleText(th: 'ค้นหา', en: 'Search'),
  StratumStateKind.brand: SampleText(th: 'แบรนด์', en: 'Brand'),
};

const _kindCues = {
  StratumStateKind.positive: SampleText(
    th: 'เครื่องหมายถูก',
    en: 'A check mark',
  ),
  StratumStateKind.info: SampleText(th: 'ตัวอักษร i', en: 'A letter i'),
  StratumStateKind.warning: SampleText(
    th: 'เครื่องหมายตกใจในสี่เหลี่ยมข้าวหลามตัด',
    en: 'An exclamation mark in a diamond',
  ),
  StratumStateKind.negative: SampleText(
    th: 'เครื่องหมายตกใจในสามเหลี่ยม',
    en: 'An exclamation mark in a triangle',
  ),
  StratumStateKind.search: SampleText(th: 'แว่นขยาย', en: 'A magnifier'),
  StratumStateKind.brand: SampleText(th: 'โลโก้แบรนด์', en: 'The brand logo'),
};

/// One state per kind, each with the icon shape that tells it apart without
/// color.
final _kindStates = [
  for (final kind in StratumStateKind.values)
    AccessibilityState(
      name: _kindNames[kind]!,
      cue: _kindCues[kind]!,
      build: (context) => _state(
        context,
        stateKind: kind,
        title: StateTexts.nothingHere,
        description: StateTexts.addFirst,
        size: WidgetSize.small,
      ),
    ),
];

/// A cell's width: a state section fills its parent, so a wrapping row needs
/// one.
const _cellWidth = 340.0;

VariantCell _cell(String caption, Widget state) => VariantCell(
  caption: caption,
  child: SizedBox(width: _cellWidth, child: state),
);

/// Every type, accent, kind, size, and action position, one section per
/// group.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'type',
      cells: [
        for (final type in StratumStateSectionType.values)
          _cell(type.name, _state(context, type: type)),
      ],
    ),
    VariantSection(
      title: 'accent',
      cells: [
        for (final accent in StratumStateSectionAccent.values)
          _cell(accent.name, _state(context, accent: accent)),
      ],
    ),
    VariantSection(
      title: 'stateKind',
      cells: [
        for (final kind in StratumStateKind.values)
          _cell(kind.name, _state(context, stateKind: kind)),
      ],
    ),
    VariantSection(
      title: 'icon',
      cells: [
        _cell(
          'Bell',
          StratumStateSection(
            title: SampleTexts.title.of(context),
            description: SampleTexts.message.of(context),
            icon: const Icon(PhosphorIconsRegular.bell),
            type: StratumStateSectionType.icon,
            center: false,
          ),
        ),
      ],
    ),
    VariantSection(
      title: 'size',
      cells: [
        for (final size in stateSizes)
          _cell(size.name, _state(context, size: size)),
      ],
    ),
    VariantSection(
      title: 'center',
      cells: [
        for (final center in [false, true])
          _cell('$center', _state(context, center: center)),
      ],
    ),
    VariantSection(
      title: 'actions position',
      cells: [
        for (final position in StratumBottomActionsPosition.values)
          _cell(
            position.name,
            _state(
              context,
              actions: _quiet(context, secondary: true, position: position),
            ),
          ),
      ],
    ),
  ],
);

const _shopScenario = 'E-commerce - empty cart';
const _bankScenario = 'Banking - transactions failed to load';
const _foodScenario = 'Food delivery - no dish matches the search';

const _cartHeading = SampleText(th: 'ตะกร้าสินค้า', en: 'Your cart');
const _cartTitle = SampleText(
  th: 'ตะกร้าของคุณว่างเปล่า',
  en: 'Your cart is empty',
);
const _cartBody = SampleText(
  th: 'เพิ่มสินค้าที่ชอบแล้วจะแสดงที่นี่',
  en: 'Add something you like and it shows up here.',
);
const _startShopping = SampleText(th: 'เริ่มช้อปปิ้ง', en: 'Start shopping');

const _historyHeading = SampleText(th: 'รายการเดินบัญชี', en: 'Transactions');
const _failTitle = SampleText(
  th: 'โหลดรายการไม่สำเร็จ',
  en: 'Could not load transactions',
);
const _failBody = SampleText(
  th: 'ตรวจสอบอินเทอร์เน็ตแล้วลองอีกครั้ง',
  en: 'Check your connection and try again.',
);
const _retry = SampleText(th: 'ลองอีกครั้ง', en: 'Retry');
const _getHelp = SampleText(th: 'ติดต่อเรา', en: 'Get help');

const _searchHeading = SampleText(th: 'ค้นหาเมนู', en: 'Search the menu');
const _searchTitle = SampleText(
  th: 'ไม่พบ "ต้มข่าไก่"',
  en: 'No match for "tom kha"',
);
const _searchBody = SampleText(
  th: 'ลองสะกดคำอื่น หรือเลือกจากหมวดหมู่',
  en: 'Try another spelling or browse the categories.',
);
const _browse = SampleText(th: 'ดูหมวดหมู่', en: 'Browse categories');

/// A screen of [heading] over [state], the way a page shows one.
Widget _screen(
  BuildContext context, {
  required SampleText heading,
  required Widget state,
}) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(heading.of(context)), state],
);

Widget _shopScene(BuildContext context) => _screen(
  context,
  heading: _cartHeading,
  state: _state(
    context,
    type: StratumStateSectionType.illustration,
    center: true,
    title: _cartTitle,
    description: _cartBody,
    actions: quietButtons(context: context, primary: _startShopping),
  ),
);

Widget _bankScene(BuildContext context) => _screen(
  context,
  heading: _historyHeading,
  state: _state(
    context,
    stateKind: StratumStateKind.negative,
    title: _failTitle,
    description: _failBody,
    actions: quietButtons(
      context: context,
      primary: _retry,
      secondary: _getHelp,
    ),
  ),
);

Widget _foodScene(BuildContext context) => _screen(
  context,
  heading: _searchHeading,
  state: _state(
    context,
    stateKind: StratumStateKind.search,
    accent: StratumStateSectionAccent.medium,
    center: true,
    title: _searchTitle,
    description: _searchBody,
    actions: quietButtons(context: context, primary: _browse),
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: stateRingPlaygroundSetup,
  builder: (context, args) => StratumStateSection(
    title: args.title.valueOf(context),
    description: args.description.valueOf(context),
    illustration: args.illustration.build(context),
    icon: args.icon.build(context),
    center: args.center,
    type: args.type,
    accent: args.accent,
    stateKind: args.stateKind,
    stateIconColor: args.stateIconColor.build(context),
    brandMark: slotFor(context, args.brandMark, name: 'brand mark'),
    actions: args.actions.build(context),
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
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
  scenarios: accessibilityScenarios(build: _full, states: _kindStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _foodScenario, scene: _foodScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
