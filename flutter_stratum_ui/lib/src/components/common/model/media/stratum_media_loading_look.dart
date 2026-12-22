/// What Image and Video show while their picture loads.
enum StratumMediaLoadingLook {
  /// The blurred ThumbHash preview, else the plain surface with a medium
  /// indeterminate spinner.
  spinner,

  /// A skeleton shimmer filling the box.
  skeleton,
}
