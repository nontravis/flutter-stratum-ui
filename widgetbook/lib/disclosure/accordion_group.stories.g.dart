// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'accordion_group.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumAccordionGroup, StoryArgs<StratumAccordionGroup>>;
typedef _Scenario = StratumAccordionGroupScenario;
typedef _Defaults = StratumAccordionGroupDefaults;
typedef _Story = StratumAccordionGroupStory;
typedef _Args = AccordionGroupKnobsArgs;
final StratumAccordionGroupComponent =
    Component<StratumAccordionGroup, StoryArgs<StratumAccordionGroup>>(
      name: componentMeta.name ?? 'StratumAccordionGroup',
      path: componentMeta.path ?? 'disclosure',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Shows several [StratumAccordion] rows as one list, such as an FAQ.

Also called: Accordion list, FAQ list.
Every row stays an independent section with its own open state, so any
number of rows stay open at once and opening one never closes another.
The group's [style] and [size] apply to every row and win over a row's
own; a null [style] draws simple rows and a null [size] is large whatever
the theme's default size, and any other explicit size fails an
assertion. A [customHeight] picks the largest size whose header fits it.
Under [StratumAccordionStyle.outline] the rows join in one bordered box
with a line between rows; under shaded they sit apart by a gap that grows
with the size. Fills the width its parent gives unless [customWidth] sets
one. A row's own width and header height give way to the group's.

## Use when

- An FAQ or a settings category has several related sections, each with
  its own header

## Don't use when

- Only one section collapses; use a single [StratumAccordion] instead
- The content is a multi-level hierarchy; use a tree view instead

## Accessibility

- Adds no role of its own; each header is a button that reads its open or
  closed state, so put a heading above the group to name the list
- Tab reaches each header in row order, entering an open row's body
  before the next header''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumAccordionGroupScenario =
    Scenario<StratumAccordionGroup, AccordionGroupKnobsArgs>;
typedef StratumAccordionGroupDefaults =
    Defaults<StratumAccordionGroup, AccordionGroupKnobsArgs>;

class StratumAccordionGroupStory
    extends Story<StratumAccordionGroup, AccordionGroupKnobsArgs> {
  StratumAccordionGroupStory({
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

class AccordionGroupKnobsArgs extends StoryArgs<StratumAccordionGroup> {
  AccordionGroupKnobsArgs({
    required Arg<RequiredPreset<List<StratumAccordion>>> children,
    Arg<WindowSize?>? windowSize,
    Arg<StratumAccordionStyle?>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
  }) : this.childrenArg = $initArg('children', children, null)!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize,
         NullableEnumArg<WindowSize>(null, values: WindowSize.values),
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         NullableEnumArg<StratumAccordionStyle>(
           null,
           values: StratumAccordionStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  AccordionGroupKnobsArgs.fixed({
    required RequiredPreset<List<StratumAccordion>> children,
    WindowSize? windowSize = null,
    StratumAccordionStyle? style = null,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    ThemeMode? themeMode = null,
  }) : this.childrenArg = $initArg('children', Arg.fixed(children), null)!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize == null ? null : Arg.fixed(windowSize),
         null,
       ),
       this.styleArg = $initArg(
         'style',
         style == null ? null : Arg.fixed(style),
         null,
       ),
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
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
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<RequiredPreset<List<StratumAccordion>>> childrenArg;

  final Arg<WindowSize?>? windowSizeArg;

  final Arg<StratumAccordionStyle?>? styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  RequiredPreset<List<StratumAccordion>> get children => childrenArg.value;

  WindowSize? get windowSize => windowSizeArg?.value;

  StratumAccordionStyle? get style => styleArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    childrenArg,
    windowSizeArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    themeModeArg,
  ];
}
