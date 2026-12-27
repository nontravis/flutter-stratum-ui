/// Says when a `StratumTreeView` shows the expand button of a row that has an
/// icon and sub items.
enum StratumTreeExpandButtonMode {
  /// Shows the button in the icon's place while the row is hovered, pressed,
  /// or carries the focus ring; iOS and Android draw as [always].
  onHover,

  /// Shows the button beside the icon at all times.
  always,
}
