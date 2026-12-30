import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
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
import 'bottom_actions_knobs.dart';

part 'bottom_actions.stories.g.dart';
part 'bottom_actions.stories.usage.g.dart';

/// The callback the shown usage code passes for the main action; it saves
/// nothing.
void confirmSave() {}

/// The callback the shown usage code passes for the supporting action; the app
/// closes its own sheet here.
void dismissSheet() {}

@UsageExample.show()
Widget _example(BuildContext context) => StratumBottomActions(
  secondaryButton: StratumButton(
    label: 'Cancel',
    style: StratumButtonStyle.outline,
    onPressed: dismissSheet,
  ),
  primaryButton: StratumButton(label: 'Save', onPressed: confirmSave),
  size: WidgetSize.large,
  safeArea: true,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=4001-22262',
  ),
  usage: _$usage,
  dos: [
    'Show two or three buttons in most cases: all four at once causes '
        'decision fatigue.',
    'Turn the safe area on whenever the bar sits at the bottom edge of a '
        'mobile screen.',
    'Give each button its own style: the bar draws none, and keeps each '
        'button\'s look, states, and motion. Set the size on the bar to size '
        'every button at once.',
    'Place a filled brand button in the primary role and a destructive '
        'button in the negative role.',
  ],
  donts: [
    'Use it for actions that belong in the top bar; that takes the top '
        'navigation.',
    'Use it for a single action that can sit inline with the content; that '
        'takes the Button.',
    'Swap the destructive action into the spot the main action usually '
        'holds: users tap that spot by habit.',
  ],
  accessibility: [
    'The bar adds no screen-reader node of its own while enabled; each '
        'action reads as its own button, in the order it shows on screen.',
    'Tab moves through the actions in that on-screen order; a row mirrors '
        'under right-to-left text and a column does not.',
    'At large text sizes the actions wrap or stack, so no label is cut off.',
    'While disabled, the content fades, every action refuses input, and one '
        'disabled node reads above them.',
    'Each action keeps its own target size, contrast, and motion.',
  ],
);

const meta = Meta(StratumBottomActions.new, argsType: BottomActionsKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Bottom actions',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width of the Figma frame the bar is drawn in.
const _barWidth = 420.0;

/// The width of the narrow column the `Narrow column` preset sets.
const _narrowColumnWidth = 280.0;

const _confirmLabel = SampleText(th: 'ยืนยัน', en: 'Confirm');
const _backLabel = SampleText(th: 'ย้อนกลับ', en: 'Back');
const _laterLabel = SampleText(th: 'ไว้ทีหลัง', en: 'Not now');
const _deleteLabel = SampleText(th: 'ลบ', en: 'Delete');

StratumButton _button(
  BuildContext context,
  SampleText label,
  StratumButtonStyle style,
) => StratumButton(label: label.of(context), style: style, onPressed: () {});

Widget _primaryButton(BuildContext context) =>
    _button(context, _confirmLabel, StratumButtonStyle.filledBrand);

Widget _secondaryButton(BuildContext context) =>
    _button(context, _backLabel, StratumButtonStyle.outline);

Widget _tertiaryButton(BuildContext context) =>
    _button(context, _laterLabel, StratumButtonStyle.ghost);

Widget _negativeButton(BuildContext context) =>
    _button(context, _deleteLabel, StratumButtonStyle.destructive);

final _filledBrandPreset = Preset<Widget>(
  'Filled brand button',
  _primaryButton,
);

final _outlinePreset = Preset<Widget>('Outline button', _secondaryButton);

final _primaryButtons = <Preset<Widget>>[
  const Preset.none(),
  _filledBrandPreset,
];

final _secondaryButtons = <Preset<Widget>>[const Preset.none(), _outlinePreset];

final _tertiaryButtons = <Preset<Widget>>[
  const Preset.none(),
  Preset('Ghost button', _tertiaryButton),
];

final _negativeButtons = <Preset<Widget>>[
  const Preset.none(),
  Preset('Destructive button', _negativeButton),
];

final _slots = <Preset<Widget>>[
  const Preset.none(),
  Preset('Slot', (context) => const StratumSlot(name: 'Slot')),
];

final _customStyles = <Preset<StratumBottomActionsStyle>>[
  const Preset.none(),
  Preset(
    'Padding',
    (context) => StratumBottomActionsStyle(
      padding: EdgeInsets.all(context.theme.space.xl),
    ),
  ),
  Preset(
    'Spacing',
    (context) => StratumBottomActionsStyle(spacing: context.theme.space.xs),
  ),
  Preset(
    'Run spacing',
    (context) => StratumBottomActionsStyle(runSpacing: context.theme.space.xl),
  ),
  Preset(
    'Vertical spacing',
    (context) =>
        StratumBottomActionsStyle(verticalSpacing: context.theme.space.xl),
  ),
  Preset(
    'Narrow column',
    (context) =>
        const StratumBottomActionsStyle(maxVerticalWidth: _narrowColumnWidth),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
///
/// The primary and secondary roles start on their buttons, so the bar opens
/// on the pair most screens use.
BottomActionsKnobsArgs _knobs() => BottomActionsKnobsArgs(
  primaryButton: PresetArg(
    _filledBrandPreset,
    name: 'primaryButton',
    values: _primaryButtons,
  ),
  secondaryButton: PresetArg(
    _outlinePreset,
    name: 'secondaryButton',
    values: _secondaryButtons,
  ),
  tertiaryButton: presetKnob('tertiaryButton', _tertiaryButtons),
  negativeButton: presetKnob('negativeButton', _negativeButtons),
  slot: presetKnob('slot', _slots),
  customWidth: presetKnob('customWidth', bottomActionsCustomWidthPresets),
  customHeight: presetKnob('customHeight', bottomActionsCustomHeightPresets),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
BottomActionsKnobsArgs _fixedKnobs() => BottomActionsKnobsArgs.fixed(
  primaryButton: _primaryButtons.first,
  secondaryButton: _secondaryButtons.first,
  tertiaryButton: _tertiaryButtons.first,
  negativeButton: _negativeButtons.first,
  slot: _slots.first,
  customWidth: bottomActionsCustomWidthPresets.first,
  customHeight: bottomActionsCustomHeightPresets.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumBottomActions _frameChild(
  BuildContext context,
  BottomActionsKnobsArgs args,
) => const StratumBottomActions();

/// A bar at the Figma frame's width, so its fill-width actions have a width to
/// share.
Widget _framed(Widget bar) => SizedBox(width: _barWidth, child: bar);

/// The bar with its main and supporting actions, the Accessibility
/// scenarios' component.
Widget _bar(BuildContext context) => _framed(
  StratumBottomActions(
    primaryButton: _primaryButton(context),
    secondaryButton: _secondaryButton(context),
    size: WidgetSize.large,
  ),
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive action'),
    cue: const SampleText(
      th: 'ข้อความ ลบ และตำแหน่งแรกสุดของแถว',
      en: 'The label Delete, placed first in the row',
    ),
    build: (context) => _framed(
      StratumBottomActions(
        negativeButton: _negativeButton(context),
        primaryButton: _primaryButton(context),
        size: WidgetSize.large,
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ปุ่มจางลงและไม่รับการกด',
      en: 'The actions fade and take no press',
    ),
    build: (context) => _framed(
      StratumBottomActions(
        primaryButton: _primaryButton(context),
        secondaryButton: _secondaryButton(context),
        size: WidgetSize.large,
        disabled: true,
      ),
    ),
  ),
];

Widget _fullBar(
  BuildContext context, {
  required StratumBottomActionsPosition position,
  required bool reverse,
}) => _framed(
  StratumBottomActions(
    primaryButton: _primaryButton(context),
    secondaryButton: _secondaryButton(context),
    tertiaryButton: _tertiaryButton(context),
    negativeButton: _negativeButton(context),
    position: position,
    reverse: reverse,
    size: WidgetSize.large,
  ),
);

/// One section per position, each drawing the bar with `reverse` off then on,
/// then the bar with a slot.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final position in StratumBottomActionsPosition.values)
      VariantSection(
        title: position.name,
        cells: [
          for (final reverse in const [false, true])
            VariantCell(
              caption: 'reverse $reverse',
              child: _fullBar(context, position: position, reverse: reverse),
            ),
        ],
      ),
    VariantSection(
      title: 'slot',
      cells: [
        VariantCell(
          caption: 'large',
          child: _framed(
            const StratumBottomActions(
              slot: StratumSlot(name: 'Slot'),
              size: WidgetSize.large,
            ),
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      playgroundSetup(context, _framed(child), args),
  builder: (context, args) => StratumBottomActions(
    primaryButton: args.primaryButton.build(context),
    secondaryButton: args.secondaryButton.build(context),
    tertiaryButton: args.tertiaryButton.build(context),
    negativeButton: args.negativeButton.build(context),
    slot: args.slot.build(context),
    position: args.position,
    reverse: args.reverse,
    safeArea: args.safeArea,
    windowSize: args.windowSize,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    customStyle: args.customStyle.build(context),
  ),
);

/// Every position with `reverse` off and on, and the slot.
final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _bar, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _bankScenario = 'Banking: confirm a transfer';
const _shopScenario = 'Shopping: checkout in a bottom sheet';
const _settingsScenario = 'Settings: discard or save';

const _transferTitle = SampleText(
  th: 'โอนเงิน ฿2,500 ให้สมชาย',
  en: 'Transfer ฿2,500 to Somchai',
);
const _transferNote = SampleText(
  th: 'ค่าธรรมเนียม ฿0 โอนถึงทันที',
  en: 'No fee, arrives right away',
);
const _transferCancel = SampleText(th: 'ยกเลิก', en: 'Cancel');
const _transferConfirm = SampleText(th: 'ยืนยันการโอน', en: 'Confirm transfer');
const _orderTitle = SampleText(th: 'สรุปคำสั่งซื้อ', en: 'Order summary');
const _orderTotal = SampleText(th: 'รวมทั้งหมด ฿1,240', en: 'Total ฿1,240');
const _pay = SampleText(th: 'ชำระเงิน', en: 'Pay now');
const _addPromo = SampleText(th: 'ใส่รหัสส่วนลด', en: 'Add a promo code');
const _saveForLater = SampleText(th: 'เก็บไว้ดูทีหลัง', en: 'Save for later');
const _profileTitle = SampleText(th: 'แก้ไขโปรไฟล์', en: 'Edit profile');
const _profileNote = SampleText(
  th: 'คุณมีการเปลี่ยนแปลงที่ยังไม่ได้บันทึก',
  en: 'You have unsaved changes',
);
const _discard = SampleText(th: 'ทิ้งการเปลี่ยนแปลง', en: 'Discard changes');
const _keepEditing = SampleText(th: 'แก้ไขต่อ', en: 'Keep editing');
const _save = SampleText(th: 'บันทึก', en: 'Save');

Widget _scene(
  BuildContext context, {
  required SampleText title,
  required SampleText note,
  required Widget bar,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(title.of(context)), Text(note.of(context)), bar],
);

Widget _bankScene(BuildContext context) => _scene(
  context,
  title: _transferTitle,
  note: _transferNote,
  bar: StratumBottomActions(
    secondaryButton: _button(
      context,
      _transferCancel,
      StratumButtonStyle.outline,
    ),
    primaryButton: _button(
      context,
      _transferConfirm,
      StratumButtonStyle.filledBrand,
    ),
    size: WidgetSize.large,
    safeArea: true,
  ),
);

Widget _shopScene(BuildContext context) => _scene(
  context,
  title: _orderTitle,
  note: _orderTotal,
  bar: StratumBottomActions(
    position: StratumBottomActionsPosition.vertical,
    primaryButton: _button(context, _pay, StratumButtonStyle.filledBrand),
    secondaryButton: _button(context, _addPromo, StratumButtonStyle.outline),
    tertiaryButton: _button(context, _saveForLater, StratumButtonStyle.ghost),
    size: WidgetSize.large,
  ),
);

Widget _settingsScene(BuildContext context) => _scene(
  context,
  title: _profileTitle,
  note: _profileNote,
  bar: StratumBottomActions(
    negativeButton: _button(context, _discard, StratumButtonStyle.destructive),
    secondaryButton: _button(context, _keepEditing, StratumButtonStyle.outline),
    primaryButton: _button(context, _save, StratumButtonStyle.filledBrand),
    size: WidgetSize.large,
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
