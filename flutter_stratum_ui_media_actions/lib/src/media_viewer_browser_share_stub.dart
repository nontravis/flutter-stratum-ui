import 'dart:typed_data';

/// The stand-in off the web, where the share plugin opens the sheet.
bool canShareInBrowser({required String name, required String mimeType}) =>
    false;

/// The stand-in off the web, where the share plugin opens the sheet.
Future<bool> shareInBrowser(
  Uint8List bytes, {
  required String name,
  required String mimeType,
}) => throw UnsupportedError('There is no browser share sheet off the web.');
