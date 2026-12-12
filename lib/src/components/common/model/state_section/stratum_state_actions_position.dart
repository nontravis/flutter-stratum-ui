/// Where a state section places its action buttons.
enum StratumStateActionsPosition {
  /// In a row at the start edge. The default.
  start,

  /// In a row at the end edge.
  end,

  /// In a row at the center.
  center,

  /// In a row that fills the width, each button sharing it.
  fullWidth,

  /// In a column that fills the width, the primary action on top.
  fullWidthStacked,
}
