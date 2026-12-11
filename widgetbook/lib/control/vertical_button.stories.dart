import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/vertical_button/vertical_button.dart';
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
import 'vertical_button_knobs.dart';

part 'vertical_button.stories.g.dart';
part 'vertical_button.stories.usage.g.dart';

/// The callback the shown usage code passes; it opens nothing.
void showMembers() {}

@UsageExample.show()
Widget _example(BuildContext context) => StratumVerticalButton(
  icon: PhosphorIconsRegular.users,
  label: 'Members',
  onPressed: showMembers,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55489-25047',
  ),
  usage: _$usage,
  dos: [
    'Name the action in one or two short words, such as "Members", and let the '
        'icon show what it is about.',
    'Add the object to the semantic label when one label repeats on a screen.',
    'Let the label wrap: give the button a tight width or a larger text scale '
        'and the button grows taller.',
  ],
  donts: [
    'Use it when a text label alone names the action, or it needs a badge or a '
        'shortcut hint; that takes the Button.',
    'Use it for an icon with no text; that takes the Icon button.',
    'Cut the label with an ellipsis; rewrite a longer label instead.',
  ],
  accessibility: [
    'A screen reader meets one button node, named by the semantic label or the '
        'label; the icon adds no node of its own.',
    'Tab reaches the button; Enter and Space run it, and the focus ring draws '
        'outside its edge.',
    'With no callback the button keeps its look but takes no Tab stop and '
        'reads as no button.',
    'The target grows to the platform minimum around its drawn size, and the '
        'label scales and wraps with the text size.',
    'While loading, the button keeps its size, label, and Tab stop but runs '
        'nothing; the spinner or bar takes the icon\'s place, and a screen '
        'reader reads the loading label, or the percent once progress shows.',
    'The hover and press change jumps when motion is reduced, and the '
        'spinner stops on a still frame.',
  ],
);

const meta = Meta(StratumVerticalButton.new, argsType: VerticalButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Vertical button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma VerticalButton set draws; the button has no other step.
const _buttonSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _membersLabel = SampleText(th: 'สมาชิก', en: 'Members');
const _savingLabel = SampleText(th: 'กำลังส่งคำเชิญ', en: 'Sending invites');
final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sending invites', (context) => _savingLabel.of(context)),
];

final _icons = <RequiredPreset<IconData>>[
  RequiredPreset('Users', (context) => PhosphorIconsRegular.users),
  RequiredPreset('House', (context) => PhosphorIconsRegular.house),
  RequiredPreset('Bell', (context) => PhosphorIconsRegular.bell),
  RequiredPreset('Camera', (context) => PhosphorIconsRegular.camera),
];

final _customStyles = <Preset<StratumVerticalButtonCustomStyle>>[
  const Preset.none(),
  Preset(
    'Taller',
    (context) =>
        const StratumVerticalButtonCustomStyle(height: 80, iconSide: 28),
  ),
  Preset(
    'Square corners',
    (context) =>
        const StratumVerticalButtonCustomStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand colors',
    (context) => StratumVerticalButtonCustomStyle(
      background: context.theme.color.background.subtle.brand,
      foreground: context.theme.color.text.color.brand,
      borderColor: context.theme.color.border.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
VerticalButtonKnobsArgs _knobs() => VerticalButtonKnobsArgs(
  icon: requiredPresetKnob('icon', _icons),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _buttonSizes),
  customWidth: presetKnob('customWidth', verticalButtonCustomWidthPresets),
  customHeight: presetKnob('customHeight', verticalButtonCustomHeightPresets),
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
  metrics: presetKnob('metrics', verticalButtonMetricsPresets),
  spinnerMetrics: presetKnob('spinnerMetrics', buttonSpinnerMetricsPresets),
  progressBarMetrics: presetKnob('progressBarMetrics', buttonBarMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
VerticalButtonKnobsArgs _fixedKnobs() => VerticalButtonKnobsArgs.fixed(
  icon: _icons.first,
  loadingLabel: _loadingLabels.first,
  customStyle: _customStyles.first,
  customWidth: verticalButtonCustomWidthPresets.first,
  customHeight: verticalButtonCustomHeightPresets.first,
  metrics: verticalButtonMetricsPresets.first,
  spinnerMetrics: buttonSpinnerMetricsPresets.first,
  progressBarMetrics: buttonBarMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumVerticalButton _frameChild(
  BuildContext context,
  VerticalButtonKnobsArgs args,
) => const StratumVerticalButton(
  icon: PhosphorIconsRegular.users,
  label: 'Members',
);

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumVerticalButton(
  icon: PhosphorIconsRegular.users,
  label: _membersLabel.of(context),
  onPressed: () {},
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive'),
    cue: const SampleText(
      th: 'ข้อความและสิ่งที่จะถูกลบ',
      en: 'The label and the object it removes',
    ),
    build: (context) => StratumVerticalButton(
      icon: PhosphorIconsRegular.trash,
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
    build: (context) => StratumVerticalButton(
      icon: PhosphorIconsRegular.users,
      label: _membersLabel.of(context),
      disabled: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนไอคอน',
      en: 'The spinner shape in place of the icon',
    ),
    build: (context) => StratumVerticalButton(
      icon: PhosphorIconsRegular.users,
      label: _membersLabel.of(context),
      loading: true,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ความคืบหน้า', en: 'Progress'),
    cue: const SampleText(th: 'ความยาวของแถบ 40%', en: 'The bar filled to 40%'),
    build: (context) => StratumVerticalButton(
      icon: PhosphorIconsRegular.users,
      label: _membersLabel.of(context),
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
  build: (context, triggered) => StratumVerticalButton(
    icon: PhosphorIconsRegular.users,
    label: _membersLabel.of(context),
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// One state a Variants row draws, with the label beside each.
class _VariantState {
  const _VariantState(
    this.name, {
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.progress,
  });

  final String name;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final double? progress;
}

const _variantStates = <_VariantState>[
  _VariantState('normal'),
  _VariantState('hovered', state: FullWidgetState.hovered),
  _VariantState('pressed', state: FullWidgetState.pressed),
  _VariantState('disabled', disabled: true),
  _VariantState('loading', loading: true),
  _VariantState('progress', loading: true, progress: 0.4),
];

/// Every style at every size and state, one section per style and state.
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
                child: StratumVerticalButton(
                  icon: PhosphorIconsRegular.users,
                  label: _membersLabel.of(context),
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
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumVerticalButton(
    icon: args.icon.valueOf(context),
    label: args.label,
    semanticLabel: args.semanticLabel,
    style: args.style,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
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

const _tabBarScenario = 'Tab bar: switching sections';
const _gridScenario = 'Action grid: quick actions';
const _teamScenario = 'Team space: managing members';

const _home = SampleText(th: 'หน้าหลัก', en: 'Home');
const _search = SampleText(th: 'ค้นหา', en: 'Search');
const _alerts = SampleText(th: 'แจ้งเตือน', en: 'Alerts');
const _profile = SampleText(th: 'โปรไฟล์', en: 'Profile');
const _camera = SampleText(th: 'กล้อง', en: 'Camera');
const _photos = SampleText(th: 'รูปภาพ', en: 'Photos');
const _files = SampleText(th: 'ไฟล์', en: 'Files');
const _calendar = SampleText(th: 'ปฏิทิน', en: 'Calendar');
const _mail = SampleText(th: 'อีเมล', en: 'Mail');
const _reports = SampleText(th: 'รายงาน', en: 'Reports');
const _teamTitle = SampleText(th: 'ทีมออกแบบ', en: 'Design team');
const _invite = SampleText(th: 'เชิญ', en: 'Invite');
const _remove = SampleText(th: 'นำออก', en: 'Remove');
const _removeName = SampleText(th: 'นำสมาชิกออกจากทีม', en: 'Remove member');

Widget _tab(
  BuildContext context, {
  required IconData icon,
  required SampleText label,
  bool current = false,
}) => Expanded(
  child: StratumVerticalButton(
    icon: icon,
    label: label.of(context),
    style: current ? StratumButtonStyle.filledBrand : StratumButtonStyle.ghost,
    onPressed: () {},
  ),
);

Widget _tabBarScene(BuildContext context) => RowLayout(
  gap: context.theme.space.xs,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    _tab(
      context,
      icon: PhosphorIconsRegular.house,
      label: _home,
      current: true,
    ),
    _tab(context, icon: PhosphorIconsRegular.magnifyingGlass, label: _search),
    _tab(context, icon: PhosphorIconsRegular.bell, label: _alerts),
    _tab(context, icon: PhosphorIconsRegular.user, label: _profile),
  ],
);

Widget _gridAction(
  BuildContext context, {
  required IconData icon,
  required SampleText label,
}) => StratumVerticalButton(
  icon: icon,
  label: label.of(context),
  style: StratumButtonStyle.outline,
  size: WidgetSize.large,
  onPressed: () {},
);

Widget _gridScene(BuildContext context) => WrapLayout(
  gap: context.theme.space.xs,
  runGap: context.theme.space.xs,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    _gridAction(context, icon: PhosphorIconsRegular.camera, label: _camera),
    _gridAction(context, icon: PhosphorIconsRegular.image, label: _photos),
    _gridAction(context, icon: PhosphorIconsRegular.folder, label: _files),
    _gridAction(context, icon: PhosphorIconsRegular.calendar, label: _calendar),
    _gridAction(context, icon: PhosphorIconsRegular.envelope, label: _mail),
    _gridAction(context, icon: PhosphorIconsRegular.chartBar, label: _reports),
  ],
);

Widget _teamScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_teamTitle.of(context)),
    WrapLayout(
      gap: context.theme.space.xs,
      runGap: context.theme.space.xs,
      children: [
        StratumVerticalButton(
          icon: PhosphorIconsRegular.users,
          label: _membersLabel.of(context),
          style: StratumButtonStyle.shaded,
          onPressed: () {},
        ),
        StratumVerticalButton(
          icon: PhosphorIconsRegular.userPlus,
          label: _invite.of(context),
          style: StratumButtonStyle.filled,
          onPressed: () {},
        ),
        StratumVerticalButton(
          icon: PhosphorIconsRegular.userPlus,
          label: _invite.of(context),
          style: StratumButtonStyle.filled,
          loading: true,
          progress: 0.6,
          onPressed: () {},
        ),
        StratumVerticalButton(
          icon: PhosphorIconsRegular.trash,
          label: _remove.of(context),
          semanticLabel: _removeName.of(context),
          style: StratumButtonStyle.destructive,
          onPressed: () {},
        ),
      ],
    ),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _tabBarScenario, scene: _tabBarScene),
    ExampleScenario(name: _gridScenario, scene: _gridScene),
    ExampleScenario(name: _teamScenario, scene: _teamScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
