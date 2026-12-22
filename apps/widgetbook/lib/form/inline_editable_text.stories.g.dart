// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'inline_editable_text.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumInlineEditableText, StoryArgs<StratumInlineEditableText>>;
typedef _Scenario = StratumInlineEditableTextScenario;
typedef _Defaults = StratumInlineEditableTextDefaults;
typedef _Story = StratumInlineEditableTextStory;
typedef _Args = InlineEditableTextKnobsArgs;
final StratumInlineEditableTextComponent =
    Component<StratumInlineEditableText, StoryArgs<StratumInlineEditableText>>(
      name: componentMeta.name ?? 'StratumInlineEditableText',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A single line of text that reads as plain text and turns into a text field
when the user activates it, such as a board name or a record title renamed
where it is read.

The Developer holds the text: the field shows [text], and [onSubmitted]
hears the text the user commits, which is the new [text] to show next. A
parent that refuses the change keeps showing its own text. A null
[onSubmitted] makes the text read only: no gesture starts an edit and
Tab skips it. While the text is empty the [placeholder] shows in a lighter
look.

A double click, a double tap, or a long press, or Enter or Space on the
focused text, starts editing in one line; a single click or tap only
focuses the text without a focus ring, and no hint names the gesture.
Enter or moving focus away commits the edit, and Esc cancels it and
restores the text from before. A commit that leaves the text empty, or
changes nothing, reports nothing and keeps the text from before. Until
editing starts the field builds no text controller or editor, so a long
list of names costs almost nothing.

The fill, border, and ring sit 8 px out from each side of the text and 1 px
above and below, inside the box, so the text sits 8 px in from the box
edge and nothing the field paints falls outside its box. Offset the field
to line the text up with its neighbours.

The field draws no label or helper text; [semanticLabel] names it for a
screen reader. A status message shows in the field frame's status row
under the text.

## Use when

- One visible value, such as a record title or a board name, can be
  renamed where it is read

## Don't use when

- The value is one field among others in a form: use a text input
- The value needs several lines to edit: use [StratumTextArea]
- The edit needs explicit save and cancel buttons

## Accessibility

- A screen reader reads the [semanticLabel], the text, and a hint that
  the text can be edited; give a label that names what the text edits,
  such as "Board name"
- Tab reaches the text and Enter or Space starts editing, as does the
  screen reader's activate action; the focus ring shows on any focus but a
  click or tap, and while editing, and a key pressed after a click turns it
  on; a disabled value or one in a feedback state draws it only while
  focused
- A double click, a double tap, or a long press starts the edit from a
  mouse, a finger, or a stylus; a single click or tap only focuses and
  draws no ring
- The mouse cursor over an editable value is the text cursor; a read only
  value shows the basic cursor and a disabled value the forbidden cursor
- Esc cancels the edit and stops at the field, so an enclosing dialog or
  sheet stays open
- The box is 30 px tall at rest, which meets 24 x 24 px but not the 44 and
  48 px mobile minimum; Tab with Enter starts the same edit
- The box grows with the text scale and the text wraps, so nothing clips
- Ring, fill, and status color changes jump when motion is reduced''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumInlineEditableTextScenario =
    Scenario<StratumInlineEditableText, InlineEditableTextKnobsArgs>;
typedef StratumInlineEditableTextDefaults =
    Defaults<StratumInlineEditableText, InlineEditableTextKnobsArgs>;

class StratumInlineEditableTextStory
    extends Story<StratumInlineEditableText, InlineEditableTextKnobsArgs> {
  StratumInlineEditableTextStory({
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

class InlineEditableTextKnobsArgs extends StoryArgs<StratumInlineEditableText> {
  InlineEditableTextKnobsArgs({
    required Arg<RequiredPreset<String>> text,
    required Arg<Preset<String>> placeholder,
    required Arg<RequiredPreset<String>> semanticLabel,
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
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
  }) : this.textArg = $initArg('text', text, null)!,
       this.placeholderArg = $initArg('placeholder', placeholder, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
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
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!;

  InlineEditableTextKnobsArgs.fixed({
    required RequiredPreset<String> text,
    required Preset<String> placeholder,
    required RequiredPreset<String> semanticLabel,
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
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
  }) : this.textArg = $initArg('text', Arg.fixed(text), null)!,
       this.placeholderArg = $initArg(
         'placeholder',
         Arg.fixed(placeholder),
         null,
       )!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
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

  final Arg<RequiredPreset<String>> textArg;

  final Arg<Preset<String>> placeholderArg;

  final Arg<RequiredPreset<String>> semanticLabelArg;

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

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  RequiredPreset<String> get text => textArg.value;

  Preset<String> get placeholder => placeholderArg.value;

  RequiredPreset<String> get semanticLabel => semanticLabelArg.value;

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

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  @override
  List<Arg?> get list => [
    textArg,
    placeholderArg,
    semanticLabelArg,
    errorTextArg,
    warningTextArg,
    successTextArg,
    selectionActionsBuilderArg,
    contextMenuBuilderArg,
    styleArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
  ];
}
