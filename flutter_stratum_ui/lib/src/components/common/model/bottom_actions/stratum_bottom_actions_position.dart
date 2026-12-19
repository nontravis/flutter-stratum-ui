/// Where a bottom actions bar places its actions.
enum StratumBottomActionsPosition {
  /// The role actions in a row that wraps onto further rows.
  horizontal,

  /// The role actions in one column, each as wide as the column.
  vertical,

  /// The slot widget alone, at the bar's full inner width.
  slot,
}
