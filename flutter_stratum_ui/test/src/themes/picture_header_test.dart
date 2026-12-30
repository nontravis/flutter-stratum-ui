import 'dart:typed_data' show ByteData, Endian, Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_stratum_ui/src/themes/picture_header.dart';
import 'package:flutter_test/flutter_test.dart';

import 'guarded_picture_fixtures.dart';

/// The declared size of [bytes], or null when the header is not a size.
({int width, int height})? sizeOf(Uint8List bytes) => switch (readPictureHeader(
  bytes,
)) {
  PictureSize(:final width, :final height) => (width: width, height: height),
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

/// A decodable 8 by 8 gray JPEG, so the engine accepts the bytes built on it.
const List<int> _grayJpeg = [
  0xff,
  0xd8,
  0xff,
  0xe0,
  0x0,
  0x10,
  0x4a,
  0x46,
  0x49,
  0x46,
  0x0,
  0x1,
  0x1,
  0x0,
  0x0,
  0x1,
  0x0,
  0x1,
  0x0,
  0x0,
  0xff,
  0xdb,
  0x0,
  0x43,
  0x0,
  0x10,
  0xb,
  0xc,
  0xe,
  0xc,
  0xa,
  0x10,
  0xe,
  0xd,
  0xe,
  0x12,
  0x11,
  0x10,
  0x13,
  0x18,
  0x28,
  0x1a,
  0x18,
  0x16,
  0x16,
  0x18,
  0x31,
  0x23,
  0x25,
  0x1d,
  0x28,
  0x3a,
  0x33,
  0x3d,
  0x3c,
  0x39,
  0x33,
  0x38,
  0x37,
  0x40,
  0x48,
  0x5c,
  0x4e,
  0x40,
  0x44,
  0x57,
  0x45,
  0x37,
  0x38,
  0x50,
  0x6d,
  0x51,
  0x57,
  0x5f,
  0x62,
  0x67,
  0x68,
  0x67,
  0x3e,
  0x4d,
  0x71,
  0x79,
  0x70,
  0x64,
  0x78,
  0x5c,
  0x65,
  0x67,
  0x63,
  0xff,
  0xc0,
  0x0,
  0xb,
  0x8,
  0x0,
  0x8,
  0x0,
  0x8,
  0x1,
  0x1,
  0x11,
  0x0,
  0xff,
  0xc4,
  0x0,
  0x1f,
  0x0,
  0x0,
  0x1,
  0x5,
  0x1,
  0x1,
  0x1,
  0x1,
  0x1,
  0x1,
  0x0,
  0x0,
  0x0,
  0x0,
  0x0,
  0x0,
  0x0,
  0x0,
  0x1,
  0x2,
  0x3,
  0x4,
  0x5,
  0x6,
  0x7,
  0x8,
  0x9,
  0xa,
  0xb,
  0xff,
  0xc4,
  0x0,
  0xb5,
  0x10,
  0x0,
  0x2,
  0x1,
  0x3,
  0x3,
  0x2,
  0x4,
  0x3,
  0x5,
  0x5,
  0x4,
  0x4,
  0x0,
  0x0,
  0x1,
  0x7d,
  0x1,
  0x2,
  0x3,
  0x0,
  0x4,
  0x11,
  0x5,
  0x12,
  0x21,
  0x31,
  0x41,
  0x6,
  0x13,
  0x51,
  0x61,
  0x7,
  0x22,
  0x71,
  0x14,
  0x32,
  0x81,
  0x91,
  0xa1,
  0x8,
  0x23,
  0x42,
  0xb1,
  0xc1,
  0x15,
  0x52,
  0xd1,
  0xf0,
  0x24,
  0x33,
  0x62,
  0x72,
  0x82,
  0x9,
  0xa,
  0x16,
  0x17,
  0x18,
  0x19,
  0x1a,
  0x25,
  0x26,
  0x27,
  0x28,
  0x29,
  0x2a,
  0x34,
  0x35,
  0x36,
  0x37,
  0x38,
  0x39,
  0x3a,
  0x43,
  0x44,
  0x45,
  0x46,
  0x47,
  0x48,
  0x49,
  0x4a,
  0x53,
  0x54,
  0x55,
  0x56,
  0x57,
  0x58,
  0x59,
  0x5a,
  0x63,
  0x64,
  0x65,
  0x66,
  0x67,
  0x68,
  0x69,
  0x6a,
  0x73,
  0x74,
  0x75,
  0x76,
  0x77,
  0x78,
  0x79,
  0x7a,
  0x83,
  0x84,
  0x85,
  0x86,
  0x87,
  0x88,
  0x89,
  0x8a,
  0x92,
  0x93,
  0x94,
  0x95,
  0x96,
  0x97,
  0x98,
  0x99,
  0x9a,
  0xa2,
  0xa3,
  0xa4,
  0xa5,
  0xa6,
  0xa7,
  0xa8,
  0xa9,
  0xaa,
  0xb2,
  0xb3,
  0xb4,
  0xb5,
  0xb6,
  0xb7,
  0xb8,
  0xb9,
  0xba,
  0xc2,
  0xc3,
  0xc4,
  0xc5,
  0xc6,
  0xc7,
  0xc8,
  0xc9,
  0xca,
  0xd2,
  0xd3,
  0xd4,
  0xd5,
  0xd6,
  0xd7,
  0xd8,
  0xd9,
  0xda,
  0xe1,
  0xe2,
  0xe3,
  0xe4,
  0xe5,
  0xe6,
  0xe7,
  0xe8,
  0xe9,
  0xea,
  0xf1,
  0xf2,
  0xf3,
  0xf4,
  0xf5,
  0xf6,
  0xf7,
  0xf8,
  0xf9,
  0xfa,
  0xff,
  0xda,
  0x0,
  0x8,
  0x1,
  0x1,
  0x0,
  0x0,
  0x3f,
  0x0,
  0x2b,
  0xff,
  0xd9,
];

/// [_grayJpeg] with its frame header set to [width] by [height], [afterSoi]
/// bytes after its start, [afterApp0] after its first segment, and
/// [afterFrame] after its frame header.
Uint8List _realJpeg({
  required int width,
  required int height,
  List<int> afterSoi = const [],
  List<int> afterApp0 = const [],
  List<int> afterFrame = const [],
}) {
  const app0End = 20;
  const frameLength = 13;
  var frame = 0;
  while (!(_grayJpeg[frame] == 0xFF && _grayJpeg[frame + 1] == 0xC0)) {
    frame++;
  }
  return Uint8List.fromList([
    ..._grayJpeg.sublist(0, 2),
    ...afterSoi,
    ..._grayJpeg.sublist(2, app0End),
    ...afterApp0,
    ..._grayJpeg.sublist(app0End, frame + 5),
    height >> 8, height & 0xFF, width >> 8, width & 0xFF, //
    ..._grayJpeg.sublist(frame + 9, frame + frameLength),
    ...afterFrame,
    ..._grayJpeg.sublist(frame + frameLength),
  ]);
}

List<int> _le16(int value) => [value & 0xFF, value >> 8];

/// A GIF with a [screenWidth] by [screenHeight] logical screen, then [body].
Uint8List _gif(int screenWidth, int screenHeight, List<int> body) =>
    Uint8List.fromList([
      ...'GIF89a'.codeUnits,
      ..._le16(screenWidth),
      ..._le16(screenHeight),
      0, 0, 0, // no color table, background, aspect
      ...body,
    ]);

/// An image descriptor of [width] by [height] at [left], [top].
List<int> _frame(int width, int height, {int left = 0, int top = 0}) => [
  0x2C,
  ..._le16(left),
  ..._le16(top),
  ..._le16(width),
  ..._le16(height),
  0,
];

/// A graphic control extension whose data block is [blockLength] bytes.
List<int> _graphicControl(int blockLength) => [
  0x21,
  0xF9,
  blockLength,
  ...List.filled(blockLength, 0),
  0,
];

/// A loop count application extension whose data block is [blockLength]
/// bytes.
List<int> _loopCount(int blockLength, {String identifier = 'NETSCAPE2.0'}) => [
  0x21,
  0xFF,
  11,
  ...identifier.codeUnits,
  blockLength,
  ...List.filled(blockLength, 1),
  0,
];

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

/// A file whose `udta` holds an item table that runs on into the `free` box
/// after it, where a 16384 by 16384 size box lies, ahead of a 64 by 48 still.
Uint8List _overrunningItemTable() {
  const hex =
      '000000186674797068656963000000006d696631686569630000006f75647461'
      '0000000e7069746d0000000000010000002369696e6600000000000100000015'
      '696e6665020000000001000068766331000000001e696c6f6300000000440000'
      '01000100000001000000000000001000000048697072700000002c6970636f00'
      '00001061626364000000306672656500000014697370650000000000004000'
      '000040000000001469706d61000000000000000100010102000000406d657461'
      '0000000000000034697072700000001c6970636f000000146973706500000000'
      '00000040000000300000001069706d610000000000000000';
  return Uint8List.fromList([
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);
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
          readPictureHeader(png.sublist(0, length)),
          isA<PictureUnreadable>(),
        );
      }
    });

    test('whose first chunk is not a header is unreadable', () {
      final png = hostilePng(10, 10);
      png[12] = 0x58;
      expect(readPictureHeader(png), isA<PictureUnreadable>());
    });
  });

  group('an animated PNG', () {
    const huge = (width: 12000, height: 10000, x: 0, y: 0);

    test('whose frames all fit its canvas declares the canvas', () {
      for (final hidesDefault in [false, true]) {
        final png = animatedPng(const [
          wholeCanvas,
          (width: 1, height: 1, x: 63, y: 47),
        ], hidesDefault: hidesDefault);

        expect(sizeOf(png), (width: 64, height: 48), reason: '$hidesDefault');
      }
    });

    test('with a frame bigger than its canvas or outside it is refused', () {
      const outside = [
        huge,
        (width: 65, height: 48, x: 0, y: 0),
        (width: 64, height: 49, x: 0, y: 0),
        (width: 64, height: 48, x: 1, y: 0),
        (width: 64, height: 48, x: 0, y: 1),
        (width: 1, height: 1, x: 0xFFFFFFFF, y: 0),
      ];
      for (final frame in outside) {
        for (final png in [
          animatedPng([wholeCanvas, frame]),
          animatedPng([frame]),
          animatedPng([frame], hidesDefault: true),
        ]) {
          expect(
            readPictureHeader(png),
            isA<PictureRejected>(),
            reason: '$frame',
          );
        }
      }
    });

    test('with such a frame before its animation chunk is refused', () {
      final png = animatedPng(const [wholeCanvas]);
      // After the signature and the header chunk.
      const headerEnd = 33;

      final bytes = Uint8List.fromList([
        ...png.sublist(0, headerEnd),
        ...pngFrameChunk(huge),
        ...png.sublist(headerEnd),
      ]);

      expect(readPictureHeader(bytes), isA<PictureRejected>());
    });

    test(
      'cut inside a chunk, or with a frame chunk too short, is unreadable',
      () {
        final png = animatedPng(const [wholeCanvas, wholeCanvas]);
        const endChunkLength = 12;
        final cut = png.sublist(0, png.length - endChunkLength - 4);
        final short = animatedPng(const [wholeCanvas]);
        // The length field of the frame chunk, which follows the header and the
        // animation chunk.
        ByteData.sublistView(short).setUint32(53, 8);

        expect(readPictureHeader(cut), isA<PictureUnreadable>());
        expect(readPictureHeader(short), isA<PictureUnreadable>());
      },
    );

    // A quarter of the decode budget a frame.
    const quarter = (width: 4096, height: 4096, x: 0, y: 0);

    test('whose frames together fill the decode budget declares its '
        'canvas', () {
      final png = animatedPng(List.filled(4, quarter), canvas: quarter);

      expect(sizeOf(png), (width: 4096, height: 4096));
    });

    test('whose frames together pass the decode budget is refused, though '
        'each is within it', () {
      for (final hidesDefault in [false, true]) {
        final png = animatedPng(
          [...List.filled(4, quarter), (width: 1, height: 1, x: 0, y: 0)],
          canvas: quarter,
          hidesDefault: hidesDefault,
        );

        expect(png.length, lessThan(1000));
        expect(
          readPictureHeader(png),
          isA<PictureRejected>(),
          reason: '$hidesDefault',
        );
      }
    });

    test('is walked no further than the frame that passes the budget', () {
      final png = animatedPng(List.filled(5, quarter), canvas: quarter);
      const endChunkLength = 12;

      // A chunk that runs past the bytes would make the walk unreadable.
      final bytes = Uint8List.fromList([
        ...png.sublist(0, png.length - endChunkLength),
        ...List.filled(40, 0xFF),
      ]);

      expect(readPictureHeader(bytes), isA<PictureRejected>());
    });

    test('with frames whose area overflows 64 bits is refused', () {
      const vast = (width: 0xFFFFFFFF, height: 0xFFFFFFFF, x: 0, y: 0);

      final png = animatedPng([vast, vast], canvas: vast);

      expect(readPictureHeader(png), isA<PictureRejected>());
    });

    test('is walked no further than its end chunk', () {
      final png = animatedPng(const [wholeCanvas]);

      final bytes = Uint8List.fromList([...png, ...List.filled(40, 0xFF)]);

      expect(sizeOf(bytes), (width: 64, height: 48));
    });

    test('that is a still picture is walked no further than its data', () {
      final png = hostilePng(64, 48);
      const endChunkLength = 12;

      final bytes = Uint8List.fromList([
        ...png.sublist(0, png.length - endChunkLength),
        ...pngFrameChunk(huge),
        ...List.filled(40, 0xFF),
      ]);

      expect(sizeOf(bytes), (width: 64, height: 48));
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

    test('is read past stuffed bytes that hide its real frame header', () {
      final fakeFrame = [
        0xFF,
        0xC0,
        0,
        17,
        8,
        0,
        1,
        0,
        1,
        3,
        1,
        0x22,
        0,
        2,
        0x11,
        1,
        3,
        0x11,
        1,
      ];
      final bytes = Uint8List.fromList([
        ..._jpeg(width: 16000, height: 16000, before: [0xFF, 0, 0, 0x19]),
        0xFF, 0xE1, 0, 0x15, ...fakeFrame, // APP1 holding a fake frame
        0xFF, 0xDA, 0, 2,
      ]);
      expect(sizeOf(bytes), (width: 16000, height: 16000));
    });

    test('is read past padding between segments', () {
      final app0 = [0xFF, 0xE0, 0, 4, 0, 0, 0, 0];
      expect(sizeOf(_jpeg(width: 640, height: 480, before: app0)), (
        width: 640,
        height: 480,
      ));
    });

    test('with a segment shorter than its length field is unreadable', () {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE1, 0, 1, 0, 0]);
      expect(readPictureHeader(bytes), isA<PictureUnreadable>());
    });

    test('that ends before a frame header is unreadable', () {
      final bytes = _jpeg(width: 64, height: 48);
      for (final length in [2, 3, 6, 10]) {
        expect(
          readPictureHeader(bytes.sublist(0, length)),
          isA<PictureUnreadable>(),
        );
      }
    });

    test('whose scan starts before a frame header is unreadable', () {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xDA, 0, 2, 0, 0]);
      expect(readPictureHeader(bytes), isA<PictureUnreadable>());
    });
  });

  group('a GIF', () {
    test('declares its size in its logical screen and first frame', () {
      expect(sizeOf(_gif(300, 200, _frame(300, 200))), (
        width: 300,
        height: 200,
      ));
    });

    test('grows the canvas when its first frame lies past the screen', () {
      expect(sizeOf(_gif(1, 1, _frame(16, 16, left: 65000, top: 65000))), (
        width: 65016,
        height: 65016,
      ));
    });

    test('with an empty screen reads its first frame', () {
      expect(sizeOf(_gif(0, 0, _frame(16000, 9000))), (
        width: 16000,
        height: 9000,
      ));
    });

    test('is read past a color table and an extension', () {
      final gif = Uint8List.fromList([
        ...'GIF89a'.codeUnits,
        ..._le16(2),
        ..._le16(2),
        0x80, 0, 0, // a 2 color table follows
        1, 2, 3, 4, 5, 6,
        0x21, 0xF9, 4, 0, 0, 0, 0, 0, // graphic control extension
        ..._frame(2, 2, left: 100),
      ]);
      expect(sizeOf(gif), (width: 102, height: 2));
    });

    test('is read past a graphic control block and a loop count', () {
      final body = [..._graphicControl(4), ..._loopCount(3), ..._frame(9, 7)];
      expect(sizeOf(_gif(2, 2, body)), (width: 9, height: 7));
    });

    test('whose graphic control block is not 4 bytes is unreadable', () {
      for (final blockLength in [0, 1, 3, 5]) {
        final body = [..._graphicControl(blockLength), ..._frame(2, 2)];
        expect(
          readPictureHeader(_gif(2, 2, body)),
          isA<PictureUnreadable>(),
          reason: 'a $blockLength byte graphic control block',
        );
      }
    });

    test('whose loop count block is 1 or 2 bytes is unreadable', () {
      for (final identifier in ['NETSCAPE2.0', 'ANIMEXTS1.0']) {
        for (final blockLength in [1, 2]) {
          final body = [
            ..._loopCount(blockLength, identifier: identifier),
            ..._frame(2, 2),
          ];
          expect(
            readPictureHeader(_gif(2, 2, body)),
            isA<PictureUnreadable>(),
            reason: 'a $blockLength byte $identifier block',
          );
        }
      }
    });

    test('whose short graphic control block hides its real first frame is '
        'unreadable', () {
      final body = [
        0x21, 0xF9, 3, 0, 0, 0, 0, // a 3 byte graphic control block
        ..._frame(1, 1),
        0, 0x02, 0, 0x3B,
        ...List.filled(32, 0),
        ..._frame(16000, 16000), 0x02, 0x02, 0x44, 0x01, 0, 0x3B,
      ];
      final gif = _gif(1, 1, body);
      expect(gif, hasLength(82));
      expect(readPictureHeader(gif), isA<PictureUnreadable>());
    });

    test('cut short before its first frame is unreadable', () {
      for (final body in [
        <int>[],
        [0x21, 0xF9, 4, 0],
        [0x3B],
        _frame(2, 2).sublist(0, 9),
      ]) {
        expect(readPictureHeader(_gif(3, 2, body)), isA<PictureUnreadable>());
      }
    });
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
      expect(readPictureHeader(webp.sublist(0, 26)), isA<PictureUnreadable>());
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
        readPictureHeader(
          _bmp(headerSize: 40, width: 2, height: 2).sublist(0, 24),
        ),
        isA<PictureUnreadable>(),
      );
    });
  });

  group('a HEIF file', () {
    final Matcher isUnreadable = isA<PictureUnreadable>();

    /// The box that lists [boxes] of a file's pictures.
    List<int> meta(List<int> boxes) => isoFullBox('meta', boxes);

    /// [picture] with [boxes] after its own.
    Uint8List followedBy(Uint8List picture, List<int> boxes) =>
        Uint8List.fromList([...picture, ...boxes]);

    /// A video sample entry of 65535 by 65535 pixels.
    final hugeEntry = isoBox('hvc1', [
      ...List.filled(24, 0),
      0xFF, 0xFF, 0xFF, 0xFF, //
      ...List.filled(50, 0),
    ]);

    test('from a phone reads the size of its tile grid', () {
      expect(sizeOf(tiledHeic(4032, 3024)), (width: 4032, height: 3024));
    });

    test('of one untiled picture reads its size', () {
      expect(sizeOf(plainHeic(4032, 3024)), (width: 4032, height: 3024));
    });

    test('with a motion clip and a trailer after it reads the size of its '
        'still', () {
      final clip = [...isoBox('ftyp', 'mp42'.codeUnits), ...hugeEntry];
      final photo = followedBy(tiledHeic(4032, 3024), [
        ...isoBox('mpvd', clip),
        ...isoBox('sefd', 'SEFT'.codeUnits),
      ]);
      expect(sizeOf(photo), (width: 4032, height: 3024));
    });

    test('is known by a compatible brand', () {
      final boxes = meta(isoProperties(isoSizeBox(30, 20)));
      expect(
        sizeOf(isoFile(boxes, brand: 'isom', compatible: ['mp41', 'msf1'])),
        (width: 30, height: 20),
      );
      expect(
        readPictureHeader(isoFile(boxes, brand: 'isom', compatible: ['mp41'])),
        isA<PictureUnknown>(),
      );
    });

    test('with an AVIF brand or an AV1 picture reads its size as an AVIF', () {
      final boxes = meta(isoProperties(isoSizeBox(64, 32)));
      final files = {
        'an AVIF still': plainAvif(64, 32),
        'a HEIC picture under a compatible AVIF brand': plainHeic(
          64,
          32,
          compatible: ['mif1', 'heic', 'avif'],
        ),
        'a still under a sequence brand': isoFile(
          boxes,
          compatible: ['mif1', 'avis'],
        ),
        'an AV1 picture under a HEIF brand': plainHeic(
          64,
          32,
          itemType: 'av01',
        ),
        'a tiled AVIF': tiledHeic(64, 32, gridWidth: 64, brand: 'avif'),
      };
      for (final MapEntry(:key, :value) in files.entries) {
        final size = switch (readPictureHeader(value)) {
          PictureAvif(:final size) => (size.width, size.height),
          _ => null,
        };
        final tile = key == 'a tiled AVIF' ? (512, 512) : (64, 32);
        expect(size, tile, reason: key);
      }
    });

    test('with an AVIF brand in a layout the reader does not read is of no '
        'known format', () {
      final files = {
        'a sequence': movingAvif(),
        'an AVIF with no size': isoFile(meta([]), brand: 'avif'),
        'an AVIF cut short': plainAvif(64, 32).sublist(0, 60),
        'an AV1 grid with no location under a HEIF brand': isoFile(
          meta([
            ...isoItemInfos([isoItemInfo(1, 'av01'), isoItemInfo(2, 'grid')]),
            ...isoProperties(isoSizeBox(64, 48)),
          ]),
        ),
      };
      for (final MapEntry(:key, :value) in files.entries) {
        expect(readPictureHeader(value), isA<PictureUnknown>(), reason: key);
      }
    });

    test('reads the largest width and height any size box declares', () {
      final sizes = [...isoSizeBox(10, 9000), ...isoSizeBox(16000, 20)];
      expect(sizeOf(isoFile(meta(isoProperties(sizes)))), (
        width: 16000,
        height: 9000,
      ));
    });

    test('reads a grid that declares more than its size box', () {
      final files = {
        'in the header boxes': tiledHeic(
          640,
          480,
          gridWidth: 16000,
          gridHeight: 9000,
        ),
        'in the media data': tiledHeic(
          640,
          480,
          gridWidth: 16000,
          gridHeight: 9000,
          isGridInFile: true,
        ),
        'in 32 bits': tiledHeic(
          640,
          480,
          gridWidth: 16000,
          gridHeight: 9000,
          hasWideGrid: true,
        ),
        'as an overlay': tiledHeic(
          640,
          480,
          gridWidth: 16000,
          gridHeight: 9000,
          derivedType: 'iovl',
        ),
      };
      for (final MapEntry(:key, :value) in files.entries) {
        expect(sizeOf(value), (width: 16000, height: 9000), reason: key);
      }
    });

    test('whose grid data lies past the end is unreadable', () {
      final heic = tiledHeic(640, 480);
      // The grid's location is the last 8 bytes before the media data.
      final location = heic.length - 40 - 8;
      heic[location] = 0x7F;
      expect(readPictureHeader(heic), isUnreadable);
    });

    test('is read through a 64 bit length and a length to the end', () {
      final body = [0, 0, 0, 0, ...isoProperties(isoSizeBox(30, 20))];
      final long = [
        0, 0, 0, 1, ...'meta'.codeUnits, //
        0, 0, 0, 0, 0, 0, 0, 16 + body.length, ...body,
      ];
      final toEnd = [0, 0, 0, 0, ...'meta'.codeUnits, ...body];
      expect(sizeOf(isoFile(long)), (width: 30, height: 20));
      expect(sizeOf(isoFile(toEnd)), (width: 30, height: 20));
    });

    test('with no size is unreadable', () {
      expect(readPictureHeader(isoFile([])), isUnreadable);
      expect(readPictureHeader(isoFile(meta([]))), isUnreadable);
      expect(
        readPictureHeader(isoFile(meta(isoProperties(isoSizeBox(0, 20))))),
        isUnreadable,
      );
    });

    test('cut short inside its header boxes is unreadable', () {
      final heic = plainHeic(30, 20);
      const mediaDataLength = 24;
      for (var length = 8; length < heic.length - mediaDataLength; length++) {
        expect(
          readPictureHeader(heic.sublist(0, length)),
          isUnreadable,
          reason: 'cut at $length',
        );
      }
      expect(readPictureHeader(heic.sublist(0, heic.length - 1)), isUnreadable);
    });

    test('with stray bytes too few for a box after the last one reads its '
        'size', () {
      for (final count in [1, 7]) {
        expect(sizeOf(followedBy(plainHeic(30, 20), List.filled(count, 0))), (
          width: 30,
          height: 20,
        ), reason: '$count bytes');
      }
      final insideParent = meta([
        ...isoProperties(isoSizeBox(30, 20)),
        0, 0, 0, 0, //
      ]);
      expect(readPictureHeader(isoFile(insideParent)), isUnreadable);
    });

    test('with a box length that does not fit is unreadable', () {
      final size = isoSizeBox(30, 20);
      List<int> withLength(List<int> length) => [...length, ...size.sublist(4)];
      final hidden = isoSizeBox(16000, 16000);
      final properties = {
        'too short': withLength([0, 0, 0, 7]),
        'past its parent': withLength([0, 0, 0, 60]),
        'to the end inside a parent': [
          ...size, 0, 0, 0, 0, ...'free'.codeUnits, ...hidden, //
        ],
        'a 64 bit length below its own header': [
          0, 0, 0, 1, ...'ispe'.codeUnits, 0, 0, 0, 0, 0, 0, 0, 15, //
          ...size.sublist(8),
        ],
        'a 64 bit length past any file': [
          0, 0, 0, 1, ...'ispe'.codeUnits, //
          0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, ...size.sublist(8),
        ],
        'a size box with no room for a size': [
          ...size,
          ...isoFullBox('ispe', [0, 0, 0, 1]),
        ],
      };
      for (final MapEntry(:key, :value) in properties.entries) {
        expect(
          readPictureHeader(isoFile(meta(isoProperties(value)))),
          isUnreadable,
          reason: key,
        );
      }
    });

    test('outside the one plain layout is unreadable', () {
      final properties = isoProperties(isoSizeBox(64, 48));
      final still = meta(properties);
      final hidden = isoProperties(isoSizeBox(16000, 16000));
      List<int> track(List<int> boxes) => isoBox('moov', isoBox('trak', boxes));
      final files = {
        'an item table that runs out of its box': _overrunningItemTable(),
        'an item table outside the header boxes': [
          ...still,
          ...isoBox('udta', hidden),
        ],
        'a track': [...still, ...track(hugeEntry)],
        'a sample entry in user data': [
          ...still,
          ...track(isoBox('udta', hugeEntry)),
        ],
        'a sample entry inside a sound entry': [
          ...still,
          ...track(
            isoFullBox('stsd', [
              0, 0, 0, 1, //
              ...isoBox('mp4a', isoBox('wave', hugeEntry)),
            ]),
          ),
        ],
        'a second meta': [...still, ...still],
        'a second iprp': meta([...properties, ...properties]),
        'a second ipco': meta(
          isoBox('iprp', [...isoBox('ipco', []), ...isoBox('ipco', [])]),
        ),
        'an unknown box in iprp': meta(
          isoBox('iprp', [
            ...isoBox('ipco', isoSizeBox(64, 48)),
            ...isoBox('wave', hugeEntry),
          ]),
        ),
        'an unknown box in meta': meta([
          ...properties,
          ...isoBox('udta', hidden),
        ]),
        'a dinf with more than its dref': meta([
          ...properties,
          ...isoBox('dinf', hugeEntry),
        ]),
        'a reference that runs out of its box': meta([
          ...properties,
          ...isoFullBox('iref', [0, 0, 0, 60, ...'dimg'.codeUnits]),
        ]),
        'a group that runs out of its box': meta([
          ...properties,
          ...isoBox('grpl', [0, 0, 0, 60, ...'altr'.codeUnits]),
        ]),
        'a property that scales a picture': meta(
          isoProperties([
            ...isoSizeBox(64, 48),
            ...isoFullBox('iscl', [0, 200, 0, 1, 0, 200, 0, 1]),
          ]),
        ),
        'a meta with flags': isoFullBox('meta', version: 1, properties),
      };
      for (final MapEntry(:key, :value) in files.entries) {
        final bytes = value is Uint8List ? value : isoFile(value);
        expect(readPictureHeader(bytes), isUnreadable, reason: key);
      }
    });

    test('with an item that may hold a size of its own is unreadable', () {
      List<int> withItems(List<List<int>> infos) =>
          meta([...isoItemInfos(infos), ...isoProperties(isoSizeBox(64, 48))]);
      final tables = {
        'an item of another codec': withItems([isoItemInfo(1, 'jpeg')]),
        'an item of another codec after an AV1 one': withItems([
          isoItemInfo(1, 'av01'),
          isoItemInfo(2, 'jpeg'),
        ]),
        'an item of no named type': withItems([
          isoFullBox('infe', [0, 1, 0, 0, 0]),
        ]),
        'a box that is no item': withItems([isoBox('wave', hugeEntry)]),
        'a grid with no location': withItems([isoItemInfo(1, 'grid')]),
      };
      for (final MapEntry(:key, :value) in tables.entries) {
        expect(readPictureHeader(isoFile(value)), isUnreadable, reason: key);
      }
    });

    test('is not searched where no decoder opens a box', () {
      final hidden = isoProperties(isoSizeBox(16000, 16000));
      final still = meta([
        ...isoItemInfos([
          for (final type in ['hvc1', 'iden', 'tmap', 'Exif', 'mime', 'uri '])
            isoItemInfo(1, type),
        ]),
        ...isoBox('idat', hidden),
        ...isoBox('grpl', isoFullBox('altr', hidden)),
        ...isoProperties(isoSizeBox(30, 20)),
      ]);
      for (final type in ['mdat', 'free', 'skip', 'uuid', 'mpvd', 'sefd']) {
        expect(sizeOf(isoFile([...isoBox(type, hidden), ...still])), (
          width: 30,
          height: 20,
        ), reason: type);
      }
    });

    test('with a brand list longer than any writer makes is unreadable', () {
      final boxes = meta(isoProperties(isoSizeBox(30, 20)));
      expect(
        readPictureHeader(
          isoFile(boxes, compatible: List.filled(1100, 'mif1')),
        ),
        isUnreadable,
      );
    });

    test('of more boxes than any photo has is unreadable', () {
      const maxBoxes = 16384;
      final still = meta(isoProperties(isoSizeBox(30, 20)));
      const stillBoxes = 6; // ftyp, meta, iprp, ipco, ispe, ipma
      Uint8List withFree(int count) => isoFile([
        for (var i = 0; i < count; i++) ...isoBox('free', const []),
        ...still,
      ]);

      expect(sizeOf(withFree(maxBoxes - stillBoxes)), (width: 30, height: 20));
      expect(
        readPictureHeader(withFree(maxBoxes - stillBoxes + 1)),
        isUnreadable,
      );
    });
  });

  test('bytes of no known format are unknown, and empty bytes too', () {
    expect(
      readPictureHeader(Uint8List.fromList('not a picture'.codeUnits)),
      isA<PictureUnknown>(),
    );
    expect(readPictureHeader(Uint8List(0)), isA<PictureUnknown>());
  });

  group('the reader agrees with the engine', () {
    const fakeFrame = [
      0xFF,
      0xC0,
      0,
      17,
      8,
      0,
      1,
      0,
      1,
      3,
      1,
      0x22,
      0,
      2,
      0x11,
      1,
      3,
      0x11,
      1, //
    ];
    final cases = <String, Uint8List>{
      'a JPEG': _realJpeg(width: 640, height: 480),
      'a JPEG with an EXIF segment': _realJpeg(
        width: 640,
        height: 480,
        afterApp0: [0xFF, 0xE1, 0, 8, ...'Exif'.codeUnits, 0, 0],
      ),
      'a JPEG with padding between segments': _realJpeg(
        width: 640,
        height: 480,
        afterApp0: [0, 0],
      ),
      'a JPEG with stuffed bytes before the real frame': _realJpeg(
        width: 16000,
        height: 16000,
        afterSoi: [0xFF, 0, 0, 0x19],
        afterFrame: [0xFF, 0xE1, 0, 0x15, ...fakeFrame],
      ),
      'a GIF': _gif(300, 200, _frame(300, 200)),
      'a GIF whose first frame lies past the screen': _gif(
        1,
        1,
        _frame(16, 16, left: 65000, top: 65000),
      ),
      'a GIF with an empty screen': _gif(0, 0, _frame(40, 30)),
      'a GIF with a color table': Uint8List.fromList([
        ...'GIF89a'.codeUnits,
        ..._le16(2),
        ..._le16(2),
        0x80, 0, 0, 1, 2, 3, 4, 5, 6, //
        ..._frame(2, 2, left: 100),
      ]),
      'an animated GIF': _gif(2, 2, [
        ..._graphicControl(4),
        ..._loopCount(3),
        ..._frame(9, 7),
      ]),
      'a GIF whose first frame has no width, far to the right': _gif(
        4,
        4,
        _frame(0, 5, left: 60000),
      ),
    };
    for (final entry in cases.entries) {
      testWidgets('on ${entry.key}', (tester) async {
        final engine = await tester.runAsync(() async {
          try {
            final buffer = await ui.ImmutableBuffer.fromUint8List(entry.value);
            final descriptor = await ui.ImageDescriptor.encoded(buffer);
            final size = (width: descriptor.width, height: descriptor.height);
            descriptor.dispose();
            buffer.dispose();
            return size;
          } on Object {
            return null;
          }
        });

        expect(engine, isNotNull, reason: 'the engine rejects the bytes');
        expect(sizeOf(entry.value), engine);
      }, skip: kIsWeb);
    }
  });
}
