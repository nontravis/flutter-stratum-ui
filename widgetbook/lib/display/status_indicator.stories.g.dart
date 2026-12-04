// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'status_indicator.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumStatusIndicator, StoryArgs<StratumStatusIndicator>>;
typedef _Scenario = StratumStatusIndicatorScenario;
typedef _Defaults = StratumStatusIndicatorDefaults;
typedef _Story = StratumStatusIndicatorStory;
typedef _Args = StatusIndicatorKnobsArgs;
final StratumStatusIndicatorComponent =
    Component<StratumStatusIndicator, StoryArgs<StratumStatusIndicator>>(
      name: componentMeta.name ?? 'StratumStatusIndicator',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Pairs a status dot with a short text label, so the status reads clearly
without relying on color.

Also called: Status Pill. Hugs its content at the theme's default size.
[color] picks the dot's hue and [dotPosition] its side of the label. A
[label] that does not fit ends in an ellipsis on one line at the unscaled
text size and wraps onto more lines once the platform enlarges text; a
[maxLines] limit and its ellipsis hold at every text scale. [customHeight]
sets the least height; the label and dot keep the largest step that fits it.
[customWidth] sets the width, wrapping the label inside it.

## Use when

- A status stands alone, such as in a settings panel, a detail view, or an
  empty screen, with no nearby text naming it

## Don't use when

- The signal rings an avatar; use the avatar status ring instead
- Nearby text already names the status; use the status dot instead

## Accessibility

- Reads the [label]; the dot is decorative and hidden from the screen
  reader, so the status is not read twice
- Give each status its own word, even when two statuses share a hue: color
  never carries the meaning alone
- Takes no focus and no tap''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumStatusIndicatorScenario =
    Scenario<StratumStatusIndicator, StatusIndicatorKnobsArgs>;
typedef StratumStatusIndicatorDefaults =
    Defaults<StratumStatusIndicator, StatusIndicatorKnobsArgs>;

class StratumStatusIndicatorStory
    extends Story<StratumStatusIndicator, StatusIndicatorKnobsArgs> {
  StratumStatusIndicatorStory({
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

class StatusIndicatorKnobsArgs extends StoryArgs<StratumStatusIndicator> {
  StatusIndicatorKnobsArgs({
    required Arg<RequiredPreset<String>> label,
    Arg<StratumStatusIndicatorVariant>? variant,
    Arg<ColorEnum>? color,
    Arg<StratumDotPosition>? dotPosition,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<int?>? maxLines,
    required Arg<Preset<StratumStatusIndicatorMetrics>> metrics,
    required Arg<Preset<StratumStatusDotMetrics>> statusDotMetrics,
    required Arg<Preset<StratumChipStyle>> customStyle,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.variantArg = $initArg(
         'variant',
         variant,
         EnumArg<StratumStatusIndicatorVariant>(
           StratumStatusIndicatorVariant.outline,
           values: StratumStatusIndicatorVariant.values,
         ),
       )!,
       this.colorArg = $initArg(
         'color',
         color,
         EnumArg<ColorEnum>(ColorEnum.green, values: ColorEnum.values),
       )!,
       this.dotPositionArg = $initArg(
         'dotPosition',
         dotPosition,
         EnumArg<StratumDotPosition>(
           StratumDotPosition.start,
           values: StratumDotPosition.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.maxLinesArg = $initArg('maxLines', maxLines, NullableIntArg(null))!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.statusDotMetricsArg = $initArg(
         'statusDotMetrics',
         statusDotMetrics,
         null,
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  StatusIndicatorKnobsArgs.fixed({
    required RequiredPreset<String> label,
    StratumStatusIndicatorVariant variant =
        StratumStatusIndicatorVariant.outline,
    ColorEnum color = ColorEnum.green,
    StratumDotPosition dotPosition = StratumDotPosition.start,
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    int? maxLines = null,
    required Preset<StratumStatusIndicatorMetrics> metrics,
    required Preset<StratumStatusDotMetrics> statusDotMetrics,
    required Preset<StratumChipStyle> customStyle,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.variantArg = $initArg('variant', Arg.fixed(variant), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
       this.dotPositionArg = $initArg(
         'dotPosition',
         Arg.fixed(dotPosition),
         null,
       )!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.maxLinesArg = $initArg(
         'maxLines',
         maxLines == null ? null : Arg.fixed(maxLines),
         null,
       ),
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.statusDotMetricsArg = $initArg(
         'statusDotMetrics',
         Arg.fixed(statusDotMetrics),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<String>> labelArg;

  final Arg<StratumStatusIndicatorVariant> variantArg;

  final Arg<ColorEnum> colorArg;

  final Arg<StratumDotPosition> dotPositionArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<int?>? maxLinesArg;

  final Arg<Preset<StratumStatusIndicatorMetrics>> metricsArg;

  final Arg<Preset<StratumStatusDotMetrics>> statusDotMetricsArg;

  final Arg<Preset<StratumChipStyle>> customStyleArg;

  RequiredPreset<String> get label => labelArg.value;

  StratumStatusIndicatorVariant get variant => variantArg.value;

  ColorEnum get color => colorArg.value;

  StratumDotPosition get dotPosition => dotPositionArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  int? get maxLines => maxLinesArg?.value;

  Preset<StratumStatusIndicatorMetrics> get metrics => metricsArg.value;

  Preset<StratumStatusDotMetrics> get statusDotMetrics =>
      statusDotMetricsArg.value;

  Preset<StratumChipStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    variantArg,
    colorArg,
    dotPositionArg,
    sizeArg,
    customHeightArg,
    customWidthArg,
    maxLinesArg,
    metricsArg,
    statusDotMetricsArg,
    customStyleArg,
  ];
}
