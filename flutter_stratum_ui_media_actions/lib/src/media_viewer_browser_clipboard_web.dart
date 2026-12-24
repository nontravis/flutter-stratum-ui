import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Whether the browser gives this page a clipboard; it gives none to a page it
/// does not trust, such as one served over plain `http`.
bool get hasBrowserClipboard => web.window.navigator
    .getProperty<JSAny?>('clipboard'.toJS)
    .isDefinedAndNotNull;

/// Writes [png] to the browser's clipboard and waits for its answer.
///
/// Call it while the press is being handled: the browser takes the picture as
/// a promise, so it counts the write as the reader's gesture although [png] is
/// not ready yet. Throws what [png] throws, or what the browser refuses with.
Future<void> writePictureToBrowserClipboard(Future<Uint8List> png) async {
  Object? readError;
  StackTrace? readStack;
  final blob = png
      .then<web.Blob>(
        (bytes) =>
            web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: 'image/png')),
        onError: (Object error, StackTrace stack) {
          readError = error;
          readStack = stack;
          Error.throwWithStackTrace(error, stack);
        },
      )
      .toJS;
  // A browser that refuses at once never takes the promise, whose later
  // failure would then be reported as unhandled.
  blob.toDart.ignore();
  try {
    final item = JSObject()..setProperty('image/png'.toJS, blob);
    await web.window.navigator.clipboard
        .write([web.ClipboardItem(item)].toJS)
        .toDart;
  } on Object {
    // The browser names the rejected promise, not why the picture failed.
    if (readError case final error?) {
      Error.throwWithStackTrace(error, readStack!);
    }
    rethrow;
  }
}
