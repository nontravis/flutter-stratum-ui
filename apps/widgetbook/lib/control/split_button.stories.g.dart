// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'split_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumSplitButton, StoryArgs<StratumSplitButton>>;
typedef _Scenario = StratumSplitButtonScenario;
typedef _Defaults = StratumSplitButtonDefaults;
typedef _Story = StratumSplitButtonStory;
typedef _Args = SplitButtonKnobsArgs;
final StratumSplitButtonComponent =
    Component<StratumSplitButton, StoryArgs<StratumSplitButton>>(
      name: componentMeta.name ?? 'StratumSplitButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Runs one main action named by a short text label, and hands the app a
caret beside it to ask for the action's alternatives.

Draws the Figma SplitButton: a main part and a caret part in one of six
[StratumButtonStyle]s at the four sizes [StratumSplitButtonMetrics] holds.
Each part has its own tap surface, so it shows its own hover and press
look, focus ring, and Tab stop. The package opens no menu: a tap, click,
Enter, Space, or Down Arrow on the caret calls [onMenuPressed], and the app
shows its own. The button is as wide as its parts in a parent that gives no
tight width, and fills a tight width with the main part, its content
centered. A [label] that does not fit, or a larger text scale, wraps onto
more lines between words and grows both parts taller. In a width too
narrow for the caret's full tap target and the longest word, the caret
keeps that target and the label shrinks to one line cut with an ellipsis. A
[customWidth] sets the width of both parts together, and a [customHeight]
sets their least height with the label, icons, and caret of the largest
step that fits, each over the size step. A hovered part draws its style's
hover fill and the inner bevel of the theme's hover shadow level that its
Figma frame binds. A forced `state`
shows on the main part.

## Use when

- One main action has related alternatives the user may want instead, such
  as "Save" beside "Save as" and "Save a copy"

## Don't use when

- The action has no alternatives; use [StratumButton] instead
- One recognizable glyph names the action; use [StratumIconButton] instead

## Accessibility

- Reads two button nodes: the main part named by [semanticLabel] when set,
  else [label], followed by [badgeText] ([badgeIcon] adds no word), and the
  caret part named by [menuLabel], each with its enabled, disabled, and
  focused states
- Holds two Tab stops, the main part then the caret; a part whose callback
  is null takes no stop and reads as no activatable button
- While [loading], keeps its size, both parts' focus and Tab stops, but
  runs nothing on a tap, Enter, Space, or Down Arrow; shows one spinner or
  bar across the whole button, and reads [loadingLabel] or the built-in
  loading label, or the percent once [progress] shows
- Scales the label with the text size and wraps it; both parts grow taller,
  and in a tight width the screen reader still reads the whole label
- Honors reduced motion by jumping the hover and press change and stopping
  the spinner on a still frame''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSplitButtonScenario =
    Scenario<StratumSplitButton, SplitButtonKnobsArgs>;
typedef StratumSplitButtonDefaults =
    Defaults<StratumSplitButton, SplitButtonKnobsArgs>;

class StratumSplitButtonStory
    extends Story<StratumSplitButton, SplitButtonKnobsArgs> {
  StratumSplitButtonStory({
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

class SplitButtonKnobsArgs extends StoryArgs<StratumSplitButton> {
  SplitButtonKnobsArgs({
    Arg<String>? label,
    Arg<String>? menuLabel,
    Arg<String?>? semanticLabel,
    required Arg<Preset<IconData>> leadingIcon,
    required Arg<Preset<IconData>> trailingIcon,
    required Arg<Preset<String>> badgeText,
    required Arg<Preset<IconData>> badgeIcon,
    required Arg<Preset<String>> loadingLabel,
    Arg<double?>? progress,
    Arg<StratumButtonStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumSplitButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumSplitButtonMetrics>> metrics,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
    required Arg<Preset<StratumProgressBarMetrics>> progressBarMetrics,
  }) : this.labelArg = $initArg('label', label, StringArg('Save changes'))!,
       this.menuLabelArg = $initArg(
         'menuLabel',
         menuLabel,
         StringArg('More save options'),
       )!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         NullableStringArg(null),
       )!,
       this.leadingIconArg = $initArg('leadingIcon', leadingIcon, null)!,
       this.trailingIconArg = $initArg('trailingIcon', trailingIcon, null)!,
       this.badgeTextArg = $initArg('badgeText', badgeText, null)!,
       this.badgeIconArg = $initArg('badgeIcon', badgeIcon, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.progressArg = $initArg(
         'progress',
         progress,
         NullableDoubleArg(null),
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

  SplitButtonKnobsArgs.fixed({
    String label = 'Save changes',
    String menuLabel = 'More save options',
    String? semanticLabel = null,
    required Preset<IconData> leadingIcon,
    required Preset<IconData> trailingIcon,
    required Preset<String> badgeText,
    required Preset<IconData> badgeIcon,
    required Preset<String> loadingLabel,
    double? progress = null,
    StratumButtonStyle style = StratumButtonStyle.filledBrand,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumSplitButtonCustomStyle> customStyle,
    required Preset<StratumSplitButtonMetrics> metrics,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
    required Preset<StratumProgressBarMetrics> progressBarMetrics,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.menuLabelArg = $initArg('menuLabel', Arg.fixed(menuLabel), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel == null ? null : Arg.fixed(semanticLabel),
         null,
       ),
       this.leadingIconArg = $initArg(
         'leadingIcon',
         Arg.fixed(leadingIcon),
         null,
       )!,
       this.trailingIconArg = $initArg(
         'trailingIcon',
         Arg.fixed(trailingIcon),
         null,
       )!,
       this.badgeTextArg = $initArg('badgeText', Arg.fixed(badgeText), null)!,
       this.badgeIconArg = $initArg('badgeIcon', Arg.fixed(badgeIcon), null)!,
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

  final Arg<String> labelArg;

  final Arg<String> menuLabelArg;

  final Arg<String?>? semanticLabelArg;

  final Arg<Preset<IconData>> leadingIconArg;

  final Arg<Preset<IconData>> trailingIconArg;

  final Arg<Preset<String>> badgeTextArg;

  final Arg<Preset<IconData>> badgeIconArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<double?>? progressArg;

  final Arg<StratumButtonStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumSplitButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumSplitButtonMetrics>> metricsArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  final Arg<Preset<StratumProgressBarMetrics>> progressBarMetricsArg;

  String get label => labelArg.value;

  String get menuLabel => menuLabelArg.value;

  String? get semanticLabel => semanticLabelArg?.value;

  Preset<IconData> get leadingIcon => leadingIconArg.value;

  Preset<IconData> get trailingIcon => trailingIconArg.value;

  Preset<String> get badgeText => badgeTextArg.value;

  Preset<IconData> get badgeIcon => badgeIconArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  double? get progress => progressArg?.value;

  StratumButtonStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumSplitButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumSplitButtonMetrics> get metrics => metricsArg.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  Preset<StratumProgressBarMetrics> get progressBarMetrics =>
      progressBarMetricsArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    menuLabelArg,
    semanticLabelArg,
    leadingIconArg,
    trailingIconArg,
    badgeTextArg,
    badgeIconArg,
    loadingLabelArg,
    progressArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    stateArg,
    disabledArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    spinnerMetricsArg,
    progressBarMetricsArg,
  ];
}
