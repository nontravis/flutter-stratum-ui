// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'barcode.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumBarcode, StoryArgs<StratumBarcode>>;
typedef _Scenario = StratumBarcodeScenario;
typedef _Defaults = StratumBarcodeDefaults;
typedef _Story = StratumBarcodeStory;
typedef _Args = BarcodeKnobsArgs;
final StratumBarcodeComponent =
    Component<StratumBarcode, StoryArgs<StratumBarcode>>(
      name: componentMeta.name ?? 'StratumBarcode',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Draws the data a backend sends as a barcode on a white card.

Also called: linear barcode, bar code.

The bars are dark and the card is white in every theme and mode, so a
scanner reads it; [themeMode] changes nothing on the card. Data the picked
[type] cannot hold, null, and empty data show the error look.

`customHeight` sets the bars' height in logical px, the text left out, and
the box grows taller for the text; null is 80. `customWidth` sets the
card's width; null fills the parent's width, and a parent with no width
limit gives the bars 2 px per narrowest bar. A parent with less room
shrinks the card, never the bars' height.

## Use when

- A coupon, a product, or a parcel number reaches the screen as digits or
  letters a scanner reads

## Don't use when

- The data is a link or a ticket; use a QR code instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumBarcodeScenario = Scenario<StratumBarcode, BarcodeKnobsArgs>;
typedef StratumBarcodeDefaults = Defaults<StratumBarcode, BarcodeKnobsArgs>;

class StratumBarcodeStory extends Story<StratumBarcode, BarcodeKnobsArgs> {
  StratumBarcodeStory({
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

class BarcodeKnobsArgs extends StoryArgs<StratumBarcode> {
  BarcodeKnobsArgs({
    required Arg<Preset<String>> data,
    Arg<bool>? showText,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<String>> expiredText,
    required Arg<Preset<String>> refreshLabel,
    required Arg<Preset<String>> errorText,
    Arg<bool>? expired,
    Arg<StratumBarcodeType>? type,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    Arg<bool>? refreshable,
  }) : this.dataArg = $initArg('data', data, null)!,
       this.showTextArg = $initArg('showText', showText, BoolArg(true))!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.expiredTextArg = $initArg('expiredText', expiredText, null)!,
       this.refreshLabelArg = $initArg('refreshLabel', refreshLabel, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.expiredArg = $initArg('expired', expired, BoolArg(false))!,
       this.typeArg = $initArg(
         'type',
         type,
         EnumArg<StratumBarcodeType>(
           StratumBarcodeType.code128,
           values: StratumBarcodeType.values,
         ),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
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

  BarcodeKnobsArgs.fixed({
    required Preset<String> data,
    bool showText = true,
    required Preset<String> semanticLabel,
    required Preset<String> expiredText,
    required Preset<String> refreshLabel,
    required Preset<String> errorText,
    bool expired = false,
    StratumBarcodeType type = StratumBarcodeType.code128,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool loading = false,
    ThemeMode? themeMode = null,
    bool refreshable = false,
  }) : this.dataArg = $initArg('data', Arg.fixed(data), null)!,
       this.showTextArg = $initArg('showText', Arg.fixed(showText), null)!,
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
       this.typeArg = $initArg('type', Arg.fixed(type), null)!,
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

  final Arg<bool> showTextArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<String>> expiredTextArg;

  final Arg<Preset<String>> refreshLabelArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<bool> expiredArg;

  final Arg<StratumBarcodeType> typeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<bool> refreshableArg;

  Preset<String> get data => dataArg.value;

  bool get showText => showTextArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get expiredText => expiredTextArg.value;

  Preset<String> get refreshLabel => refreshLabelArg.value;

  Preset<String> get errorText => errorTextArg.value;

  bool get expired => expiredArg.value;

  StratumBarcodeType get type => typeArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  bool get refreshable => refreshableArg.value;

  @override
  List<Arg?> get list => [
    dataArg,
    showTextArg,
    semanticLabelArg,
    expiredTextArg,
    refreshLabelArg,
    errorTextArg,
    expiredArg,
    typeArg,
    customWidthArg,
    customHeightArg,
    loadingArg,
    themeModeArg,
    refreshableArg,
  ];
}
