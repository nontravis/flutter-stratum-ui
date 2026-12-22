// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'comment.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumComment, StoryArgs<StratumComment>>;
typedef _Scenario = StratumCommentScenario;
typedef _Defaults = StratumCommentDefaults;
typedef _Story = StratumCommentStory;
typedef _Args = CommentKnobsArgs;
final StratumCommentComponent =
    Component<StratumComment, StoryArgs<StratumComment>>(
      name: componentMeta.name ?? 'StratumComment',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows one user's posted comment with its author, time, body, like and
dislike counts, and a Reply action.

Draws the Figma Comment at the [level] of its reply depth: the avatar and
the content side by side, indented from the start by 0, 44, or 88 px, which
mirrors in right-to-left. It takes the width its parent gives and keeps one
piece of state, whether the body is open for editing: the counts and the
pressed like or dislike follow [comment], which the app passes back after
each press. The time reads in the month names and clock of the locale, such
as "February 19, 7:37 AM".

## Use when

- A list or a reply thread shows one comment, or a notification preview
  shows one highlighted comment

## Don't use when

- The user writes a comment or a reply

## Accessibility

- Reads the author as a heading, then the time, the body, and the actions
- Reads each reaction button as a toggle button named by its author and
  count, such as "Like Jane Cooper's comment, 324 likes"; [likeLabel] and
  [dislikeLabel] replace that name and take the author and the count
- A pressed like or dislike shows a filled icon and a highlighted comment
  shows a text label, never color alone
- Edit, on an own comment with an [onEditSubmitted], turns the body into a
  multiline field named "Comment" ([editFieldLabel] replaces the name) with
  focus in it, and Save and Cancel
  replace the actions; Esc, from anywhere in the comment, and Cancel close
  the field, and Save, Cancel, and Esc return focus to Edit; Save is
  disabled while the text is blank or equals the body, and a sliver keeps
  the comment built while its field is open
- Wraps the text and the action row at any text scale; the avatar keeps its
  size

Editing needs an `Overlay` above the comment, which `WidgetsApp` gives.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCommentScenario = Scenario<StratumComment, CommentKnobsArgs>;
typedef StratumCommentDefaults = Defaults<StratumComment, CommentKnobsArgs>;

class StratumCommentStory extends Story<StratumComment, CommentKnobsArgs> {
  StratumCommentStory({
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

class CommentKnobsArgs extends StoryArgs<StratumComment> {
  CommentKnobsArgs({
    required Arg<RequiredPreset<StratumCommentData>> comment,
    Arg<StratumCommentLevel>? level,
    Arg<String?>? replyToAuthor,
    Arg<bool>? showActions,
    Arg<bool>? showLike,
    Arg<bool>? showDislike,
    Arg<bool>? showReply,
    required Arg<Preset<String Function(String, int)>> likeLabel,
    required Arg<Preset<String Function(String, int)>> dislikeLabel,
    Arg<String?>? replyLabel,
    Arg<String?>? editLabel,
    Arg<String?>? deleteLabel,
    Arg<String?>? saveLabel,
    Arg<String?>? cancelLabel,
    Arg<String?>? editFieldLabel,
    Arg<String?>? editedLabel,
    Arg<String?>? highlightLabel,
    required Arg<Preset<String Function(String)>> replyToLabel,
    required Arg<Preset<StratumCommentCustomStyle>> customStyle,
    Arg<bool>? editable,
  }) : this.commentArg = $initArg('comment', comment, null)!,
       this.levelArg = $initArg(
         'level',
         level,
         EnumArg<StratumCommentLevel>(
           StratumCommentLevel.first,
           values: StratumCommentLevel.values,
         ),
       )!,
       this.replyToAuthorArg = $initArg(
         'replyToAuthor',
         replyToAuthor,
         NullableStringArg(null),
       )!,
       this.showActionsArg = $initArg(
         'showActions',
         showActions,
         BoolArg(true),
       )!,
       this.showLikeArg = $initArg('showLike', showLike, BoolArg(true))!,
       this.showDislikeArg = $initArg(
         'showDislike',
         showDislike,
         BoolArg(true),
       )!,
       this.showReplyArg = $initArg('showReply', showReply, BoolArg(true))!,
       this.likeLabelArg = $initArg('likeLabel', likeLabel, null)!,
       this.dislikeLabelArg = $initArg('dislikeLabel', dislikeLabel, null)!,
       this.replyLabelArg = $initArg(
         'replyLabel',
         replyLabel,
         NullableStringArg(null),
       )!,
       this.editLabelArg = $initArg(
         'editLabel',
         editLabel,
         NullableStringArg(null),
       )!,
       this.deleteLabelArg = $initArg(
         'deleteLabel',
         deleteLabel,
         NullableStringArg(null),
       )!,
       this.saveLabelArg = $initArg(
         'saveLabel',
         saveLabel,
         NullableStringArg(null),
       )!,
       this.cancelLabelArg = $initArg(
         'cancelLabel',
         cancelLabel,
         NullableStringArg(null),
       )!,
       this.editFieldLabelArg = $initArg(
         'editFieldLabel',
         editFieldLabel,
         NullableStringArg(null),
       )!,
       this.editedLabelArg = $initArg(
         'editedLabel',
         editedLabel,
         NullableStringArg(null),
       )!,
       this.highlightLabelArg = $initArg(
         'highlightLabel',
         highlightLabel,
         NullableStringArg(null),
       )!,
       this.replyToLabelArg = $initArg('replyToLabel', replyToLabel, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.editableArg = $initArg('editable', editable, BoolArg(true))!;

  CommentKnobsArgs.fixed({
    required RequiredPreset<StratumCommentData> comment,
    StratumCommentLevel level = StratumCommentLevel.first,
    String? replyToAuthor = null,
    bool showActions = true,
    bool showLike = true,
    bool showDislike = true,
    bool showReply = true,
    required Preset<String Function(String, int)> likeLabel,
    required Preset<String Function(String, int)> dislikeLabel,
    String? replyLabel = null,
    String? editLabel = null,
    String? deleteLabel = null,
    String? saveLabel = null,
    String? cancelLabel = null,
    String? editFieldLabel = null,
    String? editedLabel = null,
    String? highlightLabel = null,
    required Preset<String Function(String)> replyToLabel,
    required Preset<StratumCommentCustomStyle> customStyle,
    bool editable = true,
  }) : this.commentArg = $initArg('comment', Arg.fixed(comment), null)!,
       this.levelArg = $initArg('level', Arg.fixed(level), null)!,
       this.replyToAuthorArg = $initArg(
         'replyToAuthor',
         replyToAuthor == null ? null : Arg.fixed(replyToAuthor),
         null,
       ),
       this.showActionsArg = $initArg(
         'showActions',
         Arg.fixed(showActions),
         null,
       )!,
       this.showLikeArg = $initArg('showLike', Arg.fixed(showLike), null)!,
       this.showDislikeArg = $initArg(
         'showDislike',
         Arg.fixed(showDislike),
         null,
       )!,
       this.showReplyArg = $initArg('showReply', Arg.fixed(showReply), null)!,
       this.likeLabelArg = $initArg('likeLabel', Arg.fixed(likeLabel), null)!,
       this.dislikeLabelArg = $initArg(
         'dislikeLabel',
         Arg.fixed(dislikeLabel),
         null,
       )!,
       this.replyLabelArg = $initArg(
         'replyLabel',
         replyLabel == null ? null : Arg.fixed(replyLabel),
         null,
       ),
       this.editLabelArg = $initArg(
         'editLabel',
         editLabel == null ? null : Arg.fixed(editLabel),
         null,
       ),
       this.deleteLabelArg = $initArg(
         'deleteLabel',
         deleteLabel == null ? null : Arg.fixed(deleteLabel),
         null,
       ),
       this.saveLabelArg = $initArg(
         'saveLabel',
         saveLabel == null ? null : Arg.fixed(saveLabel),
         null,
       ),
       this.cancelLabelArg = $initArg(
         'cancelLabel',
         cancelLabel == null ? null : Arg.fixed(cancelLabel),
         null,
       ),
       this.editFieldLabelArg = $initArg(
         'editFieldLabel',
         editFieldLabel == null ? null : Arg.fixed(editFieldLabel),
         null,
       ),
       this.editedLabelArg = $initArg(
         'editedLabel',
         editedLabel == null ? null : Arg.fixed(editedLabel),
         null,
       ),
       this.highlightLabelArg = $initArg(
         'highlightLabel',
         highlightLabel == null ? null : Arg.fixed(highlightLabel),
         null,
       ),
       this.replyToLabelArg = $initArg(
         'replyToLabel',
         Arg.fixed(replyToLabel),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.editableArg = $initArg('editable', Arg.fixed(editable), null)!;

  final Arg<RequiredPreset<StratumCommentData>> commentArg;

  final Arg<StratumCommentLevel> levelArg;

  final Arg<String?>? replyToAuthorArg;

  final Arg<bool> showActionsArg;

  final Arg<bool> showLikeArg;

  final Arg<bool> showDislikeArg;

  final Arg<bool> showReplyArg;

  final Arg<Preset<String Function(String, int)>> likeLabelArg;

  final Arg<Preset<String Function(String, int)>> dislikeLabelArg;

  final Arg<String?>? replyLabelArg;

  final Arg<String?>? editLabelArg;

  final Arg<String?>? deleteLabelArg;

  final Arg<String?>? saveLabelArg;

  final Arg<String?>? cancelLabelArg;

  final Arg<String?>? editFieldLabelArg;

  final Arg<String?>? editedLabelArg;

  final Arg<String?>? highlightLabelArg;

  final Arg<Preset<String Function(String)>> replyToLabelArg;

  final Arg<Preset<StratumCommentCustomStyle>> customStyleArg;

  final Arg<bool> editableArg;

  RequiredPreset<StratumCommentData> get comment => commentArg.value;

  StratumCommentLevel get level => levelArg.value;

  String? get replyToAuthor => replyToAuthorArg?.value;

  bool get showActions => showActionsArg.value;

  bool get showLike => showLikeArg.value;

  bool get showDislike => showDislikeArg.value;

  bool get showReply => showReplyArg.value;

  Preset<String Function(String, int)> get likeLabel => likeLabelArg.value;

  Preset<String Function(String, int)> get dislikeLabel =>
      dislikeLabelArg.value;

  String? get replyLabel => replyLabelArg?.value;

  String? get editLabel => editLabelArg?.value;

  String? get deleteLabel => deleteLabelArg?.value;

  String? get saveLabel => saveLabelArg?.value;

  String? get cancelLabel => cancelLabelArg?.value;

  String? get editFieldLabel => editFieldLabelArg?.value;

  String? get editedLabel => editedLabelArg?.value;

  String? get highlightLabel => highlightLabelArg?.value;

  Preset<String Function(String)> get replyToLabel => replyToLabelArg.value;

  Preset<StratumCommentCustomStyle> get customStyle => customStyleArg.value;

  bool get editable => editableArg.value;

  @override
  List<Arg?> get list => [
    commentArg,
    levelArg,
    replyToAuthorArg,
    showActionsArg,
    showLikeArg,
    showDislikeArg,
    showReplyArg,
    likeLabelArg,
    dislikeLabelArg,
    replyLabelArg,
    editLabelArg,
    deleteLabelArg,
    saveLabelArg,
    cancelLabelArg,
    editFieldLabelArg,
    editedLabelArg,
    highlightLabelArg,
    replyToLabelArg,
    customStyleArg,
    editableArg,
  ];
}
