// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'combobox.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumCombobox, StoryArgs<StratumCombobox>>;
typedef _Scenario<T extends Object> = StratumComboboxScenario<T>;
typedef _Defaults = StratumComboboxDefaults;
typedef _Story<T extends Object> = StratumComboboxStory<T>;
typedef _Args<T extends Object> = ComboboxKnobsArgs<T>;
final StratumComboboxComponent =
    Component<StratumCombobox, StoryArgs<StratumCombobox>>(
      name: componentMeta.name ?? 'StratumCombobox',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A field where the user types to filter a list of options and picks one, or
keeps a value the list lacks, such as a country or a city.

The Developer builds the list: [optionsBuilder] gets the typed text and
returns the matching options now or later, and the field shows its spinner
while a later answer is pending. It runs once per change of the text, and a
slower answer to an older text never replaces the answer to a newer one. A
builder that throws or returns a failing future is reported through
[FlutterError.reportError] and leaves the list closed; telling the user
stays the Developer's job, through [errorText]. The list shows one text row
per option from [displayStringForOption], and one "no results" row when
nothing matches typed text. Picking a row fills the field with its text,
calls [onSelected] once, and closes the list; text the list lacks stays in
the field and picks nothing, so the Developer checks it and reports the
result
through [errorText].

The Developer holds the pick, as with a slider: the field shows [value]
whenever it changes and after each pick, and a change to any value, null
included, wins over the text the user typed; only a null the parent sets in
the same frame as the typing, in its [onChanged], leaves that text alone.
Text the user typed after a pick stays while the user edits it. A non-null
[onCleared] shows a clear button while the field holds text. The field sits
in a [StratumFieldFrame], which draws the [label], the focus ring, and one
status message or the [helperText].

## Use when

- The list is long, such as countries or cities, and typing finds a value
  faster than scrolling

## Don't use when

- The list is short and the user only picks one value: use a dropdown
- The picked values must stay visible as removable tags
- No predefined options exist: use a text field

## Accessibility

- A screen reader reads a text field with its [label], its text, and
  whether the list is open; the helper text or status message is its hint
- A screen reader hears the number of matching options when the list
  changes, "no results" when none match, and that options are loading
- Tab reaches the field and shows the focus ring; the arrow button takes no
  Tab stop. Down Arrow or Alt+Down opens the list, Up Arrow opens it on
  the last row, Up and Down Arrow move the highlighted row while focus
  stays in the field, Enter picks it and keeps focus, and Esc or Alt+Up
  closes the list and keeps the text
- The highlighted row draws a ring beside its fill, and the picked row
  shows a check mark and reads as selected
- The small clear button draws a 24 x 24 px frame, which is also its hit box
- A disabled field takes no focus and no pointer input
- Ring, fill, status color, and list fade changes jump when motion is
  reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumComboboxScenario<T extends Object> =
    Scenario<StratumCombobox<T>, ComboboxKnobsArgs<T>>;
typedef StratumComboboxDefaults = Defaults<StratumCombobox, ComboboxKnobsArgs>;

class StratumComboboxStory<T extends Object>
    extends Story<StratumCombobox<T>, ComboboxKnobsArgs<T>> {
  StratumComboboxStory({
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

class ComboboxKnobsArgs<T extends Object>
    extends StoryArgs<StratumCombobox<T>> {
  ComboboxKnobsArgs({
    required Arg<RequiredPreset<FutureOr<Iterable<String>> Function(String)>>
    optionsBuilder,
    required Arg<Preset<String>> value,
    required Arg<Preset<void Function()>> onCleared,
    Arg<SlotPreset>? icon,
    Arg<WidgetSize?>? size,
    required Arg<Preset<String>> placeholder,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    required Arg<Preset<String>> warningText,
    required Arg<Preset<String>> successText,
    Arg<StratumFieldStyle>? style,
    Arg<bool>? disabled,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
  }) : this.optionsBuilderArg = $initArg(
         'optionsBuilder',
         optionsBuilder,
         null,
       )!,
       this.valueArg = $initArg('value', value, null)!,
       this.onClearedArg = $initArg('onCleared', onCleared, null)!,
       this.iconArg = $initArg(
         'icon',
         icon,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.placeholderArg = $initArg('placeholder', placeholder, null)!,
       this.labelArg = $initArg('label', label, null)!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.warningTextArg = $initArg('warningText', warningText, null)!,
       this.successTextArg = $initArg('successText', successText, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumFieldStyle>(
           StratumFieldStyle.outline,
           values: StratumFieldStyle.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!;

  ComboboxKnobsArgs.fixed({
    required RequiredPreset<FutureOr<Iterable<String>> Function(String)>
    optionsBuilder,
    required Preset<String> value,
    required Preset<void Function()> onCleared,
    SlotPreset icon = SlotPreset.none,
    WidgetSize? size = null,
    required Preset<String> placeholder,
    required Preset<String> label,
    required Preset<String> helperText,
    required Preset<String> errorText,
    required Preset<String> warningText,
    required Preset<String> successText,
    StratumFieldStyle style = StratumFieldStyle.outline,
    bool disabled = false,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
  }) : this.optionsBuilderArg = $initArg(
         'optionsBuilder',
         Arg.fixed(optionsBuilder),
         null,
       )!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.onClearedArg = $initArg('onCleared', Arg.fixed(onCleared), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.placeholderArg = $initArg(
         'placeholder',
         Arg.fixed(placeholder),
         null,
       )!,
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
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!;

  final Arg<RequiredPreset<FutureOr<Iterable<String>> Function(String)>>
  optionsBuilderArg;

  final Arg<Preset<String>> valueArg;

  final Arg<Preset<void Function()>> onClearedArg;

  final Arg<SlotPreset> iconArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<String>> placeholderArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<Preset<String>> warningTextArg;

  final Arg<Preset<String>> successTextArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  RequiredPreset<FutureOr<Iterable<String>> Function(String)>
  get optionsBuilder => optionsBuilderArg.value;

  Preset<String> get value => valueArg.value;

  Preset<void Function()> get onCleared => onClearedArg.value;

  SlotPreset get icon => iconArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<String> get placeholder => placeholderArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get errorText => errorTextArg.value;

  Preset<String> get warningText => warningTextArg.value;

  Preset<String> get successText => successTextArg.value;

  StratumFieldStyle get style => styleArg.value;

  bool get disabled => disabledArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  @override
  List<Arg?> get list => [
    optionsBuilderArg,
    valueArg,
    onClearedArg,
    iconArg,
    sizeArg,
    placeholderArg,
    labelArg,
    helperTextArg,
    errorTextArg,
    warningTextArg,
    successTextArg,
    styleArg,
    disabledArg,
    customWidthArg,
    customHeightArg,
  ];
}
