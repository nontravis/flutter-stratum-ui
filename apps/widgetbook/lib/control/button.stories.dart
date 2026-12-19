import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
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
import 'button_knobs.dart';

part 'button.stories.g.dart';
part 'button.stories.usage.g.dart';

/// The callback the shown usage code passes; it saves nothing.
void saveChanges() {}

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumButton(label: 'Save changes', onPressed: saveChanges);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55483-24307',
  ),
  usage: _$usage,
  dos: [
    'Write the label in sentence case and name what will happen, such as '
        '"Add to cart", in one to three words.',
    'Add the object to the semantic label when one label repeats on a '
        'screen, such as "Edit address".',
    'Let the label wrap: give the button a tight width or a larger text '
        'scale and it grows taller.',
  ],
  donts: [
    'Use a generic label such as "OK" or "Yes": the user must read around the '
        'button to learn what it does.',
    'Cut the label with an ellipsis; rewrite a longer label instead.',
    'Use it when one recognizable glyph names the action; that takes the '
        'IconButton.',
  ],
  accessibility: [
    'A screen reader reads the semantic label, else the label, as the name of '
        'one button node, followed by the badge text and, after a comma, the '
        'key names of its shortcut while its caps show, with its enabled, '
        'disabled, and focused states.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button.',
    'The button binds no key of its shortcut: a scope above runs it, and with '
        'no action of its own a tap runs it too.',
    'The target grows to the platform minimum around the drawn size, and the '
        'label scales and wraps with the text size.',
    'While loading, the button keeps its size, place, and Tab stop but runs '
        'nothing on a tap, Enter, or Space; a screen reader reads the name, '
        'then the loading label, or the percent once progress shows.',
    'The hover and press change jumps when motion is reduced, and the '
        'spinner stops on a still frame.',
  ],
);

const meta = Meta(StratumButton.new, argsType: ButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma Button set draws; the button has no other step.
const _buttonSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

const _saveLabel = SampleText(th: 'บันทึกการเปลี่ยนแปลง', en: 'Save changes');
const _savingLabel = SampleText(th: 'กำลังบันทึก', en: 'Saving');
final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Saving', (context) => _savingLabel.of(context)),
];

final _customStyles = <Preset<StratumButtonCustomStyle>>[
  const Preset.none(),
  Preset(
    'Taller',
    (context) => const StratumButtonCustomStyle(height: 64, iconSide: 28),
  ),
  Preset(
    'Square corners',
    (context) =>
        const StratumButtonCustomStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand colors',
    (context) => StratumButtonCustomStyle(
      background: context.theme.color.background.subtle.brand,
      foreground: context.theme.color.text.color.brand,
      borderColor: context.theme.color.border.color.brand,
    ),
  ),
];

/// The shortcut the scenes and the variants show on a button.
final _saveShortcut = StratumKeyboardShortcut(
  id: 'save',
  keys: const [StratumKey.primary(), StratumKey.character('S')],
  onInvoked: () {},
);

/// [button] under a scope that declares [_saveShortcut].
Widget _inSaveScope(Widget button) =>
    StratumShortcutScope(shortcuts: [_saveShortcut], child: button);

/// [playgroundSetup] with every shortcut preset declared in a scope around the
/// button, so the one a knob picks can run and draw its caps; the presets
/// build below the callback report the setup adds.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => StratumShortcutScope(
      shortcuts: [
        for (final preset in buttonShortcutPresets) ?preset.build(context),
      ],
      child: child,
    ),
  ),
  args,
);

/// A fresh set of knobs: one per constructor param, in constructor order.
ButtonKnobsArgs _knobs() => ButtonKnobsArgs(
  leadingIcon: presetKnob('leadingIcon', buttonIconPresets),
  trailingIcon: presetKnob('trailingIcon', buttonIconPresets),
  badgeText: presetKnob('badgeText', buttonBadgePresets),
  shortcut: presetKnob('shortcut', buttonShortcutPresets),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _buttonSizes),
  customWidth: presetKnob('customWidth', buttonCustomWidthPresets),
  customHeight: presetKnob('customHeight', buttonCustomHeightPresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  progress: NullableDoubleArg(
    null,
    name: 'progress',
    style: const SliderDoubleArgStyle(min: 0, max: 1, divisions: 100),
  ),
  customStyle: presetKnob('customStyle', _customStyles),
  metrics: presetKnob('metrics', buttonMetricsPresets),
  spinnerMetrics: presetKnob('spinnerMetrics', buttonSpinnerMetricsPresets),
  progressBarMetrics: presetKnob('progressBarMetrics', buttonBarMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ButtonKnobsArgs _fixedKnobs() => ButtonKnobsArgs.fixed(
  leadingIcon: buttonIconPresets.first,
  trailingIcon: buttonIconPresets.first,
  badgeText: buttonBadgePresets.first,
  shortcut: buttonShortcutPresets.first,
  loadingLabel: _loadingLabels.first,
  customStyle: _customStyles.first,
  customWidth: buttonCustomWidthPresets.first,
  customHeight: buttonCustomHeightPresets.first,
  metrics: buttonMetricsPresets.first,
  spinnerMetrics: buttonSpinnerMetricsPresets.first,
  progressBarMetrics: buttonBarMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumButton _frameChild(BuildContext context, ButtonKnobsArgs args) =>
    const StratumButton(label: 'Save changes');

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) =>
    StratumButton(label: _saveLabel.of(context), onPressed: () {});

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive'),
    cue: const SampleText(
      th: 'ข้อความและสิ่งที่จะถูกลบ',
      en: 'The label and the object it removes',
    ),
    build: (context) => StratumButton(
      label: const SampleText(
        th: 'ลบความคิดเห็น',
        en: 'Delete comment',
      ).of(context),
      style: StratumButtonStyle.destructive,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumButton(
      label: _saveLabel.of(context),
      disabled: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนข้อความ',
      en: 'The spinner shape in place of the label',
    ),
    build: (context) => StratumButton(
      label: _saveLabel.of(context),
      loading: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ความคืบหน้า', en: 'Progress'),
    cue: const SampleText(th: 'ความยาวของแถบ 40%', en: 'The bar filled to 40%'),
    build: (context) => StratumButton(
      label: _saveLabel.of(context),
      loading: true,
      progress: 0.4,
      onPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนปุ่ม',
    en: 'Rest the pointer on the button',
  ),
  build: (context, triggered) => StratumButton(
    label: _saveLabel.of(context),
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// The states one Variants row draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  bool disabled,
  bool loading,
  double? progress,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    disabled: false,
    loading: false,
    progress: null,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    disabled: false,
    loading: false,
    progress: null,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    disabled: false,
    loading: false,
    progress: null,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    disabled: true,
    loading: false,
    progress: null,
  ),
  (
    name: 'loading',
    state: FullWidgetState.normal,
    disabled: false,
    loading: true,
    progress: null,
  ),
  (
    name: 'progress',
    state: FullWidgetState.normal,
    disabled: false,
    loading: true,
    progress: 0.4,
  ),
];

/// Every style at every size and state, one section per style and state, then
/// one section per style that shows each optional part at the large size.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumButtonStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _buttonSizes)
              VariantCell(
                caption: size.name,
                child: StratumButton(
                  label: _saveLabel.of(context),
                  style: style,
                  size: size,
                  state: variant.state,
                  disabled: variant.disabled,
                  loading: variant.loading,
                  progress: variant.progress,
                  onPressed: () {},
                ),
              ),
          ],
        ),
    for (final style in StratumButtonStyle.values)
      VariantSection(
        title: '${style.name} parts',
        cells: [
          VariantCell(
            caption: 'leading icon',
            child: StratumButton(
              label: _saveLabel.of(context),
              style: style,
              size: WidgetSize.large,
              leadingIcon: PhosphorIconsRegular.check,
              onPressed: () {},
            ),
          ),
          VariantCell(
            caption: 'trailing icon',
            child: StratumButton(
              label: _saveLabel.of(context),
              style: style,
              size: WidgetSize.large,
              trailingIcon: PhosphorIconsRegular.arrowRight,
              onPressed: () {},
            ),
          ),
          VariantCell(
            caption: 'badge',
            child: StratumButton(
              label: _saveLabel.of(context),
              style: style,
              size: WidgetSize.large,
              badgeText: '233',
              onPressed: () {},
            ),
          ),
          VariantCell(
            caption: 'shortcut',
            child: _inSaveScope(
              StratumButton(
                label: _saveLabel.of(context),
                style: style,
                size: WidgetSize.large,
                shortcut: _saveShortcut,
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumButton(
    label: args.label,
    semanticLabel: args.semanticLabel,
    style: args.style,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    leadingIcon: args.leadingIcon.build(context),
    trailingIcon: args.trailingIcon.build(context),
    badgeText: args.badgeText.build(context),
    shortcut: args.shortcut.build(context),
    state: args.state,
    disabled: args.disabled,
    loading: args.loading,
    loadingLabel: args.loadingLabel.build(context),
    progress: args.progress,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
    spinnerMetrics: args.spinnerMetrics.build(context),
    progressBarMetrics: args.progressBarMetrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _button,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _foodScenario = 'Food delivery: placing an order';
const _bankScenario = 'Banking: confirming a transfer';
const _chatScenario = 'Chat: composing a message';

const _dish = SampleText(th: 'ข้าวมันไก่ 2 กล่อง', en: '2 chicken rice boxes');
const _total = SampleText(th: 'รวม ฿240', en: 'Total ฿240');
const _editOrder = SampleText(th: 'แก้ไขรายการ', en: 'Edit order');
const _cart = SampleText(th: 'ตะกร้า', en: 'Cart');
const _placeOrder = SampleText(th: 'สั่งอาหาร', en: 'Place order');
const _recipient = SampleText(
  th: 'โอนให้ สมชาย ใจดี',
  en: 'Transfer to Somchai',
);
const _amount = SampleText(th: '฿1,500.00', en: '฿1,500.00');
const _confirmTransfer = SampleText(th: 'ยืนยันการโอน', en: 'Confirm transfer');
const _cancelTransfer = SampleText(th: 'ยกเลิก', en: 'Cancel');
const _removePayee = SampleText(th: 'ลบผู้รับเงิน', en: 'Remove payee');
const _draft = SampleText(
  th: 'เจอกันหน้าร้านตอนหกโมงเย็นนะ',
  en: 'See you at the shop at six',
);
const _attach = SampleText(th: 'แนบไฟล์', en: 'Attach file');
const _send = SampleText(th: 'ส่งข้อความ', en: 'Send message');

Widget _foodScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_dish.of(context)),
    Text(_total.of(context)),
    WrapLayout(
      gap: context.theme.space.xs,
      runGap: context.theme.space.xs,
      children: [
        StratumButton(
          label: _editOrder.of(context),
          style: StratumButtonStyle.outline,
          leadingIcon: PhosphorIconsRegular.pencilSimple,
          onPressed: () {},
        ),
        StratumButton(
          label: _cart.of(context),
          style: StratumButtonStyle.shaded,
          leadingIcon: PhosphorIconsRegular.shoppingCart,
          badgeText: '2',
          onPressed: () {},
        ),
        StratumButton(
          label: _placeOrder.of(context),
          trailingIcon: PhosphorIconsRegular.arrowRight,
          onPressed: () {},
        ),
      ],
    ),
  ],
);

Widget _bankScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_recipient.of(context)),
    Text(_amount.of(context)),
    _inSaveScope(
      StratumButton(
        label: _confirmTransfer.of(context),
        style: StratumButtonStyle.filled,
        size: WidgetSize.large,
        leadingIcon: PhosphorIconsRegular.check,
        shortcut: _saveShortcut,
        onPressed: () {},
      ),
    ),
    StratumButton(
      label: _confirmTransfer.of(context),
      style: StratumButtonStyle.filled,
      size: WidgetSize.large,
      loading: true,
      progress: 0.6,
      onPressed: () {},
    ),
    StratumButton(
      label: _cancelTransfer.of(context),
      style: StratumButtonStyle.ghost,
      size: WidgetSize.large,
      onPressed: () {},
    ),
    StratumButton(
      label: _removePayee.of(context),
      semanticLabel: '${_removePayee.of(context)} ${_recipient.of(context)}',
      style: StratumButtonStyle.destructive,
      size: WidgetSize.large,
      onPressed: () {},
    ),
  ],
);

Widget _chatScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_draft.of(context)),
    WrapLayout(
      gap: context.theme.space.xs,
      runGap: context.theme.space.xs,
      children: [
        StratumButton(
          label: _attach.of(context),
          style: StratumButtonStyle.ghost,
          size: WidgetSize.small,
          leadingIcon: PhosphorIconsRegular.paperclip,
          onPressed: () {},
        ),
        StratumButton(
          label: _send.of(context),
          size: WidgetSize.small,
          trailingIcon: PhosphorIconsRegular.paperPlaneTilt,
          onPressed: () {},
        ),
      ],
    ),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _chatScenario, scene: _chatScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
