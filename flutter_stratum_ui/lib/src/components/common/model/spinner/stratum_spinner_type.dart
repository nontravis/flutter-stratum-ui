/// How a `StratumSpinner` draws its wait.
enum StratumSpinnerType {
  /// A looping arc for work with no known end.
  indeterminate,

  /// An arc that fills to a known value.
  progress,

  /// A pie that fills to a known value.
  pieFill,
}
