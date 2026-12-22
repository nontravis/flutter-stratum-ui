/// How a menu's rows sit in a sheet when the window is narrower than a tablet.
enum StratumMenuStyle {
  /// Rises from the bottom edge, as wide as the window up to 400 px, centred.
  bottomSheet,

  /// A sheet 8 px in from the screen edges, at most 400 wide with those margins
  /// and centred, with rounded corners.
  floating,
}
