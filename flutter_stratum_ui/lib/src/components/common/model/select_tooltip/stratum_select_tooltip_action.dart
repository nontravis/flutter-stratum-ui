/// What a select tooltip item does to the selected text.
enum StratumSelectTooltipAction {
  /// Cuts the selection.
  cut,

  /// Copies the selection.
  copy,

  /// Pastes the clipboard text.
  paste,

  /// Selects all the text.
  selectAll,

  /// An action the app adds; its item carries its own label.
  custom,
}
