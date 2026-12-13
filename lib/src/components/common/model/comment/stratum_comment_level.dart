/// How deep in a thread a comment sits, which sets its indent.
enum StratumCommentLevel {
  /// A comment on the page, with no indent.
  first,

  /// A reply to a comment, indented one step.
  second,

  /// A reply to a reply, indented two steps.
  third;

  /// The level of a comment [depth] replies below the page: 0 for a comment
  /// on the page, 1 for a reply, 2 and deeper for [third]. The depth counts
  /// from 0, not from 1.
  static StratumCommentLevel forDepth(int depth) => switch (depth) {
    <= 0 => first,
    1 => second,
    _ => third,
  };
}
