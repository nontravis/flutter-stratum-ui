// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'text_skeleton.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumTextSkeleton, StoryArgs<StratumTextSkeleton>>;
typedef _Scenario = StratumTextSkeletonScenario;
typedef _Defaults = StratumTextSkeletonDefaults;
typedef _Story = StratumTextSkeletonStory;
typedef _Args = TextSkeletonKnobsArgs;
final StratumTextSkeletonComponent =
    Component<StratumTextSkeleton, StoryArgs<StratumTextSkeleton>>(
      name: componentMeta.name ?? 'StratumTextSkeleton',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Holds the place of one or more lines of text, such as a headline or a
paragraph, while the real copy loads.

Also called: Shimmer, Content Loader.

Draws a bar as tall as [fontSize] at the text scale, inside a row of
[metrics], else the Figma row of that size, at the same scale, so the layout
does not jump when the copy arrives. The bar is [length] of the
width, on the [align] side, which mirrors in right-to-left text. With
[lines] above one, every line but the last is full and the last takes
[length]; `random` picks each line's step from [seed], the same on every
platform. The parent must bound its width; a `Row` child needs an
`Expanded`. Runs one shimmer for all its lines on the theme's loading
colors when no skeleton mode surrounds it, holds the base color while
`context.reducesMotion` is true, and stays out of the semantics tree.

## Use when

- Lines of text arrive after a request and their rough number and length
  are known
- Several shapes show together; wrap them in one [StratumSkeleton], which
  paints them on one shimmer, where each bare shape runs its own

## Don't use when

- The loading content is a picture or a rectangular block; use
  [StratumSquareSkeleton] instead
- The loading content is round, such as a profile photo; use
  [StratumOvalSkeleton] instead
- A whole list of rows is loading; use [StratumListSkeleton] instead

## Accessibility

- Hides the bar from screen readers; mark the region busy from the
  skeleton mode or from the app
- Honors reduced motion by showing the shape without the shimmer''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTextSkeletonScenario =
    Scenario<StratumTextSkeleton, TextSkeletonKnobsArgs>;
typedef StratumTextSkeletonDefaults =
    Defaults<StratumTextSkeleton, TextSkeletonKnobsArgs>;

class StratumTextSkeletonStory
    extends Story<StratumTextSkeleton, TextSkeletonKnobsArgs> {
  StratumTextSkeletonStory({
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

class TextSkeletonKnobsArgs extends StoryArgs<StratumTextSkeleton> {
  TextSkeletonKnobsArgs({
    Arg<FontSize>? fontSize,
    Arg<StratumTextSkeletonLength>? length,
    Arg<StratumTextSkeletonAlign>? align,
    Arg<int>? lines,
    Arg<int>? seed,
    Arg<int>? shimmerDuration,
    Arg<double>? shimmerBand,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumTextSkeletonMetrics>> metrics,
  }) : this.fontSizeArg = $initArg(
         'fontSize',
         fontSize,
         EnumArg<FontSize>(FontSize.s16, values: FontSize.values),
       )!,
       this.lengthArg = $initArg(
         'length',
         length,
         EnumArg<StratumTextSkeletonLength>(
           StratumTextSkeletonLength.threeFifths,
           values: StratumTextSkeletonLength.values,
         ),
       )!,
       this.alignArg = $initArg(
         'align',
         align,
         EnumArg<StratumTextSkeletonAlign>(
           StratumTextSkeletonAlign.start,
           values: StratumTextSkeletonAlign.values,
         ),
       )!,
       this.linesArg = $initArg('lines', lines, IntArg(1))!,
       this.seedArg = $initArg('seed', seed, IntArg(0))!,
       this.shimmerDurationArg = $initArg(
         'shimmerDuration',
         shimmerDuration,
         IntArg(defaultShimmerMilliseconds),
       )!,
       this.shimmerBandArg = $initArg(
         'shimmerBand',
         shimmerBand,
         DoubleArg(defaultShimmerBand),
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  TextSkeletonKnobsArgs.fixed({
    FontSize fontSize = FontSize.s16,
    StratumTextSkeletonLength length = StratumTextSkeletonLength.threeFifths,
    StratumTextSkeletonAlign align = StratumTextSkeletonAlign.start,
    int lines = 1,
    int seed = 0,
    int shimmerDuration = defaultShimmerMilliseconds,
    double shimmerBand = defaultShimmerBand,
    ThemeMode? themeMode = null,
    required Preset<StratumTextSkeletonMetrics> metrics,
  }) : this.fontSizeArg = $initArg('fontSize', Arg.fixed(fontSize), null)!,
       this.lengthArg = $initArg('length', Arg.fixed(length), null)!,
       this.alignArg = $initArg('align', Arg.fixed(align), null)!,
       this.linesArg = $initArg('lines', Arg.fixed(lines), null)!,
       this.seedArg = $initArg('seed', Arg.fixed(seed), null)!,
       this.shimmerDurationArg = $initArg(
         'shimmerDuration',
         Arg.fixed(shimmerDuration),
         null,
       )!,
       this.shimmerBandArg = $initArg(
         'shimmerBand',
         Arg.fixed(shimmerBand),
         null,
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<FontSize> fontSizeArg;

  final Arg<StratumTextSkeletonLength> lengthArg;

  final Arg<StratumTextSkeletonAlign> alignArg;

  final Arg<int> linesArg;

  final Arg<int> seedArg;

  final Arg<int> shimmerDurationArg;

  final Arg<double> shimmerBandArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumTextSkeletonMetrics>> metricsArg;

  FontSize get fontSize => fontSizeArg.value;

  StratumTextSkeletonLength get length => lengthArg.value;

  StratumTextSkeletonAlign get align => alignArg.value;

  int get lines => linesArg.value;

  int get seed => seedArg.value;

  int get shimmerDuration => shimmerDurationArg.value;

  double get shimmerBand => shimmerBandArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumTextSkeletonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    fontSizeArg,
    lengthArg,
    alignArg,
    linesArg,
    seedArg,
    shimmerDurationArg,
    shimmerBandArg,
    themeModeArg,
    metricsArg,
  ];
}
