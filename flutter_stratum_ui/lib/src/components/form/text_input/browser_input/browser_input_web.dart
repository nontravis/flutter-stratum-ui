import 'dart:js_interop';

import 'package:web/web.dart' as web;

const _pasteEvent = 'paste';

const _inputEvent = 'input';

/// How the `inputType` of the browser's own undo and redo starts.
const _historyInputType = 'history';

/// The element the engine builds its view in, its text inputs included.
const _flutterViewTag = 'flutter-view';

/// The wrapper the engine puts around every platform view, whose elements
/// belong to other code.
const _platformViewTag = 'flt-platform-view';

/// The text an input or a text area holds, whichever the engine types into.
extension type _TextElement(JSObject _) implements JSObject {
  external set value(String text);
}

/// Takes the browser's paste, undo, and redo away from the engine's own inputs
/// until the returned call stops it. A paste hands its text to [onPaste]; an
/// undo or redo puts [currentText] back in the input. An event that starts in a
/// platform view or elsewhere in the page is left where it started.
void Function() guardBrowserInput({
  required void Function(String text) onPaste,
  required String Function() currentText,
}) {
  final onPasteEvent = (web.ClipboardEvent event) {
    final data = event.clipboardData;
    if (data == null || !_startsInFlutterItself(event)) return;
    event.preventDefault();
    onPaste(data.getData('text/plain'));
  }.toJS;
  final onInputEvent = (web.Event event) {
    // A script, such as a password manager's, may send a plain input event,
    // which has no input type.
    if (!event.isA<web.InputEvent>() ||
        !(event as web.InputEvent).inputType.startsWith(_historyInputType) ||
        !_startsInFlutterItself(event)) {
      return;
    }
    // The browser has changed the input already: keep the engine from reading
    // it, and put the text back.
    event.stopImmediatePropagation();
    _TextElement(event.composedPath().toDart.first).value = currentText();
  }.toJS;
  // Capture: the engine's own listeners on its input run later.
  final capture = true.toJS;
  web.window.addEventListener(_pasteEvent, onPasteEvent, capture);
  web.window.addEventListener(_inputEvent, onInputEvent, capture);
  return () {
    web.window.removeEventListener(_pasteEvent, onPasteEvent, capture);
    web.window.removeEventListener(_inputEvent, onInputEvent, capture);
  };
}

/// Whether [event] started in the Flutter view and in none of its platform
/// views. Read off the composed path, since the event's target hides what a
/// shadow root holds.
bool _startsInFlutterItself(web.Event event) {
  final tags = [
    for (final target in event.composedPath().toDart)
      if (target.isA<web.Element>()) (target as web.Element).localName,
  ];
  return tags.contains(_flutterViewTag) && !tags.contains(_platformViewTag);
}
