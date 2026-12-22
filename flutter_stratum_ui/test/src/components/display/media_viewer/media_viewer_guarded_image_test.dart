import 'dart:async';
import 'dart:typed_data' show ByteData, Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture, kIsWeb;
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_guarded_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_image_header.dart';
import 'package:flutter_test/flutter_test.dart';

import 'guarded_picture_fixtures.dart';

/// Thrown by a stub decode, so a test can tell a decode that ran from the
/// guard's own refusal.
class _Decoded implements Exception {
  const new();
}

/// A picture that decodes [bytes] through the callback it is given, and is no
/// [MemoryImage].
class _BytesImage extends ImageProvider<_BytesImage> {
  const new(this.bytes);

  final Uint8List bytes;

  @override
  Future<_BytesImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_BytesImage>(this);

  @override
  ImageStreamCompleter loadImage(
    _BytesImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: ui.ImmutableBuffer.fromUint8List(bytes).then(decode),
    scale: 1,
  );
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
    final png = hostilePng(16000, 16000);

    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(png)), decode),
    );

    expect(png.length, lessThan(300));
    expect(calls(), 0);
    expect(outcome, isA<StateError>());
  });

  testWidgets('a header exactly at the budget still decodes', (tester) async {
    final (decode, calls) = countingDecode();
    final png = hostilePng(16384, 4096);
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
    final png = hostilePng(8000, 8000);

    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(png)), decode),
    );

    expect(calls(), 1);
    expect(outcome, isA<_Decoded>());
  });

  testWidgets('a header cut short fails the load', (tester) async {
    final (decode, calls) = countingDecode();
    final bytes = hostilePng(10, 10).sublist(0, 20);

    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(bytes)), decode),
    );

    expect(calls(), 0);
    expect(outcome, isA<StateError>());
  });

  testWidgets(
    'bytes of no known format fail the load when the engine reads them',
    (tester) async {
      final (decode, calls) = countingDecode();
      final bytes = Uint8List.fromList('not a picture'.codeUnits);

      final outcome = await tester.runAsync(
        () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(bytes)), decode),
      );

      expect(calls(), 0);
      expect(outcome, isNotNull);
      expect(outcome, isNot(isA<_Decoded>()));
    },
    skip: kIsWeb,
  );

  testWidgets('on the web, bytes of no known format pass to the decode', (
    tester,
  ) async {
    final (decode, calls) = countingDecode();
    final bytes = Uint8List.fromList('not a picture'.codeUnits);

    final outcome = await tester.runAsync(
      () => _loadOutcome(MediaViewerGuardedImage(MemoryImage(bytes)), decode),
    );

    expect(calls(), 1);
    expect(outcome, isA<_Decoded>());
  }, skip: !kIsWeb);

  testWidgets('a picture that is not a memory picture is read by the engine, '
      'which the web has not', (tester) async {
    final (decode, calls) = countingDecode();

    final outcome = await tester.runAsync(
      () => _loadOutcome(
        MediaViewerGuardedImage(_BytesImage(hostilePng(16000, 16000))),
        decode,
      ),
    );

    expect(calls(), kIsWeb ? 1 : 0);
    expect(outcome, kIsWeb ? isA<_Decoded>() : isA<StateError>());
  });

  test(
    'a header whose sides multiply past 64 bits is still over the budget',
    () {
      expect(
        isRefusedHeader(const MediaViewerImageSize(0xFFFFFFFF, 0xFFFFFFFF)),
        isTrue,
      );
      expect(
        isRefusedHeader(const MediaViewerImageSize(0xFFFFFFFF, 1)),
        isTrue,
      );
      expect(isRefusedHeader(const MediaViewerImageSize(16384, 4096)), isFalse);
    },
  );

  test('the engine reads a header off the web only', () {
    expect(engineReadsHeader(isWeb: false), isTrue);
    expect(engineReadsHeader(isWeb: true), isFalse);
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
