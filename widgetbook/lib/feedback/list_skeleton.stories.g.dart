// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'list_skeleton.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumListSkeleton, StoryArgs<StratumListSkeleton>>;
typedef _Scenario = StratumListSkeletonScenario;
typedef _Defaults = StratumListSkeletonDefaults;
typedef _Story = StratumListSkeletonStory;
typedef _Args = ListSkeletonKnobsArgs;
final StratumListSkeletonComponent =
    Component<StratumListSkeleton, StoryArgs<StratumListSkeleton>>(
      name: componentMeta.name ?? 'StratumListSkeleton',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Holds the place of one row of a list, such as a feed item or a search
result, while it loads.

Also called: Shimmer, Content Loader.

Draws a rounded bar as wide as its parent and [dimension] logical px
tall, or fills the space its parent gives when [dimension] is null, so
the parent must bound it. Inside a Column or ListView, which leave a
height unbounded, give a [dimension]. Runs its own shimmer on the theme's
loading colors when no skeleton mode surrounds it, holds the base color
while `context.reducesMotion` is true, and stays out of the semantics
tree.

## Use when

- A list, feed, or table is loading and its rows share one layout
- Several shapes show together; wrap them in one [StratumSkeleton], which
  paints them on one shimmer, where each bare shape runs its own

## Don't use when

- One block of text is loading; use [StratumTextSkeleton] instead
- One picture or one round photo is loading; use [StratumSquareSkeleton]
  or [StratumOvalSkeleton] instead

## Accessibility

- Hides the shape from screen readers; mark the region busy from the
  skeleton mode or from the app
- Honors reduced motion by showing the shape without the shimmer''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumListSkeletonScenario =
    Scenario<StratumListSkeleton, ListSkeletonKnobsArgs>;
typedef StratumListSkeletonDefaults =
    Defaults<StratumListSkeleton, ListSkeletonKnobsArgs>;

class StratumListSkeletonStory
    extends Story<StratumListSkeleton, ListSkeletonKnobsArgs> {
  StratumListSkeletonStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    ListSkeletonKnobsArgs? args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(args: args ?? ListSkeletonKnobsArgs());
}

class ListSkeletonKnobsArgs extends StoryArgs<StratumListSkeleton> {
  ListSkeletonKnobsArgs({
    Arg<ThemeMode?>? themeMode,
    Arg<double?>? dimension,
    Arg<int>? shimmerDuration,
    Arg<double>? shimmerBand,
  }) : this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.dimensionArg = $initArg(
         'dimension',
         dimension,
         NullableDoubleArg(24),
       )!,
       this.shimmerDurationArg = $initArg(
         'shimmerDuration',
         shimmerDuration,
         IntArg(defaultShimmerMilliseconds),
       )!,
       this.shimmerBandArg = $initArg(
         'shimmerBand',
         shimmerBand,
         DoubleArg(defaultShimmerBand),
       )!;

  ListSkeletonKnobsArgs.fixed({
    ThemeMode? themeMode = null,
    double? dimension = 24,
    int shimmerDuration = defaultShimmerMilliseconds,
    double shimmerBand = defaultShimmerBand,
  }) : this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.dimensionArg = $initArg(
         'dimension',
         dimension == null ? null : Arg.fixed(dimension),
         null,
       ),
       this.shimmerDurationArg = $initArg(
         'shimmerDuration',
         Arg.fixed(shimmerDuration),
         null,
       )!,
       this.shimmerBandArg = $initArg(
         'shimmerBand',
         Arg.fixed(shimmerBand),
         null,
       )!;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<double?>? dimensionArg;

  final Arg<int> shimmerDurationArg;

  final Arg<double> shimmerBandArg;

  ThemeMode? get themeMode => themeModeArg?.value;

  double? get dimension => dimensionArg?.value;

  int get shimmerDuration => shimmerDurationArg.value;

  double get shimmerBand => shimmerBandArg.value;

  @override
  List<Arg?> get list => [
    themeModeArg,
    dimensionArg,
    shimmerDurationArg,
    shimmerBandArg,
  ];
}
