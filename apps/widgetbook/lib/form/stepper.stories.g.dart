// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'stepper.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumStepper, StoryArgs<StratumStepper>>;
typedef _Scenario = StratumStepperScenario;
typedef _Defaults = StratumStepperDefaults;
typedef _Story = StratumStepperStory;
typedef _Args = StepperKnobsArgs;
final StratumStepperComponent =
    Component<StratumStepper, StoryArgs<StratumStepper>>(
      name: componentMeta.name ?? 'StratumStepper',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A minus, number, and plus control that raises or lowers a small count by
fixed steps, such as guests, nights, or the items of a cart row.

The Developer holds the number: the stepper shows [value] and [onChanged]
hears each change, whether the user typed it, pressed a button, held one,
used a key, or used a screen-reader action. A parent that refuses a change
keeps showing its own [value]. A click on the number places the caret, and
the typed number follows the rules of [StratumNumberInput]: an
out-of-range number waits until Enter or a leave, then clamps to the
nearest bound. A null [onChanged] makes the stepper read only. [min],
[max], and [step] set the range and the size of a step; at a bound the
button for that direction dims and does nothing. A non-null
[onRemovePressed] turns delete mode on: at [min] the minus button becomes
the trash, and pressing it calls [onRemovePressed] once, with no step.

The stepper draws no label or helper text; [label] names it for a screen
reader and [unit] names what it counts. A status message shows in the
field frame's status row under the box. The border paints 1 px outside
the box, except a shaded box at rest or disabled, so give a clipping
parent, such as a list row or a table cell, 1 px of room on each side.

## Use when

- The user adjusts a small count within a narrow range, such as guests,
  nights, or a cart quantity

## Don't use when

- The range is wide or the number is mostly typed: use
  [StratumNumberInput]

## Accessibility

- A screen reader reads the number as a text field with the [label], the
  number and [unit], such as "3 guests", and the number an increase or a
  decrease would give; its increase and decrease actions step by one [step]
- The buttons read "Increase guests" and "Decrease guests" (the [label]
  when set), and in delete mode the trash reads "Remove guests", never a
  decrease. At a bound the matching button stays in the tree, dims, and
  reads unavailable
- Tab reaches the stepper as one stop; the buttons take none. Up and Down
  step by one [step], Left and Right move the caret, Home and End jump to
  [min] and [max], and Page Up and Page Down step ten times. In delete
  mode Delete and Backspace remove once the number text is empty
- Holding a button repeats its step, so no precise taps are needed
- Fill and ring changes jump when motion is reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumStepperScenario = Scenario<StratumStepper, StepperKnobsArgs>;
typedef StratumStepperDefaults = Defaults<StratumStepper, StepperKnobsArgs>;

class StratumStepperStory extends Story<StratumStepper, StepperKnobsArgs> {
  StratumStepperStory({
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

class StepperKnobsArgs extends StoryArgs<StratumStepper> {
  StepperKnobsArgs({
    Arg<int>? value,
    required Arg<Preset<num>> min,
    required Arg<Preset<num>> max,
    required Arg<RequiredPreset<num>> step,
    required Arg<Preset<String>> unit,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> errorText,
    required Arg<Preset<String>> warningText,
    required Arg<Preset<String>> successText,
    required Arg<
      Preset<
        List<StratumSelectTooltipItem> Function(
          BuildContext,
          List<StratumSelectTooltipItem>,
        )
      >
    >
    selectionActionsBuilder,
    required Arg<Preset<Widget Function(BuildContext, EditableTextState)>>
    contextMenuBuilder,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<bool>? removable,
  }) : this.valueArg = $initArg('value', value, IntArg(3))!,
       this.minArg = $initArg('min', min, null)!,
       this.maxArg = $initArg('max', max, null)!,
       this.stepArg = $initArg('step', step, null)!,
       this.unitArg = $initArg('unit', unit, null)!,
       this.labelArg = $initArg('label', label, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.warningTextArg = $initArg('warningText', warningText, null)!,
       this.successTextArg = $initArg('successText', successText, null)!,
       this.selectionActionsBuilderArg = $initArg(
         'selectionActionsBuilder',
         selectionActionsBuilder,
         null,
       )!,
       this.contextMenuBuilderArg = $initArg(
         'contextMenuBuilder',
         contextMenuBuilder,
         null,
       )!,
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
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.removableArg = $initArg('removable', removable, BoolArg(false))!;

  StepperKnobsArgs.fixed({
    int value = 3,
    required Preset<num> min,
    required Preset<num> max,
    required RequiredPreset<num> step,
    required Preset<String> unit,
    required Preset<String> label,
    required Preset<String> errorText,
    required Preset<String> warningText,
    required Preset<String> successText,
    required Preset<
      List<StratumSelectTooltipItem> Function(
        BuildContext,
        List<StratumSelectTooltipItem>,
      )
    >
    selectionActionsBuilder,
    required Preset<Widget Function(BuildContext, EditableTextState)>
    contextMenuBuilder,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    bool removable = false,
  }) : this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.minArg = $initArg('min', Arg.fixed(min), null)!,
       this.maxArg = $initArg('max', Arg.fixed(max), null)!,
       this.stepArg = $initArg('step', Arg.fixed(step), null)!,
       this.unitArg = $initArg('unit', Arg.fixed(unit), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
       this.warningTextArg = $initArg(
         'warningText',
         Arg.fixed(warningText),
         null,
       )!,
       this.successTextArg = $initArg(
         'successText',
         Arg.fixed(successText),
         null,
       )!,
       this.selectionActionsBuilderArg = $initArg(
         'selectionActionsBuilder',
         Arg.fixed(selectionActionsBuilder),
         null,
       )!,
       this.contextMenuBuilderArg = $initArg(
         'contextMenuBuilder',
         Arg.fixed(contextMenuBuilder),
         null,
       )!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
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
       this.removableArg = $initArg('removable', Arg.fixed(removable), null)!;

  final Arg<int> valueArg;

  final Arg<Preset<num>> minArg;

  final Arg<Preset<num>> maxArg;

  final Arg<RequiredPreset<num>> stepArg;

  final Arg<Preset<String>> unitArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<Preset<String>> warningTextArg;

  final Arg<Preset<String>> successTextArg;

  final Arg<
    Preset<
      List<StratumSelectTooltipItem> Function(
        BuildContext,
        List<StratumSelectTooltipItem>,
      )
    >
  >
  selectionActionsBuilderArg;

  final Arg<Preset<Widget Function(BuildContext, EditableTextState)>>
  contextMenuBuilderArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<bool> removableArg;

  int get value => valueArg.value;

  Preset<num> get min => minArg.value;

  Preset<num> get max => maxArg.value;

  RequiredPreset<num> get step => stepArg.value;

  Preset<String> get unit => unitArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get errorText => errorTextArg.value;

  Preset<String> get warningText => warningTextArg.value;

  Preset<String> get successText => successTextArg.value;

  Preset<
    List<StratumSelectTooltipItem> Function(
      BuildContext,
      List<StratumSelectTooltipItem>,
    )
  >
  get selectionActionsBuilder => selectionActionsBuilderArg.value;

  Preset<Widget Function(BuildContext, EditableTextState)>
  get contextMenuBuilder => contextMenuBuilderArg.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  bool get removable => removableArg.value;

  @override
  List<Arg?> get list => [
    valueArg,
    minArg,
    maxArg,
    stepArg,
    unitArg,
    labelArg,
    errorTextArg,
    warningTextArg,
    successTextArg,
    selectionActionsBuilderArg,
    contextMenuBuilderArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    removableArg,
  ];
}
