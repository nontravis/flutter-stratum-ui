import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_reaction.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const double _hostWidth = 560;

final DateTime _time = DateTime(2026, 2, 19, 7, 37);

StratumCommentData _data(
  String id,
  String author, {
  List<StratumCommentData> replies = const [],
  int likeCount = 0,
  int dislikeCount = 0,
  StratumCommentReaction? ownReaction,
}) => StratumCommentData(
  id: id,
  author: author,
  body: 'A comment by $author.',
  time: _time,
  replies: replies,
  likeCount: likeCount,
  dislikeCount: dislikeCount,
  ownReaction: ownReaction,
);

/// Jane holds a reply from Leslie, who holds a reply from Esther, who holds a
/// reply from Cody.
StratumCommentData get _jane => _data(
  'jane',
  'Jane Cooper',
  replies: [
    _data(
      'leslie',
      'Leslie Alexander',
      replies: [
        _data(
          'esther',
          'Esther Howard',
          replies: [_data('cody', 'Cody Fisher')],
        ),
      ],
    ),
  ],
);

/// Draws a comment with every action wired, so each button reads enabled, the
/// way an app passes the reply target to its own comment.
Widget _wired(
  BuildContext context,
  StratumCommentData comment,
  StratumCommentLevel level,
  String? replyToAuthor,
) => StratumComment(
  comment: comment,
  level: level,
  replyToAuthor: replyToAuthor,
  onLikePressed: _noop,
  onDislikePressed: _noop,
  onReplyPressed: _noop,
);

void _noop() {}

Widget _block(
  List<StratumCommentData> comments, {
  Widget Function(
    BuildContext,
    StratumCommentData,
    StratumCommentLevel,
    String?,
  )?
  commentBuilder,
}) => themedHost(
  Overlay.wrap(
    child: SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: _hostWidth,
          child: StratumCommentsBlock(
            comments: comments,
            form: const SizedBox(height: 48),
            commentBuilder: commentBuilder,
          ),
        ),
      ),
    ),
  ),
);

/// [child] in the language [code], with the built-in labels of that language.
Widget _inLocale(String code, Widget child) => Localizations(
  locale: Locale(code),
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

/// The label of each node a screen reader visits, in its order.
List<String> _traversal(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.getSemanticsData().label,
];

String _like(String author, int count) =>
    builtInLabelsFor(const Locale('en')).likeCommentLabel(author, count);

String _dislike(String author, int count) =>
    builtInLabelsFor(const Locale('en')).dislikeCommentLabel(author, count);

void main() {
  group('StratumCommentsBlock semantics', () {
    testWidgets('screen reader: a thread reads the count, then each comment '
        'as its author, time, body, and actions', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _block([
          _data(
            'jane',
            'Jane Cooper',
            likeCount: 3,
            dislikeCount: 1,
            replies: [_data('leslie', 'Leslie Alexander', likeCount: 1)],
          ),
        ], commentBuilder: _wired),
      );
      expect(_traversal(tester), [
        '2 comments',
        'Jane Cooper',
        contains('February 19, 7:37'),
        'A comment by Jane Cooper.',
        _like('Jane Cooper', 3),
        _dislike('Jane Cooper', 1),
        'Reply',
        'Leslie Alexander, Reply to Jane Cooper',
        contains('February 19, 7:37'),
        'A comment by Leslie Alexander.',
        _like('Leslie Alexander', 1),
        _dislike('Leslie Alexander', 0),
        'Reply',
      ]);
      handle.dispose();
    });

    testWidgets('screen reader: a reply at any level reads whom it answers '
        'and a comment on the page reads only its author', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_block([_jane]));
      for (final (label, header) in [
        ('Jane Cooper', true),
        ('Leslie Alexander, Reply to Jane Cooper', true),
        ('Esther Howard, Reply to Leslie Alexander', true),
        ('Cody Fisher, Reply to Esther Howard', true),
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(label: label, isHeader: header),
        );
      }
      expect(find.bySemanticsLabel(RegExp('^Jane Cooper, ')), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: the like button reads Like, the author, '
        'comment, and the count, and says it is pressed', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _block([
          _data(
            'jane',
            'Jane Cooper',
            likeCount: 324,
            ownReaction: StratumCommentReaction.like,
          ),
        ], commentBuilder: _wired),
      );
      final label = _like('Jane Cooper', 324);
      expect(label, "Like Jane Cooper's comment, 324 likes");
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a like button of a comment the reader has not '
        'liked says it is not pressed', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _block([
          _data('jane', 'Jane Cooper', likeCount: 324),
        ], commentBuilder: _wired),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_like('Jane Cooper', 324))),
        matchesSemantics(
          label: _like('Jane Cooper', 324),
          isButton: true,
          hasToggledState: true,
          isToggled: false,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the like count reads 1 like at one and the '
        'number with likes at any other count', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (count, text) in [
        (0, '0 likes'),
        (1, '1 like'),
        (2, '2 likes'),
        (1000, '1000 likes'),
      ]) {
        await tester.pumpWidget(
          _block([
            _data('jane', 'Jane Cooper', likeCount: count),
          ], commentBuilder: _wired),
        );
        expect(
          find.bySemanticsLabel("Like Jane Cooper's comment, $text"),
          findsOneWidget,
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: the dislike button reads the same way with '
        'dislike in place of like', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (count, text) in [(1, '1 dislike'), (7, '7 dislikes')]) {
        await tester.pumpWidget(
          _block([
            _data('jane', 'Jane Cooper', dislikeCount: count),
          ], commentBuilder: _wired),
        );
        expect(
          find.bySemanticsLabel("Dislike Jane Cooper's comment, $text"),
          findsOneWidget,
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: the like button and a reply read in Thai in '
        'a Thai app', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _inLocale('th', _block([_jane], commentBuilder: _wired)),
      );
      final thai = builtInLabelsFor(const Locale('th'));
      expect(
        find.bySemanticsLabel(thai.likeCommentLabel('Jane Cooper', 0)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Leslie Alexander, ${thai.replyToLabel('Jane Cooper')}',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });
}
