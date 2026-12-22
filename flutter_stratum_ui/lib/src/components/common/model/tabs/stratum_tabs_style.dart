/// How a `StratumTabs` bar draws its tabs and marks the selected one.
enum StratumTabsStyle {
  /// Tabs on a shaded track; the selected tab rises as a bordered card.
  filled,

  /// Bare tabs on a line; the selected tab carries an underline.
  underline,

  /// Tabs joined into one outlined strip; the selected tab takes a stronger
  /// border and a fill.
  outline,

  /// Separate tabs; the selected tab takes a quiet fill and border.
  shaded,
}
