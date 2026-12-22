import 'dart:async';
import 'dart:typed_data' show ByteData, Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_guarded_image.dart';
import 'package:flutter_test/flutter_test.dart';

/// Thrown by a stub decode, so a test can tell a decode that ran from the
/// guard's own refusal.
class _Decoded implements Exception {
  const new();
}

/// What a load ended in: its error, or null when a picture arrived.
Future<Object?> _loadOutcome(
  ImageProvider provider,
  ImageDecoderCallback decode,
) async {
  final key = await provider.obtainKey(ImageConfiguration.empty);
  final done = Completer<Object?>();
  // ignore: invalid_use_of_protected_member, the stub decode needs loadImage.
  final stream = provider.loadImage(key, decode);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      info.image.dispose();
      if (!done.isCompleted) done.complete(null);
    },
    onError: (error, _) {
      if (!done.isCompleted) done.complete(error);
    },
  );
  stream.addListener(listener);
  final outcome = await done.future;
  stream.removeListener(listener);
  return outcome;
}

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

/// A PNG whose header declares [width] by [height] pixels and whose data is a
/// few bytes of one scanline, never the full picture.
Uint8List _hostilePng(int width, int height) => Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
  ..._chunk('IHDR', [..._be32(width), ..._be32(height), 8, 6, 0, 0, 0]),
  ..._chunk('IDAT', _scanlineData),
  ..._chunk('IEND', const []),
]);

/// A real PNG of [width] by [height] pixels.
Future<Uint8List> _realPng(int width, int height) async {
  final image = await createTestImage(
    width: width,
    height: height,
    cache: false,
  );
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return Uint8List.sublistView(data ?? ByteData(0));
}

void main() {
  /// A decode that counts its calls and ends in [_Decoded] after it frees the
  /// buffer it was given, as a real decode does.
  (ImageDecoderCallback, int Function()) countingDecode() {
    var calls = 0;
    Future<ui.Codec> decode(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) {
      calls++;
      buffer.dispose();
      throw const _Decoded();
    }

    return (decode, () => calls);
  }

  testWidgets('a header over the decoded-size budget decodes nothing', (
    tester,
  ) async {
    final (decode, calls) = countingDecode();
    final png = _hostilePng(16000, 16000);

    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(png)), decode),
    );

    expect(png.length, lessThan(300));
    expect(calls(), 0);
    expect(outcome, isA<StateError>());
  });

  testWidgets('a header exactly at the budget still decodes', (tester) async {
    final (decode, calls) = countingDecode();
    final png = _hostilePng(16384, 4096);
    expect(16384 * 4096 * 4, kMediaViewerMaxDecodedBytes);

    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(png)), decode),
    );

    expect(calls(), 1);
    expect(outcome, isA<_Decoded>());
  });

  testWidgets('an 8000 by 8000 header is under the budget and decodes', (
    tester,
  ) async {
    final (decode, calls) = countingDecode();
    final png = _hostilePng(8000, 8000);

    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(png)), decode),
    );

    expect(calls(), 1);
    expect(outcome, isA<_Decoded>());
  });

  testWidgets('a header that cannot be read fails the load', (tester) async {
    final (decode, calls) = countingDecode();
    final bytes = Uint8List.fromList('not a picture'.codeUnits);

    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(bytes)), decode),
    );

    expect(calls(), 0);
    expect(outcome, isNotNull);
    expect(outcome, isNot(isA<_Decoded>()));
  });

  testWidgets('a picture within the budget decodes as before', (tester) async {
    var calls = 0;
    Future<ui.Codec> decode(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) {
      calls++;
      return ui.instantiateImageCodecFromBuffer(buffer);
    }

    final png = (await tester.runAsync(() => _realPng(64, 48)))!;
    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(png)), decode),
    );

    expect(calls, 1);
    expect(outcome, isNull);
  });

  test('two guards over one picture are one cache entry', () async {
    final inner = MemoryImage(Uint8List(8));
    final one = MediaViewerGuardedImage(inner);
    final other = MediaViewerGuardedImage(inner);
    final key = await one.obtainKey(ImageConfiguration.empty);

    expect(one, other);
    expect(one.hashCode, other.hashCode);
    expect(key, await other.obtainKey(ImageConfiguration.empty));
    expect(
      key,
      isNot(
        await MediaViewerGuardedImage(MemoryImage(Uint8List(9)))
            .obtainKey(ImageConfiguration.empty),
      ),
    );
  });
}
