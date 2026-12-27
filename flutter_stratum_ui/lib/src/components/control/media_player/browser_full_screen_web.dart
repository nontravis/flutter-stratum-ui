import 'dart:js_interop';

import 'package:meta/meta.dart';
import 'package:web/web.dart' as web;

/// The browser's full screen of the whole page. A browser may refuse it, as an
/// iPhone's does, and then this takes nothing.
///
/// Internal: no barrel exports this file.
@internal
class BrowserFullScreen {
  bool _isEntered = false;

  /// Whether the browser went full screen for this call; false also where the
  /// page already was, which this leaves as it is.
  Future<bool> enter() async {
    if (web.document.fullscreenElement != null) return false;
    try {
      // Asked in the same task as the press, which the browser requires.
      await web.document.documentElement!.requestFullscreen().toDart;
    } on Object {
      return false;
    }
    return _isEntered = true;
  }

  /// Gives back the full screen this took, if the browser still has it.
  Future<void> exit() async {
    if (!_isEntered || web.document.fullscreenElement == null) return;
    _isEntered = false;
    try {
      await web.document.exitFullscreen().toDart;
    } on Object {
      // The browser left by itself in the meantime.
    }
  }

  /// The browser leaving full screen by its own key or button.
  Stream<void> get left =>
      const web.EventStreamProvider<web.Event>('fullscreenchange')
          .forTarget(web.document)
          .where((_) => web.document.fullscreenElement == null);
}
