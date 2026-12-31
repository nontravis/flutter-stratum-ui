// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'trend_text.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumTrendText, StoryArgs<StratumTrendText>>;
typedef _Scenario = StratumTrendTextScenario;
typedef _Defaults = StratumTrendTextDefaults;
typedef _Story = StratumTrendTextStory;
typedef _Args = TrendTextKnobsArgs;
final StratumTrendTextComponent =
    Component<StratumTrendText, StoryArgs<StratumTrendText>>(
      name: componentMeta.name ?? 'StratumTrendText',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Says how far a number moved, which way, and since when: a mark, a signed
number, and a [note] such as "vs last month", on one line.

Also called: Delta, Badge Delta, Trend.

[number] gives the value or the ready text, its unit, and its words. Its
size, color, mono font, sign display, and arrow are not read, as the trend
sets them, nor are its `isRolling`, `isSelectable`, `themeMode`, and
`customStyle`.

[mark] is a line through [values], an arrow that follows the number's sign,
or nothing. [trendColor] says whether the move is good and colors the mark
and the number together; a number that shows as zero is neutral and has no
sign or arrow. [style] puts the number and an arrow in a badge, and leaves a
line outside. A missing number shows "--" and the [note] alone, and
[loading] shows one skeleton bar. The [note] takes the next line when there
is no room; a number wider than its place shrinks to fit.

## Use when

- A main number needs a quiet line that says whether it is better than
  before

## Don't use when

- Only the shape of the move matters, such as in a table column; use the
  sparkline
- The number has no earlier period to compare with; use the number text

## Accessibility

- Reads as one phrase, such as "Up 10 percent, vs last month"; the mark and
  the badge are silent
- A positive or negative color needs a sign: a debug build stops on a
  number written with none
- Takes no focus, pointer, or key; the loading shimmer stops while motion is
  reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTrendTextScenario =
    Scenario<StratumTrendText, TrendTextKnobsArgs>;
typedef StratumTrendTextDefaults =
    Defaults<StratumTrendText, TrendTextKnobsArgs>;

class StratumTrendTextStory
    extends Story<StratumTrendText, TrendTextKnobsArgs> {
  StratumTrendTextStory({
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

class TrendTextKnobsArgs extends StoryArgs<StratumTrendText> {
  TrendTextKnobsArgs({
    required Arg<RequiredPreset<StratumNumberText>> number,
    required Arg<RequiredPreset<List<num>>> values,
    Arg<StratumTrendMark>? mark,
    required Arg<Preset<String>> note,
    required Arg<Preset<String>> semanticsLabel,
    Arg<StratumTrendColor>? trendColor,
    required Arg<RequiredPreset<FontSize>> fontSize,
    Arg<StratumTrendTextStyle>? style,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.numberArg = $initArg('number', number, null)!,
       this.valuesArg = $initArg('values', values, null)!,
       this.markArg = $initArg(
         'mark',
         mark,
         EnumArg<StratumTrendMark>(
           StratumTrendMark.line,
           values: StratumTrendMark.values,
         ),
       )!,
       this.noteArg = $initArg('note', note, null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
         null,
       )!,
       this.trendColorArg = $initArg(
         'trendColor',
         trendColor,
         EnumArg<StratumTrendColor>(
           StratumTrendColor.neutral,
           values: StratumTrendColor.values,
         ),
       )!,
       this.fontSizeArg = $initArg('fontSize', fontSize, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumTrendTextStyle>(
           StratumTrendTextStyle.ghost,
           values: StratumTrendTextStyle.values,
         ),
       )!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  TrendTextKnobsArgs.fixed({
    required RequiredPreset<StratumNumberText> number,
    required RequiredPreset<List<num>> values,
    StratumTrendMark mark = StratumTrendMark.line,
    required Preset<String> note,
    required Preset<String> semanticsLabel,
    StratumTrendColor trendColor = StratumTrendColor.neutral,
    required RequiredPreset<FontSize> fontSize,
    StratumTrendTextStyle style = StratumTrendTextStyle.ghost,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
  }) : this.numberArg = $initArg('number', Arg.fixed(number), null)!,
       this.valuesArg = $initArg('values', Arg.fixed(values), null)!,
       this.markArg = $initArg('mark', Arg.fixed(mark), null)!,
       this.noteArg = $initArg('note', Arg.fixed(note), null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         Arg.fixed(semanticsLabel),
         null,
       )!,
       this.trendColorArg = $initArg(
         'trendColor',
         Arg.fixed(trendColor),
         null,
       )!,
       this.fontSizeArg = $initArg('fontSize', Arg.fixed(fontSize), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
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
       )!;

  final Arg<RequiredPreset<StratumNumberText>> numberArg;

  final Arg<RequiredPreset<List<num>>> valuesArg;

  final Arg<StratumTrendMark> markArg;

  final Arg<Preset<String>> noteArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<StratumTrendColor> trendColorArg;

  final Arg<RequiredPreset<FontSize>> fontSizeArg;

  final Arg<StratumTrendTextStyle> styleArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  RequiredPreset<StratumNumberText> get number => numberArg.value;

  RequiredPreset<List<num>> get values => valuesArg.value;

  StratumTrendMark get mark => markArg.value;

  Preset<String> get note => noteArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  StratumTrendColor get trendColor => trendColorArg.value;

  RequiredPreset<FontSize> get fontSize => fontSizeArg.value;

  StratumTrendTextStyle get style => styleArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    numberArg,
    valuesArg,
    markArg,
    noteArg,
    semanticsLabelArg,
    trendColorArg,
    fontSizeArg,
    styleArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
  ];
}
