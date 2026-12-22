import 'dart:typed_data' show ByteData, Endian, Uint8List;

import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_image_header.dart';
import 'package:flutter_test/flutter_test.dart';

import 'guarded_picture_fixtures.dart';

/// The declared size of [bytes], or null when the header is not a size.
({int width, int height})? sizeOf(Uint8List bytes) =>
    switch (readMediaViewerImageHeader(bytes)) {
      MediaViewerImageSize(:final width, :final height) => (
        width: width,
        height: height,
      ),
      _ => null,
    };

Uint8List _jpeg({
  required int width,
  required int height,
  int marker = 0xC0,
  List<int> before = const [],
}) {
  return Uint8List.fromList([
    0xFF, 0xD8, // SOI
    ...before,
    0xFF, marker, 0, 17, 8, height >> 8, height & 0xFF, width >> 8,
    width & 0xFF, 3, 1, 0x22, 0, 2, 0x11, 1, 3, 0x11, 1,
  ]);
}

Uint8List _gif(int width, int height) => Uint8List.fromList([
  ...'GIF89a'.codeUnits,
  width & 0xFF,
  width >> 8,
  height & 0xFF,
  height >> 8,
  0,
  0,
  0,
]);

Uint8List _webp(String format, List<int> payload) {
  final body = [
    ...'WEBP'.codeUnits,
    ...format.codeUnits,
    0,
    0,
    0,
    0,
    ...payload,
  ];
  return Uint8List.fromList([
    ...'RIFF'.codeUnits,
    body.length & 0xFF,
    0,
    0,
    0,
    ...body,
  ]);
}

List<int> _le24(int value) => [value & 0xFF, (value >> 8) & 0xFF, value >> 16];

Uint8List _bmp({
  required int headerSize,
  required int width,
  required int height,
}) {
  final data = ByteData(30)
    ..setUint8(0, 0x42)
    ..setUint8(1, 0x4D)
    ..setUint32(14, headerSize, Endian.little);
  if (headerSize == 12) {
    data
      ..setUint16(18, width, Endian.little)
      ..setUint16(20, height, Endian.little);
  } else {
    data
      ..setInt32(18, width, Endian.little)
      ..setInt32(22, height, Endian.little);
  }
  return data.buffer.asUint8List();
}

void main() {
  group('a PNG', () {
    test('declares its size in the header chunk', () {
      expect(sizeOf(hostilePng(16000, 9000)), (width: 16000, height: 9000));
    });

    test('cut short inside the header is unreadable', () {
      final png = hostilePng(10, 10);
      for (final length in [8, 12, 23]) {
        expect(
          readMediaViewerImageHeader(png.sublist(0, length)),
          isA<MediaViewerImageUnreadable>(),
        );
      }
    });

    test('whose first chunk is not a header is unreadable', () {
      final png = hostilePng(10, 10);
      png[12] = 0x58;
      expect(
        readMediaViewerImageHeader(png),
        isA<MediaViewerImageUnreadable>(),
      );
    });
  });

  group('a JPEG', () {
    test('declares its size in its frame header', () {
      expect(sizeOf(_jpeg(width: 4000, height: 3000)), (
        width: 4000,
        height: 3000,
      ));
    });

    test('reads a progressive frame header', () {
      expect(sizeOf(_jpeg(width: 64, height: 48, marker: 0xC2)), (
        width: 64,
        height: 48,
      ));
    });

    test('is read past an EXIF segment before the frame header', () {
      final exif = [0xFF, 0xE1, 0, 8, ...'Exif'.codeUnits, 0, 0];
      expect(sizeOf(_jpeg(width: 640, height: 480, before: exif)), (
        width: 640,
        height: 480,
      ));
    });

    test('is not read from a table marker that looks like a frame', () {
      // A DHT segment (C4) before the frame header is skipped, not read.
      final table = [0xFF, 0xC4, 0, 4, 0, 0];
      expect(sizeOf(_jpeg(width: 5, height: 6, before: table)), (
        width: 5,
        height: 6,
      ));
    });

    test('with a segment shorter than its length field is unreadable', () {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE1, 0, 1, 0, 0]);
      expect(
        readMediaViewerImageHeader(bytes),
        isA<MediaViewerImageUnreadable>(),
      );
    });

    test('that ends before a frame header is unreadable', () {
      final bytes = _jpeg(width: 64, height: 48);
      for (final length in [2, 3, 6, 10]) {
        expect(
          readMediaViewerImageHeader(bytes.sublist(0, length)),
          isA<MediaViewerImageUnreadable>(),
        );
      }
    });

    test('whose scan starts before a frame header is unreadable', () {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xDA, 0, 2, 0, 0]);
      expect(
        readMediaViewerImageHeader(bytes),
        isA<MediaViewerImageUnreadable>(),
      );
    });
  });

  test('a GIF declares its size in its logical screen', () {
    expect(sizeOf(_gif(300, 200)), (width: 300, height: 200));
    expect(
      readMediaViewerImageHeader(_gif(3, 2).sublist(0, 9)),
      isA<MediaViewerImageUnreadable>(),
    );
  });

  group('a WebP', () {
    test('lossy declares its size in its frame', () {
      final payload = [
        0, 0, 0, // frame tag
        0x9D, 0x01, 0x2A, 0x40, 0x01, 0xF0, 0, // 320 by 240
      ];
      expect(sizeOf(_webp('VP8 ', payload)), (width: 320, height: 240));
    });

    test('lossless declares its size in its signature word', () {
      // Width 100 and height 50, stored as 99 and 49 in 14 bits each.
      const bits = 99 | (49 << 14);
      final payload = [
        0x2F,
        bits & 0xFF,
        (bits >> 8) & 0xFF,
        (bits >> 16) & 0xFF,
        (bits >> 24) & 0xFF,
        0,
        0,
        0,
        0,
        0,
      ];
      expect(sizeOf(_webp('VP8L', payload)), (width: 100, height: 50));
    });

    test('extended declares its canvas', () {
      final payload = [0, 0, 0, 0, ..._le24(15999), ..._le24(8999)];
      expect(sizeOf(_webp('VP8X', payload)), (width: 16000, height: 9000));
    });

    test('cut short is unreadable', () {
      final webp = _webp('VP8X', [0, 0, 0, 0, ..._le24(9), ..._le24(9)]);
      expect(
        readMediaViewerImageHeader(webp.sublist(0, 26)),
        isA<MediaViewerImageUnreadable>(),
      );
    });
  });

  group('a BMP', () {
    test('declares its size in its info header', () {
      expect(sizeOf(_bmp(headerSize: 40, width: 20, height: 10)), (
        width: 20,
        height: 10,
      ));
    });

    test('with a negative height reads its absolute value', () {
      expect(sizeOf(_bmp(headerSize: 40, width: 20, height: -10)), (
        width: 20,
        height: 10,
      ));
    });

    test('declares its size in a core header', () {
      expect(sizeOf(_bmp(headerSize: 12, width: 7, height: 9)), (
        width: 7,
        height: 9,
      ));
    });

    test('cut short is unreadable', () {
      expect(
        readMediaViewerImageHeader(
          _bmp(headerSize: 40, width: 2, height: 2).sublist(0, 24),
        ),
        isA<MediaViewerImageUnreadable>(),
      );
    });
  });

  test('bytes of no known format are unknown, and empty bytes too', () {
    expect(
      readMediaViewerImageHeader(Uint8List.fromList('not a picture'.codeUnits)),
      isA<MediaViewerImageUnknown>(),
    );
    expect(
      readMediaViewerImageHeader(Uint8List(0)),
      isA<MediaViewerImageUnknown>(),
    );
  });
}
