// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'skeleton.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumSkeleton, StoryArgs<StratumSkeleton>>;
typedef _Scenario = StratumSkeletonScenario;
typedef _Defaults = StratumSkeletonDefaults;
typedef _Story = StratumSkeletonStory;
typedef _Args = SkeletonKnobsArgs;
final StratumSkeletonComponent =
    Component<StratumSkeleton, StoryArgs<StratumSkeleton>>(
      name: componentMeta.name ?? 'StratumSkeleton',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Turns its [child] widget tree into skeleton shapes on one shared shimmer
while [enabled], so a screen keeps its real shape while its data loads.

Also called: Skeleton screen, Skeletonizer, Shimmer.

Draws the text, images, and icons of [child] as skeleton shapes on the
theme's loading colors, ignores taps on it, takes its nodes out of the Tab
order, and reads to a screen reader as one busy node with the built-in
loading label. A skeleton shape inside it joins the one shimmer. The
shimmer stops on the base color while `context.reducesMotion` is true.
Disabled, it shows [child] as normal.

## Use when

- A screen or a list of real widgets waits for its data and a skeleton of
  its own would drift from it
- Many skeleton shapes show on one screen; put them all under one
  [StratumSkeleton], which runs one ticker and one shimmer, where each
  bare shape runs its own

## Don't use when

- One placeholder is enough; use [StratumSquareSkeleton],
  [StratumOvalSkeleton], [StratumTextSkeleton], or [StratumListSkeleton]
  instead
- The load can fail; show the failure in [child] once it is known

## Accessibility

- Exposes one busy node with the built-in loading label and hides the
  text of [child] while enabled
- Takes the nodes of [child] out of the Tab order and ignores taps while
  enabled
- Honors reduced motion by showing the shapes without the shimmer''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSkeletonScenario = Scenario<StratumSkeleton, SkeletonKnobsArgs>;
typedef StratumSkeletonDefaults = Defaults<StratumSkeleton, SkeletonKnobsArgs>;

class StratumSkeletonStory extends Story<StratumSkeleton, SkeletonKnobsArgs> {
  StratumSkeletonStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    SkeletonKnobsArgs? args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(args: args ?? SkeletonKnobsArgs());
}

class SkeletonKnobsArgs extends StoryArgs<StratumSkeleton> {
  SkeletonKnobsArgs({
    Arg<ThemeMode?>? themeMode,
    Arg<bool>? enabled,
    Arg<SlotPreset>? child,
    Arg<int>? shimmerDuration,
    Arg<double>? shimmerBand,
  }) : this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.enabledArg = $initArg('enabled', enabled, BoolArg(true))!,
       this.childArg = $initArg(
         'child',
         child,
         EnumArg<SlotPreset>(SlotPreset.text, values: SlotPreset.values),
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

  SkeletonKnobsArgs.fixed({
    ThemeMode? themeMode = null,
    bool enabled = true,
    SlotPreset child = SlotPreset.text,
    int shimmerDuration = defaultShimmerMilliseconds,
    double shimmerBand = defaultShimmerBand,
  }) : this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.enabledArg = $initArg('enabled', Arg.fixed(enabled), null)!,
       this.childArg = $initArg('child', Arg.fixed(child), null)!,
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

  final Arg<bool> enabledArg;

  final Arg<SlotPreset> childArg;

  final Arg<int> shimmerDurationArg;

  final Arg<double> shimmerBandArg;

  ThemeMode? get themeMode => themeModeArg?.value;

  bool get enabled => enabledArg.value;

  SlotPreset get child => childArg.value;

  int get shimmerDuration => shimmerDurationArg.value;

  double get shimmerBand => shimmerBandArg.value;

  @override
  List<Arg?> get list => [
    themeModeArg,
    enabledArg,
    childArg,
    shimmerDurationArg,
    shimmerBandArg,
  ];
}
