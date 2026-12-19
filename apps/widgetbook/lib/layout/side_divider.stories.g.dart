// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'side_divider.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumSideDivider, StoryArgs<StratumSideDivider>>;
typedef _Scenario = StratumSideDividerScenario;
typedef _Defaults = StratumSideDividerDefaults;
typedef _Story = StratumSideDividerStory;
typedef _Args = SideDividerKnobsArgs;
final StratumSideDividerComponent =
    Component<StratumSideDivider, StoryArgs<StratumSideDivider>>(
      name: componentMeta.name ?? 'StratumSideDivider',
      path: componentMeta.path ?? 'layout',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The edge between a page's side pane and its main content, with an optional
grab handle that shows the pane can be resized. It marks a page-level
boundary only, and it paints from the divider state its split computes:
the split owns the drag, the keys, the focus ring, the resize cursor, and
the slider.

## Use when

- A side panel needs a visible edge, or the user may drag to widen or
  narrow it

## Don't use when

- Separating rows or fields inside a card or list; use a horizontal or
  vertical divider instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSideDividerScenario =
    Scenario<StratumSideDivider, SideDividerKnobsArgs>;
typedef StratumSideDividerDefaults =
    Defaults<StratumSideDivider, SideDividerKnobsArgs>;

class StratumSideDividerStory
    extends Story<StratumSideDivider, SideDividerKnobsArgs> {
  StratumSideDividerStory({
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

class SideDividerKnobsArgs extends StoryArgs<StratumSideDivider> {
  SideDividerKnobsArgs({
    Arg<StratumSideDividerHandle>? handle,
    required Arg<Preset<SplitDividerState>> state,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.handleArg = $initArg(
         'handle',
         handle,
         EnumArg<StratumSideDividerHandle>(
           StratumSideDividerHandle.center,
           values: StratumSideDividerHandle.values,
         ),
       )!,
       this.stateArg = $initArg('state', state, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  SideDividerKnobsArgs.fixed({
    StratumSideDividerHandle handle = StratumSideDividerHandle.center,
    required Preset<SplitDividerState> state,
    required Preset<WidgetStyle> customStyle,
  }) : this.handleArg = $initArg('handle', Arg.fixed(handle), null)!,
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<StratumSideDividerHandle> handleArg;

  final Arg<Preset<SplitDividerState>> stateArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  StratumSideDividerHandle get handle => handleArg.value;

  Preset<SplitDividerState> get state => stateArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [handleArg, stateArg, customStyleArg];
}
