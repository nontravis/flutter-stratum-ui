/// The family of a file, which picks the icon a file shows when its name has
/// no format mark of its own.
enum StratumFileKind {
  /// A raster image.
  bitmap,

  /// A vector image.
  vector,

  /// A video.
  video,

  /// A text document.
  docs,

  /// A spreadsheet.
  spreadsheet,

  /// Audio.
  music,

  /// Source code or markup.
  code,

  /// Anything else, such as an archive; draws the plain file icon.
  other,
}
