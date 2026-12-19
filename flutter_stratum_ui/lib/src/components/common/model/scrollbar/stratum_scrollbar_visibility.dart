/// When a scrollbar shows its thumb.
enum StratumScrollbarVisibility {
  /// The thumb stays visible while the content overflows.
  always,

  /// The thumb shows while the content scrolls and hides after it rests; the
  /// default.
  onScroll,
}
