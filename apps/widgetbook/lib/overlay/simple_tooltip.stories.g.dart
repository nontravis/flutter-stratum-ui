// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'simple_tooltip.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumSimpleTooltip, StoryArgs<StratumSimpleTooltip>>;
typedef _Scenario = StratumSimpleTooltipScenario;
typedef _Defaults = StratumSimpleTooltipDefaults;
typedef _Story = StratumSimpleTooltipStory;
typedef _Args = SimpleTooltipKnobsArgs;
final StratumSimpleTooltipComponent =
    Component<StratumSimpleTooltip, StoryArgs<StratumSimpleTooltip>>(
      name: componentMeta.name ?? 'StratumSimpleTooltip',
      path: componentMeta.path ?? 'overlay',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws the small dark bubble that names an element or gives a one-phrase
hint, with an optional shortcut and a pointing tail.

Also called: Hint, Tooltip Bubble. The bubble only draws; it places,
opens, and closes nothing, and it takes its width from its parent's
constraints, so a long [text] wraps inside them. A scope above it
declares [shortcut].

## Use when

- An icon button needs its name shown, or a control needs a hint that fits
  in one phrase

## Don't use when

- The hint needs a title, an image, or an action; use a rich tooltip
  instead
- The user opens a panel to read or act in; use a popover instead
- The only copy of a fact would live in the hint: touch users reach it
  only by a long-press

## Content

- Write [text] in under about 60 characters, in sentence case, with no
  trailing period
- A null or empty [text] draws nothing
- The caps of [shortcut] show while the hint visibility shows hints

## Accessibility

- The bubble stays hidden from the screen reader: its text names or
  describes the trigger, which carries the label
- Adds no focus stop, tap target, or key handling; a tap on the bubble or
  its caps runs nothing
- Grows with its text at a larger text scale and wraps
- Moves and resizes nothing itself, so reduced motion changes nothing''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSimpleTooltipScenario =
    Scenario<StratumSimpleTooltip, SimpleTooltipKnobsArgs>;
typedef StratumSimpleTooltipDefaults =
    Defaults<StratumSimpleTooltip, SimpleTooltipKnobsArgs>;

class StratumSimpleTooltipStory
    extends Story<StratumSimpleTooltip, SimpleTooltipKnobsArgs> {
  StratumSimpleTooltipStory({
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

class SimpleTooltipKnobsArgs extends StoryArgs<StratumSimpleTooltip> {
  SimpleTooltipKnobsArgs({
    required Arg<Preset<String>> text,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    Arg<StratumOverlaySide?>? tailSide,
    Arg<double>? tailOffset,
    Arg<ThemeMode?>? themeMode,
  }) : this.textArg = $initArg('text', text, null)!,
       this.shortcutArg = $initArg('shortcut', shortcut, null)!,
       this.tailSideArg = $initArg(
         'tailSide',
         tailSide,
         NullableEnumArg<StratumOverlaySide>(
           null,
           values: StratumOverlaySide.values,
         ),
       )!,
       this.tailOffsetArg = $initArg('tailOffset', tailOffset, DoubleArg(0.5))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  SimpleTooltipKnobsArgs.fixed({
    required Preset<String> text,
    required Preset<StratumKeyboardShortcut> shortcut,
    StratumOverlaySide? tailSide = null,
    double tailOffset = 0.5,
    ThemeMode? themeMode = null,
  }) : this.textArg = $initArg('text', Arg.fixed(text), null)!,
       this.shortcutArg = $initArg('shortcut', Arg.fixed(shortcut), null)!,
       this.tailSideArg = $initArg(
         'tailSide',
         tailSide == null ? null : Arg.fixed(tailSide),
         null,
       ),
       this.tailOffsetArg = $initArg(
         'tailOffset',
         Arg.fixed(tailOffset),
         null,
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<Preset<String>> textArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<StratumOverlaySide?>? tailSideArg;

  final Arg<double> tailOffsetArg;

  final Arg<ThemeMode?>? themeModeArg;

  Preset<String> get text => textArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  StratumOverlaySide? get tailSide => tailSideArg?.value;

  double get tailOffset => tailOffsetArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    textArg,
    shortcutArg,
    tailSideArg,
    tailOffsetArg,
    themeModeArg,
  ];
}
