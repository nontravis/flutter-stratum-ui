// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'rich_tooltip_container.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      StratumRichTooltipContainer,
      StoryArgs<StratumRichTooltipContainer>
    >;
typedef _Scenario = StratumRichTooltipContainerScenario;
typedef _Defaults = StratumRichTooltipContainerDefaults;
typedef _Story = StratumRichTooltipContainerStory;
typedef _Args = RichTooltipContainerKnobsArgs;
final StratumRichTooltipContainerComponent =
    Component<
      StratumRichTooltipContainer,
      StoryArgs<StratumRichTooltipContainer>
    >(
      name: componentMeta.name ?? 'StratumRichTooltipContainer',
      path: componentMeta.path ?? 'overlay',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a [StratumRichTooltip] beside [child] on a pointer rest, keyboard
focus, or a touch, and names [child] for a screen reader.

## Accessibility

- [triggerLabel] is the trigger's screen-reader name, read once; with no
  action, the tooltip's title and description read as its description
- A preview that opens counts as an action in every line here, except that
  a press on it leaves the tooltip open
- While a route covers a tooltip with such a preview, such as the media
  viewer, nothing closes it; a callback that leaves the page closes it by
  [controller] first
- With an action, the tooltip stays open while the pointer or focus is on
  the trigger or the bubble, and a touch opens it with no timeout: an
  outside tap, an action, or back closes it
- With an action, the trigger reads as expanded while the tooltip is open,
  and Tab moves from the trigger through the actions; Tab past the last
  one closes the tooltip and moves on to the element after the trigger,
  and Escape closes it and returns focus to the trigger
- With an action, a back press while the tooltip is open closes the tooltip
  first and leaves the route; the next back pops it. A pressed action
  closes the tooltip, then runs its handler, so a handler that pops the
  route pops it at once
- With an action, the bubble reads as a region named by the tooltip's
  title, or by [triggerLabel] when it has none
- With no action, the bubble stays hidden from the screen reader and takes
  no Tab stop
- The tooltip's shortcut ends the trigger's description with its key names
  while the hint visibility shows hints, unless a control below draws the
  same shortcut's caps itself and reads them; a tooltip holding only a
  shortcut opens nothing while the hint visibility hides it''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumRichTooltipContainerScenario =
    Scenario<StratumRichTooltipContainer, RichTooltipContainerKnobsArgs>;
typedef StratumRichTooltipContainerDefaults =
    Defaults<StratumRichTooltipContainer, RichTooltipContainerKnobsArgs>;

class StratumRichTooltipContainerStory
    extends Story<StratumRichTooltipContainer, RichTooltipContainerKnobsArgs> {
  StratumRichTooltipContainerStory({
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

class RichTooltipContainerKnobsArgs
    extends StoryArgs<StratumRichTooltipContainer> {
  RichTooltipContainerKnobsArgs({
    required Arg<RequiredPreset<Widget>> child,
    required Arg<RequiredPreset<String>> triggerLabel,
    required Arg<RequiredPreset<StratumRichTooltip>> tooltip,
    Arg<StratumOverlaySide>? side,
    Arg<StratumTouchTrigger>? touchTrigger,
    Arg<ThemeMode?>? themeMode,
  }) : this.childArg = $initArg('child', child, null)!,
       this.triggerLabelArg = $initArg('triggerLabel', triggerLabel, null)!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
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

  RichTooltipContainerKnobsArgs.fixed({
    required RequiredPreset<Widget> child,
    required RequiredPreset<String> triggerLabel,
    required RequiredPreset<StratumRichTooltip> tooltip,
    StratumOverlaySide side = StratumOverlaySide.top,
    StratumTouchTrigger touchTrigger = StratumTouchTrigger.longPress,
    ThemeMode? themeMode = null,
  }) : this.childArg = $initArg('child', Arg.fixed(child), null)!,
       this.triggerLabelArg = $initArg(
         'triggerLabel',
         Arg.fixed(triggerLabel),
         null,
       )!,
       this.tooltipArg = $initArg('tooltip', Arg.fixed(tooltip), null)!,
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

  final Arg<RequiredPreset<StratumRichTooltip>> tooltipArg;

  final Arg<StratumOverlaySide> sideArg;

  final Arg<StratumTouchTrigger> touchTriggerArg;

  final Arg<ThemeMode?>? themeModeArg;

  RequiredPreset<Widget> get child => childArg.value;

  RequiredPreset<String> get triggerLabel => triggerLabelArg.value;

  RequiredPreset<StratumRichTooltip> get tooltip => tooltipArg.value;

  StratumOverlaySide get side => sideArg.value;

  StratumTouchTrigger get touchTrigger => touchTriggerArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    childArg,
    triggerLabelArg,
    tooltipArg,
    sideArg,
    touchTriggerArg,
    themeModeArg,
  ];
}
