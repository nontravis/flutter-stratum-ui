// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'text_input.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumTextInput, StoryArgs<StratumTextInput>>;
typedef _Scenario = StratumTextInputScenario;
typedef _Defaults = StratumTextInputDefaults;
typedef _Story = StratumTextInputStory;
typedef _Args = TextInputKnobsArgs;
final StratumTextInputComponent =
    Component<StratumTextInput, StoryArgs<StratumTextInput>>(
      name: componentMeta.name ?? 'StratumTextInput',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A single-line field for one free-form value, such as a name, an email, a
URL, or a search query.

The field fills the width of its parent unless `customWidth` sets one, and
`size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
box height, at least 24 px, and picks the largest step that fits it for the
parts inside.
The box sits in a [StratumFieldFrame], which draws the [label], the focus
ring, and one status message or the [helperText]. Enter sends the value to
[onSubmitted] and never adds a line.

The border paints 1 px outside the box, except a shaded box at rest or
disabled, so give a clipping parent, such as a list row or a table cell,
1 px of room on each side.

## Use when

- The answer is one open-ended line that needs no structure

## Don't use when

- The value holds line breaks: use a text area
- The value is picked from a list or is a number with a range

## Accessibility

- A screen reader reads a text field with its [label], its value, and the
  status message or helper text as its hint; while its [shortcut] shows
  the caps, the key names end the label after a comma
- Tab reaches the field and shows the focus ring; Enter submits''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTextInputScenario =
    Scenario<StratumTextInput, TextInputKnobsArgs>;
typedef StratumTextInputDefaults =
    Defaults<StratumTextInput, TextInputKnobsArgs>;

class StratumTextInputStory
    extends Story<StratumTextInput, TextInputKnobsArgs> {
  StratumTextInputStory({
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

class TextInputKnobsArgs extends StoryArgs<StratumTextInput> {
  TextInputKnobsArgs({
    required Arg<Preset<String>> placeholder,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    required Arg<Preset<String>> warningText,
    required Arg<Preset<String>> successText,
    Arg<bool>? isRequired,
    Arg<bool>? isClearable,
    required Arg<Preset<StratumTextInputLeftItem>> leftItem,
    required Arg<Preset<StratumTextInputRightItem>> rightItem,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    required Arg<Preset<TextInputType>> keyboardType,
    required Arg<Preset<TextInputAction>> textInputAction,
    Arg<bool>? obscureText,
    required Arg<RequiredPreset<int>> maxLines,
    required Arg<Preset<Iterable<String>>> autofillHints,
    required Arg<Preset<List<TextInputFormatter>>> inputFormatters,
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
    required Arg<Preset<String>> clearButtonLabel,
    required Arg<Preset<String>> loadingLabel,
    Arg<StratumFieldStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<bool>? loading,
  }) : this.placeholderArg = $initArg('placeholder', placeholder, null)!,
       this.labelArg = $initArg('label', label, null)!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.warningTextArg = $initArg('warningText', warningText, null)!,
       this.successTextArg = $initArg('successText', successText, null)!,
       this.isRequiredArg = $initArg('isRequired', isRequired, BoolArg(false))!,
       this.isClearableArg = $initArg(
         'isClearable',
         isClearable,
         BoolArg(false),
       )!,
       this.leftItemArg = $initArg('leftItem', leftItem, null)!,
       this.rightItemArg = $initArg('rightItem', rightItem, null)!,
       this.shortcutArg = $initArg('shortcut', shortcut, null)!,
       this.keyboardTypeArg = $initArg('keyboardType', keyboardType, null)!,
       this.textInputActionArg = $initArg(
         'textInputAction',
         textInputAction,
         null,
       )!,
       this.obscureTextArg = $initArg(
         'obscureText',
         obscureText,
         BoolArg(false),
       )!,
       this.maxLinesArg = $initArg('maxLines', maxLines, null)!,
       this.autofillHintsArg = $initArg('autofillHints', autofillHints, null)!,
       this.inputFormattersArg = $initArg(
         'inputFormatters',
         inputFormatters,
         null,
       )!,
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
       this.clearButtonLabelArg = $initArg(
         'clearButtonLabel',
         clearButtonLabel,
         null,
       )!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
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

  TextInputKnobsArgs.fixed({
    required Preset<String> placeholder,
    required Preset<String> label,
    required Preset<String> helperText,
    required Preset<String> errorText,
    required Preset<String> warningText,
    required Preset<String> successText,
    bool isRequired = false,
    bool isClearable = false,
    required Preset<StratumTextInputLeftItem> leftItem,
    required Preset<StratumTextInputRightItem> rightItem,
    required Preset<StratumKeyboardShortcut> shortcut,
    required Preset<TextInputType> keyboardType,
    required Preset<TextInputAction> textInputAction,
    bool obscureText = false,
    required RequiredPreset<int> maxLines,
    required Preset<Iterable<String>> autofillHints,
    required Preset<List<TextInputFormatter>> inputFormatters,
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
    required Preset<String> clearButtonLabel,
    required Preset<String> loadingLabel,
    StratumFieldStyle style = StratumFieldStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    bool loading = false,
  }) : this.placeholderArg = $initArg(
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
       this.isRequiredArg = $initArg(
         'isRequired',
         Arg.fixed(isRequired),
         null,
       )!,
       this.isClearableArg = $initArg(
         'isClearable',
         Arg.fixed(isClearable),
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
       this.textInputActionArg = $initArg(
         'textInputAction',
         Arg.fixed(textInputAction),
         null,
       )!,
       this.obscureTextArg = $initArg(
         'obscureText',
         Arg.fixed(obscureText),
         null,
       )!,
       this.maxLinesArg = $initArg('maxLines', Arg.fixed(maxLines), null)!,
       this.autofillHintsArg = $initArg(
         'autofillHints',
         Arg.fixed(autofillHints),
         null,
       )!,
       this.inputFormattersArg = $initArg(
         'inputFormatters',
         Arg.fixed(inputFormatters),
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
       this.clearButtonLabelArg = $initArg(
         'clearButtonLabel',
         Arg.fixed(clearButtonLabel),
         null,
       )!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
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

  final Arg<Preset<String>> placeholderArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<Preset<String>> warningTextArg;

  final Arg<Preset<String>> successTextArg;

  final Arg<bool> isRequiredArg;

  final Arg<bool> isClearableArg;

  final Arg<Preset<StratumTextInputLeftItem>> leftItemArg;

  final Arg<Preset<StratumTextInputRightItem>> rightItemArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<Preset<TextInputType>> keyboardTypeArg;

  final Arg<Preset<TextInputAction>> textInputActionArg;

  final Arg<bool> obscureTextArg;

  final Arg<RequiredPreset<int>> maxLinesArg;

  final Arg<Preset<Iterable<String>>> autofillHintsArg;

  final Arg<Preset<List<TextInputFormatter>>> inputFormattersArg;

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

  final Arg<Preset<String>> clearButtonLabelArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  Preset<String> get placeholder => placeholderArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get errorText => errorTextArg.value;

  Preset<String> get warningText => warningTextArg.value;

  Preset<String> get successText => successTextArg.value;

  bool get isRequired => isRequiredArg.value;

  bool get isClearable => isClearableArg.value;

  Preset<StratumTextInputLeftItem> get leftItem => leftItemArg.value;

  Preset<StratumTextInputRightItem> get rightItem => rightItemArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  Preset<TextInputType> get keyboardType => keyboardTypeArg.value;

  Preset<TextInputAction> get textInputAction => textInputActionArg.value;

  bool get obscureText => obscureTextArg.value;

  RequiredPreset<int> get maxLines => maxLinesArg.value;

  Preset<Iterable<String>> get autofillHints => autofillHintsArg.value;

  Preset<List<TextInputFormatter>> get inputFormatters =>
      inputFormattersArg.value;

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

  Preset<String> get clearButtonLabel => clearButtonLabelArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  StratumFieldStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  @override
  List<Arg?> get list => [
    placeholderArg,
    labelArg,
    helperTextArg,
    errorTextArg,
    warningTextArg,
    successTextArg,
    isRequiredArg,
    isClearableArg,
    leftItemArg,
    rightItemArg,
    shortcutArg,
    keyboardTypeArg,
    textInputActionArg,
    obscureTextArg,
    maxLinesArg,
    autofillHintsArg,
    inputFormattersArg,
    autofocusArg,
    readOnlyArg,
    selectionActionsBuilderArg,
    contextMenuBuilderArg,
    clearButtonLabelArg,
    loadingLabelArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    loadingArg,
  ];
}
