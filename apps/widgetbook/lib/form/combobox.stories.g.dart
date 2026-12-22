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
stays the Developer's job, through [errorText]. The list shows one radio
Menu row per option from [displayStringForOption], and one "no results" row
when nothing matches typed text. Picking a row fills the field with its
text, calls [onSelected] once, and closes the list; text the list lacks
stays in the field and picks nothing, so the Developer checks it and reports
the result through [errorText].

The Developer holds the pick, as with a slider: the field shows [value]
whenever it changes and after each pick, and a change to any value, null
included, wins over the text the user typed; only a null the parent sets in
the same frame as the typing, in its [onChanged], leaves that text alone.
Text the user typed after a pick stays while the user edits it. A non-null
[onCleared] shows a clear button while the field holds text. The field sits
in a [StratumFieldFrame], which draws the [label] and one status message
or the [helperText]; the field draws its own focus ring on the input box,
squared at the arrow button.

The border paints 1 px outside the box, except a shaded box at rest or
disabled, so give a clipping parent, such as a list row or a table cell,
1 px of room on each side.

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
- The highlighted row draws a ring beside its tint, and the picked row
  shows a radio dot and reads as selected
- The small clear button draws a 24 x 24 px frame, which is also its hit box
- A disabled field takes no focus and no pointer input
- Below the tablet window size the list opens in a sheet whose top holds a
  text field that shares the field's text; the same keys work there, Esc or
  Alt+Up closes the sheet and keeps the text, and focus returns to the
  field
- There the field itself is read-only, so it never raises the soft
  keyboard: a tap, Enter, Down Arrow, Backspace, or a typed character opens
  the sheet, and the character or deletion lands in the sheet's text field
- Tab and Shift+Tab in the sheet move focus between its text field and its
  drag handle and never close it or reach the page behind; the rows take
  no Tab stop, so the arrow keys move the highlight while focus stays in
  the field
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
    required Arg<Preset<StratumIconContent>> lead,
    Arg<StratumIconStyle>? leadStyle,
    required Arg<Preset<String>> placeholder,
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
    Arg<StratumMenuStyle?>? menuStyle,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<bool>? clearable,
  }) : this.optionsBuilderArg = $initArg(
         'optionsBuilder',
         optionsBuilder,
         null,
       )!,
       this.valueArg = $initArg('value', value, null)!,
       this.leadArg = $initArg('lead', lead, null)!,
       this.leadStyleArg = $initArg(
         'leadStyle',
         leadStyle,
         EnumArg<StratumIconStyle>(
           StratumIconStyle.ghost,
           values: StratumIconStyle.values,
         ),
       )!,
       this.placeholderArg = $initArg('placeholder', placeholder, null)!,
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
       this.menuStyleArg = $initArg(
         'menuStyle',
         menuStyle,
         NullableEnumArg<StratumMenuStyle>(
           null,
           values: StratumMenuStyle.values,
         ),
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
       this.clearableArg = $initArg('clearable', clearable, BoolArg(false))!;

  ComboboxKnobsArgs.fixed({
    required RequiredPreset<FutureOr<Iterable<String>> Function(String)>
    optionsBuilder,
    required Preset<String> value,
    required Preset<StratumIconContent> lead,
    StratumIconStyle leadStyle = StratumIconStyle.ghost,
    required Preset<String> placeholder,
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
    StratumMenuStyle? menuStyle = null,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    bool clearable = false,
  }) : this.optionsBuilderArg = $initArg(
         'optionsBuilder',
         Arg.fixed(optionsBuilder),
         null,
       )!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.leadArg = $initArg('lead', Arg.fixed(lead), null)!,
       this.leadStyleArg = $initArg('leadStyle', Arg.fixed(leadStyle), null)!,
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
       this.menuStyleArg = $initArg(
         'menuStyle',
         menuStyle == null ? null : Arg.fixed(menuStyle),
         null,
       ),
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
       this.clearableArg = $initArg('clearable', Arg.fixed(clearable), null)!;

  final Arg<RequiredPreset<FutureOr<Iterable<String>> Function(String)>>
  optionsBuilderArg;

  final Arg<Preset<String>> valueArg;

  final Arg<Preset<StratumIconContent>> leadArg;

  final Arg<StratumIconStyle> leadStyleArg;

  final Arg<Preset<String>> placeholderArg;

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

  final Arg<StratumMenuStyle?>? menuStyleArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<bool> clearableArg;

  RequiredPreset<FutureOr<Iterable<String>> Function(String)>
  get optionsBuilder => optionsBuilderArg.value;

  Preset<String> get value => valueArg.value;

  Preset<StratumIconContent> get lead => leadArg.value;

  StratumIconStyle get leadStyle => leadStyleArg.value;

  Preset<String> get placeholder => placeholderArg.value;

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

  StratumMenuStyle? get menuStyle => menuStyleArg?.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  bool get clearable => clearableArg.value;

  @override
  List<Arg?> get list => [
    optionsBuilderArg,
    valueArg,
    leadArg,
    leadStyleArg,
    placeholderArg,
    labelArg,
    helperTextArg,
    errorTextArg,
    warningTextArg,
    successTextArg,
    selectionActionsBuilderArg,
    contextMenuBuilderArg,
    menuStyleArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    clearableArg,
  ];
}
