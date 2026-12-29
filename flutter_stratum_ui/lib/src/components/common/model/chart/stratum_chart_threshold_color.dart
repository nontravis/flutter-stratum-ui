/// What the threshold of a chart means, which picks its color.
enum StratumChartThresholdColor {
  /// A point that needs care, such as an auto top-up.
  warning,

  /// A limit nobody should cross.
  negative,

  /// A goal.
  positive,

  /// A line the app wants in its own color.
  brand,

  /// A plain comparison, such as an average.
  neutral,
}
