/// The status message a form field shows below its box, ranked by severity:
/// when a field sets more than one text, the first value here that has a
/// text is the one it shows.
enum StratumFieldStatus {
  /// The value is wrong; drawn with `⚠` in the negative colors.
  error,

  /// The value is allowed but worth a second look; drawn with `⚠` in the
  /// warning colors.
  warning,

  /// The value is right; drawn with `✓` in the positive colors.
  success,
}
