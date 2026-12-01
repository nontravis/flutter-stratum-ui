/// How much of its parent's width a `StratumTextSkeleton` bar takes, in the
/// steps the Figma set draws, or [random] to pick the steps by seed.
enum StratumTextSkeletonLength {
  /// One fifth of the width.
  oneFifth(0.2),

  /// Two fifths of the width.
  twoFifths(0.4),

  /// Half of the width.
  half(0.5),

  /// Three fifths of the width.
  threeFifths(0.6),

  /// Four fifths of the width.
  fourFifths(0.8),

  /// The full width.
  full(1),

  /// No fixed share: each line takes a step picked from the widget's seed,
  /// which reads like a paragraph over several lines.
  random(null);

  new(this.share);

  /// The share of the width, from 0 to 1; null for [random].
  final double? share;
}
