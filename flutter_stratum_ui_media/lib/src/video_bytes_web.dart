import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Puts [bytes] behind a blob address of their [mimeType].
Future<String> createVideoAddress(Uint8List bytes, String mimeType) async {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType));
  return web.URL.createObjectURL(blob);
}

/// Lets a blob address [createVideoAddress] made go.
Future<void> revokeVideoAddress(String address) async =>
    web.URL.revokeObjectURL(address);
