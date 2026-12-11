// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'radio_group.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumRadioGroup, StoryArgs<StratumRadioGroup>>;
typedef _Scenario<T> = StratumRadioGroupScenario<T>;
typedef _Defaults = StratumRadioGroupDefaults;
typedef _Story<T> = StratumRadioGroupStory<T>;
typedef _Args<T> = RadioGroupKnobsArgs<T>;
final StratumRadioGroupComponent =
    Component<StratumRadioGroup, StoryArgs<StratumRadioGroup>>(
      name: componentMeta.name ?? 'StratumRadioGroup',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lets a person pick one option of a single-choice question, under one group
label, hint, and error message, as a single field.

Draws the Figma RadioGroup: the [groupLabel] with an optional
[groupHelperText], then an optional [groupErrorText] with a warning glyph,
then the [children] in a column. It holds the selection: a radio below it
is selected while its value equals [groupValue], and a pick calls
[onChanged] with that value. A [children] row is any radio row, such as
[StratumLeftRadio], [StratumRightRadio], [StratumRadioCard], or
[StratumRadioTile], in any mix, all of the value type `T`. A row that
leaves its `style` or `size` unset takes the group's; a row that sets its
own keeps it, and a bare [StratumRadio] never takes either. The group fills
the width its parent gives and wraps its texts at any text scale. A run of
[StratumRadioTile] children lies side by side and wraps to the next line
when a line is full; every other row keeps the column, in child order. The
group error leaves every row's own look as it is.

## Use when

- Two or more exclusive options answer one question, such as "Shipping
  method"

## Don't use when

- The user can pick several options; use [StratumCheckboxGroup] instead
- Each option is a setting that applies the moment it is switched; use
  [StratumToggleGroup] instead
- There is only one option; use [StratumLeftCheckbox] instead

## Accessibility

- Reads [groupLabel] as the name of the radio group, with
  [groupHelperText] then [groupErrorText] as its hint, so each radio is
  announced inside the question it answers
- Tab enters the group on the selected radio, else the first enabled one,
  and leaves it in one stop; the arrow keys move the selection to the next
  or previous enabled radio, wrapping at the ends; Space selects the
  focused radio. The content side of a split row or [StratumRadioCard] is
  one more Tab stop, and the arrow keys act on the radio sides only
- Reads every row as not enabled and takes no input and no Tab stop while
  [disabled] is true
- Reads the radio side of every row as not enabled and takes no input and no
  Tab stop there while [onChanged] is null; the content side of a split row
  or [StratumRadioCard] keeps its press and its Tab stop
- Wraps its texts at any text scale''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumRadioGroupScenario<T> =
    Scenario<StratumRadioGroup<T>, RadioGroupKnobsArgs<T>>;
typedef StratumRadioGroupDefaults =
    Defaults<StratumRadioGroup, RadioGroupKnobsArgs>;

class StratumRadioGroupStory<T>
    extends Story<StratumRadioGroup<T>, RadioGroupKnobsArgs<T>> {
  StratumRadioGroupStory({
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

class RadioGroupKnobsArgs<T> extends StoryArgs<StratumRadioGroup<T>> {
  RadioGroupKnobsArgs({
    required Arg<Preset<String>> groupValue,
    Arg<String>? groupLabel,
    required Arg<Preset<String>> groupHelperText,
    required Arg<Preset<String>> groupErrorText,
    Arg<int>? children,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    Arg<bool>? disabled,
  }) : this.groupValueArg = $initArg('groupValue', groupValue, null)!,
       this.groupLabelArg = $initArg(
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

  RadioGroupKnobsArgs.fixed({
    required Preset<String> groupValue,
    String groupLabel = 'How should we reach you?',
    required Preset<String> groupHelperText,
    required Preset<String> groupErrorText,
    int children = 4,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    bool disabled = false,
  }) : this.groupValueArg = $initArg(
         'groupValue',
         Arg.fixed(groupValue),
         null,
       )!,
       this.groupLabelArg = $initArg(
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

  final Arg<Preset<String>> groupValueArg;

  final Arg<String> groupLabelArg;

  final Arg<Preset<String>> groupHelperTextArg;

  final Arg<Preset<String>> groupErrorTextArg;

  final Arg<int> childrenArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<bool> disabledArg;

  Preset<String> get groupValue => groupValueArg.value;

  String get groupLabel => groupLabelArg.value;

  Preset<String> get groupHelperText => groupHelperTextArg.value;

  Preset<String> get groupErrorText => groupErrorTextArg.value;

  int get children => childrenArg.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  bool get disabled => disabledArg.value;

  @override
  List<Arg?> get list => [
    groupValueArg,
    groupLabelArg,
    groupHelperTextArg,
    groupErrorTextArg,
    childrenArg,
    styleArg,
    sizeArg,
    disabledArg,
  ];
}
