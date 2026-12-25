import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_duration_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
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
import 'track_horizontal_knobs.dart';

part 'track_horizontal.stories.g.dart';
part 'track_horizontal.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumTrackHorizontal(
  semanticLabel: 'Playback position',
  value: 25,
  onChanged: (value) {},
);

@UsageExample.show()
Widget _rangeExample(BuildContext context) => StratumTrackHorizontal.range(
  semanticLabel: 'Clip',
  startValue: 20,
  endValue: 80,
  onChanged: (values) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55749-60347',
  ),
  usage: _$usage,
  dos: [
    'Use it inside a control of your own, such as a media timeline or a volume bar.',
    'Use it where a dense layout has no room for a label.',
    'Name it from the text beside it, and word the value in the unit people know, such as minutes and seconds.',
  ],
  donts: [
    'Use it in a form; use the horizontal slider, which brings the labels and the scale.',
    'Use it for a top to bottom control; use the vertical track.',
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

const meta = Meta(
  StratumTrackHorizontal.new,
  argsType: TrackHorizontalKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Track horizontal',
  path: CatalogFolder.sliderAndRange,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks, then the
/// helpers that switch them and the range form.
TrackHorizontalKnobsArgs _knobs() => TrackHorizontalKnobsArgs(
  value: handleArg('value', 50),
  valueText: presetKnob('valueText', sliderValueTexts),
  semanticValueText: presetKnob('semanticValueText', sliderSpokenTexts),
  semanticLabel: presetKnob('semanticLabel', sliderSemanticLabels),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: sliderSizes),
  customWidth: presetKnob('customWidth', sliderLengthPresets),
  customHeight: presetKnob('customHeight', sliderThicknessPresets),
  customStyle: presetKnob('customStyle', trackCustomStylePresets),
  metrics: presetKnob('metrics', sliderMetricsPresets),
  startValue: handleArg('startValue', 25),
  endValue: handleArg('endValue', 75),
  minimumName: presetKnob('minimumName', sliderMinimumNames),
  maximumName: presetKnob('maximumName', sliderMaximumNames),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TrackHorizontalKnobsArgs _fixedKnobs() => TrackHorizontalKnobsArgs.fixed(
  valueText: sliderValueTexts.first,
  semanticValueText: sliderSpokenTexts.first,
  semanticLabel: sliderSemanticLabels.first,
  customWidth: sliderLengthPresets.first,
  customHeight: sliderThicknessPresets.first,
  customStyle: trackCustomStylePresets.first,
  metrics: sliderMetricsPresets.first,
  minimumName: sliderMinimumNames.first,
  maximumName: sliderMaximumNames.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTrackHorizontal _frameChild(
  BuildContext context,
  TrackHorizontalKnobsArgs args,
) => const StratumTrackHorizontal(value: 50, semanticLabel: 'Volume');

/// The Playground's slider for the knobs in [args], at [values]; with no
/// callbacks it only shows them.
StratumTrackHorizontal _playgroundSlider(
  BuildContext context,
  TrackHorizontalKnobsArgs args, {
  required RangeValues values,
  required ValueChanged<RangeValues>? onChanged,
  required ValueChanged<RangeValues>? onChangeEnd,
}) {
  final scale = SliderKnobScale(args.minimum, args.maximum, args.step);
  final name = args.semanticLabel.build(context) ?? sliderName.of(context);
  if (args.range) {
    final held = scale.holdRange(values);
    return StratumTrackHorizontal.range(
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
  return StratumTrackHorizontal(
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
RangeValues _asked(TrackHorizontalKnobsArgs args) => args.range
    ? RangeValues(args.startValue, args.endValue)
    : RangeValues(args.startValue, args.value);

/// The Playground's stage: a host that keeps the values the user picks until a
/// knob changes them, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  TrackHorizontalKnobsArgs args,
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
  TrackVariant('55749:60343', WidgetSize.large),
  TrackVariant('55749:61331', WidgetSize.large, colored: false),
  TrackVariant('55749:60341', WidgetSize.medium),
  TrackVariant('55749:61334', WidgetSize.medium, colored: false),
  TrackVariant('55749:60346', WidgetSize.small),
  TrackVariant('55749:61337', WidgetSize.small, colored: false),
  TrackVariant('55749:60345', WidgetSize.large, disabled: true),
  TrackVariant('55749:60339', WidgetSize.medium, disabled: true),
  TrackVariant('55749:60344', WidgetSize.small, disabled: true),
  TrackVariant('55749:60337', WidgetSize.large, range: true),
  TrackVariant('55749:61349', WidgetSize.large, colored: false, range: true),
  TrackVariant('55749:60330', WidgetSize.large, disabled: true, range: true),
  TrackVariant('55749:60332', WidgetSize.medium, range: true),
  TrackVariant('55749:61357', WidgetSize.medium, colored: false, range: true),
  TrackVariant('55749:60513', WidgetSize.medium, disabled: true, range: true),
  TrackVariant('55749:60328', WidgetSize.small, range: true),
  TrackVariant('55749:61365', WidgetSize.small, colored: false, range: true),
  TrackVariant('55749:60335', WidgetSize.small, disabled: true, range: true),
];

/// The frame width of each variant of the set.
const _frameWidth = 280.0;

/// One cell of [variant].
VariantCell _cell(TrackVariant variant) => VariantCell(
  caption: variant.caption,
  child: ContainerLayout(
    style: const WidgetStyle(width: _frameWidth),
    child: variant.range
        ? StratumTrackHorizontal.range(
            startValue: 25,
            endValue: 75,
            colored: variant.colored,
            semanticLabel: 'Value',
            size: variant.size,
            disabled: variant.disabled,
          )
        : StratumTrackHorizontal(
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
  (context, value, onChanged) => StratumTrackHorizontal(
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
    build: (context) => StratumTrackHorizontal(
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
    build: (context) => StratumTrackHorizontal.range(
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
  build: (context, triggered) => StratumTrackHorizontal(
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

const _position = SampleText(th: 'ตำแหน่งการเล่น', en: 'Playback position');
const _secondsOf = SampleText(th: 'วินาทีจาก', en: 'seconds of');
const _of = SampleText(th: 'จาก', en: 'of');

/// The length of the example's song, in seconds.
const _songSeconds = 51;
const _clip = SampleText(th: 'คลิป', en: 'Clip');

/// The two Figma examples, in the order of the component's examples table.
final List<GalleryExample> _figmaExamples = [
  (
    caption: 'A song position',
    build: (context) => heldSlider(
      25,
      (context, value, onChanged) => withHandleRoom(
        StratumTrackHorizontal(
          value: value,
          maximum: _songSeconds.toDouble(),
          size: WidgetSize.small,
          colored: false,
          semanticLabel: _position.of(context),
          valueText: (value) =>
              '${value.round()} ${_secondsOf.of(context)} $_songSeconds',
          keyStep: 5,
          semanticValueText: (value) {
            final labels = builtInLabelsOf(context);
            String words(int seconds) =>
                mediaDurationWords(labels, Duration(seconds: seconds));
            return '${words(value.round())} ${_of.of(context)} '
                '${words(_songSeconds)}';
          },
          showHandleOnlyInUse: true,
          onChanged: onChanged,
        ),
      ),
    ),
  ),
  (
    caption: 'A clip to cut out',
    build: (context) => SliderHeld(
      initial: const RangeValues(20, 80),
      builder: (context, values, hold) => withHandleRoom(
        StratumTrackHorizontal.range(
          startValue: values.start,
          endValue: values.end,
          colored: false,
          semanticLabel: _clip.of(context),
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
