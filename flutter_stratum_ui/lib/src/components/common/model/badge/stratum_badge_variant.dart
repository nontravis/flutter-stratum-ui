/// How a `StratumBadge` draws its hue.
enum StratumBadgeVariant {
  /// A solid hue fill with on-color text; the strongest emphasis.
  filled,

  /// An input-colored fill with a hue border and hue text.
  outline,

  /// A tinted hue fill with hue text and a shaded border.
  subtle,

  /// Hue text only, with no fill or border.
  ghost,
}
