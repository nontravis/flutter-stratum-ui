import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/theme_toggle_button/theme_toggle_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
import 'theme_toggle_button_knobs.dart';

part 'theme_toggle_button.stories.g.dart';
part 'theme_toggle_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumThemeToggleButton(mode: ThemeMode.light, onChanged: (mode) {});

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3961-117319',
  ),
  usage: _$usage,
  dos: [
    'Pass the mode your app holds and rebuild the button with the mode '
        'onChanged hands you: the button saves nothing.',
    'Save the chosen mode in your app, so the choice outlives the session.',
    'Offer all three choices: light, dark, and system.',
  ],
  donts: [
    'Use it when only two choices exist; that takes the Switch.',
    'Use it for a change that lasts one view; save the choice or draw '
        'nothing.',
    'Rely on the glyph alone: a screen reader hears the label and the mode '
        'name.',
  ],
  accessibility: [
    'A screen reader reads one button node named Theme, or the semantic '
        'label, with the current mode as its value.',
    'A pointer rest, keyboard focus, or a long press shows the name, never '
        'the mode, as a tooltip, even while disabled; a set tooltip text '
        'replaces it and reads after the name, and an empty one '
        'shows none.',
    'Each mode shows by the shape of its glyph, never by color alone.',
    'Tab reaches the button; Enter and Space change the mode; the focus ring '
        'draws outside the button, and focus stays after the glyph changes; '
        'while the tooltip shows the first Escape closes only the tooltip.',
    'The target grows to the platform minimum around the drawn size, and '
        'the glyph keeps its side at any text scale.',
    'The glyph swap and the hover and press change jump when motion is '
        'reduced.',
  ],
);

const meta = Meta(
  StratumThemeToggleButton.new,
  argsType: ThemeToggleButtonKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Theme toggle button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma ThemeToggleButton set draws.
const _toggleStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

/// The sizes the Figma set draws; the button has no other step.
const _toggleSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _themeLabel = SampleText(th: 'ธีม', en: 'Theme');
const _appearanceTitle = SampleText(th: 'การแสดงผล', en: 'Appearance');
const _appearanceInfo = SampleText(
  th: 'เลือกสีของแอป',
  en: 'Choose the app colors',
);
const _feedTitle = SampleText(th: 'ฟีดข่าว', en: 'News feed');
const _feedInfo = SampleText(th: 'อัปเดตเมื่อสักครู่', en: 'Updated just now');
const _notesTitle = SampleText(th: 'บันทึกของฉัน', en: 'My notes');
const _notesInfo = SampleText(th: '12 บันทึก', en: '12 notes');

const _tooltipDetail = SampleText(
  th: 'สลับสีของแอป',
  en: 'Switch the app colors',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
ThemeToggleButtonKnobsArgs _knobs() => ThemeToggleButtonKnobsArgs(
  mode: EnumArg<ThemeMode>(
    ThemeMode.light,
    name: 'mode',
    values: ThemeMode.values,
  ),
  semanticLabel: presetKnob('semanticLabel', themeToggleButtonLabelPresets),
  lightModeLabel: presetKnob('lightModeLabel', themeToggleButtonLightPresets),
  darkModeLabel: presetKnob('darkModeLabel', themeToggleButtonDarkPresets),
  systemModeLabel: presetKnob(
    'systemModeLabel',
    themeToggleButtonSystemPresets,
  ),
  tooltip: presetKnob('tooltip', _tooltips),
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.ghost,
    name: 'style',
    values: _toggleStyles,
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _toggleSizes),
  customSize: presetKnob('customSize', themeToggleButtonCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', themeToggleButtonCustomStylePresets),
  metrics: presetKnob('metrics', themeToggleButtonMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ThemeToggleButtonKnobsArgs _fixedKnobs() => ThemeToggleButtonKnobsArgs.fixed(
  semanticLabel: themeToggleButtonLabelPresets.first,
  lightModeLabel: themeToggleButtonLightPresets.first,
  darkModeLabel: themeToggleButtonDarkPresets.first,
  systemModeLabel: themeToggleButtonSystemPresets.first,
  tooltip: _tooltips.first,
  customSize: themeToggleButtonCustomSizePresets.first,
  customStyle: themeToggleButtonCustomStylePresets.first,
  metrics: themeToggleButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumThemeToggleButton _frameChild(
  BuildContext context,
  ThemeToggleButtonKnobsArgs args,
) => const StratumThemeToggleButton(mode: ThemeMode.light, onChanged: null);

/// The button on the light mode, the Accessibility scenarios' component.
Widget _button(BuildContext context) => _modeToggle(context);

/// The button that holds its mode, starting on [initial].
Widget _modeToggle(
  BuildContext context, {
  ThemeMode initial = ThemeMode.light,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  String? semanticLabel,
}) => _ModeHolder(
  initial: initial,
  builder: (mode, change) => StratumThemeToggleButton(
    mode: mode,
    style: style,
    semanticLabel: semanticLabel,
    onChanged: change,
  ),
);

/// Holds a [ThemeMode] that its button changes.
class _ModeHolder extends StatefulWidget {
  const _ModeHolder({required this.initial, required this.builder});

  final ThemeMode initial;
  final Widget Function(ThemeMode mode, ValueChanged<ThemeMode> change) builder;

  @override
  State<_ModeHolder> createState() => _ModeHolderState();
}

class _ModeHolderState extends State<_ModeHolder> {
  late ThemeMode _mode = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_mode, (next) => setState(() => _mode = next));
}

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  for (final (mode, name, cue) in [
    (
      ThemeMode.light,
      const SampleText(th: 'โหมดสว่าง', en: 'Light mode'),
      const SampleText(th: 'ไอคอนดวงอาทิตย์', en: 'The sun glyph'),
    ),
    (
      ThemeMode.dark,
      const SampleText(th: 'โหมดมืด', en: 'Dark mode'),
      const SampleText(th: 'ไอคอนพระจันทร์', en: 'The moon glyph'),
    ),
    (
      ThemeMode.system,
      const SampleText(th: 'ตามระบบ', en: 'System mode'),
      const SampleText(
        th: 'ไอคอนพระจันทร์ครึ่งดวงกับดวงอาทิตย์',
        en: 'The moon and sun glyph',
      ),
    ),
  ])
    AccessibilityState(
      name: name,
      cue: cue,
      build: (context) => StratumThemeToggleButton(
        mode: mode,
        style: StratumButtonStyle.outline,
        onChanged: (_) {},
      ),
    ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumThemeToggleButton(
      mode: ThemeMode.light,
      disabled: true,
      onChanged: (_) {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'เปลี่ยนโหมดของปุ่ม',
    en: 'Change the mode of the button',
  ),
  build: (context, triggered) => StratumThemeToggleButton(
    mode: triggered ? ThemeMode.dark : ThemeMode.light,
    style: StratumButtonStyle.outline,
    onChanged: (_) {},
  ),
);

/// Every style at every size, one section per style, each cell in one mode.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in _toggleStyles)
      VariantSection(
        title: style.name,
        cells: [
          for (final mode in ThemeMode.values)
            for (final size in _toggleSizes)
              VariantCell(
                caption: '${size.name}, ${mode.name}',
                child: StratumThemeToggleButton(
                  mode: mode,
                  size: size,
                  style: style,
                  onChanged: (_) {},
                ),
              ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumThemeToggleButton(
    mode: args.mode,
    semanticLabel: args.semanticLabel.build(context),
    lightModeLabel: args.lightModeLabel.build(context),
    darkModeLabel: args.darkModeLabel.build(context),
    systemModeLabel: args.systemModeLabel.build(context),
    tooltip: args.tooltip.build(context),
    style: args.style,
    size: args.size,
    customSize: args.customSize.build(context),
    state: args.state,
    disabled: args.disabled,
    themeMode: args.themeMode,
    onChanged: reportValue<ThemeMode>(context, 'onChanged'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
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

const _settingsScenario = 'Settings - choosing the app theme';
const _feedScenario = 'News - the feed header';
const _notesScenario = 'Productivity - the notes toolbar';

/// One screen header: its [title] and [info] beside [button].
Widget _header(
  BuildContext context, {
  required SampleText title,
  required SampleText info,
  required Widget button,
}) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Expanded(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.xs2,
        children: [Text(title.of(context)), Text(info.of(context))],
      ),
    ),
    button,
  ],
);

Widget _settingsScene(BuildContext context) => _header(
  context,
  title: _appearanceTitle,
  info: _appearanceInfo,
  button: _modeToggle(context, style: StratumButtonStyle.outline),
);

Widget _feedScene(BuildContext context) => _header(
  context,
  title: _feedTitle,
  info: _feedInfo,
  button: _modeToggle(context, initial: ThemeMode.dark),
);

Widget _notesScene(BuildContext context) => _header(
  context,
  title: _notesTitle,
  info: _notesInfo,
  button: _modeToggle(
    context,
    initial: ThemeMode.system,
    style: StratumButtonStyle.shaded,
    semanticLabel: _themeLabel.of(context),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
    ExampleScenario(name: _feedScenario, scene: _feedScene),
    ExampleScenario(name: _notesScenario, scene: _notesScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
