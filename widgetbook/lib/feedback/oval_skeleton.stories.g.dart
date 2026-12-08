// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'oval_skeleton.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumOvalSkeleton, StoryArgs<StratumOvalSkeleton>>;
typedef _Scenario = StratumOvalSkeletonScenario;
typedef _Defaults = StratumOvalSkeletonDefaults;
typedef _Story = StratumOvalSkeletonStory;
typedef _Args = OvalSkeletonKnobsArgs;
final StratumOvalSkeletonComponent =
    Component<StratumOvalSkeleton, StoryArgs<StratumOvalSkeleton>>(
      name: componentMeta.name ?? 'StratumOvalSkeleton',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Holds the place of a round item, such as a profile photo or an avatar,
while it loads.

Also called: Shimmer, Content Loader.

Draws a circle of [dimension] logical px, or an oval that fills the space
its parent gives when [dimension] is null, so the parent must bound it.
Inside a Column or ListView, which leave a height unbounded, give a
[dimension]. Runs its own shimmer on the theme's loading colors when no
skeleton mode surrounds it, holds the base color while
`context.reducesMotion` is true, and stays out of the semantics tree.

## Use when

- A round picture or avatar arrives after a request and its final
  dimensions are known
- Several shapes show together; wrap them in one [StratumSkeleton], which
  paints them on one shimmer, where each bare shape runs its own

## Don't use when

- The item is square or rectangular; use [StratumSquareSkeleton] instead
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
typedef StratumOvalSkeletonScenario =
    Scenario<StratumOvalSkeleton, OvalSkeletonKnobsArgs>;
typedef StratumOvalSkeletonDefaults =
    Defaults<StratumOvalSkeleton, OvalSkeletonKnobsArgs>;

class StratumOvalSkeletonStory
    extends Story<StratumOvalSkeleton, OvalSkeletonKnobsArgs> {
  StratumOvalSkeletonStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    OvalSkeletonKnobsArgs? args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(args: args ?? OvalSkeletonKnobsArgs());
}

class OvalSkeletonKnobsArgs extends StoryArgs<StratumOvalSkeleton> {
  OvalSkeletonKnobsArgs({
    Arg<double?>? dimension,
    Arg<int>? shimmerDuration,
    Arg<double>? shimmerBand,
    Arg<ThemeMode?>? themeMode,
  }) : this.dimensionArg = $initArg(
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
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  OvalSkeletonKnobsArgs.fixed({
    double? dimension = 48,
    int shimmerDuration = defaultShimmerMilliseconds,
    double shimmerBand = defaultShimmerBand,
    ThemeMode? themeMode = null,
  }) : this.dimensionArg = $initArg(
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
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<double?>? dimensionArg;

  final Arg<int> shimmerDurationArg;

  final Arg<double> shimmerBandArg;

  final Arg<ThemeMode?>? themeModeArg;

  double? get dimension => dimensionArg?.value;

  int get shimmerDuration => shimmerDurationArg.value;

  double get shimmerBand => shimmerBandArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    dimensionArg,
    shimmerDurationArg,
    shimmerBandArg,
    themeModeArg,
  ];
}
