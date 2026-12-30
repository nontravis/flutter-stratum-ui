import 'dart:js_interop';

import 'package:flutter_stratum_ui/src/components/control/media_player/browser_full_screen.dart';
import 'package:meta/meta.dart';
import 'package:web/web.dart' as web;

/// The browser's full screen of the whole page. A browser may refuse it, as an
/// iPhone's does, and then this takes nothing.
///
/// Internal: no barrel exports this file.
@internal
BrowserFullScreen createBrowserFullScreen() => _WebBrowserFullScreen();

class _WebBrowserFullScreen implements BrowserFullScreen {
  bool _isEntered = false;

  @override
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

  @override
  Future<void> exit() async {
    if (!_isEntered || web.document.fullscreenElement == null) return;
    _isEntered = false;
    try {
      await web.document.exitFullscreen().toDart;
    } on Object {
      // The browser left by itself in the meantime.
    }
  }

  @override
  Stream<void> get left =>
      const web.EventStreamProvider<web.Event>('fullscreenchange')
          .forTarget(web.document)
          .where((_) => web.document.fullscreenElement == null);
}
