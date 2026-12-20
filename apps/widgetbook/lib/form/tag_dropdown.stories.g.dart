// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'tag_dropdown.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumTagDropdown, StoryArgs<StratumTagDropdown>>;
typedef _Scenario<T extends Object> = StratumTagDropdownScenario<T>;
typedef _Defaults = StratumTagDropdownDefaults;
typedef _Story<T extends Object> = StratumTagDropdownStory<T>;
typedef _Args<T extends Object> = TagDropdownKnobsArgs<T>;
final StratumTagDropdownComponent =
    Component<StratumTagDropdown, StoryArgs<StratumTagDropdown>>(
      name: componentMeta.name ?? 'StratumTagDropdown',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A form field for picking several values from a fixed list, each shown as a
removable tag in the field, with a label, helper text, and a status
message.

The field fills the width of its parent unless `customWidth` sets one, and
`size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
box height, at least 24 px, and picks the largest step that fits it. The box
sits in a [StratumFieldFrame], which draws the [label], the focus ring, and
one status message or the [helperText]. A tap, Enter, Space, or Down Arrow
opens the options as a list of checkbox rows that stays open while the user
ticks them. The tags follow the order of [value] and wrap onto up to
[maxLines] rows.

The border paints 1 px outside the box, except a shaded box at rest or
disabled, so give a clipping parent, such as a list row or a table cell,
1 px of room on each side.

## Use when

- A form asks for several options out of a fixed list, such as skills or
  assignees

## Don't use when

- Only one option is ever picked: use a dropdown
- The user types to filter the list or adds values not on it: use a
  combobox

## Accessibility

- Tab reaches the field and shows the focus ring on any focus; a tag's
  remove button takes no Tab stop, and Backspace in the field removes the
  last tag
- A screen reader reads one menu button with the field's name, its tags,
  and the picked count, and whether the list is open; the field needs a
  [label] or a [semanticLabel]
- While the caps of [shortcut] show, the key names follow the field's name;
  the field binds no key, and the scope that declares it runs it
- A disabled field takes no focus and no tap and does not open''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTagDropdownScenario<T extends Object> =
    Scenario<StratumTagDropdown<T>, TagDropdownKnobsArgs<T>>;
typedef StratumTagDropdownDefaults =
    Defaults<StratumTagDropdown, TagDropdownKnobsArgs>;

class StratumTagDropdownStory<T extends Object>
    extends Story<StratumTagDropdown<T>, TagDropdownKnobsArgs<T>> {
  StratumTagDropdownStory({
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

class TagDropdownKnobsArgs<T extends Object>
    extends StoryArgs<StratumTagDropdown<T>> {
  TagDropdownKnobsArgs({
    required Arg<RequiredPreset<List<StratumDropdownOption<String>>>> options,
    required Arg<Preset<Set<String>>> value,
    required Arg<Preset<String>> placeholder,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    required Arg<Preset<String>> warningText,
    required Arg<Preset<String>> successText,
    Arg<bool>? isRequired,
    required Arg<Preset<StratumTextInputLeftItem>> leftItem,
    required Arg<Preset<StratumTextInputRightItem>> rightItem,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    Arg<bool>? autofocus,
    required Arg<Preset<String>> emptyLabel,
    Arg<StratumMenuStyle?>? menuStyle,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> pickedCountLabel,
    required Arg<Preset<String>> removeLabel,
    required Arg<RequiredPreset<int>> maxLines,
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
       this.leftItemArg = $initArg('leftItem', leftItem, null)!,
       this.rightItemArg = $initArg('rightItem', rightItem, null)!,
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
       this.pickedCountLabelArg = $initArg(
         'pickedCountLabel',
         pickedCountLabel,
         null,
       )!,
       this.removeLabelArg = $initArg('removeLabel', removeLabel, null)!,
       this.maxLinesArg = $initArg('maxLines', maxLines, null)!,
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

  TagDropdownKnobsArgs.fixed({
    required RequiredPreset<List<StratumDropdownOption<String>>> options,
    required Preset<Set<String>> value,
    required Preset<String> placeholder,
    required Preset<String> label,
    required Preset<String> semanticLabel,
    required Preset<String> helperText,
    required Preset<String> errorText,
    required Preset<String> warningText,
    required Preset<String> successText,
    bool isRequired = false,
    required Preset<StratumTextInputLeftItem> leftItem,
    required Preset<StratumTextInputRightItem> rightItem,
    required Preset<StratumKeyboardShortcut> shortcut,
    bool autofocus = false,
    required Preset<String> emptyLabel,
    StratumMenuStyle? menuStyle = null,
    required Preset<String> loadingLabel,
    required Preset<String> pickedCountLabel,
    required Preset<String> removeLabel,
    required RequiredPreset<int> maxLines,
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
       this.leftItemArg = $initArg('leftItem', Arg.fixed(leftItem), null)!,
       this.rightItemArg = $initArg('rightItem', Arg.fixed(rightItem), null)!,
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
       this.pickedCountLabelArg = $initArg(
         'pickedCountLabel',
         Arg.fixed(pickedCountLabel),
         null,
       )!,
       this.removeLabelArg = $initArg(
         'removeLabel',
         Arg.fixed(removeLabel),
         null,
       )!,
       this.maxLinesArg = $initArg('maxLines', Arg.fixed(maxLines), null)!,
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

  final Arg<Preset<Set<String>>> valueArg;

  final Arg<Preset<String>> placeholderArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<Preset<String>> warningTextArg;

  final Arg<Preset<String>> successTextArg;

  final Arg<bool> isRequiredArg;

  final Arg<Preset<StratumTextInputLeftItem>> leftItemArg;

  final Arg<Preset<StratumTextInputRightItem>> rightItemArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<bool> autofocusArg;

  final Arg<Preset<String>> emptyLabelArg;

  final Arg<StratumMenuStyle?>? menuStyleArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> pickedCountLabelArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<RequiredPreset<int>> maxLinesArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  RequiredPreset<List<StratumDropdownOption<String>>> get options =>
      optionsArg.value;

  Preset<Set<String>> get value => valueArg.value;

  Preset<String> get placeholder => placeholderArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get errorText => errorTextArg.value;

  Preset<String> get warningText => warningTextArg.value;

  Preset<String> get successText => successTextArg.value;

  bool get isRequired => isRequiredArg.value;

  Preset<StratumTextInputLeftItem> get leftItem => leftItemArg.value;

  Preset<StratumTextInputRightItem> get rightItem => rightItemArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  bool get autofocus => autofocusArg.value;

  Preset<String> get emptyLabel => emptyLabelArg.value;

  StratumMenuStyle? get menuStyle => menuStyleArg?.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get pickedCountLabel => pickedCountLabelArg.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  RequiredPreset<int> get maxLines => maxLinesArg.value;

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
    leftItemArg,
    rightItemArg,
    shortcutArg,
    autofocusArg,
    emptyLabelArg,
    menuStyleArg,
    loadingLabelArg,
    pickedCountLabelArg,
    removeLabelArg,
    maxLinesArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    loadingArg,
  ];
}
