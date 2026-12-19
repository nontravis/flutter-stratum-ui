// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chart_arrow_diff.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumChartArrowDiff, StoryArgs<StratumChartArrowDiff>>;
typedef _Scenario = StratumChartArrowDiffScenario;
typedef _Defaults = StratumChartArrowDiffDefaults;
typedef _Story = StratumChartArrowDiffStory;
typedef _Args = ChartArrowDiffKnobsArgs;
final StratumChartArrowDiffComponent =
    Component<StratumChartArrowDiff, StoryArgs<StratumChartArrowDiff>>(
      name: componentMeta.name ?? 'StratumChartArrowDiff',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows the direction and size of a change between two chart values: a
dashed arrow and the signed [percent] beside it.

Also called: Chart Diff, Percent Change.

A [percent] above zero draws the arrow rising in the positive color with
a "+" sign and the text above it; below zero it draws the arrow falling in
the negative color with a "−" sign and the text below it. The text shows
two decimals in the locale's digits and decimal mark, such as "+1.54%".
A change that rounds to zero draws no arrow and shows "0.00%" in the
neutral text color. The widget hugs its content.

## Use when

- An annotation compares a current value with a prior value, target, or
  benchmark

## Don't use when

- The marker shows where estimates begin or where today sits on the time
  axis; use the estimate or today line instead

## Accessibility

- Reads as one node in words, such as "Up 1.54 percent", "Down 3.20
  percent", or "No change"; [upLabel], [downLabel], and [noChangeLabel]
  replace the whole phrase
- Direction never rests on color: the arrow's shape and the sign carry it
- Takes no focus and no tap, and moves nothing''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumChartArrowDiffScenario =
    Scenario<StratumChartArrowDiff, ChartArrowDiffKnobsArgs>;
typedef StratumChartArrowDiffDefaults =
    Defaults<StratumChartArrowDiff, ChartArrowDiffKnobsArgs>;

class StratumChartArrowDiffStory
    extends Story<StratumChartArrowDiff, ChartArrowDiffKnobsArgs> {
  StratumChartArrowDiffStory({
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

class ChartArrowDiffKnobsArgs extends StoryArgs<StratumChartArrowDiff> {
  ChartArrowDiffKnobsArgs({
    Arg<double>? percent,
    required Arg<Preset<String>> upLabel,
    required Arg<Preset<String>> downLabel,
    required Arg<Preset<String>> noChangeLabel,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.percentArg = $initArg('percent', percent, DoubleArg(1.54))!,
       this.upLabelArg = $initArg('upLabel', upLabel, null)!,
       this.downLabelArg = $initArg('downLabel', downLabel, null)!,
       this.noChangeLabelArg = $initArg('noChangeLabel', noChangeLabel, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  ChartArrowDiffKnobsArgs.fixed({
    double percent = 1.54,
    required Preset<String> upLabel,
    required Preset<String> downLabel,
    required Preset<String> noChangeLabel,
    required Preset<WidgetStyle> customStyle,
  }) : this.percentArg = $initArg('percent', Arg.fixed(percent), null)!,
       this.upLabelArg = $initArg('upLabel', Arg.fixed(upLabel), null)!,
       this.downLabelArg = $initArg('downLabel', Arg.fixed(downLabel), null)!,
       this.noChangeLabelArg = $initArg(
         'noChangeLabel',
         Arg.fixed(noChangeLabel),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<double> percentArg;

  final Arg<Preset<String>> upLabelArg;

  final Arg<Preset<String>> downLabelArg;

  final Arg<Preset<String>> noChangeLabelArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  double get percent => percentArg.value;

  Preset<String> get upLabel => upLabelArg.value;

  Preset<String> get downLabel => downLabelArg.value;

  Preset<String> get noChangeLabel => noChangeLabelArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    percentArg,
    upLabelArg,
    downLabelArg,
    noChangeLabelArg,
    customStyleArg,
  ];
}
