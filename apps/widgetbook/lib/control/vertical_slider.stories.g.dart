// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'vertical_slider.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumVerticalSlider, StoryArgs<StratumVerticalSlider>>;
typedef _Scenario = StratumVerticalSliderScenario;
typedef _Defaults = StratumVerticalSliderDefaults;
typedef _Story = StratumVerticalSliderStory;
typedef _Args = VerticalSliderKnobsArgs;
final StratumVerticalSliderComponent =
    Component<StratumVerticalSlider, StoryArgs<StratumVerticalSlider>>(
      name: componentMeta.name ?? 'StratumVerticalSlider',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A vertical slider with boundary labels and ticks, for one value, or two on a
range.

Also called: Fader, Range Slider.

The minimum is at the bottom. It keeps no value: pass each value of
`onChanged` back as [value], or as [startValue] and [endValue] on a
[StratumVerticalSlider.range]. A drag, a tap on the track, a key, and a
screen reader's increase or decrease change a value, calling `onChanged`
and then `onChangeEnd`; a drag calls `onChangeEnd` once on lift. With no
`onChanged` the slider only shows its values. A range's handles stop
against each other.

The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
above the slider: a debug build stops on an assertion without one, and a
release build gets no grown touch area.

The slider fills a height its parent fixes, else it is 280 px high with its
labels; [customHeight] is the most the track alone takes, and less room
makes it shorter. [customWidth]
sets the rail's thickness, and the handles and texts take the largest step
whose thickness fits it. The ticks stand past the trailing side, outside
the width the slider takes.

## Use when

- The value maps to a control that goes up and down, such as a mixer channel
  or a thermostat
- The space is taller than it is wide

## Don't use when

- The slider needs a label and a helper text; use `StratumHorizontalSlider`
- A control brings its own text; use `StratumTrackVertical`

## Accessibility

- Reads each handle as one slider named by [semanticLabel], with its value
  text and actions to raise and lower it; a range adds "Minimum" or
  "Maximum", in English or Thai, or [minimumName] and [maximumName]; no
  tick or tick label is read
- Holds one Tab stop per handle, the start one first; the arrows move it by
  a step, Page Up and Page Down by ten, and Home and End as far as it may
  go; no arrow swaps under right-to-left text
- Takes a tap or a drag along the track, also in the platform's minimum
  target around it, and across it on the whole of a larger handle
- Fades once while [disabled], with no input and no Tab stop
- Leaves out middle tick labels that would touch, keeping the two ends
- Jumps to a new value, with no glide, when motion is reduced
- Asserts in a debug build with no [semanticLabel], on a scale with no room
  or no finite numbers, and on a range that starts above its end''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumVerticalSliderScenario =
    Scenario<StratumVerticalSlider, VerticalSliderKnobsArgs>;
typedef StratumVerticalSliderDefaults =
    Defaults<StratumVerticalSlider, VerticalSliderKnobsArgs>;

class StratumVerticalSliderStory
    extends Story<StratumVerticalSlider, VerticalSliderKnobsArgs> {
  StratumVerticalSliderStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    required super.args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  });
}

class VerticalSliderKnobsArgs extends StoryArgs<StratumVerticalSlider> {
  VerticalSliderKnobsArgs({
    required Arg<Preset<String>> maxLabel,
    required Arg<Preset<String>> minLabel,
    Arg<bool>? showTickMark,
    required Arg<Preset<List<String>>> tickLabels,
    Arg<double>? value,
    Arg<double>? minimum,
    Arg<double>? maximum,
    Arg<double?>? step,
    Arg<bool>? colored,
    required Arg<Preset<String Function(double)>> valueText,
    Arg<bool>? showTooltip,
    required Arg<Preset<String>> semanticLabel,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumVerticalSliderCustomStyle>> customStyle,
    required Arg<Preset<StratumSliderMetrics>> metrics,
    Arg<bool>? selectable,
    Arg<bool>? range,
    Arg<double>? startValue,
    Arg<double>? endValue,
    required Arg<Preset<String>> minimumName,
    required Arg<Preset<String>> maximumName,
  }) : this.maxLabelArg = $initArg('maxLabel', maxLabel, null)!,
       this.minLabelArg = $initArg('minLabel', minLabel, null)!,
       this.showTickMarkArg = $initArg(
         'showTickMark',
         showTickMark,
         BoolArg(true),
       )!,
       this.tickLabelsArg = $initArg('tickLabels', tickLabels, null)!,
       this.valueArg = $initArg('value', value, DoubleArg(50))!,
       this.minimumArg = $initArg('minimum', minimum, DoubleArg(0))!,
       this.maximumArg = $initArg('maximum', maximum, DoubleArg(100))!,
       this.stepArg = $initArg('step', step, NullableDoubleArg(null))!,
       this.coloredArg = $initArg('colored', colored, BoolArg(true))!,
       this.valueTextArg = $initArg('valueText', valueText, null)!,
       this.showTooltipArg = $initArg(
         'showTooltip',
         showTooltip,
         BoolArg(false),
       )!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.selectableArg = $initArg('selectable', selectable, BoolArg(true))!,
       this.rangeArg = $initArg('range', range, BoolArg(false))!,
       this.startValueArg = $initArg('startValue', startValue, DoubleArg(25))!,
       this.endValueArg = $initArg('endValue', endValue, DoubleArg(75))!,
       this.minimumNameArg = $initArg('minimumName', minimumName, null)!,
       this.maximumNameArg = $initArg('maximumName', maximumName, null)!;

  VerticalSliderKnobsArgs.fixed({
    required Preset<String> maxLabel,
    required Preset<String> minLabel,
    bool showTickMark = true,
    required Preset<List<String>> tickLabels,
    double value = 50,
    double minimum = 0,
    double maximum = 100,
    double? step = null,
    bool colored = true,
    required Preset<String Function(double)> valueText,
    bool showTooltip = false,
    required Preset<String> semanticLabel,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumVerticalSliderCustomStyle> customStyle,
    required Preset<StratumSliderMetrics> metrics,
    bool selectable = true,
    bool range = false,
    double startValue = 25,
    double endValue = 75,
    required Preset<String> minimumName,
    required Preset<String> maximumName,
  }) : this.maxLabelArg = $initArg('maxLabel', Arg.fixed(maxLabel), null)!,
       this.minLabelArg = $initArg('minLabel', Arg.fixed(minLabel), null)!,
       this.showTickMarkArg = $initArg(
         'showTickMark',
         Arg.fixed(showTickMark),
         null,
       )!,
       this.tickLabelsArg = $initArg(
         'tickLabels',
         Arg.fixed(tickLabels),
         null,
       )!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.minimumArg = $initArg('minimum', Arg.fixed(minimum), null)!,
       this.maximumArg = $initArg('maximum', Arg.fixed(maximum), null)!,
       this.stepArg = $initArg(
         'step',
         step == null ? null : Arg.fixed(step),
         null,
       ),
       this.coloredArg = $initArg('colored', Arg.fixed(colored), null)!,
       this.valueTextArg = $initArg('valueText', Arg.fixed(valueText), null)!,
       this.showTooltipArg = $initArg(
         'showTooltip',
         Arg.fixed(showTooltip),
         null,
       )!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.selectableArg = $initArg(
         'selectable',
         Arg.fixed(selectable),
         null,
       )!,
       this.rangeArg = $initArg('range', Arg.fixed(range), null)!,
       this.startValueArg = $initArg(
         'startValue',
         Arg.fixed(startValue),
         null,
       )!,
       this.endValueArg = $initArg('endValue', Arg.fixed(endValue), null)!,
       this.minimumNameArg = $initArg(
         'minimumName',
         Arg.fixed(minimumName),
         null,
       )!,
       this.maximumNameArg = $initArg(
         'maximumName',
         Arg.fixed(maximumName),
         null,
       )!;

  final Arg<Preset<String>> maxLabelArg;

  final Arg<Preset<String>> minLabelArg;

  final Arg<bool> showTickMarkArg;

  final Arg<Preset<List<String>>> tickLabelsArg;

  final Arg<double> valueArg;

  final Arg<double> minimumArg;

  final Arg<double> maximumArg;

  final Arg<double?>? stepArg;

  final Arg<bool> coloredArg;

  final Arg<Preset<String Function(double)>> valueTextArg;

  final Arg<bool> showTooltipArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumVerticalSliderCustomStyle>> customStyleArg;

  final Arg<Preset<StratumSliderMetrics>> metricsArg;

  final Arg<bool> selectableArg;

  final Arg<bool> rangeArg;

  final Arg<double> startValueArg;

  final Arg<double> endValueArg;

  final Arg<Preset<String>> minimumNameArg;

  final Arg<Preset<String>> maximumNameArg;

  Preset<String> get maxLabel => maxLabelArg.value;

  Preset<String> get minLabel => minLabelArg.value;

  bool get showTickMark => showTickMarkArg.value;

  Preset<List<String>> get tickLabels => tickLabelsArg.value;

  double get value => valueArg.value;

  double get minimum => minimumArg.value;

  double get maximum => maximumArg.value;

  double? get step => stepArg?.value;

  bool get colored => coloredArg.value;

  Preset<String Function(double)> get valueText => valueTextArg.value;

  bool get showTooltip => showTooltipArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumVerticalSliderCustomStyle> get customStyle =>
      customStyleArg.value;

  Preset<StratumSliderMetrics> get metrics => metricsArg.value;

  bool get selectable => selectableArg.value;

  bool get range => rangeArg.value;

  double get startValue => startValueArg.value;

  double get endValue => endValueArg.value;

  Preset<String> get minimumName => minimumNameArg.value;

  Preset<String> get maximumName => maximumNameArg.value;

  @override
  List<Arg?> get list => [
    maxLabelArg,
    minLabelArg,
    showTickMarkArg,
    tickLabelsArg,
    valueArg,
    minimumArg,
    maximumArg,
    stepArg,
    coloredArg,
    valueTextArg,
    showTooltipArg,
    semanticLabelArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    selectableArg,
    rangeArg,
    startValueArg,
    endValueArg,
    minimumNameArg,
    maximumNameArg,
  ];
}
