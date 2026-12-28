import 'dart:js_interop';

import 'package:web/web.dart' as web;

// One function for both calls: the browser removes only the one it was given.
final JSFunction _listener = _askBeforeUnload.toJS;
final JSFunction _pressListener = _endLeave.toJS;

bool _passesNext = false;

/// Makes the browser show its own question before the tab closes, reloads, or
/// goes to another site.
void startTabCloseQuestion() {
  _passesNext = false;
  web.window
    ..addEventListener('beforeunload', _listener)
    // In capture, so that nothing on the page can keep a press from them.
    ..addEventListener('pointerdown', _pressListener, true.toJS)
    ..addEventListener('keydown', _pressListener, true.toJS);
}

void stopTabCloseQuestion() => web.window
  ..removeEventListener('beforeunload', _listener)
  ..removeEventListener('pointerdown', _pressListener, true.toJS)
  ..removeEventListener('keydown', _pressListener, true.toJS);

/// Lets the next close go with no question, for a Leave the EndUser already
/// chose.
void passNextTabCloseQuestion() => _passesNext = true;

// A press on the page shows that it stayed after a Leave.
void _endLeave(web.Event event) => _passesNext = false;

void _askBeforeUnload(web.BeforeUnloadEvent event) {
  if (_passesNext) {
    _passesNext = false;
    return;
  }
  event
    ..preventDefault()
    // Older browsers ask only for a non-empty value, which none of them shows.
    ..returnValue = 'unsaved';
}
