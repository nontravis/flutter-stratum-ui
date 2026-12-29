/// What stands before the number of a trend text.
enum StratumTrendMark {
  /// A tiny line through the real values.
  line,

  /// An arrow, up above zero and down below; a zero has none.
  arrow,

  /// Nothing; the number's sign tells the direction.
  none,
}
