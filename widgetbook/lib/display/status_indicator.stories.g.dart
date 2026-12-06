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
    Arg<StratumDotPosition>? dotPosition,
    Arg<int?>? maxLines,
    Arg<StratumStatusIndicatorVariant>? variant,
    Arg<ColorEnum>? color,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<StratumChipStyle>> customStyle,
    required Arg<Preset<StratumStatusIndicatorMetrics>> metrics,
    required Arg<Preset<StratumStatusDotMetrics>> statusDotMetrics,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.dotPositionArg = $initArg(
         'dotPosition',
         dotPosition,
         EnumArg<StratumDotPosition>(
           StratumDotPosition.start,
           values: StratumDotPosition.values,
         ),
       )!,
       this.maxLinesArg = $initArg('maxLines', maxLines, NullableIntArg(null))!,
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
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.statusDotMetricsArg = $initArg(
         'statusDotMetrics',
         statusDotMetrics,
         null,
       )!;

  StatusIndicatorKnobsArgs.fixed({
    required RequiredPreset<String> label,
    StratumDotPosition dotPosition = StratumDotPosition.start,
    int? maxLines = null,
    StratumStatusIndicatorVariant variant =
        StratumStatusIndicatorVariant.outline,
    ColorEnum color = ColorEnum.green,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    required Preset<StratumChipStyle> customStyle,
    required Preset<StratumStatusIndicatorMetrics> metrics,
    required Preset<StratumStatusDotMetrics> statusDotMetrics,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.dotPositionArg = $initArg(
         'dotPosition',
         Arg.fixed(dotPosition),
         null,
       )!,
       this.maxLinesArg = $initArg(
         'maxLines',
         maxLines == null ? null : Arg.fixed(maxLines),
         null,
       ),
       this.variantArg = $initArg('variant', Arg.fixed(variant), null)!,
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
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.statusDotMetricsArg = $initArg(
         'statusDotMetrics',
         Arg.fixed(statusDotMetrics),
         null,
       )!;

  final Arg<RequiredPreset<String>> labelArg;

  final Arg<StratumDotPosition> dotPositionArg;

  final Arg<int?>? maxLinesArg;

  final Arg<StratumStatusIndicatorVariant> variantArg;

  final Arg<ColorEnum> colorArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<StratumChipStyle>> customStyleArg;

  final Arg<Preset<StratumStatusIndicatorMetrics>> metricsArg;

  final Arg<Preset<StratumStatusDotMetrics>> statusDotMetricsArg;

  RequiredPreset<String> get label => labelArg.value;

  StratumDotPosition get dotPosition => dotPositionArg.value;

  int? get maxLines => maxLinesArg?.value;

  StratumStatusIndicatorVariant get variant => variantArg.value;

  ColorEnum get color => colorArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<StratumChipStyle> get customStyle => customStyleArg.value;

  Preset<StratumStatusIndicatorMetrics> get metrics => metricsArg.value;

  Preset<StratumStatusDotMetrics> get statusDotMetrics =>
      statusDotMetricsArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    dotPositionArg,
    maxLinesArg,
    variantArg,
    colorArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    customStyleArg,
    metricsArg,
    statusDotMetricsArg,
  ];
}
