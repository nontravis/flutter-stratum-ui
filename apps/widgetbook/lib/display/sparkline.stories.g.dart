// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'sparkline.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumSparkline, StoryArgs<StratumSparkline>>;
typedef _Scenario = StratumSparklineScenario;
typedef _Defaults = StratumSparklineDefaults;
typedef _Story = StratumSparklineStory;
typedef _Args = SparklineKnobsArgs;
final StratumSparklineComponent =
    Component<StratumSparkline, StoryArgs<StratumSparkline>>(
      name: componentMeta.name ?? 'StratumSparkline',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows which way a number has moved lately: a tiny line through [values],
first to last, with no axis, label, or card.

The lowest value sits at the bottom and the highest at the top; equal
values, or one value, draw a flat line in the middle. A value that is not
finite is left out, and with no value nothing draws while the box keeps its
place. Under right-to-left text the line runs from the right.

[trendColor] says whether the move is good, which the direction of the line
does not: a rising cost is negative. [size] is medium, 32 by 12 px, or
small, 24 by 9 px; [customWidth] sets the line's length alone. The stroke
stays 1.5 px.

## Use when

- The course of a number matters more than each value, beside the number or
  in a table row

## Don't use when

- The reader must read a value or a date; use a line chart instead

## Accessibility

- Silent without [semanticsLabel]; with one it reads as one image with that
  label, and an empty label stops a debug build
- The number beside the line, or the label, says the direction, so color
  alone never carries it
- Takes no focus, pointer, or key, and moves nothing''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSparklineScenario =
    Scenario<StratumSparkline, SparklineKnobsArgs>;
typedef StratumSparklineDefaults =
    Defaults<StratumSparkline, SparklineKnobsArgs>;

class StratumSparklineStory
    extends Story<StratumSparkline, SparklineKnobsArgs> {
  StratumSparklineStory({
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

class SparklineKnobsArgs extends StoryArgs<StratumSparkline> {
  SparklineKnobsArgs({
    required Arg<RequiredPreset<List<num>>> values,
    required Arg<Preset<String>> semanticsLabel,
    Arg<StratumTrendColor>? trendColor,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.valuesArg = $initArg('values', values, null)!,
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
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  SparklineKnobsArgs.fixed({
    required RequiredPreset<List<num>> values,
    required Preset<String> semanticsLabel,
    StratumTrendColor trendColor = StratumTrendColor.neutral,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
  }) : this.valuesArg = $initArg('values', Arg.fixed(values), null)!,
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

  final Arg<RequiredPreset<List<num>>> valuesArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<StratumTrendColor> trendColorArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  RequiredPreset<List<num>> get values => valuesArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  StratumTrendColor get trendColor => trendColorArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    valuesArg,
    semanticsLabelArg,
    trendColorArg,
    sizeArg,
    customWidthArg,
    themeModeArg,
    customStyleArg,
  ];
}
