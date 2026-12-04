// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'segmented_bar.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumSegmentedBar, StoryArgs<StratumSegmentedBar>>;
typedef _Scenario = StratumSegmentedBarScenario;
typedef _Defaults = StratumSegmentedBarDefaults;
typedef _Story = StratumSegmentedBarStory;
typedef _Args = SegmentedBarKnobsArgs;
final StratumSegmentedBarComponent =
    Component<StratumSegmentedBar, StoryArgs<StratumSegmentedBar>>(
      name: componentMeta.name ?? 'StratumSegmentedBar',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows progress through a fixed number of stages, as a row of segments
that fill one whole segment at a time, with an optional label, helper
text, and an error or success outcome.

Also called: Stepper Bar, Step Progress.

Draws [segmentCount] equal segments at the [StratumProgressBarMetrics]
thickness for its widget size, [completedCount] of them filled from the
start side in the fill color and the rest in the track color. A segment
changes color over the theme's motion on `Curves.easeInOutSine`, at once
while `context.reducesMotion` is true. Sends a screen reader one
announcement when it shows, the [label] or else the built-in loading
label, and none for a change of [completedCount]. The label shows on screen
only when [showLabel] is true.

A [feedbackState] of positive or negative shows a check or warning glyph
under the bar, with [successMessage] or [errorMessage] beside the glyph.
Success fills every segment in its color; error keeps the completed segments
and fills them in its color. It stays until the app sets [feedbackState]
back to null, and sends a screen reader one announcement each time it turns:
the message, else the built-in done or failed label. Null
draws the loading look; [FeedbackState.info] and [FeedbackState.warning]
are not supported. Going back to null announces the loading
start again.

## Use when

- A task has countable stages, such as a five-stage pipeline, and users
  care how many are done

## Don't use when

- Progress is a smooth percent; use [StratumProgressBar] instead
- The task has no known end; use [StratumIndeterminateProgressBar] instead
- The bar shows media loaded ahead of playback; use [StratumBufferingBar]
  instead

## Accessibility

- Reads as a progress bar whose label is [label], else the built-in
  loading label in English or Thai
- Reads the number of completed segments as its value, and the count
  words, such as "2 of 6", with the label, on request and never announced
- Reads the outcome message, not the progress role or the count, once an
  outcome shows
- Shows the check or warning glyph beside the outcome color, so the
  outcome never rests on color alone
- Changes a segment at once while motion is reduced

A [completedCount] of null or below 0 fills no segment; one above
[segmentCount] fills every segment.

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
typedef StratumSegmentedBarScenario =
    Scenario<StratumSegmentedBar, SegmentedBarKnobsArgs>;
typedef StratumSegmentedBarDefaults =
    Defaults<StratumSegmentedBar, SegmentedBarKnobsArgs>;

class StratumSegmentedBarStory
    extends Story<StratumSegmentedBar, SegmentedBarKnobsArgs> {
  StratumSegmentedBarStory({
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

class SegmentedBarKnobsArgs extends StoryArgs<StratumSegmentedBar> {
  SegmentedBarKnobsArgs({
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumProgressBarMetrics>> metrics,
    Arg<int>? segmentCount,
    Arg<int?>? completedCount,
    Arg<String?>? label,
    Arg<bool>? showLabel,
    Arg<String?>? helperText,
    Arg<String?>? errorMessage,
    Arg<String?>? successMessage,
    Arg<bool>? showErrorText,
    Arg<bool>? showSuccessText,
    Arg<bool>? colored,
    required Arg<Preset<String Function(int, int)>> progressCountLabel,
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
       this.segmentCountArg = $initArg(
         'segmentCount',
         segmentCount,
         IntArg(6),
       )!,
       this.completedCountArg = $initArg(
         'completedCount',
         completedCount,
         NullableIntArg(2),
       )!,
       this.labelArg = $initArg(
         'label',
         label,
         NullableStringArg('Setting up'),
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
         NullableStringArg('Setup failed'),
       )!,
       this.successMessageArg = $initArg(
         'successMessage',
         successMessage,
         NullableStringArg('Setup complete'),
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
       this.progressCountLabelArg = $initArg(
         'progressCountLabel',
         progressCountLabel,
         null,
       )!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState,
         NullableEnumArg<FeedbackState>(null, values: FeedbackState.values),
       )!;

  SegmentedBarKnobsArgs.fixed({
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
    required Preset<StratumProgressBarMetrics> metrics,
    int segmentCount = 6,
    int? completedCount = 2,
    String? label = 'Setting up',
    bool showLabel = false,
    String? helperText = null,
    String? errorMessage = 'Setup failed',
    String? successMessage = 'Setup complete',
    bool showErrorText = true,
    bool showSuccessText = true,
    bool colored = false,
    required Preset<String Function(int, int)> progressCountLabel,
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
       this.segmentCountArg = $initArg(
         'segmentCount',
         Arg.fixed(segmentCount),
         null,
       )!,
       this.completedCountArg = $initArg(
         'completedCount',
         completedCount == null ? null : Arg.fixed(completedCount),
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
       this.progressCountLabelArg = $initArg(
         'progressCountLabel',
         Arg.fixed(progressCountLabel),
         null,
       )!,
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

  final Arg<int> segmentCountArg;

  final Arg<int?>? completedCountArg;

  final Arg<String?>? labelArg;

  final Arg<bool> showLabelArg;

  final Arg<String?>? helperTextArg;

  final Arg<String?>? errorMessageArg;

  final Arg<String?>? successMessageArg;

  final Arg<bool> showErrorTextArg;

  final Arg<bool> showSuccessTextArg;

  final Arg<bool> coloredArg;

  final Arg<Preset<String Function(int, int)>> progressCountLabelArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumProgressBarMetrics> get metrics => metricsArg.value;

  int get segmentCount => segmentCountArg.value;

  int? get completedCount => completedCountArg?.value;

  String? get label => labelArg?.value;

  bool get showLabel => showLabelArg.value;

  String? get helperText => helperTextArg?.value;

  String? get errorMessage => errorMessageArg?.value;

  String? get successMessage => successMessageArg?.value;

  bool get showErrorText => showErrorTextArg.value;

  bool get showSuccessText => showSuccessTextArg.value;

  bool get colored => coloredArg.value;

  Preset<String Function(int, int)> get progressCountLabel =>
      progressCountLabelArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  @override
  List<Arg?> get list => [
    sizeArg,
    customHeightArg,
    customWidthArg,
    themeModeArg,
    metricsArg,
    segmentCountArg,
    completedCountArg,
    labelArg,
    showLabelArg,
    helperTextArg,
    errorMessageArg,
    successMessageArg,
    showErrorTextArg,
    showSuccessTextArg,
    coloredArg,
    progressCountLabelArg,
    feedbackStateArg,
  ];
}
