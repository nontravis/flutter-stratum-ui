import 'dart:ui' as ui;

/// The most pixels a picture may decode to: the media viewer's own budget of
/// 256 MiB, at 4 bytes each.
const int _maxDecodedPixels = 256 * 1024 * 1024 ~/ 4;

/// Whether a picture of [width] by [height] pixels, as the decoder that draws
/// it gives them, is safe to decode.
///
/// `canDecodeMediaPicture` reads the header alone, which can name a smaller
/// picture than the one a system decoder finds in the file.
bool isWithinDecodeBudget(int width, int height) =>
    width * height <= _maxDecodedPixels;

/// Whether the engine finds a picture in the file at [path] that is safe to
/// decode. Decodes no pixel.
Future<bool> holdsSafePicture(String path) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    try {
      final picture = await ui.ImageDescriptor.encoded(buffer);
      final isSafe = isWithinDecodeBudget(picture.width, picture.height);
      picture.dispose();
      return isSafe;
    } finally {
      buffer.dispose();
    }
  } on Exception {
    return false;
  }
}
