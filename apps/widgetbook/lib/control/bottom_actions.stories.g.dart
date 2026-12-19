// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'bottom_actions.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumBottomActions, StoryArgs<StratumBottomActions>>;
typedef _Scenario = StratumBottomActionsScenario;
typedef _Defaults = StratumBottomActionsDefaults;
typedef _Story = StratumBottomActionsStory;
typedef _Args = BottomActionsKnobsArgs;
final StratumBottomActionsComponent =
    Component<StratumBottomActions, StoryArgs<StratumBottomActions>>(
      name: componentMeta.name ?? 'StratumBottomActions',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Anchors the main and supporting actions of a flow step at the bottom of a
screen or sheet.

Draws the Figma BottomActions: one to four action widgets, each a button
the Developer builds with its own style, in a bar as wide as its parent
and as tall as its content. The bar takes the buttons as widgets and
builds none, so each keeps its own look, states, and motion; it draws no
background, border, shadow, or blur of its own. It pads its content on
start, end, and bottom by the theme's page space and on top by 0.

[size] picks the gaps between the actions and, when set, the size of every
[StratumButton] that sets none of its own. A null [size] draws the gaps of
`large` and leaves each button to its own size. A [customHeight] takes the
place of [size] with the largest button size whose height fits it, and a
[customWidth] sets the width of the bar, its padding included, in place of
its parent's.

[position] picks the layout. A `horizontal` bar orders the actions
negative, tertiary, secondary, primary from the leading edge; the
secondary and primary actions share the width the others leave, the others
hug their content, none is narrower than 100 px, and actions that do not
fit one row wrap onto the next. Actions on a row sit the theme's `space.md`
apart and wrapped rows `space.sm` apart at the sizes `huge` and `large`,
`space.sm` and `space.xs2` apart at `medium` and `small`. A `vertical` bar
stacks them in the same order from the top, `space.sm` apart at every size,
in a column at most 400 px wide centred in the bar. A `slot` bar shows
[slot] at the full inner width and ignores the role props. [reverse] flips
the order.

A role prop that is null leaves its action out and takes no space. Each
action must answer intrinsic width queries, as a button does; a
`LayoutBuilder` cannot, and a debug build asserts.

## Use when

- A screen or bottom sheet has one to four actions that commit, cancel, or
  branch the current step

## Don't use when

- The actions belong in the top bar
- A single action can sit inline with the content; use [StratumButton]
  instead

## Accessibility

- Adds no screen-reader node of its own while enabled; each action reads as
  its own button, in the order it shows on screen
- Tab moves through the actions in that on-screen order; a horizontal bar
  mirrors under right-to-left text and a vertical bar does not
- Wraps the actions onto further rows at large text sizes, so no label is
  cut off
- While [disabled], fades the content, refuses input to every action, and
  reads as one disabled node above them
- Shows each action's own target size, contrast, and motion''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumBottomActionsScenario =
    Scenario<StratumBottomActions, BottomActionsKnobsArgs>;
typedef StratumBottomActionsDefaults =
    Defaults<StratumBottomActions, BottomActionsKnobsArgs>;

class StratumBottomActionsStory
    extends Story<StratumBottomActions, BottomActionsKnobsArgs> {
  StratumBottomActionsStory({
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

class BottomActionsKnobsArgs extends StoryArgs<StratumBottomActions> {
  BottomActionsKnobsArgs({
    required Arg<Preset<Widget>> primaryButton,
    required Arg<Preset<Widget>> secondaryButton,
    required Arg<Preset<Widget>> tertiaryButton,
    required Arg<Preset<Widget>> negativeButton,
    required Arg<Preset<Widget>> slot,
    Arg<StratumBottomActionsPosition>? position,
    Arg<bool>? reverse,
    Arg<bool>? safeArea,
    Arg<WindowSize?>? windowSize,
    Arg<WidgetSize>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumBottomActionsStyle>> customStyle,
  }) : this.primaryButtonArg = $initArg('primaryButton', primaryButton, null)!,
       this.secondaryButtonArg = $initArg(
         'secondaryButton',
         secondaryButton,
         null,
       )!,
       this.tertiaryButtonArg = $initArg(
         'tertiaryButton',
         tertiaryButton,
         null,
       )!,
       this.negativeButtonArg = $initArg(
         'negativeButton',
         negativeButton,
         null,
       )!,
       this.slotArg = $initArg('slot', slot, null)!,
       this.positionArg = $initArg(
         'position',
         position,
         EnumArg<StratumBottomActionsPosition>(
           StratumBottomActionsPosition.horizontal,
           values: StratumBottomActionsPosition.values,
         ),
       )!,
       this.reverseArg = $initArg('reverse', reverse, BoolArg(false))!,
       this.safeAreaArg = $initArg('safeArea', safeArea, BoolArg(false))!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize,
         NullableEnumArg<WindowSize>(null, values: WindowSize.values),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         EnumArg<WidgetSize>(WidgetSize.large, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  BottomActionsKnobsArgs.fixed({
    required Preset<Widget> primaryButton,
    required Preset<Widget> secondaryButton,
    required Preset<Widget> tertiaryButton,
    required Preset<Widget> negativeButton,
    required Preset<Widget> slot,
    StratumBottomActionsPosition position =
        StratumBottomActionsPosition.horizontal,
    bool reverse = false,
    bool safeArea = false,
    WindowSize? windowSize = null,
    WidgetSize size = WidgetSize.large,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumBottomActionsStyle> customStyle,
  }) : this.primaryButtonArg = $initArg(
         'primaryButton',
         Arg.fixed(primaryButton),
         null,
       )!,
       this.secondaryButtonArg = $initArg(
         'secondaryButton',
         Arg.fixed(secondaryButton),
         null,
       )!,
       this.tertiaryButtonArg = $initArg(
         'tertiaryButton',
         Arg.fixed(tertiaryButton),
         null,
       )!,
       this.negativeButtonArg = $initArg(
         'negativeButton',
         Arg.fixed(negativeButton),
         null,
       )!,
       this.slotArg = $initArg('slot', Arg.fixed(slot), null)!,
       this.positionArg = $initArg('position', Arg.fixed(position), null)!,
       this.reverseArg = $initArg('reverse', Arg.fixed(reverse), null)!,
       this.safeAreaArg = $initArg('safeArea', Arg.fixed(safeArea), null)!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize == null ? null : Arg.fixed(windowSize),
         null,
       ),
       this.sizeArg = $initArg('size', Arg.fixed(size), null)!,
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
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<Preset<Widget>> primaryButtonArg;

  final Arg<Preset<Widget>> secondaryButtonArg;

  final Arg<Preset<Widget>> tertiaryButtonArg;

  final Arg<Preset<Widget>> negativeButtonArg;

  final Arg<Preset<Widget>> slotArg;

  final Arg<StratumBottomActionsPosition> positionArg;

  final Arg<bool> reverseArg;

  final Arg<bool> safeAreaArg;

  final Arg<WindowSize?>? windowSizeArg;

  final Arg<WidgetSize> sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumBottomActionsStyle>> customStyleArg;

  Preset<Widget> get primaryButton => primaryButtonArg.value;

  Preset<Widget> get secondaryButton => secondaryButtonArg.value;

  Preset<Widget> get tertiaryButton => tertiaryButtonArg.value;

  Preset<Widget> get negativeButton => negativeButtonArg.value;

  Preset<Widget> get slot => slotArg.value;

  StratumBottomActionsPosition get position => positionArg.value;

  bool get reverse => reverseArg.value;

  bool get safeArea => safeAreaArg.value;

  WindowSize? get windowSize => windowSizeArg?.value;

  WidgetSize get size => sizeArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumBottomActionsStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    primaryButtonArg,
    secondaryButtonArg,
    tertiaryButtonArg,
    negativeButtonArg,
    slotArg,
    positionArg,
    reverseArg,
    safeAreaArg,
    windowSizeArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
  ];
}
