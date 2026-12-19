// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'toggle_group.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumToggleGroup, StoryArgs<StratumToggleGroup>>;
typedef _Scenario = StratumToggleGroupScenario;
typedef _Defaults = StratumToggleGroupDefaults;
typedef _Story = StratumToggleGroupStory;
typedef _Args = ToggleGroupKnobsArgs;
final StratumToggleGroupComponent =
    Component<StratumToggleGroup, StoryArgs<StratumToggleGroup>>(
      name: componentMeta.name ?? 'StratumToggleGroup',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Groups several independent switches under one label, hint, and error
message, each applying at once and on or off whatever the others are.

Draws the Figma ToggleGroup: the [groupLabel] with an optional
[groupHelperText], then an optional [groupErrorText] with a warning glyph,
then the [children] in a column. A [children] row is any toggle row, such as
[StratumLeftToggle], [StratumRightToggle], [StratumCardToggle], or
[StratumTileToggle], in any mix, each keeping its own value and callback. A
row that leaves its `style` or `size` unset takes the group's; a row that
sets its own keeps it. The group fills the width its parent gives and wraps
its texts at any text scale. A run of [StratumTileToggle] children lies side
by side and wraps to the next line when a line is full; every other row
keeps the column, in child order. The group error leaves every row's own
look as it is.

## Use when

- A settings category, such as "Alerts", holds two to eight related
  switches

## Don't use when

- Only one option may be on at a time; use [StratumRadioGroup] instead
- The choices are sent together with a form, not applied at once; use
  [StratumCheckboxGroup] instead
- Each option needs an icon and its own card; use [StratumCardToggle]
  instead

## Accessibility

- Reads [groupLabel] as the name of the group, with [groupHelperText] then
  [groupErrorText] as its hint, so each switch is read with its category,
  such as "Alerts, Email"
- Takes no Tab stop of its own: Tab reaches each enabled switch in turn, and
  Space or Enter toggles the focused one
- Disables every row, so none takes input or a Tab stop, while [disabled] is
  true
- Wraps its texts at any text scale''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumToggleGroupScenario =
    Scenario<StratumToggleGroup, ToggleGroupKnobsArgs>;
typedef StratumToggleGroupDefaults =
    Defaults<StratumToggleGroup, ToggleGroupKnobsArgs>;

class StratumToggleGroupStory
    extends Story<StratumToggleGroup, ToggleGroupKnobsArgs> {
  StratumToggleGroupStory({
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

class ToggleGroupKnobsArgs extends StoryArgs<StratumToggleGroup> {
  ToggleGroupKnobsArgs({
    Arg<String>? groupLabel,
    required Arg<Preset<String>> groupHelperText,
    required Arg<Preset<String>> groupErrorText,
    Arg<int>? children,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    Arg<bool>? disabled,
  }) : this.groupLabelArg = $initArg(
         'groupLabel',
         groupLabel,
         StringArg('Alerts'),
       )!,
       this.groupHelperTextArg = $initArg(
         'groupHelperText',
         groupHelperText,
         null,
       )!,
       this.groupErrorTextArg = $initArg(
         'groupErrorText',
         groupErrorText,
         null,
       )!,
       this.childrenArg = $initArg('children', children, IntArg(4))!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumFieldStyle>(
           StratumFieldStyle.outline,
           values: StratumFieldStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!;

  ToggleGroupKnobsArgs.fixed({
    String groupLabel = 'Alerts',
    required Preset<String> groupHelperText,
    required Preset<String> groupErrorText,
    int children = 4,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    bool disabled = false,
  }) : this.groupLabelArg = $initArg(
         'groupLabel',
         Arg.fixed(groupLabel),
         null,
       )!,
       this.groupHelperTextArg = $initArg(
         'groupHelperText',
         Arg.fixed(groupHelperText),
         null,
       )!,
       this.groupErrorTextArg = $initArg(
         'groupErrorText',
         Arg.fixed(groupErrorText),
         null,
       )!,
       this.childrenArg = $initArg('children', Arg.fixed(children), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!;

  final Arg<String> groupLabelArg;

  final Arg<Preset<String>> groupHelperTextArg;

  final Arg<Preset<String>> groupErrorTextArg;

  final Arg<int> childrenArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<bool> disabledArg;

  String get groupLabel => groupLabelArg.value;

  Preset<String> get groupHelperText => groupHelperTextArg.value;

  Preset<String> get groupErrorText => groupErrorTextArg.value;

  int get children => childrenArg.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  bool get disabled => disabledArg.value;

  @override
  List<Arg?> get list => [
    groupLabelArg,
    groupHelperTextArg,
    groupErrorTextArg,
    childrenArg,
    styleArg,
    sizeArg,
    disabledArg,
  ];
}
