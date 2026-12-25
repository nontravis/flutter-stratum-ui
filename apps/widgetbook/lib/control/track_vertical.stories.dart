import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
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
import 'track_vertical_knobs.dart';

part 'track_vertical.stories.g.dart';
part 'track_vertical.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumTrackVertical(
  semanticLabel: 'Bass',
  value: 3,
  minimum: -12,
  maximum: 12,
  onChanged: (value) {},
);

@UsageExample.show()
Widget _rangeExample(BuildContext context) => StratumTrackVertical.range(
  semanticLabel: 'Fade range',
  startValue: 20,
  endValue: 80,
  onChanged: (values) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55751-122898',
  ),
  usage: _$usage,
  dos: [
    'Use it inside a control of your own, such as a mixer channel or an equalizer band.',
    'Use it where a dense layout has no room for a label.',
    'Name it from the text beside it, and word the value in the unit people know.',
  ],
  donts: [
    'Use it in a form; use the vertical slider, which brings the labels and the scale.',
    'Use it for a left to right control; use the horizontal track.',
  ],
  accessibility: [
    'It draws no text, so `semanticLabel` is required.',
    'Each handle is one slider with a name, a value, and actions to raise '
        'and lower it.',
    'Tab reaches each handle as one stop, the start handle first; the arrow '
        'keys move it by a step, or `keyStep`, Page Up and Page Down by ten '
        'of them, and Home and End to the ends.',
    '`semanticValueText` gives a screen reader other words than the tooltip '
        'shows, such as minutes and seconds.',
    'With `showHandleOnlyInUse` the handles show on hover, on keyboard focus, '
        'and in a drag; hidden, each stays a Tab stop and a slider to a screen '
        'reader.',
    'A tap on the rail moves the nearest handle there, so a drag is never '
        'the only way; the touch area reaches past the drawn track.',
    'A disabled slider fades as a whole, takes no input and no Tab stop, '
        'and shows the forbidden cursor.',
    'The glide to a new value jumps when motion is reduced.',
  ],
);

const meta = Meta(StratumTrackVertical.new, argsType: TrackVerticalKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Track vertical',
  path: CatalogFolder.sliderAndRange,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks, then the
/// helpers that switch them and the range form.
TrackVerticalKnobsArgs _knobs() => TrackVerticalKnobsArgs(
  value: handleArg('value', 50),
  valueText: presetKnob('valueText', sliderValueTexts),
  semanticValueText: presetKnob('semanticValueText', sliderSpokenTexts),
  semanticLabel: presetKnob('semanticLabel', sliderSemanticLabels),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: sliderSizes),
  customWidth: presetKnob('customWidth', sliderThicknessPresets),
  customHeight: presetKnob('customHeight', sliderLengthPresets),
  customStyle: presetKnob('customStyle', trackCustomStylePresets),
  metrics: presetKnob('metrics', sliderMetricsPresets),
  startValue: handleArg('startValue', 25),
  endValue: handleArg('endValue', 75),
  minimumName: presetKnob('minimumName', sliderMinimumNames),
  maximumName: presetKnob('maximumName', sliderMaximumNames),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TrackVerticalKnobsArgs _fixedKnobs() => TrackVerticalKnobsArgs.fixed(
  valueText: sliderValueTexts.first,
  semanticValueText: sliderSpokenTexts.first,
  semanticLabel: sliderSemanticLabels.first,
  customWidth: sliderThicknessPresets.first,
  customHeight: sliderLengthPresets.first,
  customStyle: trackCustomStylePresets.first,
  metrics: sliderMetricsPresets.first,
  minimumName: sliderMinimumNames.first,
  maximumName: sliderMaximumNames.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTrackVertical _frameChild(
  BuildContext context,
  TrackVerticalKnobsArgs args,
) => const StratumTrackVertical(value: 50, semanticLabel: 'Volume');

/// The Playground's slider for the knobs in [args], at [values]; with no
/// callbacks it only shows them.
StratumTrackVertical _playgroundSlider(
  BuildContext context,
  TrackVerticalKnobsArgs args, {
  required RangeValues values,
  required ValueChanged<RangeValues>? onChanged,
  required ValueChanged<RangeValues>? onChangeEnd,
}) {
  final scale = SliderKnobScale(args.minimum, args.maximum, args.step);
  final name = args.semanticLabel.build(context) ?? sliderName.of(context);
  if (args.range) {
    final held = scale.holdRange(values);
    return StratumTrackVertical.range(
      startValue: held.start,
      endValue: held.end,
      minimum: scale.minimum,
      maximum: scale.maximum,
      step: scale.step,
      keyStep: heldSliderStep(args.keyStep),
      colored: args.colored,
      valueText: args.valueText.build(context),
      semanticValueText: args.semanticValueText.build(context),
      minimumName: args.minimumName.build(context),
      maximumName: args.maximumName.build(context),
      showTooltip: args.showTooltip,
      showHandleOnlyInUse: args.showHandleOnlyInUse,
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
  return StratumTrackVertical(
    value: scale.hold(values.end),
    minimum: scale.minimum,
    maximum: scale.maximum,
    step: scale.step,
    keyStep: heldSliderStep(args.keyStep),
    colored: args.colored,
    valueText: args.valueText.build(context),
    semanticValueText: args.semanticValueText.build(context),
    showTooltip: args.showTooltip,
    showHandleOnlyInUse: args.showHandleOnlyInUse,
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
RangeValues _asked(TrackVerticalKnobsArgs args) => args.range
    ? RangeValues(args.startValue, args.endValue)
    : RangeValues(args.startValue, args.value);

/// The Playground's stage: a host that keeps the values the user picks until a
/// knob changes them, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  TrackVerticalKnobsArgs args,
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
  TrackVariant('55751:122899', WidgetSize.large),
  TrackVariant('55751:122902', WidgetSize.large, colored: false),
  TrackVariant('55751:122905', WidgetSize.medium),
  TrackVariant('55751:122908', WidgetSize.medium, colored: false),
  TrackVariant('55751:122911', WidgetSize.small),
  TrackVariant('55751:122914', WidgetSize.small, colored: false),
  TrackVariant('55751:122917', WidgetSize.large, disabled: true),
  TrackVariant('55751:122920', WidgetSize.medium, disabled: true),
  TrackVariant('55751:122923', WidgetSize.small, disabled: true),
  TrackVariant('55751:122953', WidgetSize.large, range: true),
  TrackVariant('55751:122957', WidgetSize.large, colored: false, range: true),
  TrackVariant('55751:122969', WidgetSize.large, disabled: true, range: true),
  TrackVariant('55751:122977', WidgetSize.medium, range: true),
  TrackVariant('55751:122981', WidgetSize.medium, colored: false, range: true),
  TrackVariant('55751:122997', WidgetSize.medium, disabled: true, range: true),
  TrackVariant('55751:123001', WidgetSize.small, range: true),
  TrackVariant('55751:123005', WidgetSize.small, colored: false, range: true),
  TrackVariant('55751:123021', WidgetSize.small, disabled: true, range: true),
];

/// One cell of [variant].
VariantCell _cell(TrackVariant variant) => VariantCell(
  caption: variant.caption,
  child: withHandleRoom(
    variant.range
        ? StratumTrackVertical.range(
            startValue: 25,
            endValue: 75,
            colored: variant.colored,
            semanticLabel: 'Value',
            size: variant.size,
            disabled: variant.disabled,
          )
        : StratumTrackVertical(
            value: 50,
            colored: variant.colored,
            semanticLabel: 'Value',
            size: variant.size,
            disabled: variant.disabled,
          ),
  ),
);

/// Every variant of the set, one value and then range.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'one value',
      cells: [
        for (final variant in _variants)
          if (!variant.range) _cell(variant),
      ],
    ),
    VariantSection(
      title: 'range',
      cells: [
        for (final variant in _variants)
          if (variant.range) _cell(variant),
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
  (context, value, onChanged) => StratumTrackVertical(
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
    build: (context) => StratumTrackVertical(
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
    build: (context) => StratumTrackVertical.range(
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
  build: (context, triggered) => StratumTrackVertical(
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

const _bass = SampleText(th: 'เสียงทุ้ม', en: 'Bass');
const _fade = SampleText(th: 'ช่วงเฟด', en: 'Fade range');

/// The two Figma examples, in the order of the component's examples table.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'An equalizer band',
    build: (context) => heldSlider(
      3,
      (context, value, onChanged) => withHandleRoom(
        StratumTrackVertical(
          value: value,
          minimum: -12,
          maximum: 12,
          size: WidgetSize.small,
          colored: false,
          semanticLabel: _bass.of(context),
          valueText: (value) =>
              '${value.round() > 0 ? '+' : ''}${value.round()} dB',
          onChanged: onChanged,
        ),
      ),
    ),
  ),
  (
    caption: 'A two-handle fader',
    build: (context) => SliderHeld(
      initial: const RangeValues(20, 80),
      builder: (context, values, hold) => withHandleRoom(
        StratumTrackVertical.range(
          startValue: values.start,
          endValue: values.end,
          colored: false,
          semanticLabel: _fade.of(context),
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
