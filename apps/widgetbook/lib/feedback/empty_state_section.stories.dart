import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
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
import 'empty_state_section_knobs.dart';
import 'state_knobs.dart';

part 'empty_state_section.stories.g.dart';
part 'empty_state_section.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumEmptyStateSection(
  title: 'No files yet',
  description: 'Files you upload show up here.',
  actions: StratumStateActions.buttons(
    primary: StratumFeedbackAction(label: 'Upload a file', onPressed: () {}),
  ),
);

@UsageExample.show()
Widget _centered(BuildContext context) => StratumEmptyStateSection(
  title: 'Inbox is empty',
  description: 'New messages show up here.',
  center: true,
  accent: StratumEmptyStateSectionAccent.light,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40000006-13891',
  ),
  usage: _$usage,
  dos: [
    'Use it when a panel, list, sidebar, or modal body has nothing to show '
        'yet, such as an empty inbox.',
    'Name what is missing in the title in plain words, such as "No files '
        'yet".',
    'Add one action only when the user can fill the space from here.',
  ],
  donts: [
    'Use it when an empty, error, or success state fills a page or a main '
        'section; use the state section.',
    'Use it while content is loading; use a list skeleton.',
    'Explain more than one sentence; it sits in a small container.',
  ],
  accessibility: [
    'A screen reader reads the title, then the description; the icon, also '
        'one you pass, is decorative.',
    'At the start or full width stacked, Tab reaches the primary, '
        'secondary, then tertiary action; centered, at the end, or full '
        'width, it reaches tertiary, secondary, then primary; the section '
        'takes no focus of its own.',
    'The title and description wrap inside the container and at any text '
        'scale.',
    'Each state kind differs by icon shape as well as color.',
  ],
);

const meta = Meta(
  StratumEmptyStateSection.new,
  argsType: EmptyStateSectionKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Empty state section',
  path: CatalogFolder.state,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

final _customStyles = <Preset<StratumEmptyStateSectionCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumEmptyStateSectionCustomStyle(
      titleColor: context.theme.color.text.color.brand,
      descriptionColor: context.theme.color.text.defaults.primary,
      iconColor: context.theme.color.icon.color.brand,
    ),
  ),
  Preset(
    'Primary description',
    (context) => StratumEmptyStateSectionCustomStyle(
      descriptionColor: context.theme.color.text.defaults.primary,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
EmptyStateSectionKnobsArgs _knobs() => EmptyStateSectionKnobsArgs(
  title: RequiredPresetArg(noContentTitle, name: 'title', values: stateTitles),
  description: RequiredPresetArg(
    emptyInboxDescription,
    name: 'description',
    values: stateDescriptions,
  ),
  icon: presetKnob('icon', stateIcons),
  stateIconColor: presetKnob('stateIconColor', stateIconColors),
  brandMark: EnumArg<SlotPreset>(
    SlotPreset.none,
    name: 'brandMark',
    values: SlotPreset.values,
  ),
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
EmptyStateSectionKnobsArgs _fixedKnobs() => EmptyStateSectionKnobsArgs.fixed(
  title: stateTitles.first,
  description: stateDescriptions.first,
  icon: stateIcons.first,
  stateIconColor: stateIconColors.first,
  actions: stateActionPresets.first,
  customWidth: stateCustomWidths.first,
  customHeight: stateCustomHeights.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumEmptyStateSection _frameChild(
  BuildContext context,
  EmptyStateSectionKnobsArgs args,
) => const StratumEmptyStateSection(
  title: 'Nothing here yet',
  description: 'Add one',
);

/// An empty state section with the texts the stories share.
StratumEmptyStateSection _state(
  BuildContext context, {
  StratumEmptyStateSectionAccent accent = StratumEmptyStateSectionAccent.strong,
  StratumStateKind stateKind = StratumStateKind.brand,
  WidgetSize? size,
  bool center = false,
  SampleText title = SampleTexts.title,
  SampleText description = SampleTexts.message,
  StratumStateActions? actions,
}) => StratumEmptyStateSection(
  title: title.of(context),
  description: description.of(context),
  center: center,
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

/// The empty state section of the Accessibility scenarios: a short message
/// with two actions, so it fits a stage at 200% text.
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

/// A cell's width: an empty state section fills its parent, so a wrapping row
/// needs one.
const _cellWidth = 340.0;

VariantCell _cell(String caption, Widget state) => VariantCell(
  caption: caption,
  child: SizedBox(width: _cellWidth, child: state),
);

/// Every accent, kind, size, and action position, one section per group.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'accent',
      cells: [
        for (final accent in StratumEmptyStateSectionAccent.values)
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
          StratumEmptyStateSection(
            title: SampleTexts.title.of(context),
            description: SampleTexts.message.of(context),
            icon: const Icon(PhosphorIconsRegular.bell),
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

const _chatScenario = 'Chat - empty inbox in a side panel';
const _foodScenario = 'Food delivery - no past orders in a list';
const _storageScenario = 'Cloud storage - no files in an upload dialog';

const _inboxHeading = SampleText(th: 'กล่องข้อความ', en: 'Inbox');
const _inboxTitle = SampleText(th: 'ไม่มีข้อความ', en: 'No messages');
const _inboxBody = SampleText(
  th: 'ข้อความใหม่จะแสดงที่นี่',
  en: 'New messages show up here.',
);

const _ordersHeading = SampleText(th: 'ประวัติการสั่งซื้อ', en: 'Past orders');
const _ordersTitle = SampleText(th: 'ยังไม่เคยสั่งอาหาร', en: 'No orders yet');
const _ordersBody = SampleText(
  th: 'ออเดอร์ที่ผ่านมาจะแสดงที่นี่',
  en: 'Your past orders show up here.',
);
const _browseShops = SampleText(th: 'ดูร้านอาหาร', en: 'Browse shops');

const _uploadHeading = SampleText(th: 'อัปโหลดไฟล์', en: 'Upload a file');
const _filesTitle = SampleText(th: 'ยังไม่มีไฟล์', en: 'No files yet');
const _filesBody = SampleText(
  th: 'ไฟล์ที่อัปโหลดจะแสดงที่นี่',
  en: 'Files you upload show up here.',
);
const _chooseFile = SampleText(th: 'เลือกไฟล์', en: 'Choose a file');

/// A panel of [heading] over [state], the way a small container shows one.
Widget _panel(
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

Widget _chatScene(BuildContext context) => _panel(
  context,
  heading: _inboxHeading,
  state: _state(
    context,
    accent: StratumEmptyStateSectionAccent.light,
    stateKind: StratumStateKind.search,
    center: true,
    title: _inboxTitle,
    description: _inboxBody,
  ),
);

Widget _foodScene(BuildContext context) => _panel(
  context,
  heading: _ordersHeading,
  state: _state(
    context,
    title: _ordersTitle,
    description: _ordersBody,
    actions: quietButtons(context: context, primary: _browseShops),
  ),
);

Widget _storageScene(BuildContext context) => _panel(
  context,
  heading: _uploadHeading,
  state: _state(
    context,
    accent: StratumEmptyStateSectionAccent.medium,
    center: true,
    title: _filesTitle,
    description: _filesBody,
    actions: quietButtons(context: context, primary: _chooseFile),
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: stateRingPlaygroundSetup,
  builder: (context, args) => StratumEmptyStateSection(
    title: args.title.valueOf(context),
    description: args.description.valueOf(context),
    icon: args.icon.build(context),
    center: args.center,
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
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ExampleScenario(name: _storageScenario, scene: _storageScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
