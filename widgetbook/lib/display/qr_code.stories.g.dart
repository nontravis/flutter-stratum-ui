// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'qr_code.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumQrCode, StoryArgs<StratumQrCode>>;
typedef _Scenario = StratumQrCodeScenario;
typedef _Defaults = StratumQrCodeDefaults;
typedef _Story = StratumQrCodeStory;
typedef _Args = QrCodeKnobsArgs;
final StratumQrCodeComponent =
    Component<StratumQrCode, StoryArgs<StratumQrCode>>(
      name: componentMeta.name ?? 'StratumQrCode',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Draws the data a backend sends as a QR code on a white card.

Also called: Quick Response code.

The modules are dark and the card is white in every theme and mode, so a
phone camera reads it; [themeMode] changes nothing on the card. Data a QR
code cannot hold, null, and empty data show the error look.

## Use when

- A ticket, a link, or a payment reference reaches the screen as text

## Don't use when

- The data is a product number in bars; use a barcode instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumQrCodeScenario = Scenario<StratumQrCode, QrCodeKnobsArgs>;
typedef StratumQrCodeDefaults = Defaults<StratumQrCode, QrCodeKnobsArgs>;

class StratumQrCodeStory extends Story<StratumQrCode, QrCodeKnobsArgs> {
  StratumQrCodeStory({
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

class QrCodeKnobsArgs extends StoryArgs<StratumQrCode> {
  QrCodeKnobsArgs({
    required Arg<Preset<String>> data,
    required Arg<Preset<ImageProvider<Object>>> logo,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<String>> expiredText,
    required Arg<Preset<String>> refreshLabel,
    required Arg<Preset<String>> errorText,
    Arg<bool>? expired,
    required Arg<Preset<double>> customSize,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    Arg<bool>? refreshable,
  }) : this.dataArg = $initArg('data', data, null)!,
       this.logoArg = $initArg('logo', logo, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.expiredTextArg = $initArg('expiredText', expiredText, null)!,
       this.refreshLabelArg = $initArg('refreshLabel', refreshLabel, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.expiredArg = $initArg('expired', expired, BoolArg(false))!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.refreshableArg = $initArg(
         'refreshable',
         refreshable,
         BoolArg(false),
       )!;

  QrCodeKnobsArgs.fixed({
    required Preset<String> data,
    required Preset<ImageProvider<Object>> logo,
    required Preset<String> semanticLabel,
    required Preset<String> expiredText,
    required Preset<String> refreshLabel,
    required Preset<String> errorText,
    bool expired = false,
    required Preset<double> customSize,
    bool loading = false,
    ThemeMode? themeMode = null,
    bool refreshable = false,
  }) : this.dataArg = $initArg('data', Arg.fixed(data), null)!,
       this.logoArg = $initArg('logo', Arg.fixed(logo), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.expiredTextArg = $initArg(
         'expiredText',
         Arg.fixed(expiredText),
         null,
       )!,
       this.refreshLabelArg = $initArg(
         'refreshLabel',
         Arg.fixed(refreshLabel),
         null,
       )!,
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
       this.expiredArg = $initArg('expired', Arg.fixed(expired), null)!,
       this.customSizeArg = $initArg(
         'customSize',
         Arg.fixed(customSize),
         null,
       )!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.refreshableArg = $initArg(
         'refreshable',
         Arg.fixed(refreshable),
         null,
       )!;

  final Arg<Preset<String>> dataArg;

  final Arg<Preset<ImageProvider<Object>>> logoArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<String>> expiredTextArg;

  final Arg<Preset<String>> refreshLabelArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<bool> expiredArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<bool> refreshableArg;

  Preset<String> get data => dataArg.value;

  Preset<ImageProvider<Object>> get logo => logoArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get expiredText => expiredTextArg.value;

  Preset<String> get refreshLabel => refreshLabelArg.value;

  Preset<String> get errorText => errorTextArg.value;

  bool get expired => expiredArg.value;

  Preset<double> get customSize => customSizeArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  bool get refreshable => refreshableArg.value;

  @override
  List<Arg?> get list => [
    dataArg,
    logoArg,
    semanticLabelArg,
    expiredTextArg,
    refreshLabelArg,
    errorTextArg,
    expiredArg,
    customSizeArg,
    loadingArg,
    themeModeArg,
    refreshableArg,
  ];
}
