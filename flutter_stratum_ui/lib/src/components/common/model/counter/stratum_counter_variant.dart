/// How a `StratumCounter` draws its hue.
enum StratumCounterVariant {
  /// A solid hue fill with on-color text; the strongest emphasis.
  filled,

  /// A tinted hue fill with hue text and a shaded border.
  subtle,

  /// An input-colored fill with a hue border and hue text.
  outline,
}
