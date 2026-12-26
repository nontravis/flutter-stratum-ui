/// How a file's mark is drawn.
enum StratumFileStyle {
  /// A tile that is white in every theme, with a hairline outline and the
  /// format's label in its color.
  outline,

  /// A tinted tile with the format's label on a solid chip.
  shaded,

  /// A tile filled with the format's color and a label that reads on it.
  accent,
}
