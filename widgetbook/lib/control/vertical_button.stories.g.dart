// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'vertical_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumVerticalButton, StoryArgs<StratumVerticalButton>>;
typedef _Scenario = StratumVerticalButtonScenario;
typedef _Defaults = StratumVerticalButtonDefaults;
typedef _Story = StratumVerticalButtonStory;
typedef _Args = VerticalButtonKnobsArgs;
final StratumVerticalButtonComponent =
    Component<StratumVerticalButton, StoryArgs<StratumVerticalButton>>(
      name: componentMeta.name ?? 'StratumVerticalButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Performs one action named by a short text label under an icon that shows
what the action is about.

Draws the Figma VerticalButton: an icon above a label in one of six
[StratumButtonStyle]s at the three sizes [StratumVerticalButtonMetrics]
holds; a larger size takes large and a smaller one small. The button is as
wide as its content in a parent that gives no tight width, and fills a
tight width with its content centered. A [label] that does not fit, or a
larger text scale, wraps onto more lines and grows the button taller; it is
never cut with an ellipsis. A [customWidth] sets the box width, and a
[customHeight] sets its least height with the icon and label of the
largest step that fits, each over the size step. A hovered button draws its
style's hover fill and the inner bevel of the theme's hover shadow level
that its Figma frame binds. A tap, Enter, or Space runs [onPressed] through
the tap surface of [StratumInkWell], which brings the focus ring, the hover
and press overlay where the style paints no fill of its own, and a target
grown to the platform minimum around the drawn size.

## Use when

- An action reads best as an icon over one or two short words, as in a tab
  bar, an action grid, or a toolbar of equal choices

## Don't use when

- A text label alone names the action, or it needs a badge, a shortcut
  hint, or a second icon; use [StratumButton] instead
- One recognizable glyph names the action and no text is wanted; use
  [StratumIconButton] instead
- One main action has related alternatives in a menu beside it; use
  [StratumSplitButton] instead

## Accessibility

- Reads [semanticLabel] when set, else [label], as the name of its one
  button node, with its enabled, disabled, and focused states; the icon
  adds no node of its own
- While [loading], keeps its size, label, focus, and Tab stop but runs
  nothing on a tap, Enter, or Space; reads the name, then [loadingLabel]
  or the built-in loading label, or the percent once [progress] shows
- Scales the label with the text size and wraps it; the button grows taller
- Honors reduced motion by jumping the hover and press change and stopping
  the spinner on a still frame''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumVerticalButtonScenario =
    Scenario<StratumVerticalButton, VerticalButtonKnobsArgs>;
typedef StratumVerticalButtonDefaults =
    Defaults<StratumVerticalButton, VerticalButtonKnobsArgs>;

class StratumVerticalButtonStory
    extends Story<StratumVerticalButton, VerticalButtonKnobsArgs> {
  StratumVerticalButtonStory({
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

class VerticalButtonKnobsArgs extends StoryArgs<StratumVerticalButton> {
  VerticalButtonKnobsArgs({
    required Arg<RequiredPreset<IconData>> icon,
    Arg<String>? label,
    Arg<String?>? semanticLabel,
    Arg<StratumButtonStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    required Arg<Preset<String>> loadingLabel,
    Arg<double?>? progress,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumVerticalButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumVerticalButtonMetrics>> metrics,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
    required Arg<Preset<StratumProgressBarMetrics>> progressBarMetrics,
  }) : this.iconArg = $initArg('icon', icon, null)!,
       this.labelArg = $initArg('label', label, StringArg('Members'))!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         NullableStringArg(null),
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumButtonStyle>(
           StratumButtonStyle.filledBrand,
           values: StratumButtonStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.progressArg = $initArg(
         'progress',
         progress,
         NullableDoubleArg(null),
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         spinnerMetrics,
         null,
       )!,
       this.progressBarMetricsArg = $initArg(
         'progressBarMetrics',
         progressBarMetrics,
         null,
       )!;

  VerticalButtonKnobsArgs.fixed({
    required RequiredPreset<IconData> icon,
    String label = 'Members',
    String? semanticLabel = null,
    StratumButtonStyle style = StratumButtonStyle.filledBrand,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool loading = false,
    required Preset<String> loadingLabel,
    double? progress = null,
    ThemeMode? themeMode = null,
    required Preset<StratumVerticalButtonCustomStyle> customStyle,
    required Preset<StratumVerticalButtonMetrics> metrics,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
    required Preset<StratumProgressBarMetrics> progressBarMetrics,
  }) : this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel == null ? null : Arg.fixed(semanticLabel),
         null,
       ),
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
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
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.progressArg = $initArg(
         'progress',
         progress == null ? null : Arg.fixed(progress),
         null,
       ),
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
       this.spinnerMetricsArg = $initArg(
         'spinnerMetrics',
         Arg.fixed(spinnerMetrics),
         null,
       )!,
       this.progressBarMetricsArg = $initArg(
         'progressBarMetrics',
         Arg.fixed(progressBarMetrics),
         null,
       )!;

  final Arg<RequiredPreset<IconData>> iconArg;

  final Arg<String> labelArg;

  final Arg<String?>? semanticLabelArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<double?>? progressArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumVerticalButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumVerticalButtonMetrics>> metricsArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  final Arg<Preset<StratumProgressBarMetrics>> progressBarMetricsArg;

  RequiredPreset<IconData> get icon => iconArg.value;

  String get label => labelArg.value;

  String? get semanticLabel => semanticLabelArg?.value;

  StratumButtonStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  double? get progress => progressArg?.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumVerticalButtonCustomStyle> get customStyle =>
      customStyleArg.value;

  Preset<StratumVerticalButtonMetrics> get metrics => metricsArg.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  Preset<StratumProgressBarMetrics> get progressBarMetrics =>
      progressBarMetricsArg.value;

  @override
  List<Arg?> get list => [
    iconArg,
    labelArg,
    semanticLabelArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    stateArg,
    disabledArg,
    loadingArg,
    loadingLabelArg,
    progressArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    spinnerMetricsArg,
    progressBarMetricsArg,
  ];
}
