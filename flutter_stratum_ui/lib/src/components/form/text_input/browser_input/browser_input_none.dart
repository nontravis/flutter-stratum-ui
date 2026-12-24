/// Off the web no browser holds a paste or an undo history of its own, so there
/// is nothing to stop.
void Function() guardBrowserInput({
  required void Function(String text) onPaste,
  required String Function() currentText,
}) => () {};
