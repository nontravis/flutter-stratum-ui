// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'scrollbar.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumScrollbar, StoryArgs<StratumScrollbar>>;
typedef _Scenario = StratumScrollbarScenario;
typedef _Defaults = StratumScrollbarDefaults;
typedef _Story = StratumScrollbarStory;
typedef _Args = ScrollbarKnobsArgs;
final StratumScrollbarComponent =
    Component<StratumScrollbar, StoryArgs<StratumScrollbar>>(
      name: componentMeta.name ?? 'StratumScrollbar',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws a scrollbar over the scroll view it wraps, in one of three looks.

By default the thumb and track show while the content scrolls and fade out
after it rests; set `visibility` to `always` in `customStyle` to keep the
thumb in view while the content overflows. A mouse over the bar's edge
reveals it. Under the pointer or a drag the thumb grows stronger (darker
in light mode, lighter in dark), and thickens except in the Windows look.
Pressing the track scrolls one viewport; the Windows look adds an arrow
button at each end. Pass the scroll view's own [controller]; its axis
picks the bar's axis. `customWidth` sets the bar's thickness and
`customHeight` its length along the scroll axis.

## Use when

- A sidebar, modal, code block, or log viewer has a fixed size and its
  content overflows
- Dense content, such as a data table or terminal output, needs a handle
  the user can find at once; set `visibility` to `always`

## Don't use when

- The whole page scrolls, or a virtualized list draws its own handle
- The user sets a value on a range; use a slider instead

## Accessibility

- Takes no focus and adds no screen reader node; the arrow keys, Page Up,
  Page Down, Home, and End scroll through the package scroll view it wraps,
  not through the bar, and a plain Flutter scroll view handles only the
  keys its own shortcuts map
- Pressing the track scrolls one viewport and a Windows arrow button
  scrolls one step and repeats while held (on a page view, one page and no
  repeat), so dragging is never required
- At rest the clipped edge is the cue that content overflows in on-scroll
  mode, and the thumb is the cue in always mode
- Keeps its fades and the wait when motion is reduced; only the hover and
  drag change in thickness jumps''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumScrollbarScenario =
    Scenario<StratumScrollbar, ScrollbarKnobsArgs>;
typedef StratumScrollbarDefaults =
    Defaults<StratumScrollbar, ScrollbarKnobsArgs>;

class StratumScrollbarStory
    extends Story<StratumScrollbar, ScrollbarKnobsArgs> {
  StratumScrollbarStory({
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

class ScrollbarKnobsArgs extends StoryArgs<StratumScrollbar> {
  ScrollbarKnobsArgs({
    Arg<ScrollbarContent>? child,
    Arg<StratumScrollbarLook?>? look,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<StratumScrollbarStyle>> customStyle,
  }) : this.childArg = $initArg(
         'child',
         child,
         EnumArg<ScrollbarContent>(
           ScrollbarContent.verticalList,
           values: ScrollbarContent.values,
         ),
       )!,
       this.lookArg = $initArg(
         'look',
         look,
         NullableEnumArg<StratumScrollbarLook>(
           null,
           values: StratumScrollbarLook.values,
         ),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  ScrollbarKnobsArgs.fixed({
    ScrollbarContent child = ScrollbarContent.verticalList,
    StratumScrollbarLook? look = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    required Preset<StratumScrollbarStyle> customStyle,
  }) : this.childArg = $initArg('child', Arg.fixed(child), null)!,
       this.lookArg = $initArg(
         'look',
         look == null ? null : Arg.fixed(look),
         null,
       ),
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<ScrollbarContent> childArg;

  final Arg<StratumScrollbarLook?>? lookArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<StratumScrollbarStyle>> customStyleArg;

  ScrollbarContent get child => childArg.value;

  StratumScrollbarLook? get look => lookArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<StratumScrollbarStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    childArg,
    lookArg,
    customWidthArg,
    customHeightArg,
    customStyleArg,
  ];
}
