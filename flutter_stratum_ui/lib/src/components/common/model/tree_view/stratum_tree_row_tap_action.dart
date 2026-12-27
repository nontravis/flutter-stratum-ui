/// Says what a tap on a `StratumTreeView` row with sub items does, outside its
/// expand button.
enum StratumTreeRowTapAction {
  /// Selects the row and leaves it open or closed; with no `onSelected` it
  /// opens or closes the row, as nothing can be selected.
  select,

  /// Opens or closes the row and does not select it.
  toggle,
}
