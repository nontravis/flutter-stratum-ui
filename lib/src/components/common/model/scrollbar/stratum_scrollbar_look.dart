/// Which Figma `os` variant a `StratumScrollbar` draws.
///
/// The look is the Developer's choice: the running platform never picks it.
enum StratumScrollbarLook {
  /// The Stratum bar: a thin thumb on a transparent track, colored by the
  /// theme. The default.
  custom,

  /// The macOS bar: a pill thumb with a hairline edge along the content.
  macOs,

  /// The Windows bar: a filled track, a square thumb, and an arrow button at
  /// each end.
  windows,
}
