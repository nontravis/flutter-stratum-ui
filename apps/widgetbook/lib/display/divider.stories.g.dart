// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'divider.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumDivider, StoryArgs<StratumDivider>>;
typedef _Scenario = StratumDividerScenario;
typedef _Defaults = StratumDividerDefaults;
typedef _Story = StratumDividerStory;
typedef _Args = DividerKnobsArgs;
final StratumDividerComponent =
    Component<StratumDivider, StoryArgs<StratumDivider>>(
      name: componentMeta.name ?? 'StratumDivider',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Separates content with a thin line across its parent, on either axis.

Also called: Separator, Rule.

Draws a 1 px line in the theme's default border color across the full
width of its parent for [Axis.horizontal], or down the full height for
[Axis.vertical]. A horizontal divider needs a bounded width and a vertical
one a bounded height: put a vertical divider in a [Row] of a bounded
height, such as one inside an `IntrinsicHeight` or a box with a fixed
height.

A caption [addon] puts text on the line at its place, with the line on the
open sides. On a horizontal divider start is the leading side, so
right-to-left swaps start and end; on a vertical one start is the top and
end the bottom in every text direction.

A slot [addon] holds the caller's widget at the center between two lines.
The divider adds no size of its own, so a child wider than the parent
overflows it.

## Use when

- Rows, fields, or groups need a quiet boundary between them

## Don't use when

- The edge between a page's side pane and its content needs a resize
  handle; use the page layout's side divider instead

## Accessibility

- The line adds no node to the semantics tree, takes no focus, and runs no
  motion; a caption stays a text node and a slot child keeps its own
  semantics''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumDividerScenario = Scenario<StratumDivider, DividerKnobsArgs>;
typedef StratumDividerDefaults = Defaults<StratumDivider, DividerKnobsArgs>;

class StratumDividerStory extends Story<StratumDivider, DividerKnobsArgs> {
  StratumDividerStory({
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

class DividerKnobsArgs extends StoryArgs<StratumDivider> {
  DividerKnobsArgs({
    Arg<Axis>? axis,
    required Arg<Preset<StratumDividerAddon>> addon,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.axisArg = $initArg(
         'axis',
         axis,
         EnumArg<Axis>(Axis.horizontal, values: Axis.values),
       )!,
       this.addonArg = $initArg('addon', addon, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  DividerKnobsArgs.fixed({
    Axis axis = Axis.horizontal,
    required Preset<StratumDividerAddon> addon,
    required Preset<WidgetStyle> customStyle,
  }) : this.axisArg = $initArg('axis', Arg.fixed(axis), null)!,
       this.addonArg = $initArg('addon', Arg.fixed(addon), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<Axis> axisArg;

  final Arg<Preset<StratumDividerAddon>> addonArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  Axis get axis => axisArg.value;

  Preset<StratumDividerAddon> get addon => addonArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [axisArg, addonArg, customStyleArg];
}
