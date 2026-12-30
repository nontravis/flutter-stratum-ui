// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'line_chart.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumLineChart, StoryArgs<StratumLineChart>>;
typedef _Scenario = StratumLineChartScenario;
typedef _Defaults = StratumLineChartDefaults;
typedef _Story = StratumLineChartStory;
typedef _Args = LineChartKnobsArgs;
final StratumLineChartComponent =
    Component<StratumLineChart, StoryArgs<StratumLineChart>>(
      name: componentMeta.name ?? 'StratumLineChart',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws one or more series of values over a period as lines, each in its
own color, with an optional gradient area under a line.

Also called: Line Graph, Trend Chart.

Each [StratumLineSeries] draws in its `color` and, when its `showArea` is
true, fills the area under it with that color fading out. Points sit at
their date and time over the whole days from [from] to [to], so a point at
any hour of the [to] day is inside; a point outside the period is dropped (a
debug assert reports it). Series share one value range that spans every
value and zero, rounded out to the y ticks; a chart whose values are all
equal draws a flat line. Value rows at the ticks run under the lines, each
with its number at the start; [layout], [showNumbers], [showGridRows], and
[showBaseRow] thin or hide them, and [formatValue] words the numbers.
[showTopDates] and [showBottomDates] label the first and last date of the
period above and below the plot. [showDiff] marks the change of the first
series, from its first point or [compareValue] to its last, with a dashed
arrow and its percent. [threshold] draws a dashed line at a value that
matters. With [curve] in steps every line holds a value until
the next point, then jumps, and [showDots] puts a dot at each change.
A point with a [StratumLinePoint.pinnedLabel] shows its own dot and words at
all times: above the dot, or below it with no room above, inside the plot's
sides. The words hide, and the dot stays, when they would meet those of an
earlier point, the change marker, or the today card on both sides.
While [loading] the plot is a placeholder line in the skeleton shimmer, held
still while motion is reduced; with no point in the period the grid draws
with no lines and reads the no-data word. Fills the parent's width at the
default chart height of its layout, taller when a value is below zero, or
at [customHeight], and keeps that height; the parent must give a bounded
width. A date label shows two lines at most and
ends in an ellipsis when cut. The change marker gives way in a frame
shorter than its percent, whether [customHeight] or the parent sets it, and
the summary still reads the change. When the date rows would leave the plot
under half the height, or the today card would cover them, the top date row
hides first, then the bottom one. The lines move to new
values over the theme's motion, at once while `context.reducesMotion` is
true.

A mouse that rests on the plot reads the date nearest to it, or in steps the
last date before it: a dashed line marks the date, a dot each line with a
value there, and a small card names them, as [tooltip] says. A finger or a
pen reads by a tap or a sideways drag, with a light haptic tick at each new
date; a vertical drag scrolls the page. What it read stays until a press
elsewhere, a scroll of the page, or data without that date. A tap reaches
the app's own parent too. [showHover] turns all of this off, and
[controller] sets the date from the app. With [onSelectionChanged] a click
or a tap selects the date, and the parent hears no tap: it keeps a solid
line and a ring around each of its dots until the same again clears it.
A whole line that a [StratumChartLegend] on the same [controller] reads or
selects fades the other lines to 40%.

## Keyboard

- Tab stops once at a chart that has a date to read, with the focus ring
  around it
- Left and Right read the date on that side of the screen; with none read,
  Right takes the first date and Left the last, and in right-to-left text
  the other way around
- Home and End read the first and the last date
- Up and Down scroll the page, or with a screen reader on read the next date
  and the one before
- Enter and Space select the date read, or clear it when it is the selected
  one, with [onSelectionChanged] only
- Escape clears the date read, then the selected one, then goes on to the
  page, as every other key does

## Use when

- Showing how one or more values change over a period

## Don't use when

- The values split one whole into parts; use the pie chart instead
- Each value stands alone as a share from 0 to 100; use
  [StratumChartBarItem] instead

## Accessibility

- Reads the loading word while loading and the no-data word with no point
  in the period, then the today word with its weekday and day when it marks
  today; else reads as one image whose summary names the chart
  type, the period, the today word with its weekday and day when it marks
  today, the latest value of the first series, and the change marker's
  change, such as "Line chart, Mar 1, 2025 to Mar 31, 2025,
  Latest 5, Up 1.54 percent", then the label of the threshold, or
  "Threshold 250" when it has none
- Reads one node for each series after the summary when there are two or
  more, naming its `label` (or "Series 1" by place), point count, low,
  high, and latest value; each series and each point has its own stretch
  of the plot, so touch lands on the point under the finger
- Reads at most 32 point nodes: when the points fit each reads its date and
  value, as "Mar 1, 2025, 2"; with more, each series splits the period
  into equal runs read as first and last date, low, high, and last value;
  the words pinned to a point come last, shown or hidden
- Has one adjustable node between the summary and the other nodes when there
  is a date to read: a swipe up or down reads the next or the one before,
  every date in turn, with its mark and card, as "Mar 21, 2026, 4.4,
  up 33.33 percent"; it is the stop the keys use, named "Read values" or
  [readerLabel], and what it read clears when the reader leaves it
- With [onSelectionChanged] a double tap on that node selects the date it
  reads, and each point node is a button that selects its date; both say
  "selected". A node of several points does neither
- [chartTypeLabel] replaces the type word, [upLabel] and [downLabel]
  replace the change phrase, [thresholdLabel] replaces the threshold word,
  and [semanticsLabel] replaces the whole
  summary; [formatValue] words the values it reads
- Tells lines apart by more than color only when the app pairs each with a
  [StratumChartLegend] entry
- Holds the lines still while motion is reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumLineChartScenario =
    Scenario<StratumLineChart, LineChartKnobsArgs>;
typedef StratumLineChartDefaults =
    Defaults<StratumLineChart, LineChartKnobsArgs>;

class StratumLineChartStory
    extends Story<StratumLineChart, LineChartKnobsArgs> {
  StratumLineChartStory({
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

class LineChartKnobsArgs extends StoryArgs<StratumLineChart> {
  LineChartKnobsArgs({
    required Arg<RequiredPreset<List<StratumLineSeries>>> series,
    required Arg<RequiredPreset<DateTime>> from,
    required Arg<RequiredPreset<DateTime>> to,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> noDataLabel,
    Arg<StratumLineCurve>? curve,
    Arg<bool>? showDots,
    Arg<StratumChartLayout>? layout,
    Arg<bool>? showNumbers,
    Arg<bool>? showGridRows,
    Arg<bool>? showBaseRow,
    Arg<bool>? showTopDates,
    Arg<bool>? showBottomDates,
    required Arg<Preset<DateTime>> today,
    required Arg<Preset<String>> todayLabel,
    required Arg<Preset<StratumChartThreshold>> threshold,
    required Arg<Preset<String>> thresholdLabel,
    Arg<bool>? showDiff,
    required Arg<Preset<num>> compareValue,
    required Arg<Preset<String Function(num)>> formatValue,
    required Arg<Preset<String>> chartTypeLabel,
    required Arg<Preset<String>> semanticsLabel,
    required Arg<Preset<String>> readerLabel,
    required Arg<Preset<String>> upLabel,
    required Arg<Preset<String>> downLabel,
    required Arg<Preset<StratumChartController>> controller,
    Arg<bool>? showHover,
    required Arg<Preset<StratumChartTooltip>> tooltip,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
    Arg<bool>? selectable,
  }) : this.seriesArg = $initArg('series', series, null)!,
       this.fromArg = $initArg('from', from, null)!,
       this.toArg = $initArg('to', to, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.noDataLabelArg = $initArg('noDataLabel', noDataLabel, null)!,
       this.curveArg = $initArg(
         'curve',
         curve,
         EnumArg<StratumLineCurve>(
           StratumLineCurve.linear,
           values: StratumLineCurve.values,
         ),
       )!,
       this.showDotsArg = $initArg('showDots', showDots, BoolArg(false))!,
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
       this.showDiffArg = $initArg('showDiff', showDiff, BoolArg(false))!,
       this.compareValueArg = $initArg('compareValue', compareValue, null)!,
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
       this.upLabelArg = $initArg('upLabel', upLabel, null)!,
       this.downLabelArg = $initArg('downLabel', downLabel, null)!,
       this.controllerArg = $initArg('controller', controller, null)!,
       this.showHoverArg = $initArg('showHover', showHover, BoolArg(true))!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.selectableArg = $initArg('selectable', selectable, BoolArg(false))!;

  LineChartKnobsArgs.fixed({
    required RequiredPreset<List<StratumLineSeries>> series,
    required RequiredPreset<DateTime> from,
    required RequiredPreset<DateTime> to,
    required Preset<String> loadingLabel,
    required Preset<String> noDataLabel,
    StratumLineCurve curve = StratumLineCurve.linear,
    bool showDots = false,
    StratumChartLayout layout = StratumChartLayout.full,
    bool showNumbers = true,
    bool showGridRows = true,
    bool showBaseRow = true,
    bool showTopDates = true,
    bool showBottomDates = true,
    required Preset<DateTime> today,
    required Preset<String> todayLabel,
    required Preset<StratumChartThreshold> threshold,
    required Preset<String> thresholdLabel,
    bool showDiff = false,
    required Preset<num> compareValue,
    required Preset<String Function(num)> formatValue,
    required Preset<String> chartTypeLabel,
    required Preset<String> semanticsLabel,
    required Preset<String> readerLabel,
    required Preset<String> upLabel,
    required Preset<String> downLabel,
    required Preset<StratumChartController> controller,
    bool showHover = true,
    required Preset<StratumChartTooltip> tooltip,
    required Preset<double> customHeight,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
    bool selectable = false,
  }) : this.seriesArg = $initArg('series', Arg.fixed(series), null)!,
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
       this.curveArg = $initArg('curve', Arg.fixed(curve), null)!,
       this.showDotsArg = $initArg('showDots', Arg.fixed(showDots), null)!,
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
       this.showDiffArg = $initArg('showDiff', Arg.fixed(showDiff), null)!,
       this.compareValueArg = $initArg(
         'compareValue',
         Arg.fixed(compareValue),
         null,
       )!,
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
       this.upLabelArg = $initArg('upLabel', Arg.fixed(upLabel), null)!,
       this.downLabelArg = $initArg('downLabel', Arg.fixed(downLabel), null)!,
       this.controllerArg = $initArg(
         'controller',
         Arg.fixed(controller),
         null,
       )!,
       this.showHoverArg = $initArg('showHover', Arg.fixed(showHover), null)!,
       this.tooltipArg = $initArg('tooltip', Arg.fixed(tooltip), null)!,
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

  final Arg<RequiredPreset<List<StratumLineSeries>>> seriesArg;

  final Arg<RequiredPreset<DateTime>> fromArg;

  final Arg<RequiredPreset<DateTime>> toArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> noDataLabelArg;

  final Arg<StratumLineCurve> curveArg;

  final Arg<bool> showDotsArg;

  final Arg<StratumChartLayout> layoutArg;

  final Arg<bool> showNumbersArg;

  final Arg<bool> showGridRowsArg;

  final Arg<bool> showBaseRowArg;

  final Arg<bool> showTopDatesArg;

  final Arg<bool> showBottomDatesArg;

  final Arg<Preset<DateTime>> todayArg;

  final Arg<Preset<String>> todayLabelArg;

  final Arg<Preset<StratumChartThreshold>> thresholdArg;

  final Arg<Preset<String>> thresholdLabelArg;

  final Arg<bool> showDiffArg;

  final Arg<Preset<num>> compareValueArg;

  final Arg<Preset<String Function(num)>> formatValueArg;

  final Arg<Preset<String>> chartTypeLabelArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<Preset<String>> readerLabelArg;

  final Arg<Preset<String>> upLabelArg;

  final Arg<Preset<String>> downLabelArg;

  final Arg<Preset<StratumChartController>> controllerArg;

  final Arg<bool> showHoverArg;

  final Arg<Preset<StratumChartTooltip>> tooltipArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<bool> selectableArg;

  RequiredPreset<List<StratumLineSeries>> get series => seriesArg.value;

  RequiredPreset<DateTime> get from => fromArg.value;

  RequiredPreset<DateTime> get to => toArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get noDataLabel => noDataLabelArg.value;

  StratumLineCurve get curve => curveArg.value;

  bool get showDots => showDotsArg.value;

  StratumChartLayout get layout => layoutArg.value;

  bool get showNumbers => showNumbersArg.value;

  bool get showGridRows => showGridRowsArg.value;

  bool get showBaseRow => showBaseRowArg.value;

  bool get showTopDates => showTopDatesArg.value;

  bool get showBottomDates => showBottomDatesArg.value;

  Preset<DateTime> get today => todayArg.value;

  Preset<String> get todayLabel => todayLabelArg.value;

  Preset<StratumChartThreshold> get threshold => thresholdArg.value;

  Preset<String> get thresholdLabel => thresholdLabelArg.value;

  bool get showDiff => showDiffArg.value;

  Preset<num> get compareValue => compareValueArg.value;

  Preset<String Function(num)> get formatValue => formatValueArg.value;

  Preset<String> get chartTypeLabel => chartTypeLabelArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  Preset<String> get readerLabel => readerLabelArg.value;

  Preset<String> get upLabel => upLabelArg.value;

  Preset<String> get downLabel => downLabelArg.value;

  Preset<StratumChartController> get controller => controllerArg.value;

  bool get showHover => showHoverArg.value;

  Preset<StratumChartTooltip> get tooltip => tooltipArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  bool get selectable => selectableArg.value;

  @override
  List<Arg?> get list => [
    seriesArg,
    fromArg,
    toArg,
    loadingLabelArg,
    noDataLabelArg,
    curveArg,
    showDotsArg,
    layoutArg,
    showNumbersArg,
    showGridRowsArg,
    showBaseRowArg,
    showTopDatesArg,
    showBottomDatesArg,
    todayArg,
    todayLabelArg,
    thresholdArg,
    thresholdLabelArg,
    showDiffArg,
    compareValueArg,
    formatValueArg,
    chartTypeLabelArg,
    semanticsLabelArg,
    readerLabelArg,
    upLabelArg,
    downLabelArg,
    controllerArg,
    showHoverArg,
    tooltipArg,
    customHeightArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    selectableArg,
  ];
}
