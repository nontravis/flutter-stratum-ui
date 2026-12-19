/// Where a state section places its action buttons.
enum StratumStateActionsPosition {
  /// In a row at the start edge, primary first. The default of a section with
  /// center false.
  start,

  /// In a row at the end edge, tertiary first and primary last.
  end,

  /// In a row at the center, tertiary first and primary last.
  center,

  /// In a row that fills the width, each button sharing it, tertiary first
  /// and primary last.
  fullWidth,

  /// In a column that fills the width, the primary action on top.
  fullWidthStacked,
}
