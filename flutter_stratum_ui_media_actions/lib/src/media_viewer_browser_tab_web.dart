import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_tab_file.dart';
import 'package:web/web.dart' as web;

/// The address of the file each tab shows, held until the tab is closed.
final Map<web.Window, String> _addresses = {};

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
  _addresses.removeWhere((window, address) {
    if (!window.closed) return false;
    web.URL.revokeObjectURL(address);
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
    _addresses[_window] = address;
    // Replaces the empty page, so Back does not lead to it.
    _window.location.replace(address);
    return true;
  }

  @override
  void close() => _window.close();
}
