/// The Figma look of a button: its fill, border, glyph, and hover colors.
enum StratumButtonStyle {
  /// A solid brand fill with a glyph in the on-color tone.
  filledBrand,

  /// A page-colored fill with a visible border.
  outline,

  /// No fill and no border until a pointer or press shows its overlay.
  ghost,

  /// A translucent shaded fill.
  shaded,

  /// A solid neutral fill with an inverse glyph.
  filled,

  /// A subtle negative fill for an action that removes or cannot be undone.
  destructive,
}
