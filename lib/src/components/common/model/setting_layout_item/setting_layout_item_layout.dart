/// How a `SettingLayoutItem` places its control against its label, the Figma
/// `layout` values `RESPONSIVE`, `HORIZONTAL`, and `VERTICAL`.
enum SettingLayoutItemLayout {
  /// The control sits beside the label while the row is wide enough and wraps
  /// under it when it is not; the row's own width decides.
  responsive,

  /// The label takes one third of the row and the control two thirds, always
  /// side by side.
  horizontal,

  /// The control sits under the label at the row's full width.
  vertical,
}
