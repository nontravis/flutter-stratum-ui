import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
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
import 'radio_knobs.dart';

part 'radio.stories.g.dart';
part 'radio.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => RadioGroup<String>(
  groupValue: 'express',
  onChanged: (value) {},
  child: const RowLayout(
    gap: 16,
    children: [
      StratumRadio<String>(value: 'express', semanticLabel: 'Express shipping'),
      StratumRadio<String>(
        value: 'standard',
        semanticLabel: 'Standard shipping',
      ),
    ],
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=894-11283',
  ),
  usage: _$usage,
  dos: [
    'Wrap the radios of one question in one RadioGroup of the same value '
        'type; the group holds the pick and reports a change.',
    'Name the exact option in semanticLabel, such as "Express shipping": no '
        'text shows, so the name is all a screen reader hears.',
    'Start the group on the most common option when the question has one.',
  ],
  donts: [
    'Use it outside a RadioGroup: a debug build asserts.',
    'Use it when the option needs a visible text label; use a '
        'LeftRadio instead.',
    'Use it when several answers may hold at once; use a checkbox instead.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one node, with '
        'selected or not in a mutually exclusive group, and enabled or not.',
    'Tab enters the group on the selected radio, else the first enabled one; '
        'the arrow keys move the pick, and Space picks the focused radio.',
    'The target grows to the platform minimum around the drawn circle, and '
        'the circle keeps its size at any text scale.',
    'A picked radio draws an inner dot and a radio with an error draws a '
        'thicker border, so neither rests on color alone.',
    'The change jumps to its end look when motion is reduced.',
  ],
);

const meta = Meta(StratumRadio.new, argsType: RadioKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Radio',
  path: CatalogFolder.radio,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma Radio set draws.
const _radioSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _expressLabel = SampleText(th: 'จัดส่งแบบด่วน', en: 'Express shipping');
const _standardLabel = SampleText(
  th: 'จัดส่งแบบธรรมดา',
  en: 'Standard shipping',
);
const _pickupLabel = SampleText(th: 'รับเองที่ร้าน', en: 'Pick up in store');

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
RadioKnobsArgs _knobs() => RadioKnobsArgs(
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _radioSizes),
  customSize: presetKnob('customSize', radioCustomSizePresets),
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
  metrics: presetKnob('metrics', radioMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
RadioKnobsArgs _fixedKnobs() => RadioKnobsArgs.fixed(
  customSize: radioCustomSizePresets.first,
  customStyle: _customStyles.first,
  metrics: radioMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRadio<String> _frameChild(BuildContext context, RadioKnobsArgs args) =>
    const StratumRadio<String>(
      value: 'express',
      semanticLabel: 'Express shipping',
    );

/// Holds the group value a story's radios share and sets it on each pick, so
/// a radio answers a tap; a new [initial] under a new key starts it again.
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

/// Two radios of one group, the first picked: the Accessibility scenarios'
/// component, so the keyboard scene has a group to move through.
Widget _pair(BuildContext context) => _Live(
  initial: 'express',
  builder: (context, group) => RowLayout(
    gap: context.theme.space.md,
    children: [
      StratumRadio<String>(
        value: 'express',
        semanticLabel: _expressLabel.of(context),
      ),
      StratumRadio<String>(
        value: 'standard',
        semanticLabel: _standardLabel.of(context),
      ),
    ],
  ),
);

/// One radio in a group of its own, picked or not.
Widget _single({
  required bool picked,
  required String label,
  FeedbackState? feedbackState,
  bool disabled = false,
}) => RadioGroup<String>(
  groupValue: picked ? 'only' : null,
  onChanged: (_) {},
  child: StratumRadio<String>(
    value: 'only',
    semanticLabel: label,
    feedbackState: feedbackState,
    disabled: disabled,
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
    cue: const SampleText(th: 'เส้นขอบที่หนาขึ้น', en: 'A thicker border'),
    build: (context) => _single(
      picked: false,
      label: _expressLabel.of(context),
      feedbackState: FeedbackState.negative,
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
  label: const SampleText(th: 'กดที่วงกลม', en: 'Press the circle'),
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

/// Every style at every size and pick, one section per style and state.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _radioSizes)
              for (final (name, picked) in const [('off', false), ('on', true)])
                VariantCell(
                  caption: '${size.name} $name',
                  child: RadioGroup<String>(
                    groupValue: picked ? 'only' : null,
                    onChanged: (_) {},
                    child: StratumRadio<String>(
                      value: 'only',
                      semanticLabel: _expressLabel.of(context),
                      style: style,
                      size: size,
                      state: variant.state,
                      feedbackState: variant.feedbackState,
                      disabled: variant.disabled,
                    ),
                  ),
                ),
          ],
        ),
  ],
);

/// The Playground's radios, drawn from [args]: the radio under test and a
/// sibling of the same group.
Widget _playgroundField(BuildContext context, RadioKnobsArgs args) => RowLayout(
  gap: context.theme.space.md,
  children: [
    StratumRadio<String>(
      value: args.value,
      semanticLabel: args.semanticLabel,
      feedbackState: args.feedbackState,
      style: args.style,
      size: args.size,
      customSize: args.customSize.build(context),
      state: args.state,
      disabled: args.disabled,
      themeMode: args.themeMode,
      customStyle: args.customStyle.build(context),
      metrics: args.metrics.build(context),
    ),
    StratumRadio<String>(
      value: '${args.value} sibling',
      semanticLabel: _standardLabel.of(context),
      style: args.style,
      size: args.size,
      customSize: args.customSize.build(context),
      themeMode: args.themeMode,
      customStyle: args.customStyle.build(context),
      metrics: args.metrics.build(context),
    ),
  ],
);

/// The Playground's stage: a group that keeps the pick the user makes until a
/// knob changes `value` or `selected`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  RadioKnobsArgs args,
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

const _shopScenario = 'Shopping: choosing a shipping speed';
const _surveyScenario = 'Survey: rating each statement';
const _bookingScenario = 'Booking: picking a fare';

const _shippingTitle = SampleText(th: 'วิธีจัดส่ง', en: 'Delivery');
const _statements = [
  SampleText(th: 'ใช้งานง่าย', en: 'Easy to use'),
  SampleText(th: 'ตอบสนองเร็ว', en: 'Quick to respond'),
];
const _scale = [
  SampleText(th: 'ไม่เห็นด้วย', en: 'Disagree'),
  SampleText(th: 'เฉยๆ', en: 'Neutral'),
  SampleText(th: 'เห็นด้วย', en: 'Agree'),
];
const _fareTitle = SampleText(th: 'เลือกประเภทตั๋ว', en: 'Choose a fare');
const _saverFare = SampleText(th: 'ตั๋วประหยัด', en: 'Saver fare');
const _flexFare = SampleText(th: 'ตั๋วยืดหยุ่น', en: 'Flex fare');
const _soldOutFare = SampleText(
  th: 'ตั๋วธุรกิจ เต็มแล้ว',
  en: 'Business, sold out',
);

/// A row of [text] beside a radio of [value] named [text].
Widget _option(
  BuildContext context, {
  required String value,
  required SampleText text,
  bool disabled = false,
}) => RowLayout(
  gap: context.theme.space.sm,
  children: [
    StratumRadio<String>(
      value: value,
      semanticLabel: text.of(context),
      disabled: disabled,
    ),
    Expanded(child: Text(text.of(context))),
  ],
);

Widget _shopScene(BuildContext context) => _Live(
  initial: 'express',
  builder: (context, group) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_shippingTitle.of(context)),
      _option(context, value: 'express', text: _expressLabel),
      _option(context, value: 'standard', text: _standardLabel),
      _option(context, value: 'pickup', text: _pickupLabel),
    ],
  ),
);

Widget _surveyScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    for (final statement in _statements)
      _Live(
        initial: null,
        builder: (context, group) => ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: context.theme.space.xs,
          children: [
            Text(statement.of(context)),
            for (final (i, answer) in _scale.indexed)
              RowLayout(
                gap: context.theme.space.xs,
                children: [
                  StratumRadio<String>(
                    value: '$i',
                    semanticLabel:
                        '${statement.of(context)}, ${answer.of(context)}',
                    size: WidgetSize.small,
                  ),
                  Expanded(child: Text(answer.of(context))),
                ],
              ),
          ],
        ),
      ),
  ],
);

Widget _bookingScene(BuildContext context) => _Live(
  initial: 'saver',
  builder: (context, group) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_fareTitle.of(context)),
      _option(context, value: 'saver', text: _saverFare),
      _option(context, value: 'flex', text: _flexFare),
      _option(context, value: 'business', text: _soldOutFare, disabled: true),
    ],
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _surveyScenario, scene: _surveyScene),
    ExampleScenario(name: _bookingScenario, scene: _bookingScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
