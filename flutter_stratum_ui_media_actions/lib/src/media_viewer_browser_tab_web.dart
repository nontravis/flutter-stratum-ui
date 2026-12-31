import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_tab.dart';
import 'package:web/web.dart' as web;

/// The address of the file each tab shows, held until the tab is closed.
///
/// A list, not a map by window: a release build hashes a window by a value kept
/// on it, which the tab loses as it goes to its file.
final List<({web.Window window, String address})> _shown = [];

/// Opens an empty tab with no way back to the app's page, or answers null when
/// the browser blocks it.
///
/// Call it while the press is being handled, or the browser blocks it. The
/// addresses of the files whose tabs are closed are released first.
MediaViewerBrowserTab? openBrowserTab() {
  _releaseClosed();
  final window = web.window.open('', '_blank');
  if (window == null) return null;
  window.opener = null;
  return _BrowserTab(window);
}

void _releaseClosed() {
  _shown.removeWhere((tab) {
    if (!tab.window.closed) return false;
    web.URL.revokeObjectURL(tab.address);
    return true;
  });
}

final class _BrowserTab implements MediaViewerBrowserTab {
  new(this._window);

  final web.Window _window;

  @override
  bool show(Uint8List bytes, {required String mimeType}) {
    if (_window.closed) return false;
    final address = web.URL.createObjectURL(
      web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType)),
    );
    _shown.add((window: _window, address: address));
    // Replaces the empty page, so Back does not lead to it.
    _window.location.replace(address);
    return true;
  }

  @override
  void close() => _window.close();
}

/// Each answer of [canPlayInBrowser], which every build of the bar asks for.
final Map<String, bool> _playable = {};

/// Whether the browser says it may play [mimeType].
bool canPlayInBrowser(String mimeType) => _playable[mimeType] ??=
    web.HTMLVideoElement().canPlayType(mimeType).isNotEmpty;
