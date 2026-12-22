// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'dropdown.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumDropdown, StoryArgs<StratumDropdown>>;
typedef _Scenario<T extends Object> = StratumDropdownScenario<T>;
typedef _Defaults = StratumDropdownDefaults;
typedef _Story<T extends Object> = StratumDropdownStory<T>;
typedef _Args<T extends Object> = DropdownKnobsArgs<T>;
final StratumDropdownComponent =
    Component<StratumDropdown, StoryArgs<StratumDropdown>>(
      name: componentMeta.name ?? 'StratumDropdown',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A form field for picking one value from a fixed list, with a label, helper
text, and a status message.

The field fills the width of its parent unless `customWidth` sets one, and
`size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
box height, at least 24 px, and picks the largest step that fits it. The box
sits in a [StratumFieldFrame], which draws the [label], the focus ring,
and one status message or the [helperText]. A tap, Enter, Space, or Down
Arrow opens the options as a list of radio rows, and the field keeps its
focused look while the list is open.

The border paints 1 px outside the box, except a shaded box at rest or
disabled, so give a clipping parent, such as a list row or a table cell,
1 px of room on each side.

## Use when

- A form asks for one option out of a fixed list, such as a country

## Don't use when

- The user types to filter the list: use a combobox
- The items run actions rather than set a value: use a popup menu

## Accessibility

- Tab reaches the field and shows the focus ring on any focus
- A screen reader reads one menu button with the field's name, the picked
  label as its value, and whether the list is open; the field needs a
  [label] or a [semanticLabel]
- While the caps of [shortcut] show, the field's name ends with their key
  names; the field binds no key, and the scope that declares it runs it
- A disabled field takes no focus and no tap and does not open''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumDropdownScenario<T extends Object> =
    Scenario<StratumDropdown<T>, DropdownKnobsArgs<T>>;
typedef StratumDropdownDefaults = Defaults<StratumDropdown, DropdownKnobsArgs>;

class StratumDropdownStory<T extends Object>
    extends Story<StratumDropdown<T>, DropdownKnobsArgs<T>> {
  StratumDropdownStory({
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

class DropdownKnobsArgs<T extends Object>
    extends StoryArgs<StratumDropdown<T>> {
  DropdownKnobsArgs({
    required Arg<RequiredPreset<List<StratumDropdownOption<String>>>> options,
    required Arg<Preset<String>> value,
    required Arg<Preset<String>> placeholder,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    required Arg<Preset<String>> warningText,
    required Arg<Preset<String>> successText,
    Arg<bool>? isRequired,
    required Arg<Preset<StratumIconContent>> lead,
    Arg<StratumIconStyle>? leadStyle,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    Arg<bool>? autofocus,
    required Arg<Preset<String>> emptyLabel,
    Arg<StratumMenuStyle?>? menuStyle,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> clearButtonLabel,
    Arg<bool>? isClearable,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<bool>? loading,
  }) : this.optionsArg = $initArg('options', options, null)!,
       this.valueArg = $initArg('value', value, null)!,
       this.placeholderArg = $initArg('placeholder', placeholder, null)!,
       this.labelArg = $initArg('label', label, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.warningTextArg = $initArg('warningText', warningText, null)!,
       this.successTextArg = $initArg('successText', successText, null)!,
       this.isRequiredArg = $initArg('isRequired', isRequired, BoolArg(false))!,
       this.leadArg = $initArg('lead', lead, null)!,
       this.leadStyleArg = $initArg(
         'leadStyle',
         leadStyle,
         EnumArg<StratumIconStyle>(
           StratumIconStyle.ghost,
           values: StratumIconStyle.values,
         ),
       )!,
       this.shortcutArg = $initArg('shortcut', shortcut, null)!,
       this.autofocusArg = $initArg('autofocus', autofocus, BoolArg(false))!,
       this.emptyLabelArg = $initArg('emptyLabel', emptyLabel, null)!,
       this.menuStyleArg = $initArg(
         'menuStyle',
         menuStyle,
         NullableEnumArg<StratumMenuStyle>(
           null,
           values: StratumMenuStyle.values,
         ),
       )!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.clearButtonLabelArg = $initArg(
         'clearButtonLabel',
         clearButtonLabel,
         null,
       )!,
       this.isClearableArg = $initArg(
         'isClearable',
         isClearable,
         BoolArg(false),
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
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!;

  DropdownKnobsArgs.fixed({
    required RequiredPreset<List<StratumDropdownOption<String>>> options,
    required Preset<String> value,
    required Preset<String> placeholder,
    required Preset<String> label,
    required Preset<String> semanticLabel,
    required Preset<String> helperText,
    required Preset<String> errorText,
    required Preset<String> warningText,
    required Preset<String> successText,
    bool isRequired = false,
    required Preset<StratumIconContent> lead,
    StratumIconStyle leadStyle = StratumIconStyle.ghost,
    required Preset<StratumKeyboardShortcut> shortcut,
    bool autofocus = false,
    required Preset<String> emptyLabel,
    StratumMenuStyle? menuStyle = null,
    required Preset<String> loadingLabel,
    required Preset<String> clearButtonLabel,
    bool isClearable = false,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    bool loading = false,
  }) : this.optionsArg = $initArg('options', Arg.fixed(options), null)!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.placeholderArg = $initArg(
         'placeholder',
         Arg.fixed(placeholder),
         null,
       )!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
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
       this.isRequiredArg = $initArg(
         'isRequired',
         Arg.fixed(isRequired),
         null,
       )!,
       this.leadArg = $initArg('lead', Arg.fixed(lead), null)!,
       this.leadStyleArg = $initArg('leadStyle', Arg.fixed(leadStyle), null)!,
       this.shortcutArg = $initArg('shortcut', Arg.fixed(shortcut), null)!,
       this.autofocusArg = $initArg('autofocus', Arg.fixed(autofocus), null)!,
       this.emptyLabelArg = $initArg(
         'emptyLabel',
         Arg.fixed(emptyLabel),
         null,
       )!,
       this.menuStyleArg = $initArg(
         'menuStyle',
         menuStyle == null ? null : Arg.fixed(menuStyle),
         null,
       ),
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.clearButtonLabelArg = $initArg(
         'clearButtonLabel',
         Arg.fixed(clearButtonLabel),
         null,
       )!,
       this.isClearableArg = $initArg(
         'isClearable',
         Arg.fixed(isClearable),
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
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!;

  final Arg<RequiredPreset<List<StratumDropdownOption<String>>>> optionsArg;

  final Arg<Preset<String>> valueArg;

  final Arg<Preset<String>> placeholderArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<Preset<String>> warningTextArg;

  final Arg<Preset<String>> successTextArg;

  final Arg<bool> isRequiredArg;

  final Arg<Preset<StratumIconContent>> leadArg;

  final Arg<StratumIconStyle> leadStyleArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<bool> autofocusArg;

  final Arg<Preset<String>> emptyLabelArg;

  final Arg<StratumMenuStyle?>? menuStyleArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> clearButtonLabelArg;

  final Arg<bool> isClearableArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  RequiredPreset<List<StratumDropdownOption<String>>> get options =>
      optionsArg.value;

  Preset<String> get value => valueArg.value;

  Preset<String> get placeholder => placeholderArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get errorText => errorTextArg.value;

  Preset<String> get warningText => warningTextArg.value;

  Preset<String> get successText => successTextArg.value;

  bool get isRequired => isRequiredArg.value;

  Preset<StratumIconContent> get lead => leadArg.value;

  StratumIconStyle get leadStyle => leadStyleArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  bool get autofocus => autofocusArg.value;

  Preset<String> get emptyLabel => emptyLabelArg.value;

  StratumMenuStyle? get menuStyle => menuStyleArg?.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get clearButtonLabel => clearButtonLabelArg.value;

  bool get isClearable => isClearableArg.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  @override
  List<Arg?> get list => [
    optionsArg,
    valueArg,
    placeholderArg,
    labelArg,
    semanticLabelArg,
    helperTextArg,
    errorTextArg,
    warningTextArg,
    successTextArg,
    isRequiredArg,
    leadArg,
    leadStyleArg,
    shortcutArg,
    autofocusArg,
    emptyLabelArg,
    menuStyleArg,
    loadingLabelArg,
    clearButtonLabelArg,
    isClearableArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    loadingArg,
  ];
}
