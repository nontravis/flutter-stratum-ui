/// Where a row of actions places them; start and end follow the text direction.
enum StratumBottomActionsPosition {
  /// A row the secondary and primary actions share, each action at least as
  /// wide as its size asks; actions that do not fit wrap onto further rows.
  horizontalResponsive,

  /// One row in equal parts; when one action's content is wider than its
  /// part, every action stacks at the full width.
  horizontal,

  /// Each action as wide as its content, from the start edge, wrapping.
  start,

  /// Each action as wide as its content, centred, wrapping.
  center,

  /// Each action as wide as its content, at the end edge, wrapping.
  end,

  /// One column of at most 400 px by default, centred.
  vertical,
}
