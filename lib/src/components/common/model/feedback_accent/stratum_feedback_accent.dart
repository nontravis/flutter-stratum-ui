/// How strongly an alert, callout, or toast stands out.
enum StratumFeedbackAccent {
  /// A tinted surface. The default.
  light,

  /// A stronger tinted surface.
  medium,

  /// A solid surface: the kind's color, or the brand color where the
  /// component has no kind.
  strong,
}
