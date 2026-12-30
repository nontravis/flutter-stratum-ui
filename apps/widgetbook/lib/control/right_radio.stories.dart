import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/right_radio.dart';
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
import 'right_radio_knobs.dart';

part 'right_radio.stories.g.dart';
part 'right_radio.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => RadioGroup<String>(
  groupValue: 'express',
  onChanged: (value) {},
  child: const ColumnLayout(
    gap: 12,
    children: [
      StratumRightRadio<String>(
        value: 'express',
        label: 'Express shipping',
        helperText: 'Arrives in 1 to 2 days',
      ),
      StratumRightRadio<String>(
        value: 'standard',
        label: 'Standard shipping',
        helperText: 'Arrives in 3 to 5 days',
      ),
    ],
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55596-46917',
  ),
  usage: _$usage,
  dos: [
    'Wrap the rows of one question in one RadioGroup of the same value type, '
        'at least two rows; the group holds the pick and reports a change.',
    'Put the option in label, such as "Express shipping": the label is the '
        'name a screen reader reads, and a tap on it picks the row.',
    'Use helperText for a short description and errorText for what to fix; '
        'errorText draws the circle and its line in the negative look.',
    'Start the group on the most common option when the question has one.',
    'Turn on showSplit and pass onContentPressed when the text should open '
        'something, such as a detail screen: the row then has two targets, '
        'one that picks it and one that calls onContentPressed.',
  ],
  donts: [
    'Use it outside a RadioGroup: a debug build asserts.',
    'Use it when the circle must lead and the label follow; use '
        'LeftRadio instead.',
    'Use it for a table cell that a column already names; use the bare '
        'radio instead.',
    'Use it when several answers may hold at once; use a checkbox row '
        'instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one node, with selected '
        'or not in a mutually exclusive group, and enabled or not; the '
        'helper text, then the error text, read after it.',
    'Tab enters the group on the selected row, else the first enabled one; '
        'the arrow keys move the pick and Space picks the focused row, with '
        'the focus ring around the row.',
    'The row wraps its text at any text scale and the circle keeps its size '
        'on the first label line.',
    'A picked row draws an inner dot and an error draws a thicker border and '
        'a warning glyph, so nothing rests on color alone.',
    'The change jumps to its end look when motion is reduced.',
    'With showSplit the row has two focus stops: the circle side reads as the control '
        'and the content side as a button, both named by the label and both '
        'reading the helper and error text.',
  ],
);

const meta = Meta(StratumRightRadio.new, argsType: RightRadioKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Right radio',
  path: CatalogFolder.radio,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma RightRadio set draws.
const _rowSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a row gets in a story, a phone's content width.
const _rowWidth = 360.0;

const _expressLabel = SampleText(th: 'จัดส่งแบบด่วน', en: 'Express shipping');
const _expressHelper = SampleText(
  th: 'ถึงภายใน 1 ถึง 2 วัน',
  en: 'Arrives in 1 to 2 days',
);
const _standardLabel = SampleText(
  th: 'จัดส่งแบบธรรมดา',
  en: 'Standard shipping',
);
const _standardHelper = SampleText(
  th: 'ถึงภายใน 3 ถึง 5 วัน',
  en: 'Arrives in 3 to 5 days',
);
const _pickupLabel = SampleText(th: 'รับเองที่ร้าน', en: 'Pick up in store');
const _pickupHelper = SampleText(
  th: 'พร้อมรับในวันถัดไป',
  en: 'Ready the next day',
);
const _chooseError = SampleText(
  th: 'เลือกวิธีจัดส่งก่อนไปต่อ',
  en: 'Choose a delivery method to continue',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _helpers = <Preset<String>>[const Preset.none(), _sample(_expressHelper)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_chooseError)];

/// `None`, which keeps the themed colors, then one set of brand colors.
final _customStyles = <Preset<StratumRadioCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumRadioCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      knobColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
RightRadioKnobsArgs _knobs() => RightRadioKnobsArgs(
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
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
RightRadioKnobsArgs _fixedKnobs() => RightRadioKnobsArgs.fixed(
  helperText: _helpers.first,
  errorText: _errors.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRightRadio<String> _frameChild(
  BuildContext context,
  RightRadioKnobsArgs args,
) => const StratumRightRadio<String>(
  value: 'express',
  label: 'Express shipping',
);

/// Gives [child] the width of a phone's content, as a row fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _rowWidth),
  child: child,
);

/// Holds the group value a story's rows share and sets it on each pick, so a
/// row answers a tap; a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({
    super.key,
    required this.initial,
    this.onChanged,
    required this.builder,
  });

  final String? initial;
  final ValueChanged<String?>? onChanged;
  final Widget Function(BuildContext context, String? group) builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late String? _group = widget.initial;

  @override
  Widget build(BuildContext context) => RadioGroup<String>(
    groupValue: _group,
    onChanged: (next) {
      widget.onChanged?.call(next);
      setState(() => _group = next);
    },
    child: Builder(builder: (context) => widget.builder(context, _group)),
  );
}

/// Two rows of one group, the first picked: the Accessibility scenarios'
/// component, so the keyboard scene has a group to move through.
Widget _pair(BuildContext context) => _Live(
  initial: 'express',
  builder: (context, group) => _inRow(
    ColumnLayout(
      gap: context.theme.space.sm,
      children: [
        StratumRightRadio<String>(
          value: 'express',
          label: _expressLabel.of(context),
          helperText: _expressHelper.of(context),
        ),
        StratumRightRadio<String>(
          value: 'standard',
          label: _standardLabel.of(context),
          helperText: _standardHelper.of(context),
        ),
      ],
    ),
  ),
);

/// One row in a group of its own, picked or not.
Widget _single({
  required bool picked,
  required String label,
  String? errorText,
  bool disabled = false,
}) => RadioGroup<String>(
  groupValue: picked ? 'only' : null,
  onChanged: (_) {},
  child: _inRow(
    StratumRightRadio<String>(
      value: 'only',
      label: label,
      errorText: errorText,
      disabled: disabled,
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เลือกแล้ว', en: 'Selected'),
    cue: const SampleText(
      th: 'จุดตรงกลางวงกลม',
      en: 'The dot inside the circle',
    ),
    build: (context) => _single(picked: true, label: _expressLabel.of(context)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'เส้นขอบที่หนาขึ้นและข้อความข้อผิดพลาดพร้อมสัญลักษณ์เตือน',
      en: 'A thicker border and the error line with a warning glyph',
    ),
    build: (context) => _single(
      picked: false,
      label: _expressLabel.of(context),
      errorText: _chooseError.of(context),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) =>
        _single(picked: true, label: _expressLabel.of(context), disabled: true),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่แถว', en: 'Press the row'),
  build: (context, triggered) =>
      _single(picked: triggered, label: _expressLabel.of(context)),
);

/// The states one Variants section draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  FeedbackState? feedbackState,
  bool disabled,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'negative',
    state: FullWidgetState.normal,
    feedbackState: FeedbackState.negative,
    disabled: false,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: true,
  ),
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

/// Every style at every size and pick, one section per style and state, then
/// one section per style of the text lines.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _rowSizes)
              for (final (name, picked) in const [('off', false), ('on', true)])
                VariantCell(
                  caption: '${size.name} $name',
                  child: RadioGroup<String>(
                    groupValue: picked ? 'only' : null,
                    onChanged: (_) {},
                    child: _inRow(
                      StratumRightRadio<String>(
                        value: 'only',
                        label: _expressLabel.of(context),
                        style: style,
                        size: size,
                        state: variant.state,
                        feedbackState: variant.feedbackState,
                        disabled: variant.disabled,
                      ),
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
              child: RadioGroup<String>(
                groupValue: 'only',
                onChanged: (_) {},
                child: _inRow(
                  StratumRightRadio<String>(
                    value: 'only',
                    label: _expressLabel.of(context),
                    helperText: lines.helper
                        ? _expressHelper.of(context)
                        : null,
                    errorText: lines.error ? _chooseError.of(context) : null,
                    showSplit: lines.split,
                    onContentPressed: lines.split ? () {} : null,
                    style: style,
                  ),
                ),
              ),
            ),
        ],
      ),
  ],
);

/// The Playground's rows, drawn from [args]: the row under test and a sibling
/// of the same group.
Widget _playgroundField(BuildContext context, RightRadioKnobsArgs args) =>
    _inRow(
      ColumnLayout(
        gap: context.theme.space.sm,
        children: [
          StratumRightRadio<String>(
            value: args.value,
            label: args.label,
            helperText: args.helperText.build(context),
            errorText: args.errorText.build(context),
            showSplit: args.showSplit,
            feedbackState: args.feedbackState,
            style: args.style,
            size: args.size,
            state: args.state,
            disabled: args.disabled,
            themeMode: args.themeMode,
            onContentPressed: args.showSplit
                ? reportCallback(context, 'onContentPressed')
                : null,
            customStyle: args.customStyle.build(context),
          ),
          StratumRightRadio<String>(
            value: '${args.value} sibling',
            label: _standardLabel.of(context),
            helperText: _standardHelper.of(context),
            style: args.style,
            size: args.size,
            themeMode: args.themeMode,
            customStyle: args.customStyle.build(context),
          ),
        ],
      ),
    );

/// The Playground's stage: a group that keeps the pick the user makes until a
/// knob changes `value` or `selected`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  RightRadioKnobsArgs args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => _Live(
      key: ValueKey((args.value, args.selected)),
      initial: args.selected ? args.value : null,
      onChanged: reportValue<String?>(context, 'onChanged'),
      builder: (context, group) => _playgroundField(context, args),
    ),
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: _frameChild,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _pair,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _shopScenario = 'Shopping - choosing a shipping speed';
const _bookingScenario = 'Booking - picking a fare';
const _surveyScenario = 'Survey - rating a statement';

const _shippingTitle = SampleText(th: 'วิธีจัดส่ง', en: 'Delivery');
const _fareTitle = SampleText(th: 'เลือกประเภทตั๋ว', en: 'Choose a fare');
const _saverFare = SampleText(th: 'ตั๋วประหยัด', en: 'Saver fare');
const _saverNote = SampleText(th: 'เปลี่ยนวันเดินทางไม่ได้', en: 'No changes');
const _flexFare = SampleText(th: 'ตั๋วยืดหยุ่น', en: 'Flex fare');
const _flexNote = SampleText(
  th: 'เปลี่ยนวันเดินทางได้ฟรี',
  en: 'Free changes up to a day before',
);
const _soldOutFare = SampleText(
  th: 'ตั๋วธุรกิจ เต็มแล้ว',
  en: 'Business, sold out',
);
const _statement = SampleText(
  th: 'แอปใช้งานง่าย',
  en: 'The app is easy to use',
);
const _scale = [
  SampleText(th: 'ไม่เห็นด้วย', en: 'Disagree'),
  SampleText(th: 'เฉยๆ', en: 'Neutral'),
  SampleText(th: 'เห็นด้วย', en: 'Agree'),
];

Widget _shopScene(BuildContext context) => _Live(
  initial: 'express',
  builder: (context, group) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_shippingTitle.of(context)),
      StratumRightRadio<String>(
        value: 'express',
        label: _expressLabel.of(context),
        helperText: _expressHelper.of(context),
      ),
      StratumRightRadio<String>(
        value: 'standard',
        label: _standardLabel.of(context),
        helperText: _standardHelper.of(context),
      ),
      StratumRightRadio<String>(
        value: 'pickup',
        label: _pickupLabel.of(context),
        helperText: _pickupHelper.of(context),
      ),
    ],
  ),
);

Widget _bookingScene(BuildContext context) => _Live(
  initial: 'saver',
  builder: (context, group) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_fareTitle.of(context)),
      StratumRightRadio<String>(
        value: 'saver',
        label: _saverFare.of(context),
        helperText: _saverNote.of(context),
      ),
      StratumRightRadio<String>(
        value: 'flex',
        label: _flexFare.of(context),
        helperText: _flexNote.of(context),
      ),
      StratumRightRadio<String>(
        value: 'business',
        label: _soldOutFare.of(context),
        disabled: true,
      ),
    ],
  ),
);

Widget _surveyScene(BuildContext context) => _Live(
  initial: null,
  builder: (context, group) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_statement.of(context)),
      for (final (i, answer) in _scale.indexed)
        StratumRightRadio<String>(
          value: '$i',
          label: answer.of(context),
          size: WidgetSize.small,
        ),
    ],
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _bookingScenario, scene: _bookingScene),
    ExampleScenario(name: _surveyScenario, scene: _surveyScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
