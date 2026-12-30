import 'dart:typed_data' show ByteData, Uint8List;

import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_picture_check.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../themes/guarded_picture_fixtures.dart';

/// The bytes of a PNG header declaring [width] by [height] pixels.
Uint8List _png(int width, int height) {
  final header = ByteData(24)
    ..setUint32(0, 0x89504E47)
    ..setUint32(4, 0x0D0A1A0A)
    ..setUint32(8, 13)
    ..setUint32(12, 0x49484452)
    ..setUint32(16, width)
    ..setUint32(20, height);
  return header.buffer.asUint8List();
}

void main() {
  test('a picture within the decode budget can be decoded', () {
    // 8192 x 8192 x 4 bytes is exactly the 256 MiB budget.
    expect(canDecodeMediaPicture(_png(8192, 8192)), isTrue);
  });

  test('an AVIF cannot, whatever its size', () {
    expect(canDecodeMediaPicture(plainAvif(64, 32)), isFalse);
  });

  test('a picture over the budget, cut short, or unknown cannot', () {
    expect(canDecodeMediaPicture(_png(8193, 8192)), isFalse);
    expect(canDecodeMediaPicture(_png(1, 1).sublist(0, 12)), isFalse);
    expect(canDecodeMediaPicture(Uint8List.fromList([1, 2, 3])), isFalse);
  });
}
