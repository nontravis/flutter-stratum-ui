// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chart_bar_item.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumChartBarItem, StoryArgs<StratumChartBarItem>>;
typedef _Scenario = StratumChartBarItemScenario;
typedef _Defaults = StratumChartBarItemDefaults;
typedef _Story = StratumChartBarItemStory;
typedef _Args = ChartBarItemKnobsArgs;
final StratumChartBarItemComponent =
    Component<StratumChartBarItem, StoryArgs<StratumChartBarItem>>(
      name: componentMeta.name ?? 'StratumChartBarItem',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws one vertical bar filled to a percent of its track, rounded at the
free end.

Also called: Chart Bar, Single Bar.

The bar grows from the bottom to [percent] of the item's height, in
[color]. [showBackground] draws the gray track behind it, [selected] draws
the selected look, and [loading] draws the bar as a shimmer at its percent.
Figma's hovered look is not drawn, since a chart takes no hover.

The item is 12 px wide, or [customWidth] from 12 to 40 px; a parent's tight
width wins over both.

## Use when

- Showing one share from 0 to 100 percent as a bar beside other bars of
  the same scale

## Don't use when

- The values split one whole into parts; use the pie chart instead
- The reader follows change over a sequence; use the line chart instead

## Accessibility

- Reads as one image whose value is its percent, such as "40%", formatted
  for the locale; reads "Loading" instead while [loading]
- Reads as selected while [selected]
- Takes no focus, no tap, and no hover
- Holds the shimmer still while reduced motion is on''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChartBarItemScenario =
    Scenario<StratumChartBarItem, ChartBarItemKnobsArgs>;
typedef StratumChartBarItemDefaults =
    Defaults<StratumChartBarItem, ChartBarItemKnobsArgs>;

class StratumChartBarItemStory
    extends Story<StratumChartBarItem, ChartBarItemKnobsArgs> {
  StratumChartBarItemStory({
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

class ChartBarItemKnobsArgs extends StoryArgs<StratumChartBarItem> {
  ChartBarItemKnobsArgs({
    Arg<int>? percent,
    Arg<bool>? showBackground,
    Arg<bool>? selected,
    Arg<ColorEnum>? color,
    required Arg<Preset<double>> customWidth,
    Arg<bool>? loading,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.percentArg = $initArg('percent', percent, IntArg(40))!,
       this.showBackgroundArg = $initArg(
         'showBackground',
         showBackground,
         BoolArg(true),
       )!,
       this.selectedArg = $initArg('selected', selected, BoolArg(false))!,
       this.colorArg = $initArg(
         'color',
         color,
         EnumArg<ColorEnum>(ColorEnum.brand, values: ColorEnum.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  ChartBarItemKnobsArgs.fixed({
    int percent = 40,
    bool showBackground = true,
    bool selected = false,
    ColorEnum color = ColorEnum.brand,
    required Preset<double> customWidth,
    bool loading = false,
    required Preset<WidgetStyle> customStyle,
  }) : this.percentArg = $initArg('percent', Arg.fixed(percent), null)!,
       this.showBackgroundArg = $initArg(
         'showBackground',
         Arg.fixed(showBackground),
         null,
       )!,
       this.selectedArg = $initArg('selected', Arg.fixed(selected), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<int> percentArg;

  final Arg<bool> showBackgroundArg;

  final Arg<bool> selectedArg;

  final Arg<ColorEnum> colorArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<bool> loadingArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  int get percent => percentArg.value;

  bool get showBackground => showBackgroundArg.value;

  bool get selected => selectedArg.value;

  ColorEnum get color => colorArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  bool get loading => loadingArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    percentArg,
    showBackgroundArg,
    selectedArg,
    colorArg,
    customWidthArg,
    loadingArg,
    customStyleArg,
  ];
}
