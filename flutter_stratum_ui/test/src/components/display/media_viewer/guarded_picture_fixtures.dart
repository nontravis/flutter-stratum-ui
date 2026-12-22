import 'dart:typed_data' show Uint8List;

import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_guarded_image.dart';

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = c & 1 == 1 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final byte in bytes) {
    c = _crcTable[(c ^ byte) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

List<int> _be32(int value) => [
  (value >> 24) & 0xFF,
  (value >> 16) & 0xFF,
  (value >> 8) & 0xFF,
  value & 0xFF,
];

List<int> _chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  return [..._be32(data.length), ...body, ..._be32(_crc32(body))];
}

/// A zlib stream of 32 zero bytes, the data of a picture's one scanline.
const List<int> _scanlineData = [120, 156, 99, 96, 192, 15, 0, 0, 32, 0, 1];

Uint8List _png(int width, int height, List<int> data) => Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
  ..._chunk('IHDR', [..._be32(width), ..._be32(height), 8, 6, 0, 0, 0]),
  ..._chunk('IDAT', data),
  ..._chunk('IEND', const []),
]);

/// A PNG whose header declares [width] by [height] pixels and whose data is a
/// few bytes of one scanline, never the full picture.
Uint8List hostilePng(int width, int height) =>
    _png(width, height, _scanlineData);

/// A PNG whose 64 by 48 header reads fine and whose picture data is garbage,
/// so only the decode fails.
Uint8List corruptPng() => _png(64, 48, List<int>.filled(40, 0xA5));

List<int> _le16(int value) => [value & 0xFF, value >> 8];

/// One 1 by 1 frame of a GIF, with a graphic control extension before it.
const List<int> _gifFrame = [
  0x21, 0xF9, 4, 0, 10, 0, 0, 0, // graphic control
  0x2C, 0, 0, 0, 0, 1, 0, 1, 0, 0, // image descriptor
  2, 2, 0x44, 1, 0, // LZW data: one pixel
];

/// A GIF of two frames whose logical screen declares [width] by [height]
/// pixels, so a few bytes claim a big animation; with [loops], it plays
/// without end.
Uint8List animatedGif(int width, int height, {bool loops = false}) =>
    Uint8List.fromList([
      ...'GIF89a'.codeUnits,
      ..._le16(width),
      ..._le16(height),
      0x80, 0, 0, // two-color table, background, aspect
      0, 0, 0, 255, 255, 255, // the color table
      if (loops) ...[0x21, 0xFF, 11, ...'NETSCAPE2.0'.codeUnits, 3, 1, 0, 0, 0],
      ..._gifFrame,
      ..._gifFrame,
      0x3B,
    ]);

/// [provider] without the guards and resizes the viewer wraps it in.
ImageProvider sourceOf(ImageProvider provider) => switch (provider) {
  ResizeImage(:final imageProvider) => sourceOf(imageProvider),
  MediaViewerGuardedImage(:final inner) => sourceOf(inner),
  _ => provider,
};

/// A memory picture that calls [onGranted] each time its decode is granted a
/// codec, so a test sees a decode the guard let through.
class DecodeGrantedMemoryImage extends MemoryImage {
  /// Creates a picture of [bytes] that reports each granted decode.
  const new(super.bytes, {required this.onGranted});

  /// Runs once per codec the decode callback hands back.
  final VoidCallback onGranted;

  @override
  ImageStreamCompleter loadImage(
    MemoryImage key,
    ImageDecoderCallback decode,
  ) => super.loadImage(key, (buffer, {getTargetSize}) async {
    final codec = await decode(buffer, getTargetSize: getTargetSize);
    onGranted();
    return codec;
  });
}
