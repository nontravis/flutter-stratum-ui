import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:web/web.dart' as web;

/// Whether the browser shares a file called [name] of [mimeType], asked with an
/// empty file in place of the real one.
bool canShareInBrowser({required String name, required String mimeType}) =>
    _canShare(_dataOf(Uint8List(0), name: name, mimeType: mimeType));

/// Opens the browser's share sheet with a file of [bytes].
///
/// Returns false when the reader closed the sheet. Throws a
/// [MediaViewerRefusal] when the browser never takes the file, and the
/// browser's own error when a fresh press may do better.
Future<bool> shareInBrowser(
  Uint8List bytes, {
  required String name,
  required String mimeType,
}) async {
  final data = _dataOf(bytes, name: name, mimeType: mimeType);
  if (!_canShare(data)) {
    throw const MediaViewerRefusal('The browser does not share this file.');
  }
  // Read first, since the call uses the press up.
  final isPressFresh = _isPressFresh;
  try {
    await web.window.navigator.share(data).toDart;
    return true;
  } on Object catch (error, stack) {
    // A browser's DOMException reads as its name, then its message.
    final reason = '$error';
    if (reason.startsWith('AbortError')) return false;
    // It has one name for a press that ran out and for a file it refuses.
    if (isPressFresh && reason.startsWith('NotAllowedError')) {
      Error.throwWithStackTrace(
        MediaViewerRefusal('The browser refused the file: $reason'),
        stack,
      );
    }
    rethrow;
  }
}

/// Whether the browser still counts the reader's last press; false in one that
/// does not tell.
bool get _isPressFresh {
  final navigator = web.window.navigator;
  return navigator
          .getProperty<JSAny?>('userActivation'.toJS)
          .isDefinedAndNotNull &&
      navigator.userActivation.isActive;
}

/// A browser that shares no files, or a page served over plain `http`, has no
/// `canShare`.
bool _canShare(web.ShareData data) {
  final navigator = web.window.navigator;
  return navigator.getProperty<JSAny?>('canShare'.toJS).isDefinedAndNotNull &&
      navigator.canShare(data);
}

web.ShareData _dataOf(
  Uint8List bytes, {
  required String name,
  required String mimeType,
}) => web.ShareData(
  files: [
    web.File([bytes.toJS].toJS, name, web.FilePropertyBag(type: mimeType)),
  ].toJS,
);
