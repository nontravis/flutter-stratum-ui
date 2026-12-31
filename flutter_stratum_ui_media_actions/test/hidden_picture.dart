import 'dart:typed_data';

/// A picture of [side] by [side] pixels that names itself a BMP of 1 by 1, in
/// under 1 KB.
///
/// It is a PICT, whose first 512 bytes no reader looks at. Only macOS and iOS
/// draw one, so a test that decodes it runs on macOS.
Uint8List hiddenPicture(int side) {
  final sides = [side >> 8, side & 0xFF, side >> 8, side & 0xFF];
  final start = [
    ...'BM'.codeUnits, ...List.filled(12, 0), 40, 0, 0, 0, //
    1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
  ];
  return Uint8List.fromList([
    ...start, ...List.filled(512 - start.length, 0), //
    0, 0, 0, 0, 0, 0, ...sides, // length, then the frame
    0, 0x11, 2, 0xFF, 0x0C, 0, 0xFF, 0xFE, 0, 0, // version 2 and its header
    0, 72, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, ...sides, 0, 0, 0, 0, //
    0, 0x31, 0, 0, 0, 0, ...sides, // a painted rectangle
    0, 0xFF, // the end
  ]);
}
