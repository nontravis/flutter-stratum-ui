/// How a `Show` moves between shown and hidden.
enum ShowTransition {
  /// Takes its full size at once and fades; hides by fading, then takes no
  /// space.
  fade,

  /// Changes its size, with no fade.
  size,

  /// Changes its size and fades together; the default.
  sizeAndFade,

  /// Slides by its own full size from `Show.slideDirection` while it
  /// fades.
  slide,

  /// Scales and fades.
  scale,
}

/// How a `Swap` moves from its outgoing child to the incoming one.
enum SwapTransition {
  /// The outgoing child fades out while the incoming child fades in.
  crossFade,

  /// The page transition of the same name, over no background color.
  fadeThrough,

  /// The page transition of the same name, over no background color.
  sharedAxisHorizontal,

  /// The page transition of the same name, over no background color.
  sharedAxisVertical,

  /// The page transition of the same name, over no background color.
  sharedAxisScaled,

  /// The outgoing child scales to 0.8 and fades out while the incoming
  /// child scales from 0.8 to 1 and fades in.
  scale,
}
