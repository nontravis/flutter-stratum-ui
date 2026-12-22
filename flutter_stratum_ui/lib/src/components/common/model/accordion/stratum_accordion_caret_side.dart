/// The header end a `StratumAccordion` puts its caret at.
///
/// Both values follow the text direction, so they mirror in a right-to-left
/// app.
enum StratumAccordionCaretSide {
  /// Before the label. The default.
  start,

  /// After the label and the trailing helper text.
  end,
}
