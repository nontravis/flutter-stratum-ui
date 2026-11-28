// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'square_skeleton.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumSquareSkeleton, StoryArgs<StratumSquareSkeleton>>;
typedef _Scenario = StratumSquareSkeletonScenario;
typedef _Defaults = StratumSquareSkeletonDefaults;
typedef _Story = StratumSquareSkeletonStory;
typedef _Args = SquareSkeletonKnobsArgs;
final StratumSquareSkeletonComponent =
    Component<StratumSquareSkeleton, StoryArgs<StratumSquareSkeleton>>(
      name: componentMeta.name ?? 'StratumSquareSkeleton',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Holds the place of a square or rectangular item, such as a thumbnail or a
card, while it loads.

Also called: Shimmer, Content Loader.

Draws a rounded square of [dimension] logical px, or fills the space its
parent gives when [dimension] is null, so the parent must bound it.
Inside a Column or ListView, which leave a height unbounded, give a
[dimension]. Runs its own shimmer on the theme's loading colors when no
skeleton mode surrounds it, holds the base color while
`context.reducesMotion` is true, and stays out of the semantics tree.

## Use when

- A picture, media tile, or icon box arrives after a request and its
  final dimensions are known
- Several shapes show together; wrap them in one [StratumSkeleton], which
  paints them on one shimmer, where each bare shape runs its own

## Don't use when

- The item is round; use [StratumOvalSkeleton] instead
- The item is lines of text; use [StratumTextSkeleton] instead
- A whole list of rows is loading; use [StratumListSkeleton] instead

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
typedef StratumSquareSkeletonScenario =
    Scenario<StratumSquareSkeleton, SquareSkeletonKnobsArgs>;
typedef StratumSquareSkeletonDefaults =
    Defaults<StratumSquareSkeleton, SquareSkeletonKnobsArgs>;

class StratumSquareSkeletonStory
    extends Story<StratumSquareSkeleton, SquareSkeletonKnobsArgs> {
  StratumSquareSkeletonStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    SquareSkeletonKnobsArgs? args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(args: args ?? SquareSkeletonKnobsArgs());
}

class SquareSkeletonKnobsArgs extends StoryArgs<StratumSquareSkeleton> {
  SquareSkeletonKnobsArgs({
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
         NullableDoubleArg(48),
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

  SquareSkeletonKnobsArgs.fixed({
    ThemeMode? themeMode = null,
    double? dimension = 48,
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
