// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'status_dot.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumStatusDot, StoryArgs<StratumStatusDot>>;
typedef _Scenario = StratumStatusDotScenario;
typedef _Defaults = StratumStatusDotDefaults;
typedef _Story = StratumStatusDotStory;
typedef _Args = StatusDotKnobsArgs;
final StratumStatusDotComponent =
    Component<StratumStatusDot, StoryArgs<StratumStatusDot>>(
      name: componentMeta.name ?? 'StratumStatusDot',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows the smallest presence signal: a plain dot with no visible text, for
spots too tight for text.

Also called: Presence Indicator. It names its status in [semanticsLabel];
[StratumStatusDot.decorative] drops the name for a dot whose nearby words
already say what it means, such as the dot inside the status indicator.

[color] picks the hue and takes the theme's icon color of it. Figma draws
the dot at one side whatever [size] is. [customSize] sets the side itself.

## Use when

- Showing presence beside a name in a dense list where a label would not
  fit

## Don't use when

- The signal rings an avatar; use the avatar status ring instead
- The dot must be understood on its own; use the status indicator instead
- The value is a count; use the counter instead

## Accessibility

- Reads [semanticsLabel], such as "Online", as one node; an empty label
  stops a debug build
- Adds no node for [StratumStatusDot.decorative]; use it only beside text
  that names the status: color alone never carries the meaning
- Takes no focus and no tap''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumStatusDotScenario =
    Scenario<StratumStatusDot, StatusDotKnobsArgs>;
typedef StratumStatusDotDefaults =
    Defaults<StratumStatusDot, StatusDotKnobsArgs>;

class StratumStatusDotStory
    extends Story<StratumStatusDot, StatusDotKnobsArgs> {
  StratumStatusDotStory({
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

class StatusDotKnobsArgs extends StoryArgs<StratumStatusDot> {
  StatusDotKnobsArgs({
    required Arg<RequiredPreset<String>> semanticsLabel,
    Arg<ColorEnum>? color,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumStatusDotMetrics>> metrics,
    Arg<bool>? decorative,
  }) : this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
         null,
       )!,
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
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.decorativeArg = $initArg('decorative', decorative, BoolArg(false))!;

  StatusDotKnobsArgs.fixed({
    required RequiredPreset<String> semanticsLabel,
    ColorEnum color = ColorEnum.brand,
    WidgetSize? size = null,
    required Preset<double> customSize,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumStatusDotMetrics> metrics,
    bool decorative = false,
  }) : this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         Arg.fixed(semanticsLabel),
         null,
       )!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customSizeArg = $initArg(
         'customSize',
         Arg.fixed(customSize),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.decorativeArg = $initArg(
         'decorative',
         Arg.fixed(decorative),
         null,
       )!;

  final Arg<RequiredPreset<String>> semanticsLabelArg;

  final Arg<ColorEnum> colorArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumStatusDotMetrics>> metricsArg;

  final Arg<bool> decorativeArg;

  RequiredPreset<String> get semanticsLabel => semanticsLabelArg.value;

  ColorEnum get color => colorArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumStatusDotMetrics> get metrics => metricsArg.value;

  bool get decorative => decorativeArg.value;

  @override
  List<Arg?> get list => [
    semanticsLabelArg,
    colorArg,
    sizeArg,
    customSizeArg,
    customStyleArg,
    metricsArg,
    decorativeArg,
  ];
}
