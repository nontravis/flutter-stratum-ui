// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'progress_bar.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumProgressBar, StoryArgs<StratumProgressBar>>;
typedef _Scenario = StratumProgressBarScenario;
typedef _Defaults = StratumProgressBarDefaults;
typedef _Story = StratumProgressBarStory;
typedef _Args = ProgressBarKnobsArgs;
final StratumProgressBarComponent =
    Component<StratumProgressBar, StoryArgs<StratumProgressBar>>(
      name: componentMeta.name ?? 'StratumProgressBar',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows how far work got, as a bar that fills to a value from the start
side, with an optional label, helper text, and an error or success
outcome.

Also called: Progress Indicator, Linear Progress.

Fills the Figma bar at the [StratumProgressBarMetrics] thickness for its
widget size, to [value] over the theme's motion on `Curves.easeInOutSine`,
jumping while `context.reducesMotion` is true. The fill grows from the
right in right-to-left text. Sends a screen reader one announcement when
it shows, the [label] or else the built-in loading label, and none for a
change of [value]. The label shows on screen only when [showLabel] is true.

A [feedbackState] of positive fills the whole bar in its Figma color;
negative keeps the fill at [value] in its Figma color, so a failed upload
at 40% reads 40%, and fills the whole bar when there is no value. Either
shows a check or warning glyph under the bar, with [successMessage] or
[errorMessage] beside the glyph, each message or else the built-in done or
failed label. It stays until the app sets [feedbackState]
back to null, and sends a screen reader one announcement each time it turns:
the message, else the built-in done or failed label. Null draws the loading
look; [FeedbackState.info] and [FeedbackState.warning] are not supported.
Going back to null announces the loading start again.

## Use when

- An upload, download, or export reports a percent, and the bar has room
  in a form, drawer, or card

## Don't use when

- No percent is known; use [StratumIndeterminateProgressBar]
  instead
- Progress moves in whole, countable steps; use [StratumSegmentedBar]
  instead
- The bar shows media loaded ahead of playback; use [StratumBufferingBar]
  instead

## Accessibility

- Reads as a progress bar whose label is [label], else the built-in
  loading label in English or Thai
- Reads the rounded percent of [value] as its value, on request and never
  announced
- Reads the outcome message, not the progress role or the percent, once an
  outcome shows
- Shows the check or warning glyph beside the outcome color, so the
  outcome never rests on color alone
- Jumps to a new value while motion is reduced

A bar with no [value], or a NaN one, draws the indeterminate look, a still
band while motion is reduced.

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
typedef StratumProgressBarScenario =
    Scenario<StratumProgressBar, ProgressBarKnobsArgs>;
typedef StratumProgressBarDefaults =
    Defaults<StratumProgressBar, ProgressBarKnobsArgs>;

class StratumProgressBarStory
    extends Story<StratumProgressBar, ProgressBarKnobsArgs> {
  StratumProgressBarStory({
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

class ProgressBarKnobsArgs extends StoryArgs<StratumProgressBar> {
  ProgressBarKnobsArgs({
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumProgressBarMetrics>> metrics,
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
       this.valueArg = $initArg('value', value, NullableDoubleArg(0.4))!,
       this.labelArg = $initArg(
         'label',
         label,
         NullableStringArg('Uploading'),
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
         NullableStringArg('Upload failed'),
       )!,
       this.successMessageArg = $initArg(
         'successMessage',
         successMessage,
         NullableStringArg('Uploaded'),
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
       )!;

  ProgressBarKnobsArgs.fixed({
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
    required Preset<StratumProgressBarMetrics> metrics,
    double? value = 0.4,
    String? label = 'Uploading',
    bool showLabel = false,
    String? helperText = null,
    String? errorMessage = 'Upload failed',
    String? successMessage = 'Uploaded',
    bool showErrorText = true,
    bool showSuccessText = true,
    bool colored = false,
    FeedbackState? feedbackState = null,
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
       );

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumProgressBarMetrics>> metricsArg;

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

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumProgressBarMetrics> get metrics => metricsArg.value;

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

  @override
  List<Arg?> get list => [
    sizeArg,
    customHeightArg,
    customWidthArg,
    themeModeArg,
    metricsArg,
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
  ];
}
