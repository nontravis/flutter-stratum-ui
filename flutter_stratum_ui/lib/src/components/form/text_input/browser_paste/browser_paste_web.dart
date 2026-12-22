import 'dart:js_interop';

import 'package:web/web.dart' as web;

const _pasteEvent = 'paste';

/// Hands the text of each paste event of the page to [onPaste] and keeps the
/// browser from inserting it; returns the call that stops listening.
void Function() listenToBrowserPaste(void Function(String text) onPaste) {
  final listener = (web.ClipboardEvent event) {
    final data = event.clipboardData;
    if (data == null) return;
    event.preventDefault();
    onPaste(data.getData('text/plain'));
  }.toJS;
  // Capture: the engine's own listener on its input runs later.
  final capture = true.toJS;
  web.window.addEventListener(_pasteEvent, listener, capture);
  return () => web.window.removeEventListener(_pasteEvent, listener, capture);
}
