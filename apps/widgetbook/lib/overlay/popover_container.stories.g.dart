// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'popover_container.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumPopoverContainer, StoryArgs<StratumPopoverContainer>>;
typedef _Scenario = StratumPopoverContainerScenario;
typedef _Defaults = StratumPopoverContainerDefaults;
typedef _Story = StratumPopoverContainerStory;
typedef _Args = PopoverContainerKnobsArgs;
final StratumPopoverContainerComponent =
    Component<StratumPopoverContainer, StoryArgs<StratumPopoverContainer>>(
      name: componentMeta.name ?? 'StratumPopoverContainer',
      path: componentMeta.path ?? 'overlay',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Opens a [StratumPopover] beside [child] on a tap, a click, or Enter or
Space, and names [child] for a screen reader.

## Accessibility

- [triggerLabel] is the trigger's screen-reader name, and the trigger reads
  as expanded while the popover is open
- The open popover reads as a region named by the popover's title, or by
  [triggerLabel] when it has none or draws none, as the compact look
- A tap, a click, Enter, or Space opens the popover and moves focus to its
  first control, or to the popover itself when it holds none; a pointer
  resting on [child] opens nothing
- A tall popover opens at its top: with its first control out of view, focus
  starts on the popover itself on Android and iOS, and on its scroll on web
  and desktop
- The popover shrinks to the safe-area width less 8 px on each side, and a
  tall popover stops 8 px short of the safe-area edge and scrolls its
  content, the buttons staying in place
- While [disabled] is true a press leaves the popover closed''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumPopoverContainerScenario =
    Scenario<StratumPopoverContainer, PopoverContainerKnobsArgs>;
typedef StratumPopoverContainerDefaults =
    Defaults<StratumPopoverContainer, PopoverContainerKnobsArgs>;

class StratumPopoverContainerStory
    extends Story<StratumPopoverContainer, PopoverContainerKnobsArgs> {
  StratumPopoverContainerStory({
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

class PopoverContainerKnobsArgs extends StoryArgs<StratumPopoverContainer> {
  PopoverContainerKnobsArgs({
    required Arg<RequiredPreset<Widget>> child,
    required Arg<RequiredPreset<String>> triggerLabel,
    required Arg<RequiredPreset<StratumPopover>> popover,
    Arg<StratumOverlaySide>? side,
    Arg<StratumTouchTrigger>? touchTrigger,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
  }) : this.childArg = $initArg('child', child, null)!,
       this.triggerLabelArg = $initArg('triggerLabel', triggerLabel, null)!,
       this.popoverArg = $initArg('popover', popover, null)!,
       this.sideArg = $initArg(
         'side',
         side,
         EnumArg<StratumOverlaySide>(
           StratumOverlaySide.bottom,
           values: StratumOverlaySide.values,
         ),
       )!,
       this.touchTriggerArg = $initArg(
         'touchTrigger',
         touchTrigger,
         EnumArg<StratumTouchTrigger>(
           StratumTouchTrigger.tap,
           values: StratumTouchTrigger.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  PopoverContainerKnobsArgs.fixed({
    required RequiredPreset<Widget> child,
    required RequiredPreset<String> triggerLabel,
    required RequiredPreset<StratumPopover> popover,
    StratumOverlaySide side = StratumOverlaySide.bottom,
    StratumTouchTrigger touchTrigger = StratumTouchTrigger.tap,
    bool disabled = false,
    ThemeMode? themeMode = null,
  }) : this.childArg = $initArg('child', Arg.fixed(child), null)!,
       this.triggerLabelArg = $initArg(
         'triggerLabel',
         Arg.fixed(triggerLabel),
         null,
       )!,
       this.popoverArg = $initArg('popover', Arg.fixed(popover), null)!,
       this.sideArg = $initArg('side', Arg.fixed(side), null)!,
       this.touchTriggerArg = $initArg(
         'touchTrigger',
         Arg.fixed(touchTrigger),
         null,
       )!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<RequiredPreset<Widget>> childArg;

  final Arg<RequiredPreset<String>> triggerLabelArg;

  final Arg<RequiredPreset<StratumPopover>> popoverArg;

  final Arg<StratumOverlaySide> sideArg;

  final Arg<StratumTouchTrigger> touchTriggerArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  RequiredPreset<Widget> get child => childArg.value;

  RequiredPreset<String> get triggerLabel => triggerLabelArg.value;

  RequiredPreset<StratumPopover> get popover => popoverArg.value;

  StratumOverlaySide get side => sideArg.value;

  StratumTouchTrigger get touchTrigger => touchTriggerArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    childArg,
    triggerLabelArg,
    popoverArg,
    sideArg,
    touchTriggerArg,
    disabledArg,
    themeModeArg,
  ];
}
