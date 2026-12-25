import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_vertical_slider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/vertical_slider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'slider_presets.dart';
import 'vertical_slider_knobs.dart';

part 'vertical_slider.stories.g.dart';
part 'vertical_slider.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumVerticalSlider(
  semanticLabel: 'Volume',
  value: 40,
  onChanged: (value) {},
);

@UsageExample.show()
Widget _rangeExample(BuildContext context) => StratumVerticalSlider.range(
  semanticLabel: 'Temperature',
  startValue: 18,
  endValue: 24,
  minimum: 10,
  maximum: 30,
  onChanged: (values) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55752-123662',
  ),
  usage: _$usage,
  dos: [
    'Use it when the value maps to a control that goes up and down, such as a mixer channel or a thermostat.',
    'Use it where the space is taller than it is wide.',
    'Write the boundary labels as the real limits with units.',
  ],
  donts: [
    'Use it when the slider needs a label and helper text; use the horizontal slider.',
    'Use it for a fader that brings its own text; use the vertical track.',
  ],
  accessibility: [
    'It draws no label, so `semanticLabel` is required.',
    'Ticks and tick labels are skipped by a screen reader.',
    'Each handle is one slider with a name, a value, and actions to raise '
        'and lower it.',
    'Tab reaches each handle as one stop, the start handle first; the arrow '
        'keys move it by a step, Page Up and Page Down by ten, and Home and '
        'End to the ends.',
    'A tap on the rail moves the nearest handle there, so a drag is never '
        'the only way; the touch area reaches past the drawn track.',
    'A disabled slider fades as a whole, takes no input and no Tab stop, '
        'and shows the forbidden cursor.',
    'The glide to a new value jumps when motion is reduced.',
  ],
);

const meta = Meta(StratumVerticalSlider.new, argsType: VerticalSliderKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Vertical slider',
  path: CatalogFolder.sliderAndRange,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks, then the
/// helpers that switch them and the range form.
VerticalSliderKnobsArgs _knobs() => VerticalSliderKnobsArgs(
  maxLabel: presetKnob('maxLabel', sliderMaxLabels),
  minLabel: presetKnob('minLabel', sliderMinLabels),
  tickLabels: presetKnob('tickLabels', sliderTickLabels),
  value: handleArg('value', 50),
  valueText: presetKnob('valueText', sliderValueTexts),
  semanticLabel: presetKnob('semanticLabel', sliderSemanticLabels),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: sliderSizes),
  customWidth: presetKnob('customWidth', sliderThicknessPresets),
  customHeight: presetKnob('customHeight', sliderLengthPresets),
  customStyle: presetKnob('customStyle', verticalSliderCustomStylePresets),
  metrics: presetKnob('metrics', sliderMetricsPresets),
  startValue: handleArg('startValue', 25),
  endValue: handleArg('endValue', 75),
  minimumName: presetKnob('minimumName', sliderMinimumNames),
  maximumName: presetKnob('maximumName', sliderMaximumNames),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
VerticalSliderKnobsArgs _fixedKnobs() => VerticalSliderKnobsArgs.fixed(
  maxLabel: sliderMaxLabels.first,
  minLabel: sliderMinLabels.first,
  tickLabels: sliderTickLabels.first,
  valueText: sliderValueTexts.first,
  semanticLabel: sliderSemanticLabels.first,
  customWidth: sliderThicknessPresets.first,
  customHeight: sliderLengthPresets.first,
  customStyle: verticalSliderCustomStylePresets.first,
  metrics: sliderMetricsPresets.first,
  minimumName: sliderMinimumNames.first,
  maximumName: sliderMaximumNames.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumVerticalSlider _frameChild(
  BuildContext context,
  VerticalSliderKnobsArgs args,
) => const StratumVerticalSlider(value: 50, semanticLabel: 'Volume');

/// The Playground's slider for the knobs in [args], at [values]; with no
/// callbacks it only shows them.
StratumVerticalSlider _playgroundSlider(
  BuildContext context,
  VerticalSliderKnobsArgs args, {
  required RangeValues values,
  required ValueChanged<RangeValues>? onChanged,
  required ValueChanged<RangeValues>? onChangeEnd,
}) {
  final scale = SliderKnobScale(args.minimum, args.maximum, args.step);
  final name = args.semanticLabel.build(context) ?? sliderName.of(context);
  if (args.range) {
    final held = scale.holdRange(values);
    return StratumVerticalSlider.range(
      maxLabel: args.maxLabel.build(context),
      minLabel: args.minLabel.build(context),
      showTickMark: args.showTickMark,
      tickLabels: args.tickLabels.build(context),
      startValue: held.start,
      endValue: held.end,
      minimum: scale.minimum,
      maximum: scale.maximum,
      step: scale.step,
      colored: args.colored,
      valueText: args.valueText.build(context),
      minimumName: args.minimumName.build(context),
      maximumName: args.maximumName.build(context),
      showTooltip: args.showTooltip,
      semanticLabel: name,
      size: args.size,
      customWidth: args.customWidth.build(context),
      customHeight: args.customHeight.build(context),
      disabled: args.disabled,
      themeMode: args.themeMode,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      customStyle: args.customStyle.build(context),
      metrics: args.metrics.build(context),
    );
  }
  return StratumVerticalSlider(
    maxLabel: args.maxLabel.build(context),
    minLabel: args.minLabel.build(context),
    showTickMark: args.showTickMark,
    tickLabels: args.tickLabels.build(context),
    value: scale.hold(values.end),
    minimum: scale.minimum,
    maximum: scale.maximum,
    step: scale.step,
    colored: args.colored,
    valueText: args.valueText.build(context),
    showTooltip: args.showTooltip,
    semanticLabel: name,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    onChanged: onChanged == null
        ? null
        : (value) => onChanged(RangeValues(values.start, value)),
    onChangeEnd: onChangeEnd == null
        ? null
        : (value) => onChangeEnd(RangeValues(values.start, value)),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  );
}

/// The values the knobs ask the story to start at.
RangeValues _asked(VerticalSliderKnobsArgs args) => args.range
    ? RangeValues(args.startValue, args.endValue)
    : RangeValues(args.startValue, args.value);

/// The Playground's stage: a host that keeps the values the user picks until a
/// knob changes them, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  VerticalSliderKnobsArgs args,
) => playgroundSetup(
  context,
  SliderHeld(
    initial: _asked(args),
    builder: (context, values, hold) {
      final changed = reportValue<RangeValues>(context, 'onChanged');
      final ended = reportValue<RangeValues>(context, 'onChangeEnd');
      return _playgroundSlider(
        context,
        args,
        values: values,
        onChanged: args.selectable
            ? (next) {
                hold(next);
                changed(next);
              }
            : null,
        onChangeEnd: args.selectable ? ended : null,
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundSlider(
    context,
    args,
    values: _asked(args),
    onChanged: null,
    onChangeEnd: null,
  ),
);

/// The variants of the Figma set, in its order.
const _variants = [
  SliderVariant('55752:123615', WidgetSize.large),
  SliderVariant('55753:123795', WidgetSize.large, disabled: true),
  SliderVariant('55752:123663', WidgetSize.medium),
  SliderVariant('55753:123811', WidgetSize.medium, disabled: true),
  SliderVariant('55753:123699', WidgetSize.small),
  SliderVariant('55753:123827', WidgetSize.small, disabled: true),
];

/// One cell of [variant] with the content its default instance shows.
VariantCell _cell(SliderVariant variant) => VariantCell(
  caption: variant.caption,
  child: StratumVerticalSlider(
    maxLabel: 'Max value',
    minLabel: 'Min value',
    value: 50,
    semanticLabel: 'Value',
    size: variant.size,
    disabled: variant.disabled,
  ),
);

/// Every variant of the set, one section per state.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final disabled in const [false, true])
      VariantSection(
        title: disabled ? 'disabled' : 'normal',
        cells: [
          for (final variant in _variants)
            if (variant.disabled == disabled) _cell(variant),
        ],
      ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The component at its defaults that moves, for the Accessibility
/// scenarios.
Widget _interactive(BuildContext context) => heldSlider(
  50,
  (context, value, onChanged) => StratumVerticalSlider(
    value: value,
    semanticLabel: sliderName.of(context),
    showTooltip: true,
    onChanged: onChanged,
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีจุดหยุดของ Tab',
      en: 'Half opacity and no Tab stop',
    ),
    build: (context) => StratumVerticalSlider(
      value: 50,
      semanticLabel: sliderName.of(context),
      disabled: true,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ช่วงค่า', en: 'Range'),
    cue: const SampleText(
      th: 'ปุ่มเลื่อนสองปุ่ม และแถบเติมอยู่ระหว่างกลาง',
      en: 'Two handles with the fill between them',
    ),
    build: (context) => StratumVerticalSlider.range(
      startValue: 25,
      endValue: 75,
      semanticLabel: sliderName.of(context),
    ),
  ),
];

final _valueTrigger = MotionTrigger(
  label: const SampleText(
    th: 'เปลี่ยนค่าเป็น 75',
    en: 'Change the value to 75',
  ),
  build: (context, triggered) => StratumVerticalSlider(
    value: triggered ? 75 : 25,
    semanticLabel: sliderName.of(context),
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _interactive,
    motionTrigger: _valueTrigger,
    states: _contrastStates,
    gestureAlternatives: const [railAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _speed = SampleText(th: 'ความเร็ว', en: 'Speed');
const _slower = SampleText(th: 'ช้าลง', en: 'Slower');
const _faster = SampleText(th: 'เร็วขึ้น', en: 'Faster');
const _speedUnit = SampleText(th: '× ความเร็ว', en: '× speed');
const _target = SampleText(th: 'เป้าหมาย', en: 'Target');

/// The two Figma examples, in the order of the component's examples table.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'A playback speed',
    build: (context) => heldSlider(
      1,
      (context, value, onChanged) => withHandleRoom(
        StratumVerticalSlider(
          minLabel: _slower.of(context),
          maxLabel: _faster.of(context),
          value: value,
          minimum: 0.5,
          maximum: 2,
          size: WidgetSize.medium,
          showTooltip: true,
          valueText: (value) =>
              '${value.toStringAsFixed(1)}${_speedUnit.of(context)}',
          showTickMark: false,
          semanticLabel: _speed.of(context),
          onChanged: onChanged,
        ),
      ),
    ),
  ),
  (
    caption: 'A target range',
    build: (context) => SliderHeld(
      initial: const RangeValues(20, 80),
      builder: (context, values, hold) => withHandleRoom(
        StratumVerticalSlider.range(
          startValue: values.start,
          endValue: values.end,
          tickLabels: const ['0', '20', '40', '60', '80', '100'],
          colored: false,
          semanticLabel: _target.of(context),
          onChanged: hold,
        ),
      ),
    ),
  ),
];

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: _figmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
