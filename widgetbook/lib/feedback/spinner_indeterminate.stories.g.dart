// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'spinner_indeterminate.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      StratumSpinnerIndeterminate,
      StoryArgs<StratumSpinnerIndeterminate>
    >;
typedef _Scenario = StratumSpinnerIndeterminateScenario;
typedef _Defaults = StratumSpinnerIndeterminateDefaults;
typedef _Story = StratumSpinnerIndeterminateStory;
typedef _Args = SpinnerIndeterminateKnobsArgs;
final StratumSpinnerIndeterminateComponent =
    Component<
      StratumSpinnerIndeterminate,
      StoryArgs<StratumSpinnerIndeterminate>
    >(
      name: componentMeta.name ?? 'StratumSpinnerIndeterminate',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a looping arc for work with no outcome to report; [StratumSpinner]
and the planned Button nest it as their waiting mark.

Also called: Activity Indicator, Loader.

Spins the Figma arc at the [StratumSpinnerMetrics] side and stroke for its
widget size, `medium` when none is passed, inset by the theme's `space.5xs`
at every size; [metrics] replaces them for this arc, [customSize] sets
another side in logical px, and [StratumSpinnerIndeterminate.fill] takes
the shorter side of its parent, square, and asks intrinsic queries for no
size. The stroke of both comes from the largest step that fits.
Holds a still quarter arc while `context.reducesMotion` is true, and stays
out of the semantics tree: the control that holds it reports the busy
state.

## Use when

- Building a control that waits inside itself, as the planned Button
  does while it submits

## Don't use when

- Work needs a waiting mark on a screen, or can end in success or error;
  use [StratumSpinner] instead
- A user action must lock the whole screen until it resolves; use the
  planned FullLoadingModal instead

## Accessibility

- Hides the arc from screen readers; expose the busy state on the
  control that holds it, such as "Submitting"
- Honors reduced motion by stopping the arc on a still partial arc

The arc takes the `icon.default.tertiary` token, or `icon.color.brand`
when [colored] is true; its colors, stroke cap, and stroke alignment are
passed explicitly, so no Material `Theme` or `ProgressIndicatorTheme`
above it changes those three; a `ProgressIndicatorTheme.controller`
above still drives the spin.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSpinnerIndeterminateScenario =
    Scenario<StratumSpinnerIndeterminate, SpinnerIndeterminateKnobsArgs>;
typedef StratumSpinnerIndeterminateDefaults =
    Defaults<StratumSpinnerIndeterminate, SpinnerIndeterminateKnobsArgs>;

class StratumSpinnerIndeterminateStory
    extends Story<StratumSpinnerIndeterminate, SpinnerIndeterminateKnobsArgs> {
  StratumSpinnerIndeterminateStory({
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

class SpinnerIndeterminateKnobsArgs
    extends StoryArgs<StratumSpinnerIndeterminate> {
  SpinnerIndeterminateKnobsArgs({
    Arg<bool>? colored,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumSpinnerMetrics>> metrics,
    Arg<bool>? fill,
  }) : this.coloredArg = $initArg('colored', colored, BoolArg(false))!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.fillArg = $initArg('fill', fill, BoolArg(false))!;

  SpinnerIndeterminateKnobsArgs.fixed({
    bool colored = false,
    WidgetSize? size = null,
    required Preset<double> customSize,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumSpinnerMetrics> metrics,
    bool fill = false,
  }) : this.coloredArg = $initArg('colored', Arg.fixed(colored), null)!,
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
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.fillArg = $initArg('fill', Arg.fixed(fill), null)!;

  final Arg<bool> coloredArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumSpinnerMetrics>> metricsArg;

  final Arg<bool> fillArg;

  bool get colored => coloredArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumSpinnerMetrics> get metrics => metricsArg.value;

  bool get fill => fillArg.value;

  @override
  List<Arg?> get list => [
    coloredArg,
    sizeArg,
    customSizeArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
    fillArg,
  ];
}
