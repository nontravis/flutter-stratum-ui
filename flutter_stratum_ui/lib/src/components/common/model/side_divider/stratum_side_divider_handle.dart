/// The grab handle a side divider paints on its seam.
enum StratumSideDividerHandle {
  /// One pill centered on the seam, always shown.
  center,

  /// One centered pill, shown only while hovered, dragged, or focused.
  centerHide,

  /// A pill at each end of the seam, always shown.
  topBottom,

  /// A pill at each end, shown only while hovered, dragged, or focused.
  topBottomHide,

  /// A full-length line with no pill.
  divider,
}
