import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_sort.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comments_block_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'comments_block_knobs.dart';

part 'comments_block.stories.g.dart';
part 'comments_block.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCommentsBlock(
  comments: sampleThread(context),
  form: quietCommentForm(context),
  commentBuilder: quietComment,
  onLoadMore: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=1101-24267',
  ),
  usage: _$usage,
  dos: [
    'Pass the whole thread as one list; each comment carries its replies, '
        'and a reply deeper than the third level draws at the third.',
    'Wire each comment\'s actions through the comment builder, and open a '
        'reply form with the reply form builder and the id of the comment.',
    'Pass the total count when the list holds only the first page, so the '
        'header reads the real number.',
    'Place the sliver form in a custom scroll view for a long thread, so '
        'only the rows on screen build.',
  ],
  donts: [
    'Use it when only the box to write a comment is needed; that takes the '
        'comment form.',
    'Use it when only one posted comment is needed; that takes the comment.',
    'Put it in a scroll view of its own: it sits in the page\'s scroll.',
  ],
  accessibility: [
    'Tab follows each comment from the top, then its replies, then the '
        'form; every part keeps its own keys.',
    'A reply form opens right under its comment with focus in its field, '
        'and closing it returns focus to that comment\'s Reply button.',
    'A new comment fades in on the theme\'s motion, and shows at once '
        'under reduced motion.',
    'The count header, the empty text, and every button read as text, so '
        'no meaning rests on color alone.',
    'The header and the controls wrap at any text scale; every target '
        'keeps 44 by 44 points.',
  ],
);

const meta = Meta(StratumCommentsBlock.new, argsType: CommentsBlockKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Comments block',
  path: CatalogFolder.comment,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
CommentsBlockKnobsArgs _knobs() => CommentsBlockKnobsArgs(
  comments: requiredPresetKnob('comments', commentsBlockCommentPresets),
  form: requiredPresetKnob('form', commentsBlockFormPresets),
  countLabel: presetKnob('countLabel', commentsBlockCountLabelPresets),
  showMoreRepliesLabel: presetKnob(
    'showMoreRepliesLabel',
    commentsBlockShowMoreRepliesPresets,
  ),
  replyingToPath: presetKnob('replyingToPath', commentsBlockReplyingPresets),
  postedCommentPath: presetKnob(
    'postedCommentPath',
    commentsBlockPostedPresets,
  ),
  commentBuilder: presetKnob(
    'commentBuilder',
    commentsBlockCommentBuilderPresets,
  ),
  replyFormBuilder: presetKnob(
    'replyFormBuilder',
    commentsBlockReplyFormPresets,
  ),
  sortControlBuilder: presetKnob(
    'sortControlBuilder',
    commentsBlockSortControlPresets,
  ),
  customStyle: presetKnob('customStyle', commentsBlockCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CommentsBlockKnobsArgs _fixedKnobs() => CommentsBlockKnobsArgs.fixed(
  comments: commentsBlockCommentPresets.first,
  form: commentsBlockFormPresets.first,
  countLabel: commentsBlockCountLabelPresets.first,
  showMoreRepliesLabel: commentsBlockShowMoreRepliesPresets.first,
  replyingToPath: commentsBlockReplyingPresets.first,
  postedCommentPath: commentsBlockPostedPresets.first,
  commentBuilder: commentsBlockCommentBuilderPresets.first,
  replyFormBuilder: commentsBlockReplyFormPresets.first,
  sortControlBuilder: commentsBlockSortControlPresets.first,
  customStyle: commentsBlockCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCommentsBlock _frameChild(
  BuildContext context,
  CommentsBlockKnobsArgs args,
) => StratumCommentsBlock(comments: const [], form: const SizedBox.shrink());

/// A block over [comments], its comments and controls wired to report.
Widget _block(
  BuildContext context, {
  required List<StratumCommentData> comments,
  List<String>? replyingToPath,
  bool sortable = false,
  bool loadable = false,
  bool pageable = false,
  int? totalCount,
  Widget? form,
}) => StratumCommentsBlock(
  comments: comments,
  form: form ?? quietCommentForm(context),
  totalCount: totalCount,
  sort: sortable ? StratumCommentSort.newest : null,
  replyingToPath: replyingToPath,
  commentBuilder: quietComment,
  replyFormBuilder: quietReplyForm,
  sortControlBuilder: sortable ? commentsBlockSortControl : null,
  onSortChanged: sortable ? (_) {} : null,
  onLoadMore: loadable ? () {} : null,
  onLoadMoreReplies: pageable ? (_) {} : null,
);

/// A short thread, the Accessibility scenarios' component: it stays within a
/// scenario stage at twice the text size.
Widget _shortBlock(BuildContext context) => _staged(
  _block(
    context,
    comments: [sampleThread(context).first.copyWith(replies: const [])],
    loadable: true,
    totalCount: 12,
    form: const StratumSlot(name: 'Comment form'),
  ),
);

/// [block] in a scroll view of the story's own: a scenario stage is 480 px
/// tall, and the block never scrolls itself.
Widget _staged(Widget block) => SingleChildScrollView(child: block);

/// An empty thread that gains a comment once the trigger fires.
Widget _postingBlock(BuildContext context, bool posted) => _staged(
  _block(
    context,
    comments: [if (posted) sampleNewComment(context)],
    form: const StratumSlot(name: 'Comment form'),
  ),
);

/// The states the High contrast scenario names, each with the cue that
/// carries it beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ยังไม่มีความเห็น', en: 'No comments yet'),
    cue: const SampleText(
      th: 'ข้อความ "ยังไม่มีความเห็น" เหนือกล่องโพสต์',
      en: 'The No comments yet text above the form',
    ),
    build: (context) => _staged(
      _block(
        context,
        comments: const [],
        form: const StratumSlot(name: 'Comment form'),
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ยังมีความเห็นให้โหลด', en: 'More to load'),
    cue: const SampleText(
      th: 'ปุ่มข้อความ "โหลดความเห็นเพิ่ม" ใต้รายการ',
      en: 'The Load more comments button under the list',
    ),
    build: _shortBlock,
  ),
];

/// A block in each state a comment section shows.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'thread',
      cells: [
        VariantCell(
          caption: 'comments with a reply',
          child: _block(context, comments: sampleThread(context)),
        ),
        VariantCell(
          caption: 'three levels deep',
          child: _block(context, comments: sampleDeepThread(context)),
        ),
        VariantCell(
          caption: 'hidden replies',
          child: _block(
            context,
            comments: sampleHiddenReplies(context),
            pageable: true,
          ),
        ),
        VariantCell(
          caption: 'no comments',
          child: _block(context, comments: const []),
        ),
      ],
    ),
    VariantSection(
      title: 'controls',
      cells: [
        VariantCell(
          caption: 'loaded in pages',
          child: _block(
            context,
            comments: sampleThread(context),
            loadable: true,
            totalCount: 12,
          ),
        ),
        VariantCell(
          caption: 'sort control',
          child: _block(
            context,
            comments: sampleThread(context),
            sortable: true,
          ),
        ),
        VariantCell(
          caption: 'reply form open',
          child: _block(
            context,
            comments: sampleThread(context),
            replyingToPath: const ['jane'],
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      playgroundSetup(context, SingleChildScrollView(child: child), args),
  builder: (context, args) => StratumCommentsBlock(
    comments: args.comments.valueOf(context),
    form: args.form.valueOf(context),
    totalCount: args.totalCount,
    sort: args.sort,
    countLabel: args.countLabel.build(context),
    emptyLabel: args.emptyLabel,
    loadMoreLabel: args.loadMoreLabel,
    showMoreRepliesLabel: args.showMoreRepliesLabel.build(context),
    replyingToPath: args.replyingToPath.build(context),
    postedCommentPath: args.postedCommentPath.build(context),
    postedAnnouncement: args.postedAnnouncement,
    commentBuilder: args.commentBuilder.build(context),
    replyFormBuilder: args.replyFormBuilder.build(context),
    sortControlBuilder: args.sortControlBuilder.build(context),
    customStyle: args.customStyle.build(context),
    onSortChanged: reportValue(context, 'onSortChanged'),
    onLoadMore: args.loadable ? reportCallback(context, 'onLoadMore') : null,
    onLoadMoreReplies: reportValue(context, 'onLoadMoreReplies'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _shortBlock,
    motionTrigger: MotionTrigger(
      label: const SampleText(th: 'โพสต์ความเห็น', en: 'Post a comment'),
      build: _postingBlock,
    ),
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _articleScenario = 'News - readers discuss an article';
const _recipeScenario = 'Cooking - a recipe nobody has rated';
const _forumScenario = 'Social - a long thread loaded in pages';

const _articleHeadline = SampleText(
  th: 'ค่าไฟเดือนนี้ทำไมถึงสูงขึ้น',
  en: 'Why this month’s energy bill went up',
);
const _recipeTitle = SampleText(
  th: 'พาสต้าซอสมะเขือเทศเข้มข้น',
  en: 'Rich tomato pasta',
);
const _forumTitle = SampleText(
  th: 'แชร์หนังสือที่อ่านจบเดือนนี้',
  en: 'Share a book you finished this month',
);

Widget _scene(BuildContext context, SampleText title, Widget block) =>
    SingleChildScrollView(
      child: ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: context.theme.space.md,
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
        children: [Text(title.of(context)), block],
      ),
    );

Widget _articleScene(BuildContext context) => _scene(
  context,
  _articleHeadline,
  _block(context, comments: sampleThread(context)),
);

Widget _recipeScene(BuildContext context) =>
    _scene(context, _recipeTitle, _block(context, comments: const []));

Widget _forumScene(BuildContext context) => _scene(
  context,
  _forumTitle,
  _block(
    context,
    comments: sampleHiddenReplies(context),
    sortable: true,
    loadable: true,
    pageable: true,
    totalCount: 48,
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _articleScenario,
      scene: _articleScene,
      needsWholeStage: true,
    ),
    ExampleScenario(name: _recipeScenario, scene: _recipeScene),
    ExampleScenario(
      name: _forumScenario,
      scene: _forumScene,
      needsWholeStage: true,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
