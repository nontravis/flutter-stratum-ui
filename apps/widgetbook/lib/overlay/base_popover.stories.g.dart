// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'base_popover.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumBasePopover, StoryArgs<StratumBasePopover>>;
typedef _Scenario = StratumBasePopoverScenario;
typedef _Defaults = StratumBasePopoverDefaults;
typedef _Story = StratumBasePopoverStory;
typedef _Args = BasePopoverKnobsArgs;
final StratumBasePopoverComponent =
    Component<StratumBasePopover, StoryArgs<StratumBasePopover>>(
      name: componentMeta.name ?? 'StratumBasePopover',
      path: componentMeta.path ?? 'overlay',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws the floating shell and pointing tail behind a popover, around a
[child] of the caller's own.

Also called: Popover Surface, Bubble.

The shell takes the popover background, a 0.5 px hairline border at a
tenth of the default border color, the theme's `radius.3xl` corners, and
the level 3 shadow. The bubble and the tail are one shape, so the
fill, the stroke, and the shadow follow the tail with no seam. It hugs its
[child], which brings its own padding, text, and colors, and sets no
height. A [customWidth] fixes the shell's width, the tail not counted.

The tail is an input: [tailSide] names the side of the shell it points
out of and [tailOffset] where it sits along that edge, so the shell keeps
no positioning of its own; pass the side and offset an anchored overlay
reports. The tail takes 8 px outside the [child]'s box and the shell on
its side. A null [tailSide] draws the shell with no tail.

## Use when

- Building a popover-family surface that needs the shell and the pointing
  tail around its own content

## Don't use when

- Showing content to users; use the Popover instead

## Accessibility

- Adds no role, label, focus stop, or key handling: the shell is
  decorative, and its child's semantics and focus read unchanged
- Grows with its child at a larger text scale
- Moves and resizes nothing itself, so reduced motion changes nothing''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumBasePopoverScenario =
    Scenario<StratumBasePopover, BasePopoverKnobsArgs>;
typedef StratumBasePopoverDefaults =
    Defaults<StratumBasePopover, BasePopoverKnobsArgs>;

class StratumBasePopoverStory
    extends Story<StratumBasePopover, BasePopoverKnobsArgs> {
  StratumBasePopoverStory({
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

class BasePopoverKnobsArgs extends StoryArgs<StratumBasePopover> {
  BasePopoverKnobsArgs({
    required Arg<RequiredPreset<Widget>> child,
    Arg<StratumOverlaySide?>? tailSide,
    Arg<double>? tailOffset,
    required Arg<Preset<double>> customWidth,
    Arg<ThemeMode?>? themeMode,
  }) : this.childArg = $initArg('child', child, null)!,
       this.tailSideArg = $initArg(
         'tailSide',
         tailSide,
         NullableEnumArg<StratumOverlaySide>(
           null,
           values: StratumOverlaySide.values,
         ),
       )!,
       this.tailOffsetArg = $initArg('tailOffset', tailOffset, DoubleArg(0.5))!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  BasePopoverKnobsArgs.fixed({
    required RequiredPreset<Widget> child,
    StratumOverlaySide? tailSide = null,
    double tailOffset = 0.5,
    required Preset<double> customWidth,
    ThemeMode? themeMode = null,
  }) : this.childArg = $initArg('child', Arg.fixed(child), null)!,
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
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<RequiredPreset<Widget>> childArg;

  final Arg<StratumOverlaySide?>? tailSideArg;

  final Arg<double> tailOffsetArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<ThemeMode?>? themeModeArg;

  RequiredPreset<Widget> get child => childArg.value;

  StratumOverlaySide? get tailSide => tailSideArg?.value;

  double get tailOffset => tailOffsetArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    childArg,
    tailSideArg,
    tailOffsetArg,
    customWidthArg,
    themeModeArg,
  ];
}
