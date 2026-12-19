// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'checkbox_group.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumCheckboxGroup, StoryArgs<StratumCheckboxGroup>>;
typedef _Scenario = StratumCheckboxGroupScenario;
typedef _Defaults = StratumCheckboxGroupDefaults;
typedef _Story = StratumCheckboxGroupStory;
typedef _Args = CheckboxGroupKnobsArgs;
final StratumCheckboxGroupComponent =
    Component<StratumCheckboxGroup, StoryArgs<StratumCheckboxGroup>>(
      name: componentMeta.name ?? 'StratumCheckboxGroup',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Collects checkbox options that answer one question under one group label,
hint, and error message, as a single field.

Draws the Figma CheckboxGroup: the [groupLabel] with an optional
[groupHelperText], then an optional [groupErrorText] with a warning glyph,
then the [children] in a column. A [children] row is any checkbox row, such
as [StratumLeftCheckbox], [StratumRightCheckbox], [StratumCheckboxCard], or
[StratumCheckboxTile], in any mix, each keeping its own value and
callback. A row that leaves its `style` or `size` unset takes the group's;
a row that sets its own keeps it. The group fills the width its parent
gives and wraps its texts at any text scale. A run of [StratumCheckboxTile]
children lies side by side and wraps to the next line when a line is full;
every other row keeps the column, in child order. The group error leaves
every row's own look as it is.

## Use when

- Two or more options answer one question, such as "Select all that apply"

## Don't use when

- Only one option can be picked; use [StratumRadioGroup] instead
- Each option is a setting that applies the moment it is switched; use
  [StratumToggleGroup] instead
- There is only one option; use [StratumLeftCheckbox] instead

## Accessibility

- Reads [groupLabel] as the name of the group, with [groupHelperText] then
  [groupErrorText] as its hint, so each row is announced inside the question
  it answers
- Takes no Tab stop of its own: Tab reaches each enabled row in turn, and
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
typedef StratumCheckboxGroupScenario =
    Scenario<StratumCheckboxGroup, CheckboxGroupKnobsArgs>;
typedef StratumCheckboxGroupDefaults =
    Defaults<StratumCheckboxGroup, CheckboxGroupKnobsArgs>;

class StratumCheckboxGroupStory
    extends Story<StratumCheckboxGroup, CheckboxGroupKnobsArgs> {
  StratumCheckboxGroupStory({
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

class CheckboxGroupKnobsArgs extends StoryArgs<StratumCheckboxGroup> {
  CheckboxGroupKnobsArgs({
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
         StringArg('How should we reach you?'),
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

  CheckboxGroupKnobsArgs.fixed({
    String groupLabel = 'How should we reach you?',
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
