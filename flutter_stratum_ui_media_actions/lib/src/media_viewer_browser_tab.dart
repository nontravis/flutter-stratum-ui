import 'dart:typed_data';

/// A browser tab opened at a press, before its file is ready.
abstract interface class MediaViewerBrowserTab {
  /// Shows [bytes] as [mimeType] in the tab; false when the reader has closed
  /// it.
  bool show(Uint8List bytes, {required String mimeType});

  /// Closes the tab.
  void close();
}
