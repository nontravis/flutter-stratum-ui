// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'connect_wallet_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      StratumConnectWalletButton,
      StoryArgs<StratumConnectWalletButton>
    >;
typedef _Scenario = StratumConnectWalletButtonScenario;
typedef _Defaults = StratumConnectWalletButtonDefaults;
typedef _Story = StratumConnectWalletButtonStory;
typedef _Args = ConnectWalletButtonKnobsArgs;
final StratumConnectWalletButtonComponent =
    Component<
      StratumConnectWalletButton,
      StoryArgs<StratumConnectWalletButton>
    >(
      name: componentMeta.name ?? 'StratumConnectWalletButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Starts connecting a crypto wallet, drawing the wallet's mark and name.

Draws the Figma ConnectWalletButton: one of three [StratumBrandButtonStyle]s
at the four steps [StratumBrandButtonMetrics] holds (small 32, medium 40,
large 48, and huge 56), for the [wallet] record it is given, a built-in
[StratumWalletBrand] member or one an app builds. The mark sits at the
leading edge and the label is centered in the space after it. The button
fills a bounded width and hugs its content in an unbounded one. A label that
does not fit, or a larger text scale, wraps onto more lines and grows the
button taller; it is never cut with an ellipsis. A
tap, Enter, or Space runs [onPressed] through the tap surface of
[StratumInkWell], which brings the focus ring and a target grown to the
platform minimum around the drawn size.

## Use when

- A screen lets people connect a crypto wallet the app supports, such as
  MetaMask or Ledger

## Don't use when

- The action is not connecting a wallet; use [StratumButton] instead
- The person signs in with a social account; use [StratumSocialButton]
  instead

## Accessibility

- Reads [semanticLabel] when set, else the built-in connect phrase naming
  the wallet, as the name of its one button node, also when [showLabel]
  hides the label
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
typedef StratumConnectWalletButtonScenario =
    Scenario<StratumConnectWalletButton, ConnectWalletButtonKnobsArgs>;
typedef StratumConnectWalletButtonDefaults =
    Defaults<StratumConnectWalletButton, ConnectWalletButtonKnobsArgs>;

class StratumConnectWalletButtonStory
    extends Story<StratumConnectWalletButton, ConnectWalletButtonKnobsArgs> {
  StratumConnectWalletButtonStory({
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

class ConnectWalletButtonKnobsArgs
    extends StoryArgs<StratumConnectWalletButton> {
  ConnectWalletButtonKnobsArgs({
    required Arg<RequiredPreset<StratumWalletBrand>> wallet,
    Arg<String?>? label,
    Arg<String?>? semanticLabel,
    required Arg<Preset<String>> loadingLabel,
    Arg<bool>? showLabel,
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
  }) : this.walletArg = $initArg('wallet', wallet, null)!,
       this.labelArg = $initArg('label', label, NullableStringArg(null))!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         NullableStringArg(null),
       )!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.showLabelArg = $initArg('showLabel', showLabel, BoolArg(true))!,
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

  ConnectWalletButtonKnobsArgs.fixed({
    required RequiredPreset<StratumWalletBrand> wallet,
    String? label = null,
    String? semanticLabel = null,
    required Preset<String> loadingLabel,
    bool showLabel = true,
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
  }) : this.walletArg = $initArg('wallet', Arg.fixed(wallet), null)!,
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
       this.showLabelArg = $initArg('showLabel', Arg.fixed(showLabel), null)!,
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

  final Arg<RequiredPreset<StratumWalletBrand>> walletArg;

  final Arg<String?>? labelArg;

  final Arg<String?>? semanticLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<bool> showLabelArg;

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

  RequiredPreset<StratumWalletBrand> get wallet => walletArg.value;

  String? get label => labelArg?.value;

  String? get semanticLabel => semanticLabelArg?.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  bool get showLabel => showLabelArg.value;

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
    walletArg,
    labelArg,
    semanticLabelArg,
    loadingLabelArg,
    showLabelArg,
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
