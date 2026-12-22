// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'text_area.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumTextArea, StoryArgs<StratumTextArea>>;
typedef _Scenario = StratumTextAreaScenario;
typedef _Defaults = StratumTextAreaDefaults;
typedef _Story = StratumTextAreaStory;
typedef _Args = TextAreaKnobsArgs;
final StratumTextAreaComponent =
    Component<StratumTextArea, StoryArgs<StratumTextArea>>(
      name: componentMeta.name ?? 'StratumTextArea',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A multi-line text field for open-ended prose, such as a comment, a note, or
a message.

Text that overflows the box scrolls inside it under the Stratum scrollbar;
by default the box never grows by itself. The user drags the bottom-end
corner to make the box taller, never below 96 px, and a Developer can turn
that off with [isResizable]. A Developer who sets [minLines] or
[maxLines] makes the box grow with its text instead, from [minLines] lines
up to [maxLines] lines, and then the text scrolls inside; such a box draws
no resize corner, and `customHeight` is the least height of the box. Enter
inserts a line break and never submits a form. The box sits in a
[StratumFieldFrame], which draws the [label], the focus ring, and one
status message or the [helperText]. `customWidth` sets the width of the
whole field and `customHeight` the starting height of the box; a changed
`customHeight` replaces a height the user dragged.

The border paints 1 px outside the box, except a shaded box at rest or
disabled, so give a clipping parent, such as a list row or a table cell,
1 px of room on each side.

## Use when

- The length of the answer is unknown or the text may hold line breaks
- The field needs a visible label above it and a hint or message below it

## Don't use when

- One short line is enough: use a single-line text field
- The text needs formatting such as bold or links

## Accessibility

- A screen reader reads a multiline text field with its [label], its text,
  and whether it is enabled or focused; the helper text or status message
  is its hint
- A [semanticLabel] names the field for a screen reader when no [label]
  shows; a shown [label] stays the name
- Tab reaches the field and shows the focus ring, and Tab again leaves it;
  no key resizes the box, so the text stays reachable by scrolling
- The resize corner's hit box is at least 24 x 24 px around its 8 px glyph,
  and the glyph is hidden from a screen reader
- A [readOnly] field keeps its focus and text, takes no edit, and reads as
  read only
- A disabled field takes no focus and no pointer input
- Ring, fill, and status color changes jump when motion is reduced; the
  resize drag never animates''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTextAreaScenario = Scenario<StratumTextArea, TextAreaKnobsArgs>;
typedef StratumTextAreaDefaults = Defaults<StratumTextArea, TextAreaKnobsArgs>;

class StratumTextAreaStory extends Story<StratumTextArea, TextAreaKnobsArgs> {
  StratumTextAreaStory({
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

class TextAreaKnobsArgs extends StoryArgs<StratumTextArea> {
  TextAreaKnobsArgs({
    required Arg<Preset<String>> placeholder,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    required Arg<Preset<String>> warningText,
    required Arg<Preset<String>> successText,
    Arg<String?>? semanticLabel,
    Arg<int?>? minLines,
    Arg<int?>? maxLines,
    Arg<bool>? readOnly,
    Arg<bool>? isResizable,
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
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
  }) : this.placeholderArg = $initArg('placeholder', placeholder, null)!,
       this.labelArg = $initArg('label', label, null)!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.warningTextArg = $initArg('warningText', warningText, null)!,
       this.successTextArg = $initArg('successText', successText, null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         NullableStringArg(null),
       )!,
       this.minLinesArg = $initArg('minLines', minLines, NullableIntArg(null))!,
       this.maxLinesArg = $initArg('maxLines', maxLines, NullableIntArg(null))!,
       this.readOnlyArg = $initArg('readOnly', readOnly, BoolArg(false))!,
       this.isResizableArg = $initArg(
         'isResizable',
         isResizable,
         BoolArg(true),
       )!,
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
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!;

  TextAreaKnobsArgs.fixed({
    required Preset<String> placeholder,
    required Preset<String> label,
    required Preset<String> helperText,
    required Preset<String> errorText,
    required Preset<String> warningText,
    required Preset<String> successText,
    String? semanticLabel = null,
    int? minLines = null,
    int? maxLines = null,
    bool readOnly = false,
    bool isResizable = true,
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
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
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
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel == null ? null : Arg.fixed(semanticLabel),
         null,
       ),
       this.minLinesArg = $initArg(
         'minLines',
         minLines == null ? null : Arg.fixed(minLines),
         null,
       ),
       this.maxLinesArg = $initArg(
         'maxLines',
         maxLines == null ? null : Arg.fixed(maxLines),
         null,
       ),
       this.readOnlyArg = $initArg('readOnly', Arg.fixed(readOnly), null)!,
       this.isResizableArg = $initArg(
         'isResizable',
         Arg.fixed(isResizable),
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

  final Arg<Preset<String>> placeholderArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<Preset<String>> warningTextArg;

  final Arg<Preset<String>> successTextArg;

  final Arg<String?>? semanticLabelArg;

  final Arg<int?>? minLinesArg;

  final Arg<int?>? maxLinesArg;

  final Arg<bool> readOnlyArg;

  final Arg<bool> isResizableArg;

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

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  Preset<String> get placeholder => placeholderArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get errorText => errorTextArg.value;

  Preset<String> get warningText => warningTextArg.value;

  Preset<String> get successText => successTextArg.value;

  String? get semanticLabel => semanticLabelArg?.value;

  int? get minLines => minLinesArg?.value;

  int? get maxLines => maxLinesArg?.value;

  bool get readOnly => readOnlyArg.value;

  bool get isResizable => isResizableArg.value;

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

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  @override
  List<Arg?> get list => [
    placeholderArg,
    labelArg,
    helperTextArg,
    errorTextArg,
    warningTextArg,
    successTextArg,
    semanticLabelArg,
    minLinesArg,
    maxLinesArg,
    readOnlyArg,
    isResizableArg,
    selectionActionsBuilderArg,
    contextMenuBuilderArg,
    styleArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
  ];
}
