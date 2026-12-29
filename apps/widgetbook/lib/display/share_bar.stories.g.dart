// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'share_bar.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumShareBar, StoryArgs<StratumShareBar>>;
typedef _Scenario = StratumShareBarScenario;
typedef _Defaults = StratumShareBarDefaults;
typedef _Story = StratumShareBarStory;
typedef _Args = ShareBarKnobsArgs;
final StratumShareBarComponent =
    Component<StratumShareBar, StoryArgs<StratumShareBar>>(
      name: componentMeta.name ?? 'StratumShareBar',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Splits one whole into parts by share, in one low bar as wide as its parent,
and shows what each part is made of in rows below it.

Also called: Proportion Bar, Stacked Bar.

Each [StratumShare] takes the part its `value` holds of the sum, in its
`color`, in the order given from the start side, 4 px from the next. A part
never draws under 8 px while there is room; its reading keeps the true
share. A value that is zero, negative, or not finite draws nothing; with no
value left the bar is one gray row. [size] sets the height: small 8,
medium 16, or large 32 px. New data moves the parts over the theme's
motion.

The `parts` of a share stand in a second row, inside its width and in shades
of its color, and their own parts in a third one. Each row is as high as
[size] says, 4 px from the next, while [customHeight] is the height of the
whole bar. A share with no parts leaves the place below it empty. New data
with another shape shows at once.

A mouse that rests on a part reads it: it stays full with the share it
belongs to and the parts it holds, the others fade to 40%, and a small card
above the bar names it alone, as [tooltip] says. A finger or a pen reads by
a tap or a sideways drag, with a light haptic tick at each new part; a
vertical drag scrolls the page. What it read stays until a press elsewhere,
a scroll of the page, or data without that part. Under an app root from
Stratum a touch counts in a strip around a low bar too, 44 px high on iOS,
48 on Android, and 24 elsewhere; the strip takes no room, and what stands in
it keeps its own taps. [showHover] turns the reading off, and [controller]
sets the part from the app or ties the bar to its legend. With
[onSelectionChanged] a click or a tap selects the part, and a parent hears
no tap: the part stays full and 2 px taller above and below until the same
again clears it.

The parent must give a bounded width, or [customWidth] must. More than six
shares, or parts of one parent, stop a debug build, and so do a fourth level
and parts that do not add up to their parent's value.

## Keyboard

- Tab stops once at a bar that has a part to read or select, with the focus
  ring around it
- Left and Right read the part on that side of the screen; with none read,
  Right takes the first part and Left the last, and in right-to-left text
  the other way around
- Home and End read the first and the last part, of the row being read
- Down reads the first part of the one read, and Up the one it belongs to;
  with one row both go on to the page
- Enter and Space select the part read, or clear it when it is the selected
  one, with [onSelectionChanged] only
- Escape clears the part read, then the selected one, then goes on to the
  page, as every other key does

## Use when

- Showing how one whole splits among 2 to 6 categories where a
  [StratumPieChart] has no room

## Don't use when

- The bar shows progress towards a goal; use [StratumProgressBar] instead
- The bar shows which stage is reached; use [StratumSegmentedBar] instead

## Accessibility

- Put a [StratumChartLegend] entry for each share beside the bar: it draws
  no legend, and color alone names no part. A share's entry looks read while
  one of its parts is read or selected
- Reads as one image, "Share bar", over one node for each part, such as
  "Food, 12,000, 50%", or "Food, Eating out, 4,080, 17%" for a part of a
  share, right after that share; reads the loading word while [loading], or
  the no-data word when no part is left
- Has one adjustable node before the part nodes, the stop the keys use,
  named "Read values" or [readerLabel]: a swipe up or down reads the next
  part or the one before, so a part too narrow for a finger is reached too
- With [onSelectionChanged] a double tap on that node or on a part's own
  node selects the part; both say "selected"
- Holds the shimmer still, and moves and fades the parts at once, while
  motion is reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumShareBarScenario = Scenario<StratumShareBar, ShareBarKnobsArgs>;
typedef StratumShareBarDefaults = Defaults<StratumShareBar, ShareBarKnobsArgs>;

class StratumShareBarStory extends Story<StratumShareBar, ShareBarKnobsArgs> {
  StratumShareBarStory({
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

class ShareBarKnobsArgs extends StoryArgs<StratumShareBar> {
  ShareBarKnobsArgs({
    required Arg<RequiredPreset<List<StratumShare>>> shares,
    required Arg<Preset<String>> periodLabel,
    required Arg<Preset<String Function(num)>> formatValue,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> noDataLabel,
    required Arg<Preset<String>> chartTypeLabel,
    required Arg<Preset<String>> semanticsLabel,
    required Arg<Preset<String>> readerLabel,
    required Arg<Preset<StratumChartController>> controller,
    Arg<bool>? showHover,
    required Arg<Preset<StratumChartTooltip>> tooltip,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
    Arg<bool>? selectable,
  }) : this.sharesArg = $initArg('shares', shares, null)!,
       this.periodLabelArg = $initArg('periodLabel', periodLabel, null)!,
       this.formatValueArg = $initArg('formatValue', formatValue, null)!,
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
       this.readerLabelArg = $initArg('readerLabel', readerLabel, null)!,
       this.controllerArg = $initArg('controller', controller, null)!,
       this.showHoverArg = $initArg('showHover', showHover, BoolArg(true))!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.selectableArg = $initArg('selectable', selectable, BoolArg(false))!;

  ShareBarKnobsArgs.fixed({
    required RequiredPreset<List<StratumShare>> shares,
    required Preset<String> periodLabel,
    required Preset<String Function(num)> formatValue,
    required Preset<String> loadingLabel,
    required Preset<String> noDataLabel,
    required Preset<String> chartTypeLabel,
    required Preset<String> semanticsLabel,
    required Preset<String> readerLabel,
    required Preset<StratumChartController> controller,
    bool showHover = true,
    required Preset<StratumChartTooltip> tooltip,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
    bool selectable = false,
  }) : this.sharesArg = $initArg('shares', Arg.fixed(shares), null)!,
       this.periodLabelArg = $initArg(
         'periodLabel',
         Arg.fixed(periodLabel),
         null,
       )!,
       this.formatValueArg = $initArg(
         'formatValue',
         Arg.fixed(formatValue),
         null,
       )!,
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

  final Arg<RequiredPreset<List<StratumShare>>> sharesArg;

  final Arg<Preset<String>> periodLabelArg;

  final Arg<Preset<String Function(num)>> formatValueArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> noDataLabelArg;

  final Arg<Preset<String>> chartTypeLabelArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<Preset<String>> readerLabelArg;

  final Arg<Preset<StratumChartController>> controllerArg;

  final Arg<bool> showHoverArg;

  final Arg<Preset<StratumChartTooltip>> tooltipArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<bool> selectableArg;

  RequiredPreset<List<StratumShare>> get shares => sharesArg.value;

  Preset<String> get periodLabel => periodLabelArg.value;

  Preset<String Function(num)> get formatValue => formatValueArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get noDataLabel => noDataLabelArg.value;

  Preset<String> get chartTypeLabel => chartTypeLabelArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  Preset<String> get readerLabel => readerLabelArg.value;

  Preset<StratumChartController> get controller => controllerArg.value;

  bool get showHover => showHoverArg.value;

  Preset<StratumChartTooltip> get tooltip => tooltipArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  bool get selectable => selectableArg.value;

  @override
  List<Arg?> get list => [
    sharesArg,
    periodLabelArg,
    formatValueArg,
    loadingLabelArg,
    noDataLabelArg,
    chartTypeLabelArg,
    semanticsLabelArg,
    readerLabelArg,
    controllerArg,
    showHoverArg,
    tooltipArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    selectableArg,
  ];
}
