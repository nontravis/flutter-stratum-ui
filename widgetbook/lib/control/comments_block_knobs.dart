import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_sort.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comments_block_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment_form.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'comment_knobs.dart' show sampleCommentTime;

/// One field per `StratumCommentsBlock` constructor param, the `argsType` of
/// its stories, then the helper knob `loadable`.
///
/// The callbacks have no field: the story passes callbacks that report
/// `onSortChanged called` and the like. `loadable` decides whether
/// `onLoadMore` is set, which makes the Load more comments button show.
class CommentsBlockKnobs {
  const CommentsBlockKnobs({
    required this.comments,
    required this.form,
    this.totalCount,
    this.sort,
    required this.countLabel,
    this.emptyLabel,
    this.loadMoreLabel,
    required this.showMoreRepliesLabel,
    required this.replyingToPath,
    required this.postedCommentPath,
    this.postedAnnouncement,
    required this.commentBuilder,
    required this.replyFormBuilder,
    required this.sortControlBuilder,
    required this.customStyle,
    this.loadable = true,
  });

  final RequiredPreset<List<StratumCommentData>> comments;
  final RequiredPreset<Widget> form;
  final int? totalCount;
  final StratumCommentSort? sort;
  final Preset<String Function(int count)> countLabel;
  final String? emptyLabel;
  final String? loadMoreLabel;
  final Preset<String Function(int hidden)> showMoreRepliesLabel;
  final Preset<List<String>> replyingToPath;
  final Preset<List<String>> postedCommentPath;
  final String? postedAnnouncement;
  final Preset<
    Widget Function(
      BuildContext,
      StratumCommentData,
      StratumCommentLevel,
      String?,
    )
  >
  commentBuilder;
  final Preset<Widget Function(BuildContext, StratumCommentData)>
  replyFormBuilder;
  final Preset<
    Widget Function(
      BuildContext,
      StratumCommentSort?,
      ValueChanged<StratumCommentSort>,
    )
  >
  sortControlBuilder;
  final Preset<StratumCommentsBlockCustomStyle> customStyle;
  final bool loadable;
}

const _janeName = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');
const _leslieName = SampleText(th: 'วิภา รักไทย', en: 'Leslie Alexander');
const _estherName = SampleText(th: 'ประเสริฐ มีสุข', en: 'Esther Howard');
const _codyName = SampleText(th: 'อรุณี แสงทอง', en: 'Cody Fisher');
const _kristinName = SampleText(th: 'ธนา ศรีสุข', en: 'Kristin Watson');

const _janeBody = SampleText(
  th: 'อ่านจบแล้ว ชอบตอนจบมาก ฉากสุดท้ายทำให้ต้องคิดต่อ',
  en:
      'Just finished it. The ending is great, and the last scene stays with '
      'you.',
);
const _leslieBody = SampleText(
  th: 'เห็นด้วยเลย ฉากเปิดเรื่องก็ดึงดูดมาก',
  en: 'Agreed, the opening scene pulls you right in.',
);
const _estherBody = SampleText(
  th: 'ผมชอบตัวละครรองมากกว่า',
  en: 'I liked the side characters even more.',
);
const _codyBody = SampleText(
  th: 'ขอบคุณที่แนะนำ จะลองอ่านดู',
  en: 'Thanks for the tip, I will give it a read.',
);
const _kristinBody = SampleText(
  th: 'มีเล่มต่อไหมครับ อยากอ่านต่อ',
  en: 'Is there a sequel? I would like to read on.',
);

StratumCommentData _comment(
  BuildContext context,
  String id,
  SampleText author,
  SampleText body, {
  int likeCount = 0,
  List<StratumCommentData> replies = const [],
  int hiddenReplyCount = 0,
}) => StratumCommentData(
  id: id,
  author: author.of(context),
  body: body.of(context),
  time: sampleCommentTime,
  likeCount: likeCount,
  replies: replies,
  hiddenReplyCount: hiddenReplyCount,
);

/// Jane's comment with Leslie's reply, then Kristin's comment.
List<StratumCommentData> sampleThread(BuildContext context) => [
  _comment(
    context,
    'jane',
    _janeName,
    _janeBody,
    likeCount: 24,
    replies: [_comment(context, 'leslie', _leslieName, _leslieBody)],
  ),
  _comment(context, 'kristin', _kristinName, _kristinBody),
];

/// A thread four replies deep, which draws the last two at the third level.
List<StratumCommentData> sampleDeepThread(BuildContext context) => [
  _comment(
    context,
    'jane',
    _janeName,
    _janeBody,
    replies: [
      _comment(
        context,
        'leslie',
        _leslieName,
        _leslieBody,
        replies: [
          _comment(
            context,
            'esther',
            _estherName,
            _estherBody,
            replies: [_comment(context, 'cody', _codyName, _codyBody)],
          ),
        ],
      ),
    ],
  ),
];

/// A thread whose first comment holds three replies the app has not passed.
List<StratumCommentData> sampleHiddenReplies(BuildContext context) => [
  _comment(
    context,
    'jane',
    _janeName,
    _janeBody,
    replies: [_comment(context, 'leslie', _leslieName, _leslieBody)],
    hiddenReplyCount: 3,
  ),
  _comment(context, 'kristin', _kristinName, _kristinBody),
];

/// A new comment the sample thread gains, which fades in.
StratumCommentData sampleNewComment(BuildContext context) => _comment(
  context,
  'new',
  const SampleText(th: 'มานี มีสุข', en: 'Maya Torres'),
  const SampleText(
    th: 'เพิ่งโพสต์ความเห็นนี้เมื่อสักครู่',
    en: 'I just posted this comment.',
  ),
);

/// Threads to pick from.
final commentsBlockCommentPresets = <RequiredPreset<List<StratumCommentData>>>[
  RequiredPreset('A post with replies', sampleThread),
  const RequiredPreset('No comments', _noComments),
  RequiredPreset('A thread three levels deep', sampleDeepThread),
  RequiredPreset('Hidden replies', sampleHiddenReplies),
];

List<StratumCommentData> _noComments(BuildContext context) => const [];

/// The comment form the block puts under the list, then a placeholder for it.
final commentsBlockFormPresets = <RequiredPreset<Widget>>[
  RequiredPreset('Comment form', reportingCommentForm),
  RequiredPreset(
    'Placeholder',
    (context) => const StratumSlot(name: 'Comment form'),
  ),
];

/// A comment form that reports its post; it needs a callback report above
/// it, which a Playground gives.
Widget reportingCommentForm(BuildContext context) =>
    StratumCommentForm(onSubmitted: reportValue(context, 'onSubmitted'));

/// A comment form with no callback wired, for a story with no report.
Widget quietCommentForm(BuildContext context) =>
    StratumCommentForm(onSubmitted: (_) {});

/// A `StratumComment` whose actions report their calls; it needs a callback
/// report above it, which a Playground gives.
Widget reportingComment(
  BuildContext context,
  StratumCommentData comment,
  StratumCommentLevel level,
  String? replyToAuthor,
) => StratumComment(
  comment: comment,
  level: level,
  replyToAuthor: replyToAuthor,
  onLikePressed: reportCallback(context, 'onLikePressed'),
  onDislikePressed: reportCallback(context, 'onDislikePressed'),
  onReplyPressed: reportCallback(context, 'onReplyPressed'),
);

/// A `StratumComment` with its actions enabled and nothing wired, for a story
/// with no report.
Widget quietComment(
  BuildContext context,
  StratumCommentData comment,
  StratumCommentLevel level,
  String? replyToAuthor,
) => StratumComment(
  comment: comment,
  level: level,
  replyToAuthor: replyToAuthor,
  onLikePressed: () {},
  onDislikePressed: () {},
  onReplyPressed: () {},
);

/// Comments with their actions wired, then `None`, which draws a comment
/// with no action wired.
final commentsBlockCommentBuilderPresets =
    <
      Preset<
        Widget Function(
          BuildContext,
          StratumCommentData,
          StratumCommentLevel,
          String?,
        )
      >
    >[
      const Preset('Wired comments', _reportingCommentBuilder),
      const Preset.none(),
    ];

Widget Function(BuildContext, StratumCommentData, StratumCommentLevel, String?)
_reportingCommentBuilder(BuildContext context) => reportingComment;

/// A reply form for the comment, then `None`, which draws no reply form.
final commentsBlockReplyFormPresets =
    <Preset<Widget Function(BuildContext, StratumCommentData)>>[
      const Preset('Reply form', _reportingReplyFormBuilder),
      const Preset.none(),
    ];

Widget Function(BuildContext, StratumCommentData) _reportingReplyFormBuilder(
  BuildContext context,
) =>
    (context, comment) => StratumCommentForm(
      replyTo: comment.author,
      onSubmitted: reportValue(context, 'onSubmitted'),
      onCancelled: reportCallback(context, 'onCancelled'),
    );

/// A reply form for the comment with no callback wired, for a story with no
/// report.
Widget quietReplyForm(BuildContext context, StratumCommentData comment) =>
    StratumCommentForm(
      replyTo: comment.author,
      onSubmitted: (_) {},
      onCancelled: () {},
    );

/// `None`, which opens no reply form, then the form under Jane's comment.
final commentsBlockReplyingPresets = <Preset<List<String>>>[
  const Preset.none(),
  Preset('Jane Cooper', (context) => const ['jane']),
];

/// `None`, which announces nothing, then a saved comment, which makes the
/// block announce it.
final commentsBlockPostedPresets = <Preset<List<String>>>[
  const Preset.none(),
  Preset('Saved comment', (context) => const ['saved']),
];

/// One button per order, the current one filled.
Widget commentsBlockSortControl(
  BuildContext context,
  StratumCommentSort? current,
  ValueChanged<StratumCommentSort> onPick,
) => WrapLayout(
  gap: context.theme.space.xs2,
  children: [
    for (final sort in StratumCommentSort.values)
      StratumButton(
        label: switch (sort) {
          StratumCommentSort.top => _topSort.of(context),
          StratumCommentSort.newest => _newestSort.of(context),
          StratumCommentSort.oldest => _oldestSort.of(context),
        },
        style: sort == current
            ? StratumButtonStyle.filled
            : StratumButtonStyle.ghost,
        size: WidgetSize.small,
        onPressed: () => onPick(sort),
      ),
  ],
);

const _topSort = SampleText(th: 'ยอดนิยม', en: 'Top');
const _newestSort = SampleText(th: 'ใหม่สุด', en: 'Newest');
const _oldestSort = SampleText(th: 'เก่าสุด', en: 'Oldest');

/// `None`, which draws no sort control, then three order buttons.
final commentsBlockSortControlPresets =
    <
      Preset<
        Widget Function(
          BuildContext,
          StratumCommentSort?,
          ValueChanged<StratumCommentSort>,
        )
      >
    >[const Preset.none(), const Preset('Order buttons', _sortControlBuilder)];

Widget Function(
  BuildContext,
  StratumCommentSort?,
  ValueChanged<StratumCommentSort>,
)
_sortControlBuilder(BuildContext context) => commentsBlockSortControl;

const _notes = SampleText(th: 'ความเห็น', en: 'notes');
const _answers = SampleText(th: 'คำตอบ', en: 'more answers');

/// `None`, which reads the built-in count, then a count of notes.
final commentsBlockCountLabelPresets = <Preset<String Function(int count)>>[
  const Preset.none(),
  Preset(
    'Notes',
    (context) =>
        (count) => '$count ${_notes.of(context)}',
  ),
];

/// `None`, which reads the built-in words, then a count of answers.
final commentsBlockShowMoreRepliesPresets =
    <Preset<String Function(int hidden)>>[
      const Preset.none(),
      Preset(
        'Answers',
        (context) =>
            (hidden) => '$hidden ${_answers.of(context)}',
      ),
    ];

/// `None`, which draws the theme's text colors, then a brand count, and a
/// quiet empty text.
final commentsBlockCustomStylePresets =
    <Preset<StratumCommentsBlockCustomStyle>>[
      const Preset.none(),
      Preset(
        'Brand count',
        (context) => StratumCommentsBlockCustomStyle(
          countColor: context.theme.color.text.color.brand,
        ),
      ),
      Preset(
        'Quiet empty text',
        (context) => StratumCommentsBlockCustomStyle(
          emptyColor: context.theme.color.text.defaults.tertiary,
        ),
      ),
    ];
