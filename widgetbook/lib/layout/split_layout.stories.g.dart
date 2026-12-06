// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'split_layout.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<SplitLayout, StoryArgs<SplitLayout>>;
typedef _Scenario = SplitLayoutScenario;
typedef _Defaults = SplitLayoutDefaults;
typedef _Story = SplitLayoutStory;
typedef _Args = SplitLayoutKnobsArgs;
final SplitLayoutComponent = Component<SplitLayout, StoryArgs<SplitLayout>>(
  name: componentMeta.name ?? 'SplitLayout',
  path: componentMeta.path ?? 'layout',
  docsBuilder: componentMeta.docsBuilder,
  docComment:
      r'''Lays out its [panes] side by side along [axis], with a divider the
EndUser drags between each two neighbors.

A null pane does not show, and the shown panes fill the split. Under
[TextDirection.rtl] a horizontal split mirrors, so the first pane sits
on the right. The divider takes [dividerThickness] of layout space, none
by default so neighbors stay flush. A horizontal split with no
[dividerBuilder] paints [StratumSideDivider] with its divider handle,
centered on the seam; a vertical one paints nothing, and an empty builder
paints nothing on either. Whether or
not one paints, the divider's hit area spans the platform's minimum target
size ([TapTargetSize.minimumFor]: 24 logical pixels on macOS, Windows, and
Linux, 44 on iOS, 48 on Android, and 24 on the web), or the painted width
([dividerThickness] or [dividerPaintedThickness]) when that is wider,
centered on the seam, shows a
resize cursor on hover, and takes a drag along the axis, while a tap, a
scroll, or a drag across the axis that starts there still reaches the
pane under it; a tap on it that no pane control takes shows two step
buttons across the seam, pointing by screen direction, that hide when the
divider loses focus, on a tap outside them, when a drag starts, and when
[resizable] turns off, and a double tap on it or on a step button returns
its primary pane to its own size. A tap handler above the split does not
get a divider tap, but a double-tap or long-press handler above it still
takes those gestures, so under one a divider double tap does not reset.
The divider is a Tab stop after every Tab stop of the pane before it,
shows the focus ring, steps 16 px by
the arrow keys along the axis by screen direction, 64 px with Shift held,
and goes to the start pane's minimum and maximum by Home and End; and it
reads as a slider valued by the start pane's share of the split, with
increase and decrease actions that step it. The step buttons add no Tab
stop and no slider node. With [resizable] false no divider takes a drag, a
tap, or focus or adds a slider node, while [dividerBuilder] still paints.

The split needs a bounded extent along [axis]. It builds on
`MultiSplitView` of `multi_split_view` for its layout and its pane
limits, and draws its own translucent hit layer over the seams.''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $RecipeFormRow..$generatedName = 'RecipeFormRow',
    $RecipeCard..$generatedName = 'RecipeCard',
    $RecipeListItem..$generatedName = 'RecipeListItem',
    $RecipeToolbar..$generatedName = 'RecipeToolbar',
    $RecipePageWithDrawer..$generatedName = 'RecipePageWithDrawer',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef SplitLayoutScenario = Scenario<SplitLayout, SplitLayoutKnobsArgs>;
typedef SplitLayoutDefaults = Defaults<SplitLayout, SplitLayoutKnobsArgs>;

class SplitLayoutStory extends Story<SplitLayout, SplitLayoutKnobsArgs> {
  SplitLayoutStory({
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

class SplitLayoutKnobsArgs extends StoryArgs<SplitLayout> {
  SplitLayoutKnobsArgs({
    Arg<int>? panes,
    Arg<Axis>? axis,
    Arg<bool>? resizable,
    required Arg<Preset<SplitLayoutController>> controller,
    required Arg<Preset<String>> dividerLabel,
    required Arg<Preset<Widget Function(BuildContext, SplitDividerState)>>
    dividerBuilder,
    required Arg<RequiredPreset<double>> dividerThickness,
    required Arg<Preset<double>> dividerPaintedThickness,
    required Arg<Preset<WidgetSettingKey>> setting,
    required Arg<Preset<SplitLayoutStyle>> customStyle,
  }) : this.panesArg = $initArg('panes', panes, IntArg(2))!,
       this.axisArg = $initArg(
         'axis',
         axis,
         EnumArg<Axis>(Axis.horizontal, values: Axis.values),
       )!,
       this.resizableArg = $initArg('resizable', resizable, BoolArg(true))!,
       this.controllerArg = $initArg('controller', controller, null)!,
       this.dividerLabelArg = $initArg('dividerLabel', dividerLabel, null)!,
       this.dividerBuilderArg = $initArg(
         'dividerBuilder',
         dividerBuilder,
         null,
       )!,
       this.dividerThicknessArg = $initArg(
         'dividerThickness',
         dividerThickness,
         null,
       )!,
       this.dividerPaintedThicknessArg = $initArg(
         'dividerPaintedThickness',
         dividerPaintedThickness,
         null,
       )!,
       this.settingArg = $initArg('setting', setting, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  SplitLayoutKnobsArgs.fixed({
    int panes = 2,
    Axis axis = Axis.horizontal,
    bool resizable = true,
    required Preset<SplitLayoutController> controller,
    required Preset<String> dividerLabel,
    required Preset<Widget Function(BuildContext, SplitDividerState)>
    dividerBuilder,
    required RequiredPreset<double> dividerThickness,
    required Preset<double> dividerPaintedThickness,
    required Preset<WidgetSettingKey> setting,
    required Preset<SplitLayoutStyle> customStyle,
  }) : this.panesArg = $initArg('panes', Arg.fixed(panes), null)!,
       this.axisArg = $initArg('axis', Arg.fixed(axis), null)!,
       this.resizableArg = $initArg('resizable', Arg.fixed(resizable), null)!,
       this.controllerArg = $initArg(
         'controller',
         Arg.fixed(controller),
         null,
       )!,
       this.dividerLabelArg = $initArg(
         'dividerLabel',
         Arg.fixed(dividerLabel),
         null,
       )!,
       this.dividerBuilderArg = $initArg(
         'dividerBuilder',
         Arg.fixed(dividerBuilder),
         null,
       )!,
       this.dividerThicknessArg = $initArg(
         'dividerThickness',
         Arg.fixed(dividerThickness),
         null,
       )!,
       this.dividerPaintedThicknessArg = $initArg(
         'dividerPaintedThickness',
         Arg.fixed(dividerPaintedThickness),
         null,
       )!,
       this.settingArg = $initArg('setting', Arg.fixed(setting), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<int> panesArg;

  final Arg<Axis> axisArg;

  final Arg<bool> resizableArg;

  final Arg<Preset<SplitLayoutController>> controllerArg;

  final Arg<Preset<String>> dividerLabelArg;

  final Arg<Preset<Widget Function(BuildContext, SplitDividerState)>>
  dividerBuilderArg;

  final Arg<RequiredPreset<double>> dividerThicknessArg;

  final Arg<Preset<double>> dividerPaintedThicknessArg;

  final Arg<Preset<WidgetSettingKey>> settingArg;

  final Arg<Preset<SplitLayoutStyle>> customStyleArg;

  int get panes => panesArg.value;

  Axis get axis => axisArg.value;

  bool get resizable => resizableArg.value;

  Preset<SplitLayoutController> get controller => controllerArg.value;

  Preset<String> get dividerLabel => dividerLabelArg.value;

  Preset<Widget Function(BuildContext, SplitDividerState)> get dividerBuilder =>
      dividerBuilderArg.value;

  RequiredPreset<double> get dividerThickness => dividerThicknessArg.value;

  Preset<double> get dividerPaintedThickness =>
      dividerPaintedThicknessArg.value;

  Preset<WidgetSettingKey> get setting => settingArg.value;

  Preset<SplitLayoutStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    panesArg,
    axisArg,
    resizableArg,
    controllerArg,
    dividerLabelArg,
    dividerBuilderArg,
    dividerThicknessArg,
    dividerPaintedThicknessArg,
    settingArg,
    customStyleArg,
  ];
}
