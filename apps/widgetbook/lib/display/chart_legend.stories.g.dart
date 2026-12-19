// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chart_legend.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumChartLegend, StoryArgs<StratumChartLegend>>;
typedef _Scenario = StratumChartLegendScenario;
typedef _Defaults = StratumChartLegendDefaults;
typedef _Story = StratumChartLegendStory;
typedef _Args = ChartLegendKnobsArgs;
final StratumChartLegendComponent =
    Component<StratumChartLegend, StoryArgs<StratumChartLegend>>(
      name: componentMeta.name ?? 'StratumChartLegend',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Names one series, category, or threshold of a chart: a rounded square in
its color, its [label], and an optional [value].

Also called: Chart Key.

The mark takes the same [color] the chart draws the series in, so a legend
and its series never drift apart. [value] is text the caller formats, such
as "30%" or "1,240". [loading] draws the dot and the text as one shimmer.
Place one legend per series beside the chart, in the series order; the
legend hugs its content, and a long text wraps once the parent's width ends.

## Use when

- A chart has several series or categories the reader must tell apart
- One color repeats across a dashboard and needs one explicit key

## Don't use when

- Every series is labeled directly on the chart
- A status stands alone; use the status indicator instead

## Accessibility

- Reads as one node, the [label] then the [value]; the dot adds none, so
  the color never carries the meaning alone
- Reads "Loading" instead while [loading]
- Takes no focus and no tap
- Holds the shimmer still while reduced motion is on''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChartLegendScenario =
    Scenario<StratumChartLegend, ChartLegendKnobsArgs>;
typedef StratumChartLegendDefaults =
    Defaults<StratumChartLegend, ChartLegendKnobsArgs>;

class StratumChartLegendStory
    extends Story<StratumChartLegend, ChartLegendKnobsArgs> {
  StratumChartLegendStory({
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

class ChartLegendKnobsArgs extends StoryArgs<StratumChartLegend> {
  ChartLegendKnobsArgs({
    required Arg<RequiredPreset<String>> label,
    required Arg<Preset<String>> value,
    Arg<ColorEnum>? color,
    Arg<bool>? loading,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.valueArg = $initArg('value', value, null)!,
       this.colorArg = $initArg(
         'color',
         color,
         EnumArg<ColorEnum>(ColorEnum.brand, values: ColorEnum.values),
       )!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  ChartLegendKnobsArgs.fixed({
    required RequiredPreset<String> label,
    required Preset<String> value,
    ColorEnum color = ColorEnum.brand,
    bool loading = false,
    required Preset<WidgetStyle> customStyle,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<String>> labelArg;

  final Arg<Preset<String>> valueArg;

  final Arg<ColorEnum> colorArg;

  final Arg<bool> loadingArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  RequiredPreset<String> get label => labelArg.value;

  Preset<String> get value => valueArg.value;

  ColorEnum get color => colorArg.value;

  bool get loading => loadingArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    valueArg,
    colorArg,
    loadingArg,
    customStyleArg,
  ];
}
