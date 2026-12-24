import 'dart:typed_data';

/// The stand-in off the web, where no browser holds a clipboard back.
bool get hasBrowserClipboard => true;

/// The stand-in off the web, where pictures go through the clipboard plugin.
Future<void> writePictureToBrowserClipboard(Future<Uint8List> png) {
  png.ignore();
  throw UnsupportedError('There is no browser clipboard off the web.');
}
