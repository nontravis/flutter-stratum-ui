// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'number_input.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumNumberInput, StoryArgs<StratumNumberInput>>;
typedef _Scenario = StratumNumberInputScenario;
typedef _Defaults = StratumNumberInputDefaults;
typedef _Story = StratumNumberInputStory;
typedef _Args = NumberInputKnobsArgs;
final StratumNumberInputComponent =
    Component<StratumNumberInput, StoryArgs<StratumNumberInput>>(
      name: componentMeta.name ?? 'StratumNumberInput',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A field for a number the user types or steps up and down, such as seats or
an item count.

The Developer holds the number, as with a slider: the field shows [value]
and [onChanged] hears each change, whether the user typed it, pressed a
step chip, or used a key. A parent that refuses a change keeps showing its
own [value]; the field reads that value again after each change it
reports, and on every rebuild. While the user is typing, the typed text
stays until the user leaves the field. A null [onChanged] makes the field
read only. [min], [max], and [step] set the range and the size of
a step; [step] defaults to 1, and a fractional [step] such as 0.5 lets the
field take decimals. A typed number outside the range waits until the user
leaves the field, then clamps to the nearest bound with no message. The
field sits in a [StratumFieldFrame], which draws the [label], the focus
ring, and one status message or the [helperText]. [isLoading] shows a
spinner and leaves the field typeable and steppable.

The border paints 1 px outside the box, except a shaded box at rest or
disabled, so give a clipping parent, such as a list row or a table cell,
1 px of room on each side.

## Use when

- The user enters a quantity with a minimum, a maximum, or a step

## Don't use when

- The number is free text with no range or step, such as a phone number
- The value only steps within a narrow fixed range and is never typed

## Accessibility

- A screen reader reads an adjustable value with its [label], its number,
  and the number an increase or a decrease would give, and its increase
  and decrease actions step by one [step]
- Tab reaches the field as one stop; the step chips take none. Up and Down
  step by one [step], Home and End jump to [min] and [max], and Page Up and
  Page Down step ten times
- The step chips keep their drawn size, under 24 px, and shrink only to
  share a custom box shorter than two of them; each press area is its
  chip's height by the chip column's width; the typed field and the
  keys reach the same action. At a bound the matching chip dims, stays
  in the tree, and reads unavailable
- The mouse wheel never changes the value
- Ring, fill, and status color changes jump when motion is reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumNumberInputScenario =
    Scenario<StratumNumberInput, NumberInputKnobsArgs>;
typedef StratumNumberInputDefaults =
    Defaults<StratumNumberInput, NumberInputKnobsArgs>;

class StratumNumberInputStory
    extends Story<StratumNumberInput, NumberInputKnobsArgs> {
  StratumNumberInputStory({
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

class NumberInputKnobsArgs extends StoryArgs<StratumNumberInput> {
  NumberInputKnobsArgs({
    Arg<int>? value,
    required Arg<Preset<num>> min,
    required Arg<Preset<num>> max,
    required Arg<RequiredPreset<num>> step,
    Arg<bool>? isLoading,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> helperText,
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
  }) : this.valueArg = $initArg('value', value, IntArg(5))!,
       this.minArg = $initArg('min', min, null)!,
       this.maxArg = $initArg('max', max, null)!,
       this.stepArg = $initArg('step', step, null)!,
       this.isLoadingArg = $initArg('isLoading', isLoading, BoolArg(false))!,
       this.labelArg = $initArg('label', label, null)!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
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
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!;

  NumberInputKnobsArgs.fixed({
    int value = 5,
    required Preset<num> min,
    required Preset<num> max,
    required RequiredPreset<num> step,
    bool isLoading = false,
    required Preset<String> label,
    required Preset<String> helperText,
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
  }) : this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.minArg = $initArg('min', Arg.fixed(min), null)!,
       this.maxArg = $initArg('max', Arg.fixed(max), null)!,
       this.stepArg = $initArg('step', Arg.fixed(step), null)!,
       this.isLoadingArg = $initArg('isLoading', Arg.fixed(isLoading), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.helperTextArg = $initArg(
         'helperText',
         Arg.fixed(helperText),
         null,
       )!,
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
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!;

  final Arg<int> valueArg;

  final Arg<Preset<num>> minArg;

  final Arg<Preset<num>> maxArg;

  final Arg<RequiredPreset<num>> stepArg;

  final Arg<bool> isLoadingArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> helperTextArg;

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

  int get value => valueArg.value;

  Preset<num> get min => minArg.value;

  Preset<num> get max => maxArg.value;

  RequiredPreset<num> get step => stepArg.value;

  bool get isLoading => isLoadingArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get helperText => helperTextArg.value;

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

  @override
  List<Arg?> get list => [
    valueArg,
    minArg,
    maxArg,
    stepArg,
    isLoadingArg,
    labelArg,
    helperTextArg,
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
  ];
}
