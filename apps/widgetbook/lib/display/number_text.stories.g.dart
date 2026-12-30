// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'number_text.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumNumberText, StoryArgs<StratumNumberText>>;
typedef _Scenario = StratumNumberTextScenario;
typedef _Defaults = StratumNumberTextDefaults;
typedef _Story = StratumNumberTextStory;
typedef _Args = NumberTextKnobsArgs;
final StratumNumberTextComponent =
    Component<StratumNumberText, StoryArgs<StratumNumberText>>(
      name: componentMeta.name ?? 'StratumNumberText',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows one amount, percent, or quantity on one line, its digits large and
its sign, decimals, and unit small.

Also called: Amount, Statistic, Price.

The default constructor writes a value in the locale's digits and marks,
[StratumNumberText.formatted] shows a number the app wrote, and
[StratumNumberText.range] shows two ends with a dash. A missing value
shows "--". A number that shows as zero takes the primary color and no
arrow. A number wider than its place shrinks to fit. [loading] shows a
skeleton and wins over [isHidden], which wins over a missing value. A
compact number draws its decimals as large as its digits and in their
color; with a unit such as "K", or when it dropped a digit other than 0, it
shows its full form in a tooltip. [isRolling] rolls the changed digits
of a new value, or shows it at once while motion is reduced.

## Use when

- A number is data the reader compares or acts on, such as a balance, a
  price, or a daily change

## Don't use when

- The number counts unread items on an icon or tab; use the counter
- The value is a wallet address, an account number, or a code

## Accessibility

- Reads as one node in words, such as "Up 1.25 percent"; a compact number
  reads in full, and a hidden one reads "Amount hidden" alone
- A positive or negative color needs a sign or an arrow beside it: a debug
  build stops without one
- Takes no Tab stop, and no press unless [isSelectable]; the full-number
  tooltip opens on a pointer rest, the focus of the control around the
  number, or a long press, which selects instead while the text can be
  selected''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumNumberTextScenario =
    Scenario<StratumNumberText, NumberTextKnobsArgs>;
typedef StratumNumberTextDefaults =
    Defaults<StratumNumberText, NumberTextKnobsArgs>;

class StratumNumberTextStory
    extends Story<StratumNumberText, NumberTextKnobsArgs> {
  StratumNumberTextStory({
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

class NumberTextKnobsArgs extends StoryArgs<StratumNumberText> {
  NumberTextKnobsArgs({
    required Arg<Preset<num>> value,
    Arg<int>? decimals,
    Arg<StratumNumberSignDisplay>? signDisplay,
    Arg<bool>? isCompact,
    Arg<FontSize>? fontSize,
    Arg<StratumNumberTextColor>? textColor,
    required Arg<Preset<String>> prefix,
    required Arg<Preset<String>> suffix,
    Arg<bool>? showSuffixSpace,
    Arg<bool>? showTrend,
    Arg<bool>? isApproximate,
    Arg<bool>? isMono,
    Arg<bool>? isHidden,
    Arg<bool>? isRolling,
    Arg<bool>? isSelectable,
    required Arg<Preset<String>> unitLabel,
    required Arg<Preset<String>> semanticsLabel,
    required Arg<Preset<String>> hiddenLabel,
    required Arg<Preset<String>> noDataLabel,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> minusLabel,
    required Arg<Preset<String>> plusLabel,
    required Arg<Preset<String>> upLabel,
    required Arg<Preset<String>> downLabel,
    required Arg<Preset<String>> aboutLabel,
    required Arg<Preset<String>> percentLabel,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
    Arg<NumberTextForm>? form,
    required Arg<Preset<num>> rangeEnd,
    required Arg<Preset<String>> number,
    required Arg<Preset<String>> decimal,
    required Arg<Preset<StratumNumberSign>> sign,
    required Arg<Preset<String>> rangeLabel,
  }) : this.valueArg = $initArg('value', value, null)!,
       this.decimalsArg = $initArg('decimals', decimals, IntArg(2))!,
       this.signDisplayArg = $initArg(
         'signDisplay',
         signDisplay,
         EnumArg<StratumNumberSignDisplay>(
           StratumNumberSignDisplay.negativeOnly,
           values: StratumNumberSignDisplay.values,
         ),
       )!,
       this.isCompactArg = $initArg('isCompact', isCompact, BoolArg(false))!,
       this.fontSizeArg = $initArg(
         'fontSize',
         fontSize,
         EnumArg<FontSize>(FontSize.s16, values: FontSize.values),
       )!,
       this.textColorArg = $initArg(
         'textColor',
         textColor,
         EnumArg<StratumNumberTextColor>(
           StratumNumberTextColor.primary,
           values: StratumNumberTextColor.values,
         ),
       )!,
       this.prefixArg = $initArg('prefix', prefix, null)!,
       this.suffixArg = $initArg('suffix', suffix, null)!,
       this.showSuffixSpaceArg = $initArg(
         'showSuffixSpace',
         showSuffixSpace,
         BoolArg(false),
       )!,
       this.showTrendArg = $initArg('showTrend', showTrend, BoolArg(false))!,
       this.isApproximateArg = $initArg(
         'isApproximate',
         isApproximate,
         BoolArg(false),
       )!,
       this.isMonoArg = $initArg('isMono', isMono, BoolArg(false))!,
       this.isHiddenArg = $initArg('isHidden', isHidden, BoolArg(false))!,
       this.isRollingArg = $initArg('isRolling', isRolling, BoolArg(false))!,
       this.isSelectableArg = $initArg(
         'isSelectable',
         isSelectable,
         BoolArg(false),
       )!,
       this.unitLabelArg = $initArg('unitLabel', unitLabel, null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
         null,
       )!,
       this.hiddenLabelArg = $initArg('hiddenLabel', hiddenLabel, null)!,
       this.noDataLabelArg = $initArg('noDataLabel', noDataLabel, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.minusLabelArg = $initArg('minusLabel', minusLabel, null)!,
       this.plusLabelArg = $initArg('plusLabel', plusLabel, null)!,
       this.upLabelArg = $initArg('upLabel', upLabel, null)!,
       this.downLabelArg = $initArg('downLabel', downLabel, null)!,
       this.aboutLabelArg = $initArg('aboutLabel', aboutLabel, null)!,
       this.percentLabelArg = $initArg('percentLabel', percentLabel, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.formArg = $initArg(
         'form',
         form,
         EnumArg<NumberTextForm>(
           NumberTextForm.value,
           values: NumberTextForm.values,
         ),
       )!,
       this.rangeEndArg = $initArg('rangeEnd', rangeEnd, null)!,
       this.numberArg = $initArg('number', number, null)!,
       this.decimalArg = $initArg('decimal', decimal, null)!,
       this.signArg = $initArg('sign', sign, null)!,
       this.rangeLabelArg = $initArg('rangeLabel', rangeLabel, null)!;

  NumberTextKnobsArgs.fixed({
    required Preset<num> value,
    int decimals = 2,
    StratumNumberSignDisplay signDisplay =
        StratumNumberSignDisplay.negativeOnly,
    bool isCompact = false,
    FontSize fontSize = FontSize.s16,
    StratumNumberTextColor textColor = StratumNumberTextColor.primary,
    required Preset<String> prefix,
    required Preset<String> suffix,
    bool showSuffixSpace = false,
    bool showTrend = false,
    bool isApproximate = false,
    bool isMono = false,
    bool isHidden = false,
    bool isRolling = false,
    bool isSelectable = false,
    required Preset<String> unitLabel,
    required Preset<String> semanticsLabel,
    required Preset<String> hiddenLabel,
    required Preset<String> noDataLabel,
    required Preset<String> loadingLabel,
    required Preset<String> minusLabel,
    required Preset<String> plusLabel,
    required Preset<String> upLabel,
    required Preset<String> downLabel,
    required Preset<String> aboutLabel,
    required Preset<String> percentLabel,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
    NumberTextForm form = NumberTextForm.value,
    required Preset<num> rangeEnd,
    required Preset<String> number,
    required Preset<String> decimal,
    required Preset<StratumNumberSign> sign,
    required Preset<String> rangeLabel,
  }) : this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.decimalsArg = $initArg('decimals', Arg.fixed(decimals), null)!,
       this.signDisplayArg = $initArg(
         'signDisplay',
         Arg.fixed(signDisplay),
         null,
       )!,
       this.isCompactArg = $initArg('isCompact', Arg.fixed(isCompact), null)!,
       this.fontSizeArg = $initArg('fontSize', Arg.fixed(fontSize), null)!,
       this.textColorArg = $initArg('textColor', Arg.fixed(textColor), null)!,
       this.prefixArg = $initArg('prefix', Arg.fixed(prefix), null)!,
       this.suffixArg = $initArg('suffix', Arg.fixed(suffix), null)!,
       this.showSuffixSpaceArg = $initArg(
         'showSuffixSpace',
         Arg.fixed(showSuffixSpace),
         null,
       )!,
       this.showTrendArg = $initArg('showTrend', Arg.fixed(showTrend), null)!,
       this.isApproximateArg = $initArg(
         'isApproximate',
         Arg.fixed(isApproximate),
         null,
       )!,
       this.isMonoArg = $initArg('isMono', Arg.fixed(isMono), null)!,
       this.isHiddenArg = $initArg('isHidden', Arg.fixed(isHidden), null)!,
       this.isRollingArg = $initArg('isRolling', Arg.fixed(isRolling), null)!,
       this.isSelectableArg = $initArg(
         'isSelectable',
         Arg.fixed(isSelectable),
         null,
       )!,
       this.unitLabelArg = $initArg('unitLabel', Arg.fixed(unitLabel), null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         Arg.fixed(semanticsLabel),
         null,
       )!,
       this.hiddenLabelArg = $initArg(
         'hiddenLabel',
         Arg.fixed(hiddenLabel),
         null,
       )!,
       this.noDataLabelArg = $initArg(
         'noDataLabel',
         Arg.fixed(noDataLabel),
         null,
       )!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.minusLabelArg = $initArg(
         'minusLabel',
         Arg.fixed(minusLabel),
         null,
       )!,
       this.plusLabelArg = $initArg('plusLabel', Arg.fixed(plusLabel), null)!,
       this.upLabelArg = $initArg('upLabel', Arg.fixed(upLabel), null)!,
       this.downLabelArg = $initArg('downLabel', Arg.fixed(downLabel), null)!,
       this.aboutLabelArg = $initArg(
         'aboutLabel',
         Arg.fixed(aboutLabel),
         null,
       )!,
       this.percentLabelArg = $initArg(
         'percentLabel',
         Arg.fixed(percentLabel),
         null,
       )!,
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
       this.formArg = $initArg('form', Arg.fixed(form), null)!,
       this.rangeEndArg = $initArg('rangeEnd', Arg.fixed(rangeEnd), null)!,
       this.numberArg = $initArg('number', Arg.fixed(number), null)!,
       this.decimalArg = $initArg('decimal', Arg.fixed(decimal), null)!,
       this.signArg = $initArg('sign', Arg.fixed(sign), null)!,
       this.rangeLabelArg = $initArg(
         'rangeLabel',
         Arg.fixed(rangeLabel),
         null,
       )!;

  final Arg<Preset<num>> valueArg;

  final Arg<int> decimalsArg;

  final Arg<StratumNumberSignDisplay> signDisplayArg;

  final Arg<bool> isCompactArg;

  final Arg<FontSize> fontSizeArg;

  final Arg<StratumNumberTextColor> textColorArg;

  final Arg<Preset<String>> prefixArg;

  final Arg<Preset<String>> suffixArg;

  final Arg<bool> showSuffixSpaceArg;

  final Arg<bool> showTrendArg;

  final Arg<bool> isApproximateArg;

  final Arg<bool> isMonoArg;

  final Arg<bool> isHiddenArg;

  final Arg<bool> isRollingArg;

  final Arg<bool> isSelectableArg;

  final Arg<Preset<String>> unitLabelArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<Preset<String>> hiddenLabelArg;

  final Arg<Preset<String>> noDataLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> minusLabelArg;

  final Arg<Preset<String>> plusLabelArg;

  final Arg<Preset<String>> upLabelArg;

  final Arg<Preset<String>> downLabelArg;

  final Arg<Preset<String>> aboutLabelArg;

  final Arg<Preset<String>> percentLabelArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<NumberTextForm> formArg;

  final Arg<Preset<num>> rangeEndArg;

  final Arg<Preset<String>> numberArg;

  final Arg<Preset<String>> decimalArg;

  final Arg<Preset<StratumNumberSign>> signArg;

  final Arg<Preset<String>> rangeLabelArg;

  Preset<num> get value => valueArg.value;

  int get decimals => decimalsArg.value;

  StratumNumberSignDisplay get signDisplay => signDisplayArg.value;

  bool get isCompact => isCompactArg.value;

  FontSize get fontSize => fontSizeArg.value;

  StratumNumberTextColor get textColor => textColorArg.value;

  Preset<String> get prefix => prefixArg.value;

  Preset<String> get suffix => suffixArg.value;

  bool get showSuffixSpace => showSuffixSpaceArg.value;

  bool get showTrend => showTrendArg.value;

  bool get isApproximate => isApproximateArg.value;

  bool get isMono => isMonoArg.value;

  bool get isHidden => isHiddenArg.value;

  bool get isRolling => isRollingArg.value;

  bool get isSelectable => isSelectableArg.value;

  Preset<String> get unitLabel => unitLabelArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  Preset<String> get hiddenLabel => hiddenLabelArg.value;

  Preset<String> get noDataLabel => noDataLabelArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get minusLabel => minusLabelArg.value;

  Preset<String> get plusLabel => plusLabelArg.value;

  Preset<String> get upLabel => upLabelArg.value;

  Preset<String> get downLabel => downLabelArg.value;

  Preset<String> get aboutLabel => aboutLabelArg.value;

  Preset<String> get percentLabel => percentLabelArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  NumberTextForm get form => formArg.value;

  Preset<num> get rangeEnd => rangeEndArg.value;

  Preset<String> get number => numberArg.value;

  Preset<String> get decimal => decimalArg.value;

  Preset<StratumNumberSign> get sign => signArg.value;

  Preset<String> get rangeLabel => rangeLabelArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    decimalsArg,
    signDisplayArg,
    isCompactArg,
    fontSizeArg,
    textColorArg,
    prefixArg,
    suffixArg,
    showSuffixSpaceArg,
    showTrendArg,
    isApproximateArg,
    isMonoArg,
    isHiddenArg,
    isRollingArg,
    isSelectableArg,
    unitLabelArg,
    semanticsLabelArg,
    hiddenLabelArg,
    noDataLabelArg,
    loadingLabelArg,
    minusLabelArg,
    plusLabelArg,
    upLabelArg,
    downLabelArg,
    aboutLabelArg,
    percentLabelArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    formArg,
    rangeEndArg,
    numberArg,
    decimalArg,
    signArg,
    rangeLabelArg,
  ];
}
