// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'social_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumSocialButton, StoryArgs<StratumSocialButton>>;
typedef _Scenario = StratumSocialButtonScenario;
typedef _Defaults = StratumSocialButtonDefaults;
typedef _Story = StratumSocialButtonStory;
typedef _Args = SocialButtonKnobsArgs;
final StratumSocialButtonComponent =
    Component<StratumSocialButton, StoryArgs<StratumSocialButton>>(
      name: componentMeta.name ?? 'StratumSocialButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Starts a sign-in or sign-up with a social identity provider, drawing the
provider's mark and name.

Draws the Figma SocialButton: one of three [StratumBrandButtonStyle]s at
the four steps [StratumBrandButtonMetrics] holds (small 32, medium 40,
large 48, and huge 56), for the [brand] record it is given, a built-in
[StratumSocialBrand] member or one an app builds. The
mark sits at the leading edge and the label is centered in the space after
it. The button fills a bounded width and hugs its content in an unbounded
one. A label that does not fit, or a larger text scale, wraps onto more
lines and grows the button taller; it is never cut with an ellipsis. A
tap, Enter, or Space runs [onPressed] through the tap surface of
[StratumInkWell], which brings the focus ring and a target grown to the
platform minimum around the drawn size.

## Use when

- A sign-in or sign-up screen lets people authenticate with a social
  account the app supports, such as Google or Apple

## Don't use when

- The action is not authentication; use [StratumButton] instead
- The person connects a crypto wallet; use a connect-wallet button instead

## Accessibility

- Reads [semanticLabel] when set, else the label, as the name of its one
  button node, also when [showTitle] hides the label
- Hides the mark and the visible label from the screen reader so the name
  is read once
- While [loading], keeps its size, focus, and Tab stop but runs nothing on
  a tap, Enter, or Space; reads the name, then [loadingLabel] or the
  built-in loading label
- With a null [onPressed], reads as disabled and runs nothing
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
typedef StratumSocialButtonScenario =
    Scenario<StratumSocialButton, SocialButtonKnobsArgs>;
typedef StratumSocialButtonDefaults =
    Defaults<StratumSocialButton, SocialButtonKnobsArgs>;

class StratumSocialButtonStory
    extends Story<StratumSocialButton, SocialButtonKnobsArgs> {
  StratumSocialButtonStory({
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

class SocialButtonKnobsArgs extends StoryArgs<StratumSocialButton> {
  SocialButtonKnobsArgs({
    required Arg<RequiredPreset<StratumSocialBrand>> brand,
    Arg<String?>? label,
    Arg<String?>? semanticLabel,
    required Arg<Preset<String>> loadingLabel,
    Arg<bool>? showTitle,
    Arg<StratumBrandButtonStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumBrandButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumBrandButtonMetrics>> metrics,
    required Arg<Preset<StratumSpinnerMetrics>> spinnerMetrics,
  }) : this.brandArg = $initArg('brand', brand, null)!,
       this.labelArg = $initArg('label', label, NullableStringArg(null))!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         NullableStringArg(null),
       )!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.showTitleArg = $initArg('showTitle', showTitle, BoolArg(true))!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumBrandButtonStyle>(
           StratumBrandButtonStyle.outline,
           values: StratumBrandButtonStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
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
       )!;

  SocialButtonKnobsArgs.fixed({
    required RequiredPreset<StratumSocialBrand> brand,
    String? label = null,
    String? semanticLabel = null,
    required Preset<String> loadingLabel,
    bool showTitle = true,
    StratumBrandButtonStyle style = StratumBrandButtonStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<StratumBrandButtonCustomStyle> customStyle,
    required Preset<StratumBrandButtonMetrics> metrics,
    required Preset<StratumSpinnerMetrics> spinnerMetrics,
  }) : this.brandArg = $initArg('brand', Arg.fixed(brand), null)!,
       this.labelArg = $initArg(
         'label',
         label == null ? null : Arg.fixed(label),
         null,
       ),
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel == null ? null : Arg.fixed(semanticLabel),
         null,
       ),
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.showTitleArg = $initArg('showTitle', Arg.fixed(showTitle), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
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
       )!;

  final Arg<RequiredPreset<StratumSocialBrand>> brandArg;

  final Arg<String?>? labelArg;

  final Arg<String?>? semanticLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<bool> showTitleArg;

  final Arg<StratumBrandButtonStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumBrandButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumBrandButtonMetrics>> metricsArg;

  final Arg<Preset<StratumSpinnerMetrics>> spinnerMetricsArg;

  RequiredPreset<StratumSocialBrand> get brand => brandArg.value;

  String? get label => labelArg?.value;

  String? get semanticLabel => semanticLabelArg?.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  bool get showTitle => showTitleArg.value;

  StratumBrandButtonStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumBrandButtonCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumBrandButtonMetrics> get metrics => metricsArg.value;

  Preset<StratumSpinnerMetrics> get spinnerMetrics => spinnerMetricsArg.value;

  @override
  List<Arg?> get list => [
    brandArg,
    labelArg,
    semanticLabelArg,
    loadingLabelArg,
    showTitleArg,
    styleArg,
    sizeArg,
    customHeightArg,
    stateArg,
    disabledArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    spinnerMetricsArg,
  ];
}
