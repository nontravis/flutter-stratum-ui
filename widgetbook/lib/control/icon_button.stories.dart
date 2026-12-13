import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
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
import '../kit/docs/usage_stand_ins.dart' show deleteComment;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'icon_button_knobs.dart';

part 'icon_button.stories.g.dart';
part 'icon_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumIconButton(
  icon: PhosphorIconsRegular.trash,
  semanticLabel: 'Delete comment',
  onPressed: deleteComment,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55488-29806',
  ),
  usage: _$usage,
  dos: [
    'Name the exact action, such as "Delete comment": no text shows, so the '
        'name is all a screen reader hears.',
    'Use a glyph the user recognizes in context, in a toolbar, a table row, '
        'or a card.',
  ],
  donts: [
    'Use it for the main action of a screen; that takes the Button.',
    'Use it when the glyph could be misread; add a label with the '
        'Button instead.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one button '
        'node, with its enabled, disabled, and focused states.',
    'A pointer rest, keyboard focus, or a long press shows the name as a '
        'tooltip, even while disabled or loading; a set tooltip text replaces '
        'it and reads after the name, and an empty one shows none.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button.',
    'The target grows to the platform minimum around the drawn size, and '
        'the glyph keeps its side at any text scale.',
    'While loading, the button keeps its place, size, and Tab stop but runs '
        'nothing on a tap, Enter, or Space; a screen reader reads the name, '
        'then the loading label, or the percent once progress shows.',
    'The hover and press change jumps when motion is reduced, and the '
        'spinner stops on a still frame.',
  ],
);

const meta = Meta(StratumIconButton.new, argsType: IconButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Icon button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma IconButton set draws; the button has no other step.
const _iconButtonSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

const _savingLabel = SampleText(th: 'กำลังบันทึก', en: 'Saving');
const _deleteLabel = SampleText(th: 'ลบความคิดเห็น', en: 'Delete comment');
const _likeLabel = SampleText(th: 'ถูกใจ', en: 'Like');
const _shareLabel = SampleText(th: 'แชร์', en: 'Share');
const _editLabel = SampleText(th: 'แก้ไข', en: 'Edit');
const _copyLabel = SampleText(th: 'คัดลอก', en: 'Copy');
const _saveLabel = SampleText(th: 'บันทึกไว้อ่านทีหลัง', en: 'Save for later');
final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Saving', (context) => _savingLabel.of(context)),
];

const _tooltipDetail = SampleText(
  th: 'ลบความคิดเห็นนี้ถาวร',
  en: 'Delete this comment for good',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

const _lessLabel = SampleText(th: 'ลดจำนวน', en: 'Decrease quantity');
const _moreLabel = SampleText(th: 'เพิ่มจำนวน', en: 'Increase quantity');
const _removeLabel = SampleText(th: 'เอาออกจากตะกร้า', en: 'Remove from cart');

final _icons = <RequiredPreset<IconData>>[
  RequiredPreset('Trash', (context) => PhosphorIconsRegular.trash),
  RequiredPreset('Pencil', (context) => PhosphorIconsRegular.pencilSimple),
  RequiredPreset('Share', (context) => PhosphorIconsRegular.shareNetwork),
  RequiredPreset('Heart', (context) => PhosphorIconsRegular.heart),
  RequiredPreset('Star', (context) => PhosphorIconsRegular.star),
];

final _customStyles = <Preset<StratumIconButtonCustomStyle>>[
  const Preset.none(),
  Preset(
    'Larger',
    (context) => const StratumIconButtonCustomStyle(side: 64, glyphSide: 32),
  ),
  Preset(
    'Square corners',
    (context) =>
        const StratumIconButtonCustomStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand colors',
    (context) => StratumIconButtonCustomStyle(
      background: context.theme.color.background.subtle.brand,
      foreground: context.theme.color.icon.color.brand,
      borderColor: context.theme.color.border.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
IconButtonKnobsArgs _knobs() => IconButtonKnobsArgs(
  icon: requiredPresetKnob('icon', _icons),
  size: NullableEnumArg<WidgetSize>(
    null,
    name: 'size',
    values: _iconButtonSizes,
  ),
  customSize: presetKnob('customSize', iconButtonCustomSizePresets),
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
  tooltip: presetKnob('tooltip', _tooltips),
  customStyle: presetKnob('customStyle', _customStyles),
  metrics: presetKnob('metrics', iconButtonMetricsPresets),
  spinnerMetrics: presetKnob('spinnerMetrics', iconButtonSpinnerMetricsPresets),
  progressBarMetrics: presetKnob(
    'progressBarMetrics',
    iconButtonBarMetricsPresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
IconButtonKnobsArgs _fixedKnobs() => IconButtonKnobsArgs.fixed(
  icon: _icons.first,
  customSize: iconButtonCustomSizePresets.first,
  loadingLabel: _loadingLabels.first,
  tooltip: _tooltips.first,
  customStyle: _customStyles.first,
  metrics: iconButtonMetricsPresets.first,
  spinnerMetrics: iconButtonSpinnerMetricsPresets.first,
  progressBarMetrics: iconButtonBarMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumIconButton _frameChild(BuildContext context, IconButtonKnobsArgs args) =>
    const StratumIconButton(
      icon: PhosphorIconsRegular.trash,
      semanticLabel: 'Delete comment',
    );

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumIconButton(
  icon: PhosphorIconsRegular.trash,
  semanticLabel: _deleteLabel.of(context),
  onPressed: () {},
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive'),
    cue: const SampleText(
      th: 'ไอคอนถังขยะและชื่อการกระทำ',
      en: 'The trash glyph and the action name',
    ),
    build: (context) => StratumIconButton(
      icon: PhosphorIconsRegular.trash,
      semanticLabel: _deleteLabel.of(context),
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
    build: (context) => StratumIconButton(
      icon: PhosphorIconsRegular.trash,
      semanticLabel: _deleteLabel.of(context),
      disabled: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนไอคอน',
      en: 'The spinner shape in place of the glyph',
    ),
    build: (context) => StratumIconButton(
      icon: PhosphorIconsRegular.trash,
      semanticLabel: _deleteLabel.of(context),
      loading: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ความคืบหน้า', en: 'Progress'),
    cue: const SampleText(th: 'ความยาวของแถบ 40%', en: 'The bar filled to 40%'),
    build: (context) => StratumIconButton(
      icon: PhosphorIconsRegular.trash,
      semanticLabel: _deleteLabel.of(context),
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
  build: (context, triggered) => StratumIconButton(
    icon: PhosphorIconsRegular.trash,
    semanticLabel: _deleteLabel.of(context),
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// The states one Variants row draws, with the label beside each.
typedef _VariantState = ({String name, FullWidgetState state, bool disabled});

const _variantStates = <_VariantState>[
  (name: 'normal', state: FullWidgetState.normal, disabled: false),
  (name: 'hovered', state: FullWidgetState.hovered, disabled: false),
  (name: 'pressed', state: FullWidgetState.pressed, disabled: false),
  (name: 'disabled', state: FullWidgetState.normal, disabled: true),
];

/// Every style at every size and state, one section per style and state.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumButtonStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _iconButtonSizes)
              VariantCell(
                caption: size.name,
                child: StratumIconButton(
                  icon: PhosphorIconsRegular.trash,
                  semanticLabel: _deleteLabel.of(context),
                  style: style,
                  size: size,
                  state: variant.state,
                  disabled: variant.disabled,
                  onPressed: () {},
                ),
              ),
          ],
        ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumIconButton(
    icon: args.icon.valueOf(context),
    semanticLabel: args.semanticLabel,
    style: args.style,
    size: args.size,
    customSize: args.customSize.build(context),
    state: args.state,
    disabled: args.disabled,
    loading: args.loading,
    loadingLabel: args.loadingLabel.build(context),
    themeMode: args.themeMode,
    progress: args.progress,
    tooltip: args.tooltip.build(context),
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

const _socialScenario = 'Social: acting on a comment';
const _shopScenario = 'Shopping: changing a cart line';
const _notesScenario = 'Notes: editing a note';

const _commenter = SampleText(th: 'สมชาย ใจดี', en: 'Somchai Jaidee');
const _comment = SampleText(
  th: 'ขอบคุณสำหรับสูตรนี้ ทำตามแล้วอร่อยมาก',
  en: 'Thanks for the recipe, it turned out delicious',
);
const _dish = SampleText(th: 'ข้าวมันไก่ 2 กล่อง', en: '2 chicken rice boxes');
const _linePrice = SampleText(th: '฿120 ต่อกล่อง', en: '฿120 each');
const _noteTitle = SampleText(th: 'รายการซื้อของ', en: 'Shopping list');
const _noteBody = SampleText(th: 'ไข่ นม ขนมปัง', en: 'Eggs, milk, bread');

StratumIconButton _action(
  BuildContext context, {
  required IconData icon,
  required SampleText label,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  WidgetSize? size,
}) => StratumIconButton(
  icon: icon,
  semanticLabel: label.of(context),
  style: style,
  size: size,
  onPressed: () {},
);

Widget _socialScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_commenter.of(context)),
    Text(_comment.of(context)),
    RowLayout(
      gap: context.theme.space.xs,
      children: [
        _action(context, icon: PhosphorIconsRegular.heart, label: _likeLabel),
        _action(
          context,
          icon: PhosphorIconsRegular.shareNetwork,
          label: _shareLabel,
        ),
        _action(
          context,
          icon: PhosphorIconsRegular.trash,
          label: _deleteLabel,
          style: StratumButtonStyle.destructive,
        ),
      ],
    ),
  ],
);

Widget _shopScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_dish.of(context)),
    Text(_linePrice.of(context)),
    RowLayout(
      gap: context.theme.space.xs,
      children: [
        _action(
          context,
          icon: PhosphorIconsRegular.minus,
          label: _lessLabel,
          style: StratumButtonStyle.outline,
        ),
        _action(
          context,
          icon: PhosphorIconsRegular.plus,
          label: _moreLabel,
          style: StratumButtonStyle.outline,
        ),
        _action(
          context,
          icon: PhosphorIconsRegular.trash,
          label: _removeLabel,
          style: StratumButtonStyle.destructive,
        ),
      ],
    ),
  ],
);

Widget _notesScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    RowLayout(
      gap: context.theme.space.xs,
      children: [
        _action(
          context,
          icon: PhosphorIconsRegular.pencilSimple,
          label: _editLabel,
          style: StratumButtonStyle.shaded,
        ),
        _action(
          context,
          icon: PhosphorIconsRegular.copy,
          label: _copyLabel,
          style: StratumButtonStyle.shaded,
        ),
        _action(
          context,
          icon: PhosphorIconsRegular.bookmarkSimple,
          label: _saveLabel,
          style: StratumButtonStyle.shaded,
        ),
      ],
    ),
    Text(_noteTitle.of(context)),
    Text(_noteBody.of(context)),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _notesScenario, scene: _notesScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
