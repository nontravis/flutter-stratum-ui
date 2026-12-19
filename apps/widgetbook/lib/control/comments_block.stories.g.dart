// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'comments_block.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumCommentsBlock, StoryArgs<StratumCommentsBlock>>;
typedef _Scenario = StratumCommentsBlockScenario;
typedef _Defaults = StratumCommentsBlockDefaults;
typedef _Story = StratumCommentsBlockStory;
typedef _Args = CommentsBlockKnobsArgs;
final StratumCommentsBlockComponent =
    Component<StratumCommentsBlock, StoryArgs<StratumCommentsBlock>>(
      name: componentMeta.name ?? 'StratumCommentsBlock',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows the whole comment section of a page: the count, the comments with
their replies, and the box to post a new comment.

Draws the Figma CommentsBlock as one column at the width its parent gives:
the count header, then each comment of [comments] followed by its replies
at the indent of their depth, then the "Load more comments" button, then
[form]. It is not a scroll view: it sits in the page's own scroll, builds
every row at once, and fades in a comment that [comments] adds. Replies nest
to any depth, and a reply deeper than the third level draws at the third.
When the page's own lazy list scrolls the whole block off screen, the block
is torn down and a draft in a form that has no `controller` is lost; pass
the form a controller the app keeps, or use [StratumSliverCommentsBlock],
which keeps its forms built. A long thread, or one that grows by pages,
takes [StratumSliverCommentsBlock] in a `CustomScrollView`, which builds
only the rows on screen.

## Use when

- A post, article, or item detail page shows its whole comment section

## Don't use when

- Only the box to write a new comment is needed; use `StratumCommentForm`
- Only one posted comment is needed; use `StratumComment`
- The comments are read-only with no box to post

## Accessibility

- Tab follows the on-screen order: each comment from the top, its replies,
  then the form; every part keeps its own keys
- A [replyFormBuilder] form opens right under its comment with focus in
  its field; closing it returns focus to the button that opened it
- Each reply reads whom it answers when the default comment draws it; a
  [commentBuilder] that draws a `StratumComment` passes the author it gets
  on as `replyToAuthor`
- A new comment fades in, and shows at once under reduced motion
- Wraps the count header and the controls at any text scale''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCommentsBlockScenario =
    Scenario<StratumCommentsBlock, CommentsBlockKnobsArgs>;
typedef StratumCommentsBlockDefaults =
    Defaults<StratumCommentsBlock, CommentsBlockKnobsArgs>;

class StratumCommentsBlockStory
    extends Story<StratumCommentsBlock, CommentsBlockKnobsArgs> {
  StratumCommentsBlockStory({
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

class CommentsBlockKnobsArgs extends StoryArgs<StratumCommentsBlock> {
  CommentsBlockKnobsArgs({
    required Arg<RequiredPreset<List<StratumCommentData>>> comments,
    required Arg<RequiredPreset<Widget>> form,
    Arg<int?>? totalCount,
    Arg<StratumCommentSort?>? sort,
    required Arg<Preset<String Function(int)>> countLabel,
    Arg<String?>? emptyLabel,
    Arg<String?>? loadMoreLabel,
    required Arg<Preset<String Function(int)>> showMoreRepliesLabel,
    required Arg<Preset<List<String>>> replyingToPath,
    required Arg<Preset<List<String>>> postedCommentPath,
    Arg<String?>? postedAnnouncement,
    required Arg<
      Preset<
        Widget Function(
          BuildContext,
          StratumCommentData,
          StratumCommentLevel,
          String?,
        )
      >
    >
    commentBuilder,
    required Arg<Preset<Widget Function(BuildContext, StratumCommentData)>>
    replyFormBuilder,
    required Arg<
      Preset<
        Widget Function(
          BuildContext,
          StratumCommentSort?,
          void Function(StratumCommentSort),
        )
      >
    >
    sortControlBuilder,
    required Arg<Preset<StratumCommentsBlockCustomStyle>> customStyle,
    Arg<bool>? loadable,
  }) : this.commentsArg = $initArg('comments', comments, null)!,
       this.formArg = $initArg('form', form, null)!,
       this.totalCountArg = $initArg(
         'totalCount',
         totalCount,
         NullableIntArg(null),
       )!,
       this.sortArg = $initArg(
         'sort',
         sort,
         NullableEnumArg<StratumCommentSort>(
           null,
           values: StratumCommentSort.values,
         ),
       )!,
       this.countLabelArg = $initArg('countLabel', countLabel, null)!,
       this.emptyLabelArg = $initArg(
         'emptyLabel',
         emptyLabel,
         NullableStringArg(null),
       )!,
       this.loadMoreLabelArg = $initArg(
         'loadMoreLabel',
         loadMoreLabel,
         NullableStringArg(null),
       )!,
       this.showMoreRepliesLabelArg = $initArg(
         'showMoreRepliesLabel',
         showMoreRepliesLabel,
         null,
       )!,
       this.replyingToPathArg = $initArg(
         'replyingToPath',
         replyingToPath,
         null,
       )!,
       this.postedCommentPathArg = $initArg(
         'postedCommentPath',
         postedCommentPath,
         null,
       )!,
       this.postedAnnouncementArg = $initArg(
         'postedAnnouncement',
         postedAnnouncement,
         NullableStringArg(null),
       )!,
       this.commentBuilderArg = $initArg(
         'commentBuilder',
         commentBuilder,
         null,
       )!,
       this.replyFormBuilderArg = $initArg(
         'replyFormBuilder',
         replyFormBuilder,
         null,
       )!,
       this.sortControlBuilderArg = $initArg(
         'sortControlBuilder',
         sortControlBuilder,
         null,
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.loadableArg = $initArg('loadable', loadable, BoolArg(true))!;

  CommentsBlockKnobsArgs.fixed({
    required RequiredPreset<List<StratumCommentData>> comments,
    required RequiredPreset<Widget> form,
    int? totalCount = null,
    StratumCommentSort? sort = null,
    required Preset<String Function(int)> countLabel,
    String? emptyLabel = null,
    String? loadMoreLabel = null,
    required Preset<String Function(int)> showMoreRepliesLabel,
    required Preset<List<String>> replyingToPath,
    required Preset<List<String>> postedCommentPath,
    String? postedAnnouncement = null,
    required Preset<
      Widget Function(
        BuildContext,
        StratumCommentData,
        StratumCommentLevel,
        String?,
      )
    >
    commentBuilder,
    required Preset<Widget Function(BuildContext, StratumCommentData)>
    replyFormBuilder,
    required Preset<
      Widget Function(
        BuildContext,
        StratumCommentSort?,
        void Function(StratumCommentSort),
      )
    >
    sortControlBuilder,
    required Preset<StratumCommentsBlockCustomStyle> customStyle,
    bool loadable = true,
  }) : this.commentsArg = $initArg('comments', Arg.fixed(comments), null)!,
       this.formArg = $initArg('form', Arg.fixed(form), null)!,
       this.totalCountArg = $initArg(
         'totalCount',
         totalCount == null ? null : Arg.fixed(totalCount),
         null,
       ),
       this.sortArg = $initArg(
         'sort',
         sort == null ? null : Arg.fixed(sort),
         null,
       ),
       this.countLabelArg = $initArg(
         'countLabel',
         Arg.fixed(countLabel),
         null,
       )!,
       this.emptyLabelArg = $initArg(
         'emptyLabel',
         emptyLabel == null ? null : Arg.fixed(emptyLabel),
         null,
       ),
       this.loadMoreLabelArg = $initArg(
         'loadMoreLabel',
         loadMoreLabel == null ? null : Arg.fixed(loadMoreLabel),
         null,
       ),
       this.showMoreRepliesLabelArg = $initArg(
         'showMoreRepliesLabel',
         Arg.fixed(showMoreRepliesLabel),
         null,
       )!,
       this.replyingToPathArg = $initArg(
         'replyingToPath',
         Arg.fixed(replyingToPath),
         null,
       )!,
       this.postedCommentPathArg = $initArg(
         'postedCommentPath',
         Arg.fixed(postedCommentPath),
         null,
       )!,
       this.postedAnnouncementArg = $initArg(
         'postedAnnouncement',
         postedAnnouncement == null ? null : Arg.fixed(postedAnnouncement),
         null,
       ),
       this.commentBuilderArg = $initArg(
         'commentBuilder',
         Arg.fixed(commentBuilder),
         null,
       )!,
       this.replyFormBuilderArg = $initArg(
         'replyFormBuilder',
         Arg.fixed(replyFormBuilder),
         null,
       )!,
       this.sortControlBuilderArg = $initArg(
         'sortControlBuilder',
         Arg.fixed(sortControlBuilder),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.loadableArg = $initArg('loadable', Arg.fixed(loadable), null)!;

  final Arg<RequiredPreset<List<StratumCommentData>>> commentsArg;

  final Arg<RequiredPreset<Widget>> formArg;

  final Arg<int?>? totalCountArg;

  final Arg<StratumCommentSort?>? sortArg;

  final Arg<Preset<String Function(int)>> countLabelArg;

  final Arg<String?>? emptyLabelArg;

  final Arg<String?>? loadMoreLabelArg;

  final Arg<Preset<String Function(int)>> showMoreRepliesLabelArg;

  final Arg<Preset<List<String>>> replyingToPathArg;

  final Arg<Preset<List<String>>> postedCommentPathArg;

  final Arg<String?>? postedAnnouncementArg;

  final Arg<
    Preset<
      Widget Function(
        BuildContext,
        StratumCommentData,
        StratumCommentLevel,
        String?,
      )
    >
  >
  commentBuilderArg;

  final Arg<Preset<Widget Function(BuildContext, StratumCommentData)>>
  replyFormBuilderArg;

  final Arg<
    Preset<
      Widget Function(
        BuildContext,
        StratumCommentSort?,
        void Function(StratumCommentSort),
      )
    >
  >
  sortControlBuilderArg;

  final Arg<Preset<StratumCommentsBlockCustomStyle>> customStyleArg;

  final Arg<bool> loadableArg;

  RequiredPreset<List<StratumCommentData>> get comments => commentsArg.value;

  RequiredPreset<Widget> get form => formArg.value;

  int? get totalCount => totalCountArg?.value;

  StratumCommentSort? get sort => sortArg?.value;

  Preset<String Function(int)> get countLabel => countLabelArg.value;

  String? get emptyLabel => emptyLabelArg?.value;

  String? get loadMoreLabel => loadMoreLabelArg?.value;

  Preset<String Function(int)> get showMoreRepliesLabel =>
      showMoreRepliesLabelArg.value;

  Preset<List<String>> get replyingToPath => replyingToPathArg.value;

  Preset<List<String>> get postedCommentPath => postedCommentPathArg.value;

  String? get postedAnnouncement => postedAnnouncementArg?.value;

  Preset<
    Widget Function(
      BuildContext,
      StratumCommentData,
      StratumCommentLevel,
      String?,
    )
  >
  get commentBuilder => commentBuilderArg.value;

  Preset<Widget Function(BuildContext, StratumCommentData)>
  get replyFormBuilder => replyFormBuilderArg.value;

  Preset<
    Widget Function(
      BuildContext,
      StratumCommentSort?,
      void Function(StratumCommentSort),
    )
  >
  get sortControlBuilder => sortControlBuilderArg.value;

  Preset<StratumCommentsBlockCustomStyle> get customStyle =>
      customStyleArg.value;

  bool get loadable => loadableArg.value;

  @override
  List<Arg?> get list => [
    commentsArg,
    formArg,
    totalCountArg,
    sortArg,
    countLabelArg,
    emptyLabelArg,
    loadMoreLabelArg,
    showMoreRepliesLabelArg,
    replyingToPathArg,
    postedCommentPathArg,
    postedAnnouncementArg,
    commentBuilderArg,
    replyFormBuilderArg,
    sortControlBuilderArg,
    customStyleArg,
    loadableArg,
  ];
}
