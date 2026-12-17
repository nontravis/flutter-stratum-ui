// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'comment_form.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumCommentForm, StoryArgs<StratumCommentForm>>;
typedef _Scenario = StratumCommentFormScenario;
typedef _Defaults = StratumCommentFormDefaults;
typedef _Story = StratumCommentFormStory;
typedef _Args = CommentFormKnobsArgs;
final StratumCommentFormComponent =
    Component<StratumCommentForm, StoryArgs<StratumCommentForm>>(
      name: componentMeta.name ?? 'StratumCommentForm',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Lets the current user write a comment or a reply and post it.

Draws the Figma CommentForm: a circle avatar beside a text field that
starts 96 px tall and grows with its text, with the post button under it.
It takes the width its parent gives and posts nothing itself: the app
passes the posting state back through [loading] and [errorText]. When
[loading] ends with no [errorText], the post is saved: the form clears its
field and announces it, and focus stays where it was. A non-null
[replyTo] makes it a reply form, with the reply wording and a Cancel
button, and fades in when it opens.

## Use when

- A comments block or a reply thread lets the user add a comment or a reply

## Don't use when

- The user edits or reads a comment already posted
- The whole comment section is needed

## Accessibility

- Reads the field as a multiline text field named "Comment", or in a reply
  form "Reply to" the author it answers; [fieldLabel] replaces the name
- Tab moves from the field to the post button, then Retry and Cancel; Enter
  adds a line, Ctrl+Enter, or Cmd+Enter on macOS and iOS, posts, and Esc
  closes a reply form
- Leaves the post button disabled while the text is blank, and runs
  nothing on a tap or a key while [loading], when the field turns read
  only and reads Loading after its name and Retry is disabled; under high
  contrast the post button draws as the neutral filled look, which keeps
  its label at 4.5:1
- A failed post keeps the typed text and shows [errorText] with a glyph,
  announces it once, and offers Retry; a saved post announces
  [postedAnnouncement]
- Keeps the avatar size at any text scale; the buttons wrap''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCommentFormScenario =
    Scenario<StratumCommentForm, CommentFormKnobsArgs>;
typedef StratumCommentFormDefaults =
    Defaults<StratumCommentForm, CommentFormKnobsArgs>;

class StratumCommentFormStory
    extends Story<StratumCommentForm, CommentFormKnobsArgs> {
  StratumCommentFormStory({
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

class CommentFormKnobsArgs extends StoryArgs<StratumCommentForm> {
  CommentFormKnobsArgs({
    required Arg<Preset<ImageProvider<Object>>> avatar,
    Arg<String?>? replyTo,
    Arg<String?>? placeholder,
    Arg<String?>? submitLabel,
    Arg<String?>? fieldLabel,
    required Arg<Preset<String>> errorText,
    Arg<String?>? retryLabel,
    Arg<String?>? cancelLabel,
    Arg<String?>? postedAnnouncement,
    Arg<bool>? disabled,
    Arg<bool>? loading,
    required Arg<Preset<StratumCommentFormCustomStyle>> customStyle,
  }) : this.avatarArg = $initArg('avatar', avatar, null)!,
       this.replyToArg = $initArg('replyTo', replyTo, NullableStringArg(null))!,
       this.placeholderArg = $initArg(
         'placeholder',
         placeholder,
         NullableStringArg(null),
       )!,
       this.submitLabelArg = $initArg(
         'submitLabel',
         submitLabel,
         NullableStringArg(null),
       )!,
       this.fieldLabelArg = $initArg(
         'fieldLabel',
         fieldLabel,
         NullableStringArg(null),
       )!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.retryLabelArg = $initArg(
         'retryLabel',
         retryLabel,
         NullableStringArg(null),
       )!,
       this.cancelLabelArg = $initArg(
         'cancelLabel',
         cancelLabel,
         NullableStringArg(null),
       )!,
       this.postedAnnouncementArg = $initArg(
         'postedAnnouncement',
         postedAnnouncement,
         NullableStringArg(null),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  CommentFormKnobsArgs.fixed({
    required Preset<ImageProvider<Object>> avatar,
    String? replyTo = null,
    String? placeholder = null,
    String? submitLabel = null,
    String? fieldLabel = null,
    required Preset<String> errorText,
    String? retryLabel = null,
    String? cancelLabel = null,
    String? postedAnnouncement = null,
    bool disabled = false,
    bool loading = false,
    required Preset<StratumCommentFormCustomStyle> customStyle,
  }) : this.avatarArg = $initArg('avatar', Arg.fixed(avatar), null)!,
       this.replyToArg = $initArg(
         'replyTo',
         replyTo == null ? null : Arg.fixed(replyTo),
         null,
       ),
       this.placeholderArg = $initArg(
         'placeholder',
         placeholder == null ? null : Arg.fixed(placeholder),
         null,
       ),
       this.submitLabelArg = $initArg(
         'submitLabel',
         submitLabel == null ? null : Arg.fixed(submitLabel),
         null,
       ),
       this.fieldLabelArg = $initArg(
         'fieldLabel',
         fieldLabel == null ? null : Arg.fixed(fieldLabel),
         null,
       ),
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
       this.retryLabelArg = $initArg(
         'retryLabel',
         retryLabel == null ? null : Arg.fixed(retryLabel),
         null,
       ),
       this.cancelLabelArg = $initArg(
         'cancelLabel',
         cancelLabel == null ? null : Arg.fixed(cancelLabel),
         null,
       ),
       this.postedAnnouncementArg = $initArg(
         'postedAnnouncement',
         postedAnnouncement == null ? null : Arg.fixed(postedAnnouncement),
         null,
       ),
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<Preset<ImageProvider<Object>>> avatarArg;

  final Arg<String?>? replyToArg;

  final Arg<String?>? placeholderArg;

  final Arg<String?>? submitLabelArg;

  final Arg<String?>? fieldLabelArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<String?>? retryLabelArg;

  final Arg<String?>? cancelLabelArg;

  final Arg<String?>? postedAnnouncementArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  final Arg<Preset<StratumCommentFormCustomStyle>> customStyleArg;

  Preset<ImageProvider<Object>> get avatar => avatarArg.value;

  String? get replyTo => replyToArg?.value;

  String? get placeholder => placeholderArg?.value;

  String? get submitLabel => submitLabelArg?.value;

  String? get fieldLabel => fieldLabelArg?.value;

  Preset<String> get errorText => errorTextArg.value;

  String? get retryLabel => retryLabelArg?.value;

  String? get cancelLabel => cancelLabelArg?.value;

  String? get postedAnnouncement => postedAnnouncementArg?.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  Preset<StratumCommentFormCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    avatarArg,
    replyToArg,
    placeholderArg,
    submitLabelArg,
    fieldLabelArg,
    errorTextArg,
    retryLabelArg,
    cancelLabelArg,
    postedAnnouncementArg,
    disabledArg,
    loadingArg,
    customStyleArg,
  ];
}
