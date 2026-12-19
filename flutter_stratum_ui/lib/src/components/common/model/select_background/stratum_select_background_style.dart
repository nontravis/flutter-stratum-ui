/// The border look of a `StratumSelectBackground`, the Figma `style` values
/// `SOLID` and `OUTLINE`.
enum StratumSelectBackgroundStyle {
  /// A 1 px shaded control border drawn inside the surface. The default.
  solid,

  /// A 1 px brand border drawn outside the surface, a shape cue beside the
  /// fill. The holder leaves 1 px of room around the item, or a clip cuts it.
  outline,
}
