import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The author of the comment the fixture draws.
const commentFixtureAuthor = 'Jane Cooper';

/// The words before the reaction the echo line shows.
const commentFixtureReactionPrefix = 'Reaction:';

/// Fixture for the comment: one comment whose like and dislike buttons the app
/// answers by passing the changed data back, plus a line that echoes the
/// reaction the app holds, `Reaction: none`, `Reaction: like`, or
/// `Reaction: dislike`.
class CommentFixture extends StatefulWidget {
  const CommentFixture({super.key});

  @override
  State<CommentFixture> createState() => _CommentFixtureState();
}

class _CommentFixtureState extends State<CommentFixture> {
  StratumCommentReaction? _reaction;

  void _press(StratumCommentReaction pressed) =>
      setState(() => _reaction = _reaction == pressed ? null : pressed);

  @override
  Widget build(BuildContext context) {
    final reaction = _reaction;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 360,
            child: StratumComment(
              comment: StratumCommentData(
                id: 'fixture',
                author: commentFixtureAuthor,
                body: 'Great read, thank you.',
                time: DateTime(2026, 2, 19, 7, 37),
                likeCount:
                    10 + (reaction == StratumCommentReaction.like ? 1 : 0),
                dislikeCount:
                    2 + (reaction == StratumCommentReaction.dislike ? 1 : 0),
                ownReaction: reaction,
              ),
              onLikePressed: () => _press(StratumCommentReaction.like),
              onDislikePressed: () => _press(StratumCommentReaction.dislike),
              onReplyPressed: () {},
            ),
          ),
          // The browser's ARIA snapshot joins adjacent text nodes into one
          // line, so the echo line carries its own identifier.
          Semantics(
            container: true,
            identifier: 'control.comment.reaction',
            child: Text(
              '$commentFixtureReactionPrefix ${reaction?.name ?? 'none'}',
            ),
          ),
        ],
      ),
    );
  }
}
