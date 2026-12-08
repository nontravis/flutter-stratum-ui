// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'counter.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumCounter, StoryArgs<StratumCounter>>;
typedef _Scenario = StratumCounterScenario;
typedef _Defaults = StratumCounterDefaults;
typedef _Story = StratumCounterStory;
typedef _Args = CounterKnobsArgs;
final StratumCounterComponent =
    Component<StratumCounter, StoryArgs<StratumCounter>>(
      name: componentMeta.name ?? 'StratumCounter',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a number as a compact badge, such as unread messages, pending items,
or active filters.

Also called: Count Badge, Notification Badge. A circle at one or two
digits; it stretches to a pill for wider text.

Shows [count], or `"$max+"` once [count] passes [max]; a negative [count]
shows as given. [variant] picks one of the three Figma looks, [color] the
hue, black, or white through [badgeColor].

A filled counter whose `primary-on-color` text has a contrast under 4.5:1
against its fill draws the theme's text shadow under the number. That is a
look, not a pass: on most hues, the filled text falls under 4.5:1, as does
the gray text of the outline and subtle looks. Set [customStyle]'s
`labelColor` to a color that passes.

## Use when

- Showing an unread count on a navigation item, inbox, or notification bell

## Don't use when

- The value is text, such as a status; use the badge instead
- The value is something the user picked and can remove; use the tag
  instead
- Only the presence of something new matters, not how many; use the status
  dot instead

## Accessibility

- Reads the shown text; [semanticsLabel], such as "3 unread messages",
  replaces it so the number is announced with what it counts
- Takes no focus and no tap; the digits carry the meaning, never the color''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCounterScenario = Scenario<StratumCounter, CounterKnobsArgs>;
typedef StratumCounterDefaults = Defaults<StratumCounter, CounterKnobsArgs>;

class StratumCounterStory extends Story<StratumCounter, CounterKnobsArgs> {
  StratumCounterStory({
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

class CounterKnobsArgs extends StoryArgs<StratumCounter> {
  CounterKnobsArgs({
    Arg<int>? count,
    Arg<int>? max,
    Arg<StratumCounterVariant>? variant,
    Arg<StratumBadgeColor>? color,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<String>> semanticsLabel,
    required Arg<Preset<StratumCounterMetrics>> metrics,
    required Arg<Preset<StratumChipStyle>> customStyle,
  }) : this.countArg = $initArg('count', count, IntArg(3))!,
       this.maxArg = $initArg('max', max, IntArg(99))!,
       this.variantArg = $initArg(
         'variant',
         variant,
         EnumArg<StratumCounterVariant>(
           StratumCounterVariant.filled,
           values: StratumCounterVariant.values,
         ),
       )!,
       this.colorArg = $initArg(
         'color',
         color,
         EnumArg<StratumBadgeColor>(
           StratumBadgeColor.brand,
           values: StratumBadgeColor.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
         null,
       )!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  CounterKnobsArgs.fixed({
    int count = 3,
    int max = 99,
    StratumCounterVariant variant = StratumCounterVariant.filled,
    StratumBadgeColor color = StratumBadgeColor.brand,
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
    required Preset<String> semanticsLabel,
    required Preset<StratumCounterMetrics> metrics,
    required Preset<StratumChipStyle> customStyle,
  }) : this.countArg = $initArg('count', Arg.fixed(count), null)!,
       this.maxArg = $initArg('max', Arg.fixed(max), null)!,
       this.variantArg = $initArg('variant', Arg.fixed(variant), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!,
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
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         Arg.fixed(semanticsLabel),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<int> countArg;

  final Arg<int> maxArg;

  final Arg<StratumCounterVariant> variantArg;

  final Arg<StratumBadgeColor> colorArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<Preset<StratumCounterMetrics>> metricsArg;

  final Arg<Preset<StratumChipStyle>> customStyleArg;

  int get count => countArg.value;

  int get max => maxArg.value;

  StratumCounterVariant get variant => variantArg.value;

  StratumBadgeColor get color => colorArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  Preset<StratumCounterMetrics> get metrics => metricsArg.value;

  Preset<StratumChipStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    countArg,
    maxArg,
    variantArg,
    colorArg,
    sizeArg,
    customHeightArg,
    customWidthArg,
    themeModeArg,
    semanticsLabelArg,
    metricsArg,
    customStyleArg,
  ];
}
