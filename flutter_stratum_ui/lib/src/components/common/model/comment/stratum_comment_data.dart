import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_reaction.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_comment_data.freezed.dart';

/// One posted comment and its replies, as the app holds it.
///
/// The comment widgets draw counts and the own reaction from this data and
/// keep no copy: the app answers a press by passing the changed data back.
@valueModel
class StratumCommentData with _$StratumCommentData {
  const new({
    required this.id,
    required this.author,
    required this.body,
    required this.time,
    this.avatar,
    this.likeCount = 0,
    this.dislikeCount = 0,
    this.ownReaction,
    this.edited = false,
    this.highlighted = false,
    this.isOwn = false,
    this.replies = const [],
    this.hiddenReplyCount = 0,
  }) : assert(id != '', 'StratumCommentData.id must not be empty.'),
       assert(author != '', 'StratumCommentData.author must not be empty.'),
       assert(
         likeCount >= 0,
         'StratumCommentData.likeCount must not be negative.',
       ),
       assert(
         dislikeCount >= 0,
         'StratumCommentData.dislikeCount must not be negative.',
       ),
       assert(
         hiddenReplyCount >= 0,
         'StratumCommentData.hiddenReplyCount must not be negative.',
       );

  /// Tells this comment from its siblings; never shown.
  final String id;

  /// The author's display name, never a username or an email.
  final String author;

  /// The full text of the comment.
  final String body;

  /// When the comment was posted, shown in the locale's month and time
  /// format.
  final DateTime time;

  /// The author's picture; null draws the author's initials.
  final ImageProvider? avatar;

  /// How many users liked the comment; 0 shows as 0.
  final int likeCount;

  /// How many users disliked the comment; 0 shows as 0.
  final int dislikeCount;

  /// The reaction of the signed-in user, or null when they gave none; at
  /// most one of like and dislike is ever on.
  final StratumCommentReaction? ownReaction;

  /// Whether the author changed the comment after posting.
  final bool edited;

  /// Whether the comment stands out, as in a notification preview.
  final bool highlighted;

  /// Whether the signed-in user wrote the comment, which adds Edit and
  /// Delete.
  final bool isOwn;

  /// The replies the app passes now, oldest first.
  final List<StratumCommentData> replies;

  /// The replies the app holds but has not passed yet, the N of "Show N
  /// more replies".
  final int hiddenReplyCount;
}
