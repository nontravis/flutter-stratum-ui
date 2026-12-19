// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'spinner.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumSpinner, StoryArgs<StratumSpinner>>;
typedef _Scenario = StratumSpinnerScenario;
typedef _Defaults = StratumSpinnerDefaults;
typedef _Story = StratumSpinnerStory;
typedef _Args = SpinnerKnobsArgs;
final StratumSpinnerComponent =
    Component<StratumSpinner, StoryArgs<StratumSpinner>>(
      name: componentMeta.name ?? 'StratumSpinner',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows that one piece of work runs beside the element it belongs to: a
spinning arc with an optional label.

Also called: Activity Indicator, Loader.

Spins the Figma arc at the [StratumSpinnerMetrics] side, stroke, and inset
for its widget size, with [label] centered below it when [showLabel] is
true, and stops the arc on a still frame while `context.reducesMotion` is
true. A [StratumSpinnerType.progress] or [StratumSpinnerType.pieFill]
spinner with a [value] fills a ring or a pie to it instead, moving over the
theme's motion and jumping while motion is reduced. Sends a screen reader
one announcement when it shows, the [label] or else the built-in loading
label, and none for a later change of label, size, type, or value.

A [feedbackState] of positive or negative replaces the arc or fill, at once,
by the Figma look: a green or red disc with a check or warning glyph from
the medium step up, the glyph alone in its icon color below it, whatever
the type. It stays
until the app sets [feedbackState] back to null, and sends a screen reader
one announcement each time it turns: [successMessage] or [errorMessage],
else the built-in done or failed label. Null
draws the loading look; [FeedbackState.info] and [FeedbackState.warning]
are not supported. Going back to null announces the loading
start again.

## Use when

- An action such as an upload or save runs beside the element it belongs
  to

## Don't use when

- The wait sits inside a small control with no outcome to show; use
  [StratumSpinnerIndeterminate] instead
- The whole screen must block taps; use the planned FullLoadingModal
  instead

## Accessibility

- Reads as a loading spinner whose label is [label], else the built-in
  loading label in English or Thai; the label stays readable while
  [showLabel] is false, its default
- Asserts in a debug build when [label], [successMessage], or
  [errorMessage] is empty; pass null for the built-in text
- Reads the rounded percent of [value] as its value, on request and
  never announced
- Reads the outcome message, not the loading role or the percent, once an
  outcome shows; it returns to the loading node with [feedbackState] null
- Announces once when it shows, with the outcome message when it shows with
  an outcome, and once each time its [feedbackState] turns, never per frame
- Shows the check or warning glyph with the outcome color, so the outcome
  never rests on color alone
- Honors reduced motion by stopping the arc above its label

A progress or pie fill spinner with no [value] draws the indeterminate
look; the indeterminate type ignores [value].

A [customSize] sets the square box of the arc, ring, pie outline, and
outcome disc; stroke, inset, pie segment, glyph, label, and gap take the
largest step whose side fits it. [metrics] replaces the lengths of the step
for this spinner; a [customSize] still sets the box and picks the step.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSpinnerScenario = Scenario<StratumSpinner, SpinnerKnobsArgs>;
typedef StratumSpinnerDefaults = Defaults<StratumSpinner, SpinnerKnobsArgs>;

class StratumSpinnerStory extends Story<StratumSpinner, SpinnerKnobsArgs> {
  StratumSpinnerStory({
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

class SpinnerKnobsArgs extends StoryArgs<StratumSpinner> {
  SpinnerKnobsArgs({
    Arg<double?>? value,
    Arg<String?>? label,
    Arg<bool>? showLabel,
    Arg<bool>? colored,
    Arg<FeedbackState?>? feedbackState,
    Arg<String?>? successMessage,
    Arg<String?>? errorMessage,
    Arg<StratumSpinnerType>? type,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumSpinnerMetrics>> metrics,
  }) : this.valueArg = $initArg('value', value, NullableDoubleArg(0.4))!,
       this.labelArg = $initArg('label', label, NullableStringArg('Saving'))!,
       this.showLabelArg = $initArg('showLabel', showLabel, BoolArg(false))!,
       this.coloredArg = $initArg('colored', colored, BoolArg(false))!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState,
         NullableEnumArg<FeedbackState>(null, values: FeedbackState.values),
       )!,
       this.successMessageArg = $initArg(
         'successMessage',
         successMessage,
         NullableStringArg(null),
       )!,
       this.errorMessageArg = $initArg(
         'errorMessage',
         errorMessage,
         NullableStringArg(null),
       )!,
       this.typeArg = $initArg(
         'type',
         type,
         EnumArg<StratumSpinnerType>(
           StratumSpinnerType.indeterminate,
           values: StratumSpinnerType.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  SpinnerKnobsArgs.fixed({
    double? value = 0.4,
    String? label = 'Saving',
    bool showLabel = false,
    bool colored = false,
    FeedbackState? feedbackState = null,
    String? successMessage = null,
    String? errorMessage = null,
    StratumSpinnerType type = StratumSpinnerType.indeterminate,
    WidgetSize? size = null,
    required Preset<double> customSize,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumSpinnerMetrics> metrics,
  }) : this.valueArg = $initArg(
         'value',
         value == null ? null : Arg.fixed(value),
         null,
       ),
       this.labelArg = $initArg(
         'label',
         label == null ? null : Arg.fixed(label),
         null,
       ),
       this.showLabelArg = $initArg('showLabel', Arg.fixed(showLabel), null)!,
       this.coloredArg = $initArg('colored', Arg.fixed(colored), null)!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState == null ? null : Arg.fixed(feedbackState),
         null,
       ),
       this.successMessageArg = $initArg(
         'successMessage',
         successMessage == null ? null : Arg.fixed(successMessage),
         null,
       ),
       this.errorMessageArg = $initArg(
         'errorMessage',
         errorMessage == null ? null : Arg.fixed(errorMessage),
         null,
       ),
       this.typeArg = $initArg('type', Arg.fixed(type), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customSizeArg = $initArg(
         'customSize',
         Arg.fixed(customSize),
         null,
       )!,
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
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<double?>? valueArg;

  final Arg<String?>? labelArg;

  final Arg<bool> showLabelArg;

  final Arg<bool> coloredArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<String?>? successMessageArg;

  final Arg<String?>? errorMessageArg;

  final Arg<StratumSpinnerType> typeArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumSpinnerMetrics>> metricsArg;

  double? get value => valueArg?.value;

  String? get label => labelArg?.value;

  bool get showLabel => showLabelArg.value;

  bool get colored => coloredArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  String? get successMessage => successMessageArg?.value;

  String? get errorMessage => errorMessageArg?.value;

  StratumSpinnerType get type => typeArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumSpinnerMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    labelArg,
    showLabelArg,
    coloredArg,
    feedbackStateArg,
    successMessageArg,
    errorMessageArg,
    typeArg,
    sizeArg,
    customSizeArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
