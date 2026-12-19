/// How a `StratumTag` draws its box.
enum StratumTagVariant {
  /// An input-colored fill with a normal border.
  outline,

  /// A shaded button fill with a shaded border.
  shaded,

  /// Text only, with no fill or border.
  ghost,
}
