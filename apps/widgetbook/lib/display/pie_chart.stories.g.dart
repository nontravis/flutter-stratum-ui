// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'pie_chart.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumPieChart, StoryArgs<StratumPieChart>>;
typedef _Scenario = StratumPieChartScenario;
typedef _Defaults = StratumPieChartDefaults;
typedef _Story = StratumPieChartStory;
typedef _Args = PieChartKnobsArgs;
final StratumPieChartComponent =
    Component<StratumPieChart, StoryArgs<StratumPieChart>>(
      name: componentMeta.name ?? 'StratumPieChart',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws a donut that splits one whole into slices, each in its own color.

Also called: Donut Chart, Ring Chart.

Each [StratumPieSlice] takes the share its `value` holds of the sum of the
slices, in its `color`, clockwise from the three o'clock mark, and
neighbors keep a gap. A slice whose value is zero, negative, or not finite
draws nothing. With one slice the ring is whole and has no gap; with no
positive slice it draws an empty ring. [loading] draws the ring as a
shimmer. The ring is round: it takes one side for both axes, the Figma
size or [customSize]. The slices move to new values over the theme's
motion, at once while `context.reducesMotion` is true.

A mouse that rests on the ring reads the slice at its angle: the others fade
to 40%, and the ring's [center] shows its icon, name, value, and share. With
[detail] set to [StratumPieDetail.tooltip], or in a hole too small for the
widest value, a small card above the ring names it instead, as [tooltip]
says. A finger or a pen reads by a tap or a sideways drag, with a light
haptic tick at each new slice; a vertical drag scrolls the page. The hole
and the corners around the ring read nothing. What a finger read stays until
a press elsewhere, a scroll of the page, or data without that slice. A tap
reaches the app's own parent too. [showHover] turns all of this off, and
[controller] sets the slice from the app or ties the chart to its legend.
With [onSelectionChanged] a click or a tap selects the slice, and the parent
hears no tap: the slice stays full and thicker toward the center until the
same again clears it.

## Keyboard

- Tab stops once at a chart that has a slice to read or select, with the
  focus ring around it
- Right reads the next slice and Left the one before, each staying at its
  end; with none read, Right takes the first slice and Left the last, and
  in right-to-left text both turn around
- Home and End read the first and the last slice
- Up and Down scroll the page, or with a screen reader on read the next
  slice and the one before
- Enter and Space select the slice read, or clear it when it is the selected
  one, with [onSelectionChanged] only
- Escape clears the slice read, then the selected one, then goes on to the
  page, as every other key does

## Use when

- Showing how one whole splits among a few categories that add up to it

## Don't use when

- The values do not add up to one whole; use [StratumBarChart] instead
- The reader follows change over a sequence; use [StratumLineChart]
  instead

## Accessibility

- Reads as one image whose summary is the chart type word, over one node
  for each drawn slice in order, such as "Food, 12,000, 50%", its value and
  its share, each node over its own sector, or, with more than 32
  drawn slices, over 32 nodes that each read a run of neighboring slices
  in order; the summary holds no
  total or lead slice because a ring's parts carry the meaning and a
  total of shares is always 100%; reads the loading word instead while
  [loading], or the no-data word when no slice has a share
- Has one adjustable node before the slice nodes, the stop the keys use,
  named "Read values" or [readerLabel]: a swipe up or down reads the next
  slice or the one before, so a slice too thin for a finger is reached too
- With [onSelectionChanged] a double tap on that node or on a slice's own
  node selects the slice; both say "selected". A node of several slices does
  neither
- [chartTypeLabel] replaces the type word and [semanticsLabel] replaces the
  whole summary
- Skips the center, whose words the nodes above say; words at rest, such as
  a total, need a [semanticsLabel] that holds them
- At a larger text size the center takes a smaller size, then gives way to
  the card
- Tells slices apart by more than color only when the app pairs each with
  a [StratumChartLegend] entry or a text label beside the chart
- Holds the shimmer still, and moves and fades the slices at once, while
  motion is reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumPieChartScenario = Scenario<StratumPieChart, PieChartKnobsArgs>;
typedef StratumPieChartDefaults = Defaults<StratumPieChart, PieChartKnobsArgs>;

class StratumPieChartStory extends Story<StratumPieChart, PieChartKnobsArgs> {
  StratumPieChartStory({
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

class PieChartKnobsArgs extends StoryArgs<StratumPieChart> {
  PieChartKnobsArgs({
    required Arg<RequiredPreset<List<StratumPieSlice>>> slices,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> noDataLabel,
    required Arg<Preset<String>> chartTypeLabel,
    required Arg<Preset<String>> semanticsLabel,
    required Arg<Preset<double>> customSize,
    Arg<bool>? loading,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.slicesArg = $initArg('slices', slices, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.noDataLabelArg = $initArg('noDataLabel', noDataLabel, null)!,
       this.chartTypeLabelArg = $initArg(
         'chartTypeLabel',
         chartTypeLabel,
         null,
       )!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
         null,
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  PieChartKnobsArgs.fixed({
    required RequiredPreset<List<StratumPieSlice>> slices,
    required Preset<String> loadingLabel,
    required Preset<String> noDataLabel,
    required Preset<String> chartTypeLabel,
    required Preset<String> semanticsLabel,
    required Preset<double> customSize,
    bool loading = false,
    required Preset<WidgetStyle> customStyle,
  }) : this.slicesArg = $initArg('slices', Arg.fixed(slices), null)!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.noDataLabelArg = $initArg(
         'noDataLabel',
         Arg.fixed(noDataLabel),
         null,
       )!,
       this.chartTypeLabelArg = $initArg(
         'chartTypeLabel',
         Arg.fixed(chartTypeLabel),
         null,
       )!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         Arg.fixed(semanticsLabel),
         null,
       )!,
       this.customSizeArg = $initArg(
         'customSize',
         Arg.fixed(customSize),
         null,
       )!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<List<StratumPieSlice>>> slicesArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> noDataLabelArg;

  final Arg<Preset<String>> chartTypeLabelArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<bool> loadingArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  RequiredPreset<List<StratumPieSlice>> get slices => slicesArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get noDataLabel => noDataLabelArg.value;

  Preset<String> get chartTypeLabel => chartTypeLabelArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  Preset<double> get customSize => customSizeArg.value;

  bool get loading => loadingArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    slicesArg,
    loadingLabelArg,
    noDataLabelArg,
    chartTypeLabelArg,
    semanticsLabelArg,
    customSizeArg,
    loadingArg,
    customStyleArg,
  ];
}
