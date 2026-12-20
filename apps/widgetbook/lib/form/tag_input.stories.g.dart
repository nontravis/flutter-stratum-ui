// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'tag_input.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumTagInput, StoryArgs<StratumTagInput>>;
typedef _Scenario = StratumTagInputScenario;
typedef _Defaults = StratumTagInputDefaults;
typedef _Story = StratumTagInputStory;
typedef _Args = TagInputKnobsArgs;
final StratumTagInputComponent =
    Component<StratumTagInput, StoryArgs<StratumTagInput>>(
      name: componentMeta.name ?? 'StratumTagInput',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A form field that turns each typed value into a removable tag, for several
free-form values such as emails, labels, or keywords, with a label, helper
text, and a status message.

The field fills the width of its parent unless `customWidth` sets one, and
`size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
one-row box height, at least 24 px, and picks the largest step that fits it
for the tags inside. The box sits in a [StratumFieldFrame], which draws the
[label], the focus ring, and one status message or the [helperText]. One
tag draws for each entry of [value], in order, then the typed text, on one
wrapping row. The [placeholder] shows while the field holds no tag and no
typed text, as do the ✱ mark of a required field and the keys of [shortcut],
which the latter hides on focus. While [loading], a spinner shows at the
end of the box in place of the mark and the field keeps taking typing,
commits, and removals; the app ends the loading, since the field holds no
timer.

The border paints 1 px outside the box, except a shaded box at rest or
disabled, so give a clipping parent, such as a list row or a table cell,
1 px of room on each side.

## Use when

- The user enters several emails, labels, or keywords, each removable on
  its own

## Don't use when

- Only one value is needed: use a text input
- The values come from a fixed list: use a tag dropdown

## Accessibility

- The field needs a [label] or a [semanticLabel]; a placeholder never
  stands in for it
- A tag shows its value as text, and a status message adds a glyph beside
  its color
- A screen reader reads the label, each tag with its remove button, then
  one text field; a remove button reads "Remove" plus its tag's value, or
  [removeLabel] and the value
- Each commit, skipped duplicate, removal, and selected tag sends one
  announcement in the app's language, or the text of [addedLabel],
  [duplicateLabel], or [selectedTagLabel]
- A remove button takes no Tab stop; Backspace, the arrow keys, Delete, and
  Escape reach each tag from the input, which keeps focus
- Tab runs an acting [leftItem], the input, then an acting [rightItem]; a
  decorative icon, a prefix, and a suffix take no Tab stop
- While [loading], the text field's node reads the label, then
  [loadingLabel] or the built-in "Loading"; the spinner adds no node and
  nothing is announced when loading starts or ends
- A required field reads as required whatever it holds; the ✱ mark adds no
  node
- While the keys of [shortcut] show, the field's name ends with their names
- A [readOnly] field keeps its one Tab stop and reads as read only
- A disabled field takes no focus, tap, or key and reads as disabled; its
  remove buttons stay drawn and take no press''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTagInputScenario = Scenario<StratumTagInput, TagInputKnobsArgs>;
typedef StratumTagInputDefaults = Defaults<StratumTagInput, TagInputKnobsArgs>;

class StratumTagInputStory extends Story<StratumTagInput, TagInputKnobsArgs> {
  StratumTagInputStory({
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

class TagInputKnobsArgs extends StoryArgs<StratumTagInput> {
  TagInputKnobsArgs({
    required Arg<Preset<List<String>>> value,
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
    required Arg<Preset<TextInputType>> keyboardType,
    Arg<bool>? autofocus,
    Arg<bool>? readOnly,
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
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> removeLabel,
    required Arg<Preset<String Function(String)>> addedLabel,
    required Arg<Preset<String Function(String)>> duplicateLabel,
    required Arg<Preset<String Function(String)>> selectedTagLabel,
    required Arg<RequiredPreset<int>> maxLines,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<bool>? loading,
  }) : this.valueArg = $initArg('value', value, null)!,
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
       this.keyboardTypeArg = $initArg('keyboardType', keyboardType, null)!,
       this.autofocusArg = $initArg('autofocus', autofocus, BoolArg(false))!,
       this.readOnlyArg = $initArg('readOnly', readOnly, BoolArg(false))!,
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
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.removeLabelArg = $initArg('removeLabel', removeLabel, null)!,
       this.addedLabelArg = $initArg('addedLabel', addedLabel, null)!,
       this.duplicateLabelArg = $initArg(
         'duplicateLabel',
         duplicateLabel,
         null,
       )!,
       this.selectedTagLabelArg = $initArg(
         'selectedTagLabel',
         selectedTagLabel,
         null,
       )!,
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

  TagInputKnobsArgs.fixed({
    required Preset<List<String>> value,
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
    required Preset<TextInputType> keyboardType,
    bool autofocus = false,
    bool readOnly = false,
    required Preset<
      List<StratumSelectTooltipItem> Function(
        BuildContext,
        List<StratumSelectTooltipItem>,
      )
    >
    selectionActionsBuilder,
    required Preset<Widget Function(BuildContext, EditableTextState)>
    contextMenuBuilder,
    required Preset<String> loadingLabel,
    required Preset<String> removeLabel,
    required Preset<String Function(String)> addedLabel,
    required Preset<String Function(String)> duplicateLabel,
    required Preset<String Function(String)> selectedTagLabel,
    required RequiredPreset<int> maxLines,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    bool loading = false,
  }) : this.valueArg = $initArg('value', Arg.fixed(value), null)!,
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
       this.keyboardTypeArg = $initArg(
         'keyboardType',
         Arg.fixed(keyboardType),
         null,
       )!,
       this.autofocusArg = $initArg('autofocus', Arg.fixed(autofocus), null)!,
       this.readOnlyArg = $initArg('readOnly', Arg.fixed(readOnly), null)!,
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
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.removeLabelArg = $initArg(
         'removeLabel',
         Arg.fixed(removeLabel),
         null,
       )!,
       this.addedLabelArg = $initArg(
         'addedLabel',
         Arg.fixed(addedLabel),
         null,
       )!,
       this.duplicateLabelArg = $initArg(
         'duplicateLabel',
         Arg.fixed(duplicateLabel),
         null,
       )!,
       this.selectedTagLabelArg = $initArg(
         'selectedTagLabel',
         Arg.fixed(selectedTagLabel),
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

  final Arg<Preset<List<String>>> valueArg;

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

  final Arg<Preset<TextInputType>> keyboardTypeArg;

  final Arg<bool> autofocusArg;

  final Arg<bool> readOnlyArg;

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

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> removeLabelArg;

  final Arg<Preset<String Function(String)>> addedLabelArg;

  final Arg<Preset<String Function(String)>> duplicateLabelArg;

  final Arg<Preset<String Function(String)>> selectedTagLabelArg;

  final Arg<RequiredPreset<int>> maxLinesArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  Preset<List<String>> get value => valueArg.value;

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

  Preset<TextInputType> get keyboardType => keyboardTypeArg.value;

  bool get autofocus => autofocusArg.value;

  bool get readOnly => readOnlyArg.value;

  Preset<
    List<StratumSelectTooltipItem> Function(
      BuildContext,
      List<StratumSelectTooltipItem>,
    )
  >
  get selectionActionsBuilder => selectionActionsBuilderArg.value;

  Preset<Widget Function(BuildContext, EditableTextState)>
  get contextMenuBuilder => contextMenuBuilderArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get removeLabel => removeLabelArg.value;

  Preset<String Function(String)> get addedLabel => addedLabelArg.value;

  Preset<String Function(String)> get duplicateLabel => duplicateLabelArg.value;

  Preset<String Function(String)> get selectedTagLabel =>
      selectedTagLabelArg.value;

  RequiredPreset<int> get maxLines => maxLinesArg.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  @override
  List<Arg?> get list => [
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
    keyboardTypeArg,
    autofocusArg,
    readOnlyArg,
    selectionActionsBuilderArg,
    contextMenuBuilderArg,
    loadingLabelArg,
    removeLabelArg,
    addedLabelArg,
    duplicateLabelArg,
    selectedTagLabelArg,
    maxLinesArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    loadingArg,
  ];
}
