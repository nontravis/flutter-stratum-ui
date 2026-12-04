// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'buffering_bar.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumBufferingBar, StoryArgs<StratumBufferingBar>>;
typedef _Scenario = StratumBufferingBarScenario;
typedef _Defaults = StratumBufferingBarDefaults;
typedef _Story = StratumBufferingBarStory;
typedef _Args = BufferingBarKnobsArgs;
final StratumBufferingBarComponent =
    Component<StratumBufferingBar, StoryArgs<StratumBufferingBar>>(
      name: componentMeta.name ?? 'StratumBufferingBar',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows how much video or audio has loaded ahead of playback, as a bar that
fills to the buffered amount under moving diagonal stripes, with an
optional label, helper text, and an error or success outcome.

Also called: Buffer Bar, Loaded Range.

Fills the Figma bar at the [StratumProgressBarMetrics] thickness for its
widget size, to [value] over the theme's motion on `Curves.easeInOutSine`,
jumping while `context.reducesMotion` is true. The fill and its stripes
grow from the right in right-to-left text. The stripes move along the
fill at constant speed, one cycle taking [cycle], else the theme's
`component.buffering-bar.cycle`, and stop, still drawn, while motion is
reduced or that cycle is zero. A bar with no [value]
fills across and runs its stripes across the whole bar. Sends a screen
reader one announcement when it shows, the [label] or else the built-in
loading label, and none for a change of [value]. The label shows on screen
only when [showLabel] is true.

A [feedbackState] of positive fills the whole bar in its Figma color with no
stripes, and error keeps the fill at [value] in its Figma color with its
stripes still, each with a check or warning
glyph under the bar and [successMessage] or [errorMessage] beside the glyph.
It stays until the app sets [feedbackState] back to null, and sends a screen
reader one announcement each time it turns: the message, else the built-in
done or failed label. Null
draws the loading look; [FeedbackState.info] and [FeedbackState.warning]
are not supported. Going back to null announces the loading
start again.

## Use when

- A video or audio player loads content before or during playback, beside
  its seek bar

## Don't use when

- The bar tracks an upload, download, or other task; use
  [StratumProgressBar] instead
- No buffered amount is known and nothing plays; use
  [StratumIndeterminateProgressBar] instead
- Progress moves in whole, countable steps; use [StratumSegmentedBar]
  instead

## Accessibility

- Reads as a progress bar whose label is [label], else the built-in
  loading label in English or Thai
- Reads the rounded percent of [value] as its value, on request and never
  announced; a stall that pauses playback is the player's to announce
- Reads the outcome message, not the progress role or the percent, once an
  outcome shows
- Shows the check or warning glyph beside the outcome color, so the
  outcome never rests on color alone
- Stops the stripes and jumps to a new value while motion is reduced

A [customWidth] sets the width of the label, the track, and the text rows in
px, so the track runs that long. A [customHeight] sets the track thickness
in px; the corner radius takes the largest thickness step that fits it.
[metrics] replaces the thickness of the step for this bar.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumBufferingBarScenario =
    Scenario<StratumBufferingBar, BufferingBarKnobsArgs>;
typedef StratumBufferingBarDefaults =
    Defaults<StratumBufferingBar, BufferingBarKnobsArgs>;

class StratumBufferingBarStory
    extends Story<StratumBufferingBar, BufferingBarKnobsArgs> {
  StratumBufferingBarStory({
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

class BufferingBarKnobsArgs extends StoryArgs<StratumBufferingBar> {
  BufferingBarKnobsArgs({
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumProgressBarMetrics>> metrics,
    Arg<int>? cycle,
    Arg<double?>? value,
    Arg<String?>? label,
    Arg<bool>? showLabel,
    Arg<String?>? helperText,
    Arg<String?>? errorMessage,
    Arg<String?>? successMessage,
    Arg<bool>? showErrorText,
    Arg<bool>? showSuccessText,
    Arg<bool>? colored,
    Arg<FeedbackState?>? feedbackState,
    Arg<bool>? animated,
  }) : this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.cycleArg = $initArg(
         'cycle',
         cycle,
         IntArg(defaultBufferingCycleMilliseconds),
       )!,
       this.valueArg = $initArg('value', value, NullableDoubleArg(0.4))!,
       this.labelArg = $initArg(
         'label',
         label,
         NullableStringArg('Loading the video'),
       )!,
       this.showLabelArg = $initArg('showLabel', showLabel, BoolArg(false))!,
       this.helperTextArg = $initArg(
         'helperText',
         helperText,
         NullableStringArg(null),
       )!,
       this.errorMessageArg = $initArg(
         'errorMessage',
         errorMessage,
         NullableStringArg('Loading failed'),
       )!,
       this.successMessageArg = $initArg(
         'successMessage',
         successMessage,
         NullableStringArg('Loaded'),
       )!,
       this.showErrorTextArg = $initArg(
         'showErrorText',
         showErrorText,
         BoolArg(true),
       )!,
       this.showSuccessTextArg = $initArg(
         'showSuccessText',
         showSuccessText,
         BoolArg(true),
       )!,
       this.coloredArg = $initArg('colored', colored, BoolArg(false))!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState,
         NullableEnumArg<FeedbackState>(null, values: FeedbackState.values),
       )!,
       this.animatedArg = $initArg('animated', animated, BoolArg(true))!;

  BufferingBarKnobsArgs.fixed({
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
    required Preset<StratumProgressBarMetrics> metrics,
    int cycle = defaultBufferingCycleMilliseconds,
    double? value = 0.4,
    String? label = 'Loading the video',
    bool showLabel = false,
    String? helperText = null,
    String? errorMessage = 'Loading failed',
    String? successMessage = 'Loaded',
    bool showErrorText = true,
    bool showSuccessText = true,
    bool colored = false,
    FeedbackState? feedbackState = null,
    bool animated = true,
  }) : this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.cycleArg = $initArg('cycle', Arg.fixed(cycle), null)!,
       this.valueArg = $initArg(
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
       this.helperTextArg = $initArg(
         'helperText',
         helperText == null ? null : Arg.fixed(helperText),
         null,
       ),
       this.errorMessageArg = $initArg(
         'errorMessage',
         errorMessage == null ? null : Arg.fixed(errorMessage),
         null,
       ),
       this.successMessageArg = $initArg(
         'successMessage',
         successMessage == null ? null : Arg.fixed(successMessage),
         null,
       ),
       this.showErrorTextArg = $initArg(
         'showErrorText',
         Arg.fixed(showErrorText),
         null,
       )!,
       this.showSuccessTextArg = $initArg(
         'showSuccessText',
         Arg.fixed(showSuccessText),
         null,
       )!,
       this.coloredArg = $initArg('colored', Arg.fixed(colored), null)!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState == null ? null : Arg.fixed(feedbackState),
         null,
       ),
       this.animatedArg = $initArg('animated', Arg.fixed(animated), null)!;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumProgressBarMetrics>> metricsArg;

  final Arg<int> cycleArg;

  final Arg<double?>? valueArg;

  final Arg<String?>? labelArg;

  final Arg<bool> showLabelArg;

  final Arg<String?>? helperTextArg;

  final Arg<String?>? errorMessageArg;

  final Arg<String?>? successMessageArg;

  final Arg<bool> showErrorTextArg;

  final Arg<bool> showSuccessTextArg;

  final Arg<bool> coloredArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<bool> animatedArg;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumProgressBarMetrics> get metrics => metricsArg.value;

  int get cycle => cycleArg.value;

  double? get value => valueArg?.value;

  String? get label => labelArg?.value;

  bool get showLabel => showLabelArg.value;

  String? get helperText => helperTextArg?.value;

  String? get errorMessage => errorMessageArg?.value;

  String? get successMessage => successMessageArg?.value;

  bool get showErrorText => showErrorTextArg.value;

  bool get showSuccessText => showSuccessTextArg.value;

  bool get colored => coloredArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  bool get animated => animatedArg.value;

  @override
  List<Arg?> get list => [
    sizeArg,
    customHeightArg,
    customWidthArg,
    themeModeArg,
    metricsArg,
    cycleArg,
    valueArg,
    labelArg,
    showLabelArg,
    helperTextArg,
    errorMessageArg,
    successMessageArg,
    showErrorTextArg,
    showSuccessTextArg,
    coloredArg,
    feedbackStateArg,
    animatedArg,
  ];
}
