import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_reaction.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumComment` constructor param, the `argsType` of its
/// stories, then the helper knob `editable`.
///
/// The six callbacks have no field: the story passes callbacks that report
/// `onLikePressed called` and the like. `editable` decides whether
/// `onEditSubmitted` is set, which makes Edit show on an own comment.
class CommentKnobs {
  const CommentKnobs({
    required this.comment,
    this.level = StratumCommentLevel.first,
    this.replyToAuthor,
    this.showActions = true,
    this.showLike = true,
    this.showDislike = true,
    this.showReply = true,
    required this.likeLabel,
    required this.dislikeLabel,
    this.replyLabel,
    this.editLabel,
    this.deleteLabel,
    this.saveLabel,
    this.cancelLabel,
    this.editFieldLabel,
    this.editedLabel,
    this.highlightLabel,
    required this.replyToLabel,
    required this.customStyle,
    this.editable = true,
  });

  final RequiredPreset<StratumCommentData> comment;
  final StratumCommentLevel level;
  final String? replyToAuthor;
  final bool showActions;
  final bool showLike;
  final bool showDislike;
  final bool showReply;
  final Preset<String Function(String author, int count)> likeLabel;
  final Preset<String Function(String author, int count)> dislikeLabel;
  final String? replyLabel;
  final String? editLabel;
  final String? deleteLabel;
  final String? saveLabel;
  final String? cancelLabel;
  final String? editFieldLabel;
  final String? editedLabel;
  final String? highlightLabel;
  final Preset<String Function(String author)> replyToLabel;
  final Preset<StratumCommentCustomStyle> customStyle;
  final bool editable;
}

const _author = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');
const _replier = SampleText(th: 'วิภา รักไทย', en: 'Jenny Wilson');
const _body = SampleText(
  th:
      'ช่วงปลายเดือนพฤศจิกายน ขณะที่อากาศเริ่มอุ่นขึ้น รถไฟสายวอร์ซอกำลัง'
      'แล่นเข้าใกล้ตัวเมืองด้วยความเร็วสูง',
  en:
      'Towards the end of November, during a thaw, a train on the Warsaw '
      'railway was approaching the city at full speed.',
);
const _reply = SampleText(
  th: 'เห็นด้วยเลย ฉากเปิดเรื่องดึงดูดมาก',
  en: 'Agreed, the opening scene pulls you right in.',
);

/// The moment the sample comments were posted.
final DateTime sampleCommentTime = DateTime(2026, 2, 19, 7, 37);

StratumCommentData _sample(
  BuildContext context, {
  SampleText author = _author,
  SampleText body = _body,
  int likeCount = 324,
  int dislikeCount = 25,
  StratumCommentReaction? ownReaction,
  bool edited = false,
  bool highlighted = false,
  bool isOwn = false,
}) => StratumCommentData(
  id: 'sample',
  author: author.of(context),
  body: body.of(context),
  time: sampleCommentTime,
  likeCount: likeCount,
  dislikeCount: dislikeCount,
  ownReaction: ownReaction,
  edited: edited,
  highlighted: highlighted,
  isOwn: isOwn,
);

/// The sample comment a story draws at its defaults.
StratumCommentData defaultSampleComment(BuildContext context) =>
    _sample(context);

/// A reply sample, by another author.
StratumCommentData sampleReply(BuildContext context) =>
    _sample(context, author: _replier, body: _reply, likeCount: 12);

/// Comments to pick from: the Figma default, one nobody reacted to, one the
/// user liked, one the user disliked, a highlighted one, an edited one, and
/// the user's own.
final commentPresets = <RequiredPreset<StratumCommentData>>[
  RequiredPreset('A comment on a post', defaultSampleComment),
  RequiredPreset(
    'Nobody reacted',
    (context) => _sample(context, likeCount: 0, dislikeCount: 0),
  ),
  RequiredPreset(
    'Liked by you',
    (context) => _sample(
      context,
      likeCount: 325,
      ownReaction: StratumCommentReaction.like,
    ),
  ),
  RequiredPreset(
    'Disliked by you',
    (context) => _sample(
      context,
      dislikeCount: 26,
      ownReaction: StratumCommentReaction.dislike,
    ),
  ),
  RequiredPreset(
    'Highlighted',
    (context) => _sample(context, highlighted: true),
  ),
  RequiredPreset('Edited', (context) => _sample(context, edited: true)),
  RequiredPreset(
    'Your own comment',
    (context) => _sample(context, isOwn: true),
  ),
];

const _likeOverride = SampleText(th: 'ชอบมาก', en: 'Love it');
const _dislikeOverride = SampleText(th: 'ไม่เป็นประโยชน์', en: 'Not helpful');

/// `None`, which names the like button by the built-in words, then one
/// override that keeps the author and the count the screen reader needs.
final commentLikeLabelPresets =
    <Preset<String Function(String author, int count)>>[
      const Preset.none(),
      Preset(
        'Love it',
        (context) =>
            (author, count) => '${_likeOverride.of(context)}: $author, $count',
      ),
    ];

/// `None`, which names the dislike button by the built-in words, then one
/// override that keeps the author and the count the screen reader needs.
final commentDislikeLabelPresets =
    <Preset<String Function(String author, int count)>>[
      const Preset.none(),
      Preset(
        'Not helpful',
        (context) =>
            (author, count) =>
                '${_dislikeOverride.of(context)}: $author, $count',
      ),
    ];

const _answerOverride = SampleText(th: 'ตอบความเห็นของ', en: 'In answer to');

/// `None`, which reads the built-in "Reply to" words, then one override that
/// keeps the author the reply answers.
final commentReplyToLabelPresets = <Preset<String Function(String author)>>[
  const Preset.none(),
  Preset(
    'In answer to',
    (context) =>
        (author) => '${_answerOverride.of(context)} $author',
  ),
];

/// `None`, which draws the theme's text colors, then two own looks: brand
/// colors for the author, and a quiet time and body.
final commentCustomStylePresets = <Preset<StratumCommentCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand author',
    (context) => StratumCommentCustomStyle(
      authorColor: context.theme.color.text.color.brand,
    ),
  ),
  Preset(
    'Quiet time and body',
    (context) => StratumCommentCustomStyle(
      timeColor: context.theme.color.text.defaults.tertiary,
      bodyColor: context.theme.color.text.defaults.secondary,
    ),
  ),
];
