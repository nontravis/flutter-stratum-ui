import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/card_toggle.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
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
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'card_toggle_knobs.dart';

part 'card_toggle.stories.g.dart';
part 'card_toggle.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCardToggle(
  value: true,
  label: 'Push notifications',
  helperText: 'Alerts on this phone',
  icon: const Icon(PhosphorIconsRegular.bell),
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55600-41802',
  ),
  usage: _$usage,
  dos: [
    'Put the setting in label, such as "Push notifications": the label is the '
        'name a screen reader reads, and a tap anywhere on the card switches '
        'it.',
    'Use it for a setting that takes effect at once, and pass loading while '
        'the change is saved.',
    'Use helperText for a short description and errorText for what to fix; '
        'errorText draws the track and its line in the negative look.',
    'Pass null as the value for a master switch when only some settings '
        'below it are on, and set it again from them.',
    'Turn on showSplit and pass onContentPressed when the text should open '
        'something, such as a detail screen: the card then has two targets, '
        'one that switches it and one that calls onContentPressed.',
  ],
  donts: [
    'Use it when one row per setting is enough and an icon adds nothing; use '
        'LeftToggle or RightToggle instead.',
    'Use it in a dense grid that needs no icon or description; use '
        'TileToggle instead.',
    'Use it for a choice applied only after the user submits a form; use a '
        'checkbox card instead.',
    'Use it for one choice among several; use a radio card instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one switch, on or off, '
        'and enabled or not; a mixed card reads "Partly on" and a loading one '
        '"Saving", or the mixedLabel and loadingLabel given; the helper text, '
        'then the error text, read after it, and the icon reads nothing.',
    'Without showSplit the whole card is one Tab stop; Enter and Space run '
        'onChanged and the focus ring draws around the card; a loading card '
        'keeps its Tab stop and ignores them.',
    'A tap on the card, Enter, or Space does what a drag of the knob does.',
    'With showSplit the card has two Tab stops: the track side reads as the '
        'switch and the content side as a button, both named by the label; '
        'loading blocks the track side only.',
    'The card wraps its text at any text scale and the track keeps its size '
        'on the first label line.',
    'The knob sits at the end when on, a dash shows when mixed, and an error '
        'draws a warning glyph beside its line, so nothing rests on color '
        'alone.',
    'The change jumps to its end look and the spinner arc holds still when '
        'motion is reduced.',
  ],
);

const meta = Meta(StratumCardToggle.new, argsType: CardToggleKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Card toggle',
  path: CatalogFolder.toggle,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma CardToggle set draws.
const _cardSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a card gets in a story, a phone's content width.
const _cardWidth = 360.0;

const _pushLabel = SampleText(
  th: 'การแจ้งเตือนในแอป',
  en: 'Push notifications',
);
const _pushHelper = SampleText(
  th: 'แจ้งเตือนบนโทรศัพท์เครื่องนี้',
  en: 'Alerts on this phone',
);
const _pushError = SampleText(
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

final _helpers = <Preset<String>>[const Preset.none(), _sample(_pushHelper)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_pushError)];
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
CardToggleKnobsArgs _knobs() => CardToggleKnobsArgs(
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
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _cardSizes),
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
CardToggleKnobsArgs _fixedKnobs() => CardToggleKnobsArgs.fixed(
  helperText: _helpers.first,
  errorText: _errors.first,
  mixedLabel: _mixedLabelPresets.first,
  loadingLabel: _loadingLabelPresets.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCardToggle _frameChild(BuildContext context, CardToggleKnobsArgs args) =>
    const StratumCardToggle(
      value: false,
      label: 'Push notifications',
      onChanged: null,
    );

/// Gives [child] the width of a phone's content, as a card fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _cardWidth),
  child: child,
);

/// Holds the value a card shows and sets it on each change, so a story's card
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

/// The card with a description and an icon, the Accessibility scenarios'
/// component.
Widget _card(BuildContext context) => _Live(
  initial: false,
  builder: (context, value, set) => _inRow(
    StratumCardToggle(
      value: value,
      label: _pushLabel.of(context),
      helperText: _pushHelper.of(context),
      icon: const Icon(PhosphorIconsRegular.bell),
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
      StratumCardToggle(
        value: true,
        label: _pushLabel.of(context),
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
      StratumCardToggle(
        value: null,
        label: _pushLabel.of(context),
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
      StratumCardToggle(
        value: true,
        label: _pushLabel.of(context),
        loading: true,
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'ข้อความข้อผิดพลาดพร้อมสัญลักษณ์เตือน',
      en: 'The error line with a warning glyph',
    ),
    build: (context) => _inRow(
      StratumCardToggle(
        value: false,
        label: _pushLabel.of(context),
        errorText: _pushError.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'สีจางและไม่มีวงโฟกัส',
      en: 'Faded colors and no focus ring',
    ),
    build: (context) => _inRow(
      StratumCardToggle(
        value: true,
        label: _pushLabel.of(context),
        disabled: true,
        onChanged: (_) {},
      ),
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่การ์ด', en: 'Press the card'),
  build: (context, triggered) => _inRow(
    StratumCardToggle(
      value: triggered,
      label: _pushLabel.of(context),
      onChanged: (_) {},
    ),
  ),
);

const _gestureAlternatives = [
  GestureAlternative(
    gesture: SampleText(
      th: 'ลากปุ่มกลมบนรางไปอีกด้าน',
      en: 'Drag the knob along the track',
    ),
    alternative: SampleText(
      th: 'แตะที่การ์ด หรือกด Tab ไปที่การ์ดแล้วกด Enter หรือ Space',
      en: 'Tap the card, or Tab to it and press Enter or Space',
    ),
  ),
];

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
typedef _TextLines = ({
  String name,
  bool icon,
  bool helper,
  bool error,
  bool split,
});

const _textLines = <_TextLines>[
  (name: 'label only', icon: false, helper: false, error: false, split: false),
  (name: 'icon', icon: true, helper: false, error: false, split: false),
  (name: 'helper text', icon: true, helper: true, error: false, split: false),
  (name: 'error text', icon: true, helper: false, error: true, split: false),
  (
    name: 'helper and error text',
    icon: true,
    helper: true,
    error: true,
    split: false,
  ),
  (name: 'split', icon: true, helper: true, error: false, split: true),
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
            for (final size in _cardSizes)
              for (final (name, value) in _variantValues)
                VariantCell(
                  caption: '${size.name} $name',
                  child: _inRow(
                    StratumCardToggle(
                      value: value,
                      label: _pushLabel.of(context),
                      helperText: _pushHelper.of(context),
                      icon: const Icon(PhosphorIconsRegular.bell),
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
                StratumCardToggle(
                  value: true,
                  label: _pushLabel.of(context),
                  helperText: lines.helper ? _pushHelper.of(context) : null,
                  errorText: lines.error ? _pushError.of(context) : null,
                  icon: lines.icon
                      ? const Icon(PhosphorIconsRegular.bell)
                      : null,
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

/// The Playground's card, drawn from [args] at [value].
StratumCardToggle _playgroundField(
  BuildContext context,
  CardToggleKnobsArgs args, {
  required bool? value,
  required ValueChanged<bool?> onChanged,
  required VoidCallback onContentPressed,
}) => StratumCardToggle(
  value: value,
  label: args.label,
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  icon: slotFor(context, args.icon, name: 'icon'),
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
  CardToggleKnobsArgs args,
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
    build: _card,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
    gestureAlternatives: _gestureAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _settingsScenario = 'Settings - notification cards';
const _adminScenario = 'Admin - saving a flag';
const _homeScenario = 'Smart home - a device that failed to switch';

const _alertKinds = [
  (
    label: SampleText(th: 'การแจ้งเตือนในแอป', en: 'Push notifications'),
    helper: SampleText(
      th: 'แจ้งเตือนบนโทรศัพท์เครื่องนี้',
      en: 'Alerts on this phone',
    ),
    icon: PhosphorIconsRegular.bell,
  ),
  (
    label: SampleText(th: 'อีเมล', en: 'Email digest'),
    helper: SampleText(th: 'สรุปรายสัปดาห์', en: 'A weekly summary'),
    icon: PhosphorIconsRegular.envelope,
  ),
  (
    label: SampleText(th: 'ข้อความ', en: 'Text messages'),
    helper: SampleText(th: 'รหัสยืนยันเท่านั้น', en: 'Codes only'),
    icon: PhosphorIconsRegular.chatCircle,
  ),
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
const _lightHelper = SampleText(
  th: 'ไม่ตอบสนอง ตรวจสอบการเชื่อมต่อ',
  en: 'Not responding, check the connection',
);

Widget _settingsScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    for (final (i, kind) in _alertKinds.indexed)
      _Live(
        key: ValueKey(i),
        initial: i == 0,
        builder: (context, value, set) => StratumCardToggle(
          value: value,
          label: kind.label.of(context),
          helperText: kind.helper.of(context),
          icon: Icon(kind.icon),
          onChanged: set,
        ),
      ),
  ],
);

Widget _adminScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StratumCardToggle(
      value: true,
      label: _flagLabel.of(context),
      helperText: _flagHelper.of(context),
      icon: const Icon(PhosphorIconsRegular.sparkle),
      loading: true,
      onChanged: (_) {},
    ),
    StratumCardToggle(
      value: false,
      label: _flagLabel.of(context),
      errorText: _flagError.of(context),
      icon: const Icon(PhosphorIconsRegular.sparkle),
      onChanged: (_) {},
    ),
  ],
);

Widget _homeScene(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: _Live(
    initial: true,
    builder: (context, value, set) => StratumCardToggle(
      value: value,
      label: _lightLabel.of(context),
      helperText: _lightHelper.of(context),
      icon: const Icon(PhosphorIconsRegular.lightbulb),
      feedbackState: FeedbackState.negative,
      size: WidgetSize.large,
      onChanged: set,
    ),
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
    ExampleScenario(name: _adminScenario, scene: _adminScene),
    ExampleScenario(name: _homeScenario, scene: _homeScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
