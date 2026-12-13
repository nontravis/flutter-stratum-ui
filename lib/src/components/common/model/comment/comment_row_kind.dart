import 'package:freezed_annotation/freezed_annotation.dart' show internal;

/// One line of the comments thread, as the box and the sliver form draw it.
@internal
enum CommentRowKind {
  header(inThread: false),
  empty(inThread: false),
  comment(inThread: true),
  replyForm(inThread: true),
  showMore(inThread: true),
  loadMore(inThread: true),
  form(inThread: false);

  new({required this.inThread});

  /// Whether the row sits in the comment list, where rows are one step apart;
  /// the header, the empty text, and the form sit a larger step from it.
  final bool inThread;
}
