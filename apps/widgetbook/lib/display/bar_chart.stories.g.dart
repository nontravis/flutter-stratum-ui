// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'bar_chart.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumBarChart, StoryArgs<StratumBarChart>>;
typedef _Scenario = StratumBarChartScenario;
typedef _Defaults = StratumBarChartDefaults;
typedef _Story = StratumBarChartStory;
typedef _Args = BarChartKnobsArgs;
final StratumBarChartComponent =
    Component<StratumBarChart, StoryArgs<StratumBarChart>>(
      name: componentMeta.name ?? 'StratumBarChart',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws one bar per value, side by side from a shared baseline at zero, each
in its own color and rounded at the free end.

Also called: Column Chart, Vertical Bar Chart.

A [StratumBar] draws in its own `color`, or in [color] when it has none. A
positive bar grows up from the baseline and a negative one hangs down; bars
share one scale that always includes zero, and a value that is not finite
draws as zero. A bar with a `downValue` hangs that amount down from the
baseline in the same place, in its own `downColor` or in [downColor], and
the axis counts it below zero. Bars sit in the order given, left to right,
or right to left in right-to-left text. Each bar takes 70% of its place,
from 12 px to [maxBarWidth], and narrows when 12 px do not fit. The period
[from] to [to] names the span the bars cover; [showTopDates] and
[showBottomDates] label its first and last date above and below the plot.
[threshold] draws a dashed line at a value that matters.
While [loading] the plot is placeholder rods in the skeleton shimmer, held
still while motion is reduced; with no bar the grid draws empty and reads
the no-data word. Fills the parent's width at the default chart height of
its layout, taller when a value or a down value lies below the baseline,
or at [customHeight], and keeps that height; the parent must give a
bounded width. A date label shows
two lines at most and ends in an ellipsis when cut. When the date rows would
leave the plot under half the height, or the today card would cover them,
the top date row hides first, then the bottom one. The bars move to new
values over the theme's motion, at once while `context.reducesMotion` is
true.

A mouse that rests anywhere in a bar's place reads that bar: a gray band
marks it from behind, and a small card names it, as [tooltip] says. A finger
or a pen reads by a tap or a sideways drag, with a light haptic tick at each
new bar; a vertical drag scrolls the page. What it read stays until a press
elsewhere, a scroll of the page, or data without that bar. A tap reaches the
app's own parent too. [showHover] turns all of this off, and [controller]
sets the bar from the app. With [onSelectionChanged] a click or a tap
selects the bar, and the parent hears no tap: it keeps a stronger band and
the other bars fade to 40% until the same again clears it.

## Keyboard

- Tab stops once at a chart that has a bar to read, with the focus ring
  around it
- Left and Right read the bar on that side of the screen; with none read,
  Right takes the first bar and Left the last, and in right-to-left text
  the other way around
- Home and End read the first and the last bar
- Up and Down scroll the page, or with a screen reader on read the next bar
  and the one before
- Enter and Space select the bar read, or clear it when it is the selected
  one, with [onSelectionChanged] only
- Escape clears the bar read, then the selected one, then goes on to the
  page, as every other key does

## Use when

- Comparing values side by side, such as a count per day or per category

## Don't use when

- The values split one whole into parts; use the pie chart instead
- The reader follows change over time; use [StratumLineChart] instead
- Each value stands alone as a share from 0 to 100; use
  [StratumChartBarItem] instead

## Accessibility

- Reads as one image whose summary names the chart type, the period, the
  today word with its weekday and day when it marks today, and the last
  bar's value, such as "Bar chart, Mar 1, 2025 to Mar 7, 2025,
  Latest 9", then the label of the threshold, or "Threshold 250" when it
  has none; reads the loading word while loading and the no-data word
  with no bar, then the today word with its weekday and day when it marks
  today
- Reads one node over each bar's slot, as "Mon, 4", so touch lands on the
  bar under the finger; with more than 32 bars, neighboring bars share a
  node read as first and last label, low, high, and last value
- Has one adjustable node between the summary and the bar nodes: a swipe up
  or down reads the next bar or the one before, every bar in turn, with its
  mark and card; it is the stop the keys use, named "Read values" or
  [readerLabel], and what it read clears when the reader leaves it
- With [onSelectionChanged] a double tap on that node selects the bar it
  reads, and each bar node is a button that selects its bar; both say
  "selected". A node of several bars does neither
- Reads both amounts of a bar with a `downValue` as given, each after its
  [seriesLabel] or [downSeriesLabel], as "May 2026, Income 7,000,
  Expense 4,000"
- [chartTypeLabel] replaces the type word, [thresholdLabel] replaces the
  threshold word, and [semanticsLabel] replaces the whole summary;
  [formatValue] words the values it reads
- Tells bars apart by more than color when the app pairs each with a
  [StratumChartLegend] entry or a text label beside the chart
- Holds the bars still while motion is reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumBarChartScenario = Scenario<StratumBarChart, BarChartKnobsArgs>;
typedef StratumBarChartDefaults = Defaults<StratumBarChart, BarChartKnobsArgs>;

class StratumBarChartStory extends Story<StratumBarChart, BarChartKnobsArgs> {
  StratumBarChartStory({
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

class BarChartKnobsArgs extends StoryArgs<StratumBarChart> {
  BarChartKnobsArgs({
    required Arg<RequiredPreset<List<StratumBar>>> bars,
    required Arg<RequiredPreset<DateTime>> from,
    required Arg<RequiredPreset<DateTime>> to,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> noDataLabel,
    Arg<StratumChartLayout>? layout,
    Arg<bool>? showNumbers,
    Arg<bool>? showGridRows,
    Arg<bool>? showBaseRow,
    Arg<bool>? showBackground,
    Arg<bool>? showTopDates,
    Arg<bool>? showBottomDates,
    required Arg<Preset<DateTime>> today,
    required Arg<Preset<String>> todayLabel,
    required Arg<Preset<StratumChartThreshold>> threshold,
    required Arg<Preset<String>> thresholdLabel,
    required Arg<RequiredPreset<double>> maxBarWidth,
    required Arg<Preset<String>> seriesLabel,
    required Arg<Preset<String>> downSeriesLabel,
    Arg<ColorEnum>? downColor,
    required Arg<Preset<String Function(num)>> formatValue,
    required Arg<Preset<String>> chartTypeLabel,
    required Arg<Preset<String>> semanticsLabel,
    required Arg<Preset<String>> readerLabel,
    required Arg<Preset<StratumChartController>> controller,
    Arg<bool>? showHover,
    required Arg<Preset<StratumChartTooltip>> tooltip,
    Arg<ColorEnum>? color,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
    Arg<bool>? selectable,
  }) : this.barsArg = $initArg('bars', bars, null)!,
       this.fromArg = $initArg('from', from, null)!,
       this.toArg = $initArg('to', to, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.noDataLabelArg = $initArg('noDataLabel', noDataLabel, null)!,
       this.layoutArg = $initArg(
         'layout',
         layout,
         EnumArg<StratumChartLayout>(
           StratumChartLayout.full,
           values: StratumChartLayout.values,
         ),
       )!,
       this.showNumbersArg = $initArg(
         'showNumbers',
         showNumbers,
         BoolArg(true),
       )!,
       this.showGridRowsArg = $initArg(
         'showGridRows',
         showGridRows,
         BoolArg(true),
       )!,
       this.showBaseRowArg = $initArg(
         'showBaseRow',
         showBaseRow,
         BoolArg(true),
       )!,
       this.showBackgroundArg = $initArg(
         'showBackground',
         showBackground,
         BoolArg(false),
       )!,
       this.showTopDatesArg = $initArg(
         'showTopDates',
         showTopDates,
         BoolArg(true),
       )!,
       this.showBottomDatesArg = $initArg(
         'showBottomDates',
         showBottomDates,
         BoolArg(true),
       )!,
       this.todayArg = $initArg('today', today, null)!,
       this.todayLabelArg = $initArg('todayLabel', todayLabel, null)!,
       this.thresholdArg = $initArg('threshold', threshold, null)!,
       this.thresholdLabelArg = $initArg(
         'thresholdLabel',
         thresholdLabel,
         null,
       )!,
       this.maxBarWidthArg = $initArg('maxBarWidth', maxBarWidth, null)!,
       this.seriesLabelArg = $initArg('seriesLabel', seriesLabel, null)!,
       this.downSeriesLabelArg = $initArg(
         'downSeriesLabel',
         downSeriesLabel,
         null,
       )!,
       this.downColorArg = $initArg(
         'downColor',
         downColor,
         EnumArg<ColorEnum>(ColorEnum.red, values: ColorEnum.values),
       )!,
       this.formatValueArg = $initArg('formatValue', formatValue, null)!,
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
       this.readerLabelArg = $initArg('readerLabel', readerLabel, null)!,
       this.controllerArg = $initArg('controller', controller, null)!,
       this.showHoverArg = $initArg('showHover', showHover, BoolArg(true))!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
       this.colorArg = $initArg(
         'color',
         color,
         EnumArg<ColorEnum>(ColorEnum.brand, values: ColorEnum.values),
       )!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.selectableArg = $initArg('selectable', selectable, BoolArg(false))!;

  BarChartKnobsArgs.fixed({
    required RequiredPreset<List<StratumBar>> bars,
    required RequiredPreset<DateTime> from,
    required RequiredPreset<DateTime> to,
    required Preset<String> loadingLabel,
    required Preset<String> noDataLabel,
    StratumChartLayout layout = StratumChartLayout.full,
    bool showNumbers = true,
    bool showGridRows = true,
    bool showBaseRow = true,
    bool showBackground = false,
    bool showTopDates = true,
    bool showBottomDates = true,
    required Preset<DateTime> today,
    required Preset<String> todayLabel,
    required Preset<StratumChartThreshold> threshold,
    required Preset<String> thresholdLabel,
    required RequiredPreset<double> maxBarWidth,
    required Preset<String> seriesLabel,
    required Preset<String> downSeriesLabel,
    ColorEnum downColor = ColorEnum.red,
    required Preset<String Function(num)> formatValue,
    required Preset<String> chartTypeLabel,
    required Preset<String> semanticsLabel,
    required Preset<String> readerLabel,
    required Preset<StratumChartController> controller,
    bool showHover = true,
    required Preset<StratumChartTooltip> tooltip,
    ColorEnum color = ColorEnum.brand,
    required Preset<double> customHeight,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
    bool selectable = false,
  }) : this.barsArg = $initArg('bars', Arg.fixed(bars), null)!,
       this.fromArg = $initArg('from', Arg.fixed(from), null)!,
       this.toArg = $initArg('to', Arg.fixed(to), null)!,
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
       this.layoutArg = $initArg('layout', Arg.fixed(layout), null)!,
       this.showNumbersArg = $initArg(
         'showNumbers',
         Arg.fixed(showNumbers),
         null,
       )!,
       this.showGridRowsArg = $initArg(
         'showGridRows',
         Arg.fixed(showGridRows),
         null,
       )!,
       this.showBaseRowArg = $initArg(
         'showBaseRow',
         Arg.fixed(showBaseRow),
         null,
       )!,
       this.showBackgroundArg = $initArg(
         'showBackground',
         Arg.fixed(showBackground),
         null,
       )!,
       this.showTopDatesArg = $initArg(
         'showTopDates',
         Arg.fixed(showTopDates),
         null,
       )!,
       this.showBottomDatesArg = $initArg(
         'showBottomDates',
         Arg.fixed(showBottomDates),
         null,
       )!,
       this.todayArg = $initArg('today', Arg.fixed(today), null)!,
       this.todayLabelArg = $initArg(
         'todayLabel',
         Arg.fixed(todayLabel),
         null,
       )!,
       this.thresholdArg = $initArg('threshold', Arg.fixed(threshold), null)!,
       this.thresholdLabelArg = $initArg(
         'thresholdLabel',
         Arg.fixed(thresholdLabel),
         null,
       )!,
       this.maxBarWidthArg = $initArg(
         'maxBarWidth',
         Arg.fixed(maxBarWidth),
         null,
       )!,
       this.seriesLabelArg = $initArg(
         'seriesLabel',
         Arg.fixed(seriesLabel),
         null,
       )!,
       this.downSeriesLabelArg = $initArg(
         'downSeriesLabel',
         Arg.fixed(downSeriesLabel),
         null,
       )!,
       this.downColorArg = $initArg('downColor', Arg.fixed(downColor), null)!,
       this.formatValueArg = $initArg(
         'formatValue',
         Arg.fixed(formatValue),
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
       this.readerLabelArg = $initArg(
         'readerLabel',
         Arg.fixed(readerLabel),
         null,
       )!,
       this.controllerArg = $initArg(
         'controller',
         Arg.fixed(controller),
         null,
       )!,
       this.showHoverArg = $initArg('showHover', Arg.fixed(showHover), null)!,
       this.tooltipArg = $initArg('tooltip', Arg.fixed(tooltip), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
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
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.selectableArg = $initArg(
         'selectable',
         Arg.fixed(selectable),
         null,
       )!;

  final Arg<RequiredPreset<List<StratumBar>>> barsArg;

  final Arg<RequiredPreset<DateTime>> fromArg;

  final Arg<RequiredPreset<DateTime>> toArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> noDataLabelArg;

  final Arg<StratumChartLayout> layoutArg;

  final Arg<bool> showNumbersArg;

  final Arg<bool> showGridRowsArg;

  final Arg<bool> showBaseRowArg;

  final Arg<bool> showBackgroundArg;

  final Arg<bool> showTopDatesArg;

  final Arg<bool> showBottomDatesArg;

  final Arg<Preset<DateTime>> todayArg;

  final Arg<Preset<String>> todayLabelArg;

  final Arg<Preset<StratumChartThreshold>> thresholdArg;

  final Arg<Preset<String>> thresholdLabelArg;

  final Arg<RequiredPreset<double>> maxBarWidthArg;

  final Arg<Preset<String>> seriesLabelArg;

  final Arg<Preset<String>> downSeriesLabelArg;

  final Arg<ColorEnum> downColorArg;

  final Arg<Preset<String Function(num)>> formatValueArg;

  final Arg<Preset<String>> chartTypeLabelArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<Preset<String>> readerLabelArg;

  final Arg<Preset<StratumChartController>> controllerArg;

  final Arg<bool> showHoverArg;

  final Arg<Preset<StratumChartTooltip>> tooltipArg;

  final Arg<ColorEnum> colorArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<bool> selectableArg;

  RequiredPreset<List<StratumBar>> get bars => barsArg.value;

  RequiredPreset<DateTime> get from => fromArg.value;

  RequiredPreset<DateTime> get to => toArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get noDataLabel => noDataLabelArg.value;

  StratumChartLayout get layout => layoutArg.value;

  bool get showNumbers => showNumbersArg.value;

  bool get showGridRows => showGridRowsArg.value;

  bool get showBaseRow => showBaseRowArg.value;

  bool get showBackground => showBackgroundArg.value;

  bool get showTopDates => showTopDatesArg.value;

  bool get showBottomDates => showBottomDatesArg.value;

  Preset<DateTime> get today => todayArg.value;

  Preset<String> get todayLabel => todayLabelArg.value;

  Preset<StratumChartThreshold> get threshold => thresholdArg.value;

  Preset<String> get thresholdLabel => thresholdLabelArg.value;

  RequiredPreset<double> get maxBarWidth => maxBarWidthArg.value;

  Preset<String> get seriesLabel => seriesLabelArg.value;

  Preset<String> get downSeriesLabel => downSeriesLabelArg.value;

  ColorEnum get downColor => downColorArg.value;

  Preset<String Function(num)> get formatValue => formatValueArg.value;

  Preset<String> get chartTypeLabel => chartTypeLabelArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  Preset<String> get readerLabel => readerLabelArg.value;

  Preset<StratumChartController> get controller => controllerArg.value;

  bool get showHover => showHoverArg.value;

  Preset<StratumChartTooltip> get tooltip => tooltipArg.value;

  ColorEnum get color => colorArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  bool get selectable => selectableArg.value;

  @override
  List<Arg?> get list => [
    barsArg,
    fromArg,
    toArg,
    loadingLabelArg,
    noDataLabelArg,
    layoutArg,
    showNumbersArg,
    showGridRowsArg,
    showBaseRowArg,
    showBackgroundArg,
    showTopDatesArg,
    showBottomDatesArg,
    todayArg,
    todayLabelArg,
    thresholdArg,
    thresholdLabelArg,
    maxBarWidthArg,
    seriesLabelArg,
    downSeriesLabelArg,
    downColorArg,
    formatValueArg,
    chartTypeLabelArg,
    semanticsLabelArg,
    readerLabelArg,
    controllerArg,
    showHoverArg,
    tooltipArg,
    colorArg,
    customHeightArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    selectableArg,
  ];
}
