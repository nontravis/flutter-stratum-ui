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

[size] picks one of two steps: [WidgetSize.small], also taken for null,
draws an 8 px dot and 12 px text, and [WidgetSize.medium] a 12 px dot and
14 px text. Any other size takes the nearer step. The theme's default
widget size does not apply. [customWidth] sets the width, and
[customHeight] the least height, which the legend grows past with its text;
one of 24 px or more picks the medium step.

With a [controller] and a [place] the entry is tied to the chart on that
controller that has the item. A mouse on either lights both, and the other
tied entries fade to 40%; the selected item's entry has a border. An entry
of a whole line lights that line and fades the others. The entry of a
category looks read while a part of it is read or selected. A tap selects
the item, or clears the selected one, once the chart has an
`onSelectionChanged`, which hears it as it hears a tap on the chart. An
entry whose item no chart has, and one that is [loading], stay as with no
controller.

## Keyboard

- Tab stops at an entry that can be selected, with the focus ring around it
- Enter and Space select its item, or clear it when it is the selected one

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
- Is a button that says "selected" when its chart takes a selection, 44 px
  on iOS, 48 px on Android, and 24 px elsewhere at the least; else takes no
  focus and no tap
- Holds the shimmer still and changes its look at once while reduced motion
  is on''',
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
    required Arg<Preset<StratumChartController>> controller,
    required Arg<Preset<StratumChartPlace>> place,
    Arg<ColorEnum>? color,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.valueArg = $initArg('value', value, null)!,
       this.controllerArg = $initArg('controller', controller, null)!,
       this.placeArg = $initArg('place', place, null)!,
       this.colorArg = $initArg(
         'color',
         color,
         EnumArg<ColorEnum>(ColorEnum.brand, values: ColorEnum.values),
       )!,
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
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  ChartLegendKnobsArgs.fixed({
    required RequiredPreset<String> label,
    required Preset<String> value,
    required Preset<StratumChartController> controller,
    required Preset<StratumChartPlace> place,
    ColorEnum color = ColorEnum.brand,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.controllerArg = $initArg(
         'controller',
         Arg.fixed(controller),
         null,
       )!,
       this.placeArg = $initArg('place', Arg.fixed(place), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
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
       )!;

  final Arg<RequiredPreset<String>> labelArg;

  final Arg<Preset<String>> valueArg;

  final Arg<Preset<StratumChartController>> controllerArg;

  final Arg<Preset<StratumChartPlace>> placeArg;

  final Arg<ColorEnum> colorArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  RequiredPreset<String> get label => labelArg.value;

  Preset<String> get value => valueArg.value;

  Preset<StratumChartController> get controller => controllerArg.value;

  Preset<StratumChartPlace> get place => placeArg.value;

  ColorEnum get color => colorArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    valueArg,
    controllerArg,
    placeArg,
    colorArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
  ];
}
