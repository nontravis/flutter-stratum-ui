import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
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
import 'right_toggle_knobs.dart';

part 'right_toggle.stories.g.dart';
part 'right_toggle.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumRightToggle(
  value: true,
  label: 'Dark mode',
  helperText: 'Follows the system when off',
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55600-40325',
  ),
  usage: _$usage,
  dos: [
    'Put the setting in label, such as "Dark mode": the label is the name a '
        'screen reader reads, and a tap on the row switches it.',
    'Use it for a setting that takes effect at once, and pass loading while '
        'the change is saved.',
    'Use helperText for a short description and errorText for what to fix; '
        'errorText draws the track and its line in the negative look.',
    'Pass null as the value for a master switch when only some settings '
        'below it are on, and set it again from them.',
    'Turn on showSplit and pass onContentPressed when the text should open '
        'something, such as a detail screen: the row then has two targets, '
        'one that switches it and one that calls onContentPressed.',
  ],
  donts: [
    'Use it when the switch must lead and the label follow; use '
        'LeftToggle instead.',
    'Use it where a heading or table column already names the setting; use '
        'the bare toggle instead.',
    'Use it for a choice applied only after the user submits a form; use a '
        'checkbox row instead.',
    'Use it for one choice among several; use a radio row instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one switch, on or off, '
        'and enabled or not; a mixed row reads "Partly on" and a loading one '
        '"Saving", or the mixedLabel and loadingLabel given; the helper '
        'text, then the error text, read after it.',
    'Without showSplit the whole row is one Tab stop; Enter and Space run '
        'onChanged and the focus ring draws around the row; a loading row '
        'keeps its Tab stop and ignores them.',
    'A tap on the row, Enter, or Space does what a drag of the knob does.',
    'The row wraps its text at any text scale and the track keeps its size '
        'on the first label line.',
    'The knob sits at the end when on, a dash shows when mixed, and an error '
        'draws a thicker border and a warning glyph, so nothing rests on '
        'color alone.',
    'The change jumps to its end look and the spinner arc holds still when '
        'motion is reduced.',
    'With showSplit the row has two Tab stops: the track side reads as the control '
        'and the content side as a button, both named by the label and both '
        'reading the helper and error text.',
  ],
);

const meta = Meta(StratumRightToggle.new, argsType: RightToggleKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Right toggle',
  path: CatalogFolder.toggle,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma RightToggle set draws.
const _rowSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a row gets in a story, a phone's content width.
const _rowWidth = 360.0;

const _darkModeLabel = SampleText(th: 'โหมดมืด', en: 'Dark mode');
const _darkModeHelper = SampleText(
  th: 'ใช้ตามระบบเมื่อปิด',
  en: 'Follows the system when off',
);
const _darkModeError = SampleText(
  th: 'บันทึกการตั้งค่าไม่สำเร็จ',
  en: 'Could not save the setting',
);
const _mixedLabels = SampleText(th: 'เปิดบางส่วน', en: 'Some on');
const _savingLabels = SampleText(
  th: 'กำลังบันทึกการตั้งค่า',
  en: 'Saving setting',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _helpers = <Preset<String>>[
  const Preset.none(),
  _sample(_darkModeHelper),
];
final _errors = <Preset<String>>[const Preset.none(), _sample(_darkModeError)];
final _mixedLabelPresets = <Preset<String>>[
  const Preset.none(),
  _sample(_mixedLabels),
];
final _loadingLabelPresets = <Preset<String>>[
  const Preset.none(),
  _sample(_savingLabels),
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
RightToggleKnobsArgs _knobs() => RightToggleKnobsArgs(
  value: NullableBoolArg(false, name: 'value'),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  mixedLabel: presetKnob('mixedLabel', _mixedLabelPresets),
  loadingLabel: presetKnob('loadingLabel', _loadingLabelPresets),
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _rowSizes),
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
RightToggleKnobsArgs _fixedKnobs() => RightToggleKnobsArgs.fixed(
  helperText: _helpers.first,
  errorText: _errors.first,
  mixedLabel: _mixedLabelPresets.first,
  loadingLabel: _loadingLabelPresets.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRightToggle _frameChild(
  BuildContext context,
  RightToggleKnobsArgs args,
) =>
    const StratumRightToggle(value: false, label: 'Dark mode', onChanged: null);

/// Gives [child] the width of a phone's content, as a row fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _rowWidth),
  child: child,
);

/// Holds the value a row shows and sets it on each change, so a story's row
/// answers a tap; a new [initial] under a new key starts it again.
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

/// The row at its defaults, the Accessibility scenarios' component.
Widget _row(BuildContext context) => _Live(
  initial: false,
  builder: (context, value, set) => _inRow(
    StratumRightToggle(
      value: value,
      label: _darkModeLabel.of(context),
      helperText: _darkModeHelper.of(context),
      onChanged: set,
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เปิด', en: 'On'),
    cue: const SampleText(th: 'ปุ่มกลมอยู่ปลายราง', en: 'The knob at the end'),
    build: (context) => _inRow(
      StratumRightToggle(
        value: true,
        label: _darkModeLabel.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เปิดบางส่วน', en: 'Mixed'),
    cue: const SampleText(
      th: 'เส้นขีดกลางราง',
      en: 'The dash across the track',
    ),
    build: (context) => _inRow(
      StratumRightToggle(
        value: null,
        label: _darkModeLabel.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนปุ่มกลม',
      en: 'The spinner arc in place of the knob',
    ),
    build: (context) => _inRow(
      StratumRightToggle(
        value: true,
        label: _darkModeLabel.of(context),
        loading: true,
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'เส้นขอบที่หนาขึ้นและข้อความข้อผิดพลาดพร้อมสัญลักษณ์เตือน',
      en: 'A thicker border and the error line with a warning glyph',
    ),
    build: (context) => _inRow(
      StratumRightToggle(
        value: false,
        label: _darkModeLabel.of(context),
        errorText: _darkModeError.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => _inRow(
      StratumRightToggle(
        value: true,
        label: _darkModeLabel.of(context),
        disabled: true,
        onChanged: (_) {},
      ),
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่แถว', en: 'Press the row'),
  build: (context, triggered) => _inRow(
    StratumRightToggle(
      value: triggered,
      label: _darkModeLabel.of(context),
      onChanged: (_) {},
    ),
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

/// The text lines one Variants section draws, with the label beside each.
typedef _TextLines = ({String name, bool helper, bool error, bool split});

const _textLines = <_TextLines>[
  (name: 'label only', helper: false, error: false, split: false),
  (name: 'helper text', helper: true, error: false, split: false),
  (name: 'error text', helper: false, error: true, split: false),
  (name: 'helper and error text', helper: true, error: true, split: false),
  (name: 'split', helper: true, error: false, split: true),
];

/// Every style at every size and value, one section per style and state, then
/// one section per style of the text lines.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _rowSizes)
              for (final (name, value) in _variantValues)
                VariantCell(
                  caption: '${size.name} $name',
                  child: _inRow(
                    StratumRightToggle(
                      value: value,
                      label: _darkModeLabel.of(context),
                      style: style,
                      size: size,
                      state: variant.state,
                      feedbackState: variant.feedbackState,
                      disabled: variant.disabled,
                      loading: variant.loading,
                      onChanged: variant.readOnly ? null : (_) {},
                    ),
                  ),
                ),
          ],
        ),
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: '${style.name} text lines',
        cells: [
          for (final lines in _textLines)
            VariantCell(
              caption: lines.name,
              child: _inRow(
                StratumRightToggle(
                  value: true,
                  label: _darkModeLabel.of(context),
                  helperText: lines.helper ? _darkModeHelper.of(context) : null,
                  errorText: lines.error ? _darkModeError.of(context) : null,
                  showSplit: lines.split,
                  style: style,
                  onChanged: (_) {},
                  onContentPressed: lines.split ? () {} : null,
                ),
              ),
            ),
        ],
      ),
  ],
);

/// The Playground's row, drawn from [args] at [value].
StratumRightToggle _playgroundField(
  BuildContext context,
  RightToggleKnobsArgs args, {
  required bool? value,
  required ValueChanged<bool?> onChanged,
  required VoidCallback onContentPressed,
}) => StratumRightToggle(
  value: value,
  label: args.label,
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  showSplit: args.showSplit,
  mixedLabel: args.mixedLabel.build(context),
  loadingLabel: args.loadingLabel.build(context),
  feedbackState: args.feedbackState,
  style: args.style,
  size: args.size,
  state: args.state,
  disabled: args.disabled,
  loading: args.loading,
  themeMode: args.themeMode,
  onChanged: onChanged,
  onContentPressed: args.showSplit ? onContentPressed : null,
  customStyle: args.customStyle.build(context),
);

/// The Playground's stage: a host that keeps the value the user switches to
/// until a knob changes `value`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  RightToggleKnobsArgs args,
) => playgroundSetup(
  context,
  _Live(
    key: ValueKey(args.value),
    initial: args.value,
    builder: (context, value, set) {
      final report = reportValue<bool?>(context, 'onChanged');
      return _inRow(
        _playgroundField(
          context,
          args,
          value: value,
          onChanged: (next) {
            report(next);
            set(next);
          },
          onContentPressed: reportCallback(context, 'onContentPressed'),
        ),
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundField(
    context,
    args,
    value: args.value,
    onChanged: (_) {},
    onContentPressed: () {},
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _row,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _settingsScenario = 'Settings - notification switches';
const _adminScenario = 'Admin - saving a flag';
const _homeScenario = 'Smart home - switching a light';

const _notifyAll = SampleText(
  th: 'การแจ้งเตือนทั้งหมด',
  en: 'All notifications',
);
const _notifyKinds = [
  SampleText(th: 'อีเมล', en: 'Email'),
  SampleText(th: 'ข้อความในแอป', en: 'In-app messages'),
];
const _notifyNotes = [
  SampleText(th: 'สรุปรายสัปดาห์', en: 'A weekly summary'),
  SampleText(th: 'เมื่อมีคนตอบกลับ', en: 'When someone replies'),
];
const _flagLabel = SampleText(th: 'เปิดใช้ฟีเจอร์ใหม่', en: 'New checkout');
const _flagHelper = SampleText(
  th: 'ผู้ใช้ทุกคนเห็นทันที',
  en: 'Every user sees it at once',
);
const _flagError = SampleText(
  th: 'บันทึกไม่สำเร็จ ลองอีกครั้ง',
  en: 'Could not save, try again',
);
const _lightLabel = SampleText(th: 'ไฟห้องนั่งเล่น', en: 'Living room light');
const _lightHelper = SampleText(th: 'เปิดอยู่ 2 ชั่วโมง', en: 'On for 2 hours');

Widget _settingsScene(BuildContext context) => _NotificationSettings(
  all: _notifyAll.of(context),
  kinds: [for (final kind in _notifyKinds) kind.of(context)],
  notes: [for (final note in _notifyNotes) note.of(context)],
);

class _NotificationSettings extends StatefulWidget {
  const _NotificationSettings({
    required this.all,
    required this.kinds,
    required this.notes,
  });

  final String all;
  final List<String> kinds;
  final List<String> notes;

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
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      StratumRightToggle(
        value: _master,
        label: widget.all,
        onChanged: (next) =>
            setState(() => _on = [for (final _ in _on) next ?? false]),
      ),
      for (var i = 0; i < _on.length; i++)
        StratumRightToggle(
          value: _on[i],
          label: widget.kinds[i],
          helperText: widget.notes[i],
          size: WidgetSize.medium,
          onChanged: (next) => setState(
            () => _on = [
              for (var j = 0; j < _on.length; j++)
                j == i ? (next ?? false) : _on[j],
            ],
          ),
        ),
    ],
  );
}

Widget _adminScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StratumRightToggle(
      value: true,
      label: _flagLabel.of(context),
      helperText: _flagHelper.of(context),
      loading: true,
      onChanged: (_) {},
    ),
    StratumRightToggle(
      value: false,
      label: _flagLabel.of(context),
      errorText: _flagError.of(context),
      onChanged: (_) {},
    ),
  ],
);

Widget _homeScene(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: _Live(
    initial: true,
    builder: (context, value, set) => StratumRightToggle(
      value: value,
      label: _lightLabel.of(context),
      helperText: _lightHelper.of(context),
      size: WidgetSize.large,
      onChanged: set,
    ),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
    ExampleScenario(name: _adminScenario, scene: _adminScene),
    ExampleScenario(name: _homeScenario, scene: _homeScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
