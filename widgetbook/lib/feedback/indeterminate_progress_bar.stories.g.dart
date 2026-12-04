// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'indeterminate_progress_bar.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      StratumIndeterminateProgressBar,
      StoryArgs<StratumIndeterminateProgressBar>
    >;
typedef _Scenario = StratumIndeterminateProgressBarScenario;
typedef _Defaults = StratumIndeterminateProgressBarDefaults;
typedef _Story = StratumIndeterminateProgressBarStory;
typedef _Args = IndeterminateProgressBarKnobsArgs;
final StratumIndeterminateProgressBarComponent =
    Component<
      StratumIndeterminateProgressBar,
      StoryArgs<StratumIndeterminateProgressBar>
    >(
      name: componentMeta.name ?? 'StratumIndeterminateProgressBar',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows that work is running when its end cannot be measured, as a bar whose
fill moves along the track, with an optional label, helper text, and an
error or success outcome.

Also called: Indeterminate Progress, Busy Bar.

Draws the Figma bar at the [StratumProgressBarMetrics] thickness for its
widget size, its two segments moving at constant speed, one cycle taking
[cycle], else the theme's `component.indeterminate-progress-bar.cycle`, and
holds a still band across the middle of the track while
`context.reducesMotion` is true or that cycle is zero, which moves on again
when motion returns.
Sends a screen reader one announcement when it shows, the [label] or else
the built-in loading label. The label shows on screen only when
[showLabel] is true.

A [feedbackState] of positive or negative fills the whole bar in its Figma
color and shows a check or warning glyph under it, with [successMessage] or
[errorMessage] beside the glyph. It stays until the app sets [feedbackState]
back to null, and sends a screen reader one announcement each time it turns:
the message, else the built-in done or failed label. Null draws the loading
look; [FeedbackState.info] and [FeedbackState.warning] are not supported.
Going back to null announces the loading start again.

## Use when

- Server work, such as a scan or a report build, runs with no percent or
  step count, and a track fits the layout

## Don't use when

- Progress is measurable as a percent; use [StratumProgressBar] instead
- Progress moves in whole, countable steps; use [StratumSegmentedBar]
  instead
- The bar shows media loaded ahead of playback; use [StratumBufferingBar]
  instead
- The wait sits in one spot, such as beside a field; use [StratumSpinner]
  instead

## Accessibility

- Reads as a busy loading indicator whose label is [label], else the
  built-in loading label in English or Thai, with no value
- Reads the outcome message, not the busy role, once an outcome shows
- Shows the check or warning glyph beside the outcome color, so the
  outcome never rests on color alone
- Replaces the moving fill with a still band while motion is reduced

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
typedef StratumIndeterminateProgressBarScenario =
    Scenario<
      StratumIndeterminateProgressBar,
      IndeterminateProgressBarKnobsArgs
    >;
typedef StratumIndeterminateProgressBarDefaults =
    Defaults<
      StratumIndeterminateProgressBar,
      IndeterminateProgressBarKnobsArgs
    >;

class StratumIndeterminateProgressBarStory
    extends
        Story<
          StratumIndeterminateProgressBar,
          IndeterminateProgressBarKnobsArgs
        > {
  StratumIndeterminateProgressBarStory({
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

class IndeterminateProgressBarKnobsArgs
    extends StoryArgs<StratumIndeterminateProgressBar> {
  IndeterminateProgressBarKnobsArgs({
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumProgressBarMetrics>> metrics,
    Arg<int>? cycle,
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
       this.cycleArg = $initArg(
         'cycle',
         cycle,
         IntArg(defaultIndeterminateCycleMilliseconds),
       )!,
       this.labelArg = $initArg(
         'label',
         label,
         NullableStringArg('Scanning files'),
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
         NullableStringArg('Scan failed'),
       )!,
       this.successMessageArg = $initArg(
         'successMessage',
         successMessage,
         NullableStringArg('Scan complete'),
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

  IndeterminateProgressBarKnobsArgs.fixed({
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
    required Preset<StratumProgressBarMetrics> metrics,
    int cycle = defaultIndeterminateCycleMilliseconds,
    String? label = 'Scanning files',
    bool showLabel = false,
    String? helperText = null,
    String? errorMessage = 'Scan failed',
    String? successMessage = 'Scan complete',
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
       this.cycleArg = $initArg('cycle', Arg.fixed(cycle), null)!,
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

  final Arg<int> cycleArg;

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

  int get cycle => cycleArg.value;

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
    cycleArg,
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
