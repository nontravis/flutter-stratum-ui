import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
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
import 'comment_knobs.dart';

part 'comment.stories.g.dart';
part 'comment.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumComment(
  comment: defaultSampleComment(context),
  onLikePressed: () {},
  onDislikePressed: () {},
  onReplyPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=1286-24054',
  ),
  usage: _$usage,
  dos: [
    'Pick the level by reply depth: first for a comment, second for a reply, '
        'third for a reply to a reply.',
    'Pass the changed comment back after a press: the counts and the filled '
        'icon follow the data, not the widget.',
    'Pass onEditSubmitted only for an own comment you let the user edit, '
        'and pass the saved text back with edited set.',
    'Show the author\'s display name, never a username or an email.',
  ],
  donts: [
    'Use it to write a comment or a reply; that takes the comment form.',
    'Use it as the whole comment section; that takes the comments block.',
    'Keep a count in the app\'s widget state: the comment draws only what '
        'the data holds.',
    'Ask for a delete confirmation inside the comment; onDeletePressed '
        'reports the tap and the app asks.',
  ],
  accessibility: [
    'The author name reads as a heading, then the time, the body, and the '
        'actions.',
    'Like and dislike read as toggle buttons named by the author and the '
        'count, with their pressed state.',
    'A pressed like or dislike shows a filled icon, and a highlighted '
        'comment shows a text label, so no meaning rests on color alone.',
    'Tab follows like, dislike, Reply, Edit, and Delete; every target '
        'keeps 44 by 44 points.',
    'Edit turns the body into a multiline field named Comment with focus '
        'in it; Save and Cancel replace the actions, and Esc or Cancel '
        'returns focus to Edit.',
    'The text wraps at any text scale and the avatar keeps its size.',
  ],
);

const meta = Meta(StratumComment.new, argsType: CommentKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Comment',
  path: CatalogFolder.comment,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
CommentKnobsArgs _knobs() => CommentKnobsArgs(
  comment: RequiredPresetArg(
    commentPresets.first,
    name: 'comment',
    values: commentPresets,
  ),
  level: EnumArg<StratumCommentLevel>(
    StratumCommentLevel.first,
    name: 'level',
    values: StratumCommentLevel.values,
  ),
  likeLabel: presetKnob('likeLabel', commentLikeLabelPresets),
  dislikeLabel: presetKnob('dislikeLabel', commentDislikeLabelPresets),
  replyToLabel: presetKnob('replyToLabel', commentReplyToLabelPresets),
  customStyle: presetKnob('customStyle', commentCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CommentKnobsArgs _fixedKnobs() => CommentKnobsArgs.fixed(
  comment: commentPresets.first,
  likeLabel: commentLikeLabelPresets.first,
  dislikeLabel: commentDislikeLabelPresets.first,
  replyToLabel: commentReplyToLabelPresets.first,
  customStyle: commentCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumComment _frameChild(BuildContext context, CommentKnobsArgs args) =>
    StratumComment(comment: defaultSampleComment(context));

/// A short comment, the Accessibility scenarios' component: it stays within
/// a scenario stage at twice the text size.
Widget _comment(BuildContext context) => StratumComment(
  comment: sampleReply(context),
  onLikePressed: () {},
  onDislikePressed: () {},
  onReplyPressed: () {},
);

/// The states the High contrast scenario names, each with the cue that
/// carries it beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'กดถูกใจแล้ว', en: 'Liked by you'),
    cue: const SampleText(
      th: 'ไอคอนนิ้วโป้งแบบเติมสี และจำนวนที่เพิ่มขึ้น',
      en: 'A filled thumb icon and the raised count',
    ),
    build: (context) => StratumComment(
      comment: commentPresets[2].valueOf(context),
      onLikePressed: () {},
      onDislikePressed: () {},
      onReplyPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ความคิดเห็นเด่น', en: 'Highlighted'),
    cue: const SampleText(
      th: 'ป้ายข้อความ "ไฮไลต์" ใต้เวลา',
      en: 'The Highlighted text label under the time',
    ),
    build: (context) => StratumComment(
      comment: commentPresets[4].valueOf(context),
      onLikePressed: () {},
      onDislikePressed: () {},
      onReplyPressed: () {},
    ),
  ),
];

/// A comment per level, the thread the Figma set draws, plus the states a
/// comment shows.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'level',
      cells: [
        for (final level in StratumCommentLevel.values)
          VariantCell(
            caption: level.name,
            child: StratumComment(
              comment: level == StratumCommentLevel.first
                  ? defaultSampleComment(context)
                  : sampleReply(context),
              level: level,
              replyToAuthor: level == StratumCommentLevel.first
                  ? null
                  : defaultSampleComment(context).author,
              onLikePressed: () {},
              onDislikePressed: () {},
              onReplyPressed: () {},
            ),
          ),
      ],
    ),
    VariantSection(
      title: 'state',
      cells: [
        for (final preset in commentPresets)
          VariantCell(
            caption: preset.name,
            child: StratumComment(
              comment: preset.valueOf(context),
              onLikePressed: () {},
              onDislikePressed: () {},
              onReplyPressed: () {},
              onEditSubmitted: (_) {},
              onDeletePressed: () {},
            ),
          ),
      ],
    ),
    VariantSection(
      title: 'actions',
      cells: [
        VariantCell(
          caption: 'no dislike',
          child: StratumComment(
            comment: defaultSampleComment(context),
            showDislike: false,
            onLikePressed: () {},
            onReplyPressed: () {},
          ),
        ),
        VariantCell(
          caption: 'no reply',
          child: StratumComment(
            comment: defaultSampleComment(context),
            showReply: false,
            onLikePressed: () {},
            onDislikePressed: () {},
          ),
        ),
        VariantCell(
          caption: 'no actions',
          child: StratumComment(
            comment: defaultSampleComment(context),
            showActions: false,
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumComment(
    comment: args.comment.valueOf(context),
    level: args.level,
    replyToAuthor: args.replyToAuthor,
    showActions: args.showActions,
    showLike: args.showLike,
    showDislike: args.showDislike,
    showReply: args.showReply,
    likeLabel: args.likeLabel.build(context),
    dislikeLabel: args.dislikeLabel.build(context),
    replyLabel: args.replyLabel,
    editLabel: args.editLabel,
    deleteLabel: args.deleteLabel,
    saveLabel: args.saveLabel,
    cancelLabel: args.cancelLabel,
    editFieldLabel: args.editFieldLabel,
    editedLabel: args.editedLabel,
    highlightLabel: args.highlightLabel,
    replyToLabel: args.replyToLabel.build(context),
    customStyle: args.customStyle.build(context),
    onLikePressed: reportCallback(context, 'onLikePressed'),
    onDislikePressed: reportCallback(context, 'onDislikePressed'),
    onReplyPressed: reportCallback(context, 'onReplyPressed'),
    onEditSubmitted: args.editable
        ? reportValue<String>(context, 'onEditSubmitted')
        : null,
    onDeletePressed: reportCallback(context, 'onDeletePressed'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _comment, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _articleScenario = 'News - a reader replies under an article';
const _recipeScenario = 'Cooking - a cook rates a recipe';
const _notificationScenario = 'Social - a highlighted comment in a preview';

const _articleAuthor = SampleText(th: 'นภา สุขสันต์', en: 'Nina Park');
const _articleBody = SampleText(
  th: 'บทความนี้อธิบายเรื่องค่าไฟได้ชัดเจนมาก ขอบคุณที่ทำให้เข้าใจง่าย',
  en:
      'This piece explains the energy bill clearly. Thank you for '
      'making it easy to follow.',
);
const _articleReply = SampleText(
  th: 'ขอบคุณครับ ยินดีที่เป็นประโยชน์',
  en: 'Thanks, glad it helped.',
);
const _recipeAuthor = SampleText(th: 'มานี มีสุข', en: 'Maya Torres');
const _recipeBody = SampleText(
  th: 'ลองทำตามสูตรแล้ว ซอสเข้มข้นกำลังดี แต่ลดเกลือลงครึ่งหนึ่ง',
  en: 'Tried it tonight. The sauce came out rich, though I halved the salt.',
);
const _previewAuthor = SampleText(th: 'ธนา ศรีสุข', en: 'Theo Grant');
const _previewBody = SampleText(
  th: 'ขอบคุณสำหรับรูปจากงานเมื่อวาน ภาพสวยทุกใบเลย',
  en: 'Thanks for the photos from yesterday. Every shot is lovely.',
);

StratumCommentData _scene(
  BuildContext context, {
  required String id,
  required SampleText author,
  required SampleText body,
  int likeCount = 0,
  int dislikeCount = 0,
  StratumCommentReaction? ownReaction,
  bool highlighted = false,
  bool isOwn = false,
}) => StratumCommentData(
  id: id,
  author: author.of(context),
  body: body.of(context),
  time: sampleCommentTime,
  likeCount: likeCount,
  dislikeCount: dislikeCount,
  ownReaction: ownReaction,
  highlighted: highlighted,
  isOwn: isOwn,
);

/// A comment and its reply, scrolling as an article's comments do, since a
/// large text scale grows the pair past the screen.
Widget _articleScene(BuildContext context) => SingleChildScrollView(
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      StratumComment(
        comment: _scene(
          context,
          id: 'a1',
          author: _articleAuthor,
          body: _articleBody,
          likeCount: 48,
          dislikeCount: 2,
        ),
        onLikePressed: () {},
        onDislikePressed: () {},
        onReplyPressed: () {},
      ),
      StratumComment(
        comment: _scene(
          context,
          id: 'a2',
          author: _recipeAuthor,
          body: _articleReply,
          likeCount: 6,
          isOwn: true,
        ),
        level: StratumCommentLevel.second,
        replyToAuthor: _articleAuthor.of(context),
        onLikePressed: () {},
        onDislikePressed: () {},
        onReplyPressed: () {},
        onEditSubmitted: (_) {},
        onDeletePressed: () {},
      ),
    ],
  ),
);

Widget _recipeScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StratumComment(
      comment: _scene(
        context,
        id: 'r1',
        author: _recipeAuthor,
        body: _recipeBody,
        likeCount: 17,
        ownReaction: StratumCommentReaction.like,
      ),
      onLikePressed: () {},
      onDislikePressed: () {},
      onReplyPressed: () {},
    ),
  ],
);

Widget _notificationScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StratumComment(
      comment: _scene(
        context,
        id: 'n1',
        author: _previewAuthor,
        body: _previewBody,
        highlighted: true,
      ),
      showActions: false,
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _articleScenario, scene: _articleScene),
    ExampleScenario(name: _recipeScenario, scene: _recipeScene),
    ExampleScenario(name: _notificationScenario, scene: _notificationScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
