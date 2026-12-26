/// How a toast lays out its parts.
enum StratumToastLayout {
  /// A card: the title above the message, the buttons under the text. The
  /// default.
  card,

  /// One row: the title before the message, the buttons beside them.
  inline,

  /// Draws a pill as wide as its icon and message.
  compact,
}
