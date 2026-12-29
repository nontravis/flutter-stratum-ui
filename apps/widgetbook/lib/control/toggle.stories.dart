import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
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
import 'toggle_knobs.dart';

part 'toggle.stories.g.dart';
part 'toggle.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumToggle(
  value: true,
  semanticLabel: 'Dark mode',
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=895-11077',
  ),
  usage: _$usage,
  dos: [
    'Name the exact setting in semanticLabel, such as "Dark mode": no text '
        'shows, so the name is all a screen reader hears.',
    'Use it for a setting that takes effect at once, and pass loading while '
        'the change is saved.',
    'Pass null as the value for a master switch when only some settings '
        'below it are on, and set it again from them.',
  ],
  donts: [
    'Use it when the setting needs its own label, description, or error '
        'message; use a labeled toggle instead.',
    'Use it for a choice applied only after the user submits a form; use a '
        'checkbox instead.',
    'Use it for one choice among several; use a radio instead.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one switch, on '
        'or off, and enabled or not; a mixed switch reads "Partly on" and a '
        'loading one "Saving", in English or Thai.',
    'Tab reaches the toggle; Enter and Space run onChanged; the focus ring '
        'draws outside the track.',
    'A loading toggle keeps its Tab stop and ignores Enter and Space.',
    'The target grows to the platform minimum around the drawn track, and '
        'the track keeps its size at any text scale.',
    'The knob sits at the end when on and a dash shows when mixed, so the '
        'value never rests on color alone; a toggle with an error draws a '
        'thicker border.',
    'The change jumps to its end look and the spinner arc holds still when '
        'motion is reduced.',
  ],
);

const meta = Meta(StratumToggle.new, argsType: ToggleKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Toggle',
  path: CatalogFolder.toggle,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma Toggle set draws.
const _toggleSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _darkModeLabel = SampleText(th: 'โหมดมืด', en: 'Dark mode');
const _mixedLabels = SampleText(th: 'เปิดบางส่วน', en: 'Some on');
const _savingLabels = SampleText(
  th: 'กำลังบันทึกการตั้งค่า',
  en: 'Saving setting',
);

final _mixedLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Some on', (context) => _mixedLabels.of(context)),
];

final _loadingLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Saving setting', (context) => _savingLabels.of(context)),
];

/// `None`, which keeps the themed colors, then one set of brand colors.
final _customStyles = <Preset<StratumToggleCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumToggleCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      knobColor: context.theme.color.icon.color.brand,
      markColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
ToggleKnobsArgs _knobs() => ToggleKnobsArgs(
  value: NullableBoolArg(false, name: 'value'),
  mixedLabel: presetKnob('mixedLabel', _mixedLabelPresets),
  loadingLabel: presetKnob('loadingLabel', _loadingLabelPresets),
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _toggleSizes),
  customWidth: presetKnob('customWidth', toggleCustomWidthPresets),
  customHeight: presetKnob('customHeight', toggleCustomHeightPresets),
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
  metrics: presetKnob('metrics', toggleMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ToggleKnobsArgs _fixedKnobs() => ToggleKnobsArgs.fixed(
  mixedLabel: _mixedLabelPresets.first,
  loadingLabel: _loadingLabelPresets.first,
  customWidth: toggleCustomWidthPresets.first,
  customHeight: toggleCustomHeightPresets.first,
  customStyle: _customStyles.first,
  metrics: toggleMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumToggle _frameChild(BuildContext context, ToggleKnobsArgs args) =>
    const StratumToggle(
      value: false,
      semanticLabel: 'Dark mode',
      onChanged: null,
    );

/// Holds the value a toggle shows and sets it on each change, so a story's
/// toggle answers a tap; a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({super.key, required this.initial, required this.builder});

  final bool? initial;
  final Widget Function(
    BuildContext context,
    bool? value,
    ValueChanged<bool?> set,
  )
  builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late bool? _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The toggle at its defaults, the Accessibility scenarios' component.
Widget _switch(BuildContext context) => _Live(
  initial: false,
  builder: (context, value, set) => StratumToggle(
    value: value,
    semanticLabel: _darkModeLabel.of(context),
    onChanged: set,
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เปิด', en: 'On'),
    cue: const SampleText(th: 'ปุ่มกลมอยู่ปลายราง', en: 'The knob at the end'),
    build: (context) => StratumToggle(
      value: true,
      semanticLabel: _darkModeLabel.of(context),
      onChanged: (_) {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เปิดบางส่วน', en: 'Mixed'),
    cue: const SampleText(
      th: 'เส้นขีดกลางราง',
      en: 'The dash across the track',
    ),
    build: (context) => StratumToggle(
      value: null,
      semanticLabel: _darkModeLabel.of(context),
      onChanged: (_) {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนปุ่มกลม',
      en: 'The spinner arc in place of the knob',
    ),
    build: (context) => StratumToggle(
      value: true,
      semanticLabel: _darkModeLabel.of(context),
      loading: true,
      onChanged: (_) {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(th: 'เส้นขอบที่หนาขึ้น', en: 'A thicker border'),
    build: (context) => StratumToggle(
      value: false,
      semanticLabel: _darkModeLabel.of(context),
      feedbackState: FeedbackState.negative,
      onChanged: (_) {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumToggle(
      value: true,
      semanticLabel: _darkModeLabel.of(context),
      disabled: true,
      onChanged: (_) {},
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่ราง', en: 'Press the track'),
  build: (context, triggered) => StratumToggle(
    value: triggered,
    semanticLabel: _darkModeLabel.of(context),
    onChanged: (_) {},
  ),
);

/// The states one Variants section draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  FeedbackState? feedbackState,
  bool disabled,
  bool loading,
  bool readOnly,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    feedbackState: null,
    disabled: false,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    feedbackState: null,
    disabled: false,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'negative',
    state: FullWidgetState.normal,
    feedbackState: FeedbackState.negative,
    disabled: false,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: true,
    loading: false,
    readOnly: false,
  ),
  (
    name: 'loading',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    loading: true,
    readOnly: false,
  ),
  (
    name: 'read-only',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    loading: false,
    readOnly: true,
  ),
];

/// The values one Variants row draws, with the label beside each.
const _variantValues = <(String, bool?)>[
  ('off', false),
  ('on', true),
  ('mixed', null),
];

/// Every style at every size and value, one section per style and state.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _toggleSizes)
              for (final (name, value) in _variantValues)
                VariantCell(
                  caption: '${size.name} $name',
                  child: StratumToggle(
                    value: value,
                    semanticLabel: _darkModeLabel.of(context),
                    style: style,
                    size: size,
                    state: variant.state,
                    feedbackState: variant.feedbackState,
                    disabled: variant.disabled,
                    loading: variant.loading,
                    onChanged: variant.readOnly ? null : (_) {},
                  ),
                ),
          ],
        ),
  ],
);

/// The Playground's toggle, drawn from [args] at [value].
StratumToggle _playgroundField(
  BuildContext context,
  ToggleKnobsArgs args, {
  required bool? value,
  required ValueChanged<bool?> onChanged,
}) => StratumToggle(
  value: value,
  semanticLabel: args.semanticLabel,
  mixedLabel: args.mixedLabel.build(context),
  loadingLabel: args.loadingLabel.build(context),
  feedbackState: args.feedbackState,
  style: args.style,
  size: args.size,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
  state: args.state,
  disabled: args.disabled,
  loading: args.loading,
  themeMode: args.themeMode,
  onChanged: onChanged,
  customStyle: args.customStyle.build(context),
  metrics: args.metrics.build(context),
);

/// The Playground's stage: a host that keeps the value the user switches to
/// until a knob changes `value`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  ToggleKnobsArgs args,
) => playgroundSetup(
  context,
  _Live(
    key: ValueKey(args.value),
    initial: args.value,
    builder: (context, value, set) {
      final report = reportValue<bool?>(context, 'onChanged');
      return _playgroundField(
        context,
        args,
        value: value,
        onChanged: (next) {
          report(next);
          set(next);
        },
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) =>
      _playgroundField(context, args, value: args.value, onChanged: (_) {}),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _switch,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _adminScenario = 'Admin: switching feature flags';
const _settingsScenario = 'Settings: turning on notifications';
const _homeScenario = 'Smart home: switching a light';

const _flagNames = [
  SampleText(th: 'ลองใช้ระบบค้นหาใหม่', en: 'Try the new search'),
  SampleText(th: 'แสดงราคาแบบรวมภาษี', en: 'Show prices with tax'),
];
const _savedFlag = SampleText(th: 'เปิดโหมดทดลอง', en: 'Enable beta mode');
const _notifyAll = SampleText(
  th: 'การแจ้งเตือนทั้งหมด',
  en: 'All notifications',
);
const _notifyKinds = [
  SampleText(th: 'อีเมล', en: 'Email'),
  SampleText(th: 'ข้อความในแอป', en: 'In-app messages'),
];
const _lightLabel = SampleText(th: 'ไฟห้องนั่งเล่น', en: 'Living room light');

/// A row of [label] beside [toggle].
Widget _row(BuildContext context, String label, Widget toggle) => RowLayout(
  gap: context.theme.space.sm,
  children: [
    toggle,
    Expanded(child: Text(label)),
  ],
);

Widget _adminScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    for (final (i, flag) in _flagNames.indexed)
      _Live(
        initial: i == 0,
        builder: (context, value, set) => _row(
          context,
          flag.of(context),
          StratumToggle(
            value: value,
            semanticLabel: flag.of(context),
            size: WidgetSize.small,
            onChanged: set,
          ),
        ),
      ),
    _row(
      context,
      _savedFlag.of(context),
      StratumToggle(
        value: true,
        semanticLabel: _savedFlag.of(context),
        size: WidgetSize.small,
        loading: true,
        onChanged: (_) {},
      ),
    ),
  ],
);

Widget _settingsScene(BuildContext context) => _NotificationSettings(
  all: _notifyAll.of(context),
  kinds: [for (final kind in _notifyKinds) kind.of(context)],
);

class _NotificationSettings extends StatefulWidget {
  const _NotificationSettings({required this.all, required this.kinds});

  final String all;
  final List<String> kinds;

  @override
  State<_NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<_NotificationSettings> {
  late List<bool> _on = [true, false];

  /// The master switch over [_on]: on when every kind is, mixed when some are.
  bool? get _master {
    if (_on.every((on) => on)) return true;
    if (_on.any((on) => on)) return null;
    return false;
  }

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      _row(
        context,
        widget.all,
        StratumToggle(
          value: _master,
          semanticLabel: widget.all,
          onChanged: (next) =>
              setState(() => _on = [for (final _ in _on) next ?? false]),
        ),
      ),
      for (var i = 0; i < _on.length; i++)
        _row(
          context,
          widget.kinds[i],
          StratumToggle(
            value: _on[i],
            semanticLabel: widget.kinds[i],
            size: WidgetSize.small,
            onChanged: (next) => setState(
              () => _on = [
                for (var j = 0; j < _on.length; j++)
                  j == i ? (next ?? false) : _on[j],
              ],
            ),
          ),
        ),
    ],
  );
}

Widget _homeScene(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: _Live(
    initial: true,
    builder: (context, value, set) => _row(
      context,
      _lightLabel.of(context),
      StratumToggle(
        value: value,
        semanticLabel: _lightLabel.of(context),
        size: WidgetSize.large,
        onChanged: set,
      ),
    ),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _adminScenario, scene: _adminScene),
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
    ExampleScenario(name: _homeScenario, scene: _homeScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
