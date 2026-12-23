import 'dart:typed_data' show Uint8List;

/// Checks nothing: the web has no inflater that counts without holding, and
/// there PDFium runs in the browser's worker, under a memory cap of its own.
Future<void> checkPdfParts(
  Uint8List bytes, {
  required Future<void> stopped,
}) async {}
