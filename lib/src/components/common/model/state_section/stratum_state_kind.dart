/// What a state section's state icon says about the state.
enum StratumStateKind {
  /// A check on the positive color. The default.
  positive,

  /// An info mark on the blue color.
  info,

  /// A diamond with a mark on the warning color.
  warning,

  /// A triangle with a mark on the negative color.
  negative,

  /// A magnifier on the surface color, for a search that found nothing.
  search,

  /// The brand's logo on the surface color.
  brand,
}
