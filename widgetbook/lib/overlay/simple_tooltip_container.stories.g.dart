// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'simple_tooltip_container.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      StratumSimpleTooltipContainer,
      StoryArgs<StratumSimpleTooltipContainer>
    >;
typedef _Scenario = StratumSimpleTooltipContainerScenario;
typedef _Defaults = StratumSimpleTooltipContainerDefaults;
typedef _Story = StratumSimpleTooltipContainerStory;
typedef _Args = SimpleTooltipContainerKnobsArgs;
final StratumSimpleTooltipContainerComponent =
    Component<
      StratumSimpleTooltipContainer,
      StoryArgs<StratumSimpleTooltipContainer>
    >(
      name: componentMeta.name ?? 'StratumSimpleTooltipContainer',
      path: componentMeta.path ?? 'overlay',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a [StratumSimpleTooltip] beside [child] on a pointer rest, keyboard
focus, or a touch, and names [child] for a screen reader.

## Accessibility

- [triggerLabel] is the trigger's screen-reader name, read once; a [text]
  that differs is read as its description, and one equal to it adds
  nothing
- The first [StratumInkWell] below [child] carries the name on its own
  node and replaces its own label; a sibling surface keeps its label
  until the first one leaves, then the next takes the name
- Any other child, and a surface that excludes its semantics, gets one
  merged node named by [triggerLabel]
- Labels that merge up into the named node are dropped; a descendant that
  forms its own semantics node keeps its label
- The bubble stays hidden from the screen reader
- [shortcut] ends the trigger's description with its key names while the
  hint visibility shows hints, unless a control below draws the same
  shortcut's caps itself and reads them
- A null or empty [text] shows nothing and adds no semantics''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSimpleTooltipContainerScenario =
    Scenario<StratumSimpleTooltipContainer, SimpleTooltipContainerKnobsArgs>;
typedef StratumSimpleTooltipContainerDefaults =
    Defaults<StratumSimpleTooltipContainer, SimpleTooltipContainerKnobsArgs>;

class StratumSimpleTooltipContainerStory
    extends
        Story<StratumSimpleTooltipContainer, SimpleTooltipContainerKnobsArgs> {
  StratumSimpleTooltipContainerStory({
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

class SimpleTooltipContainerKnobsArgs
    extends StoryArgs<StratumSimpleTooltipContainer> {
  SimpleTooltipContainerKnobsArgs({
    required Arg<RequiredPreset<Widget>> child,
    required Arg<RequiredPreset<String>> triggerLabel,
    required Arg<Preset<String>> text,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    Arg<StratumOverlaySide>? side,
    Arg<StratumTouchTrigger>? touchTrigger,
    Arg<ThemeMode?>? themeMode,
  }) : this.childArg = $initArg('child', child, null)!,
       this.triggerLabelArg = $initArg('triggerLabel', triggerLabel, null)!,
       this.textArg = $initArg('text', text, null)!,
       this.shortcutArg = $initArg('shortcut', shortcut, null)!,
       this.sideArg = $initArg(
         'side',
         side,
         EnumArg<StratumOverlaySide>(
           StratumOverlaySide.top,
           values: StratumOverlaySide.values,
         ),
       )!,
       this.touchTriggerArg = $initArg(
         'touchTrigger',
         touchTrigger,
         EnumArg<StratumTouchTrigger>(
           StratumTouchTrigger.longPress,
           values: StratumTouchTrigger.values,
         ),
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  SimpleTooltipContainerKnobsArgs.fixed({
    required RequiredPreset<Widget> child,
    required RequiredPreset<String> triggerLabel,
    required Preset<String> text,
    required Preset<StratumKeyboardShortcut> shortcut,
    StratumOverlaySide side = StratumOverlaySide.top,
    StratumTouchTrigger touchTrigger = StratumTouchTrigger.longPress,
    ThemeMode? themeMode = null,
  }) : this.childArg = $initArg('child', Arg.fixed(child), null)!,
       this.triggerLabelArg = $initArg(
         'triggerLabel',
         Arg.fixed(triggerLabel),
         null,
       )!,
       this.textArg = $initArg('text', Arg.fixed(text), null)!,
       this.shortcutArg = $initArg('shortcut', Arg.fixed(shortcut), null)!,
       this.sideArg = $initArg('side', Arg.fixed(side), null)!,
       this.touchTriggerArg = $initArg(
         'touchTrigger',
         Arg.fixed(touchTrigger),
         null,
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<RequiredPreset<Widget>> childArg;

  final Arg<RequiredPreset<String>> triggerLabelArg;

  final Arg<Preset<String>> textArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<StratumOverlaySide> sideArg;

  final Arg<StratumTouchTrigger> touchTriggerArg;

  final Arg<ThemeMode?>? themeModeArg;

  RequiredPreset<Widget> get child => childArg.value;

  RequiredPreset<String> get triggerLabel => triggerLabelArg.value;

  Preset<String> get text => textArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  StratumOverlaySide get side => sideArg.value;

  StratumTouchTrigger get touchTrigger => touchTriggerArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    childArg,
    triggerLabelArg,
    textArg,
    shortcutArg,
    sideArg,
    touchTriggerArg,
    themeModeArg,
  ];
}
