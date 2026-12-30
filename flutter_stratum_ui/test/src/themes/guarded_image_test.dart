import 'dart:async';
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture, kIsWeb;
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/held_image.dart';
import 'package:flutter_stratum_ui/src/themes/picture_header.dart';
import 'package:flutter_test/flutter_test.dart';

import 'guarded_picture_fixtures.dart';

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

/// A codec that holds no pictures and counts its disposals.
class _CountingCodec implements ui.Codec {
  new({required this.frameCount});

  @override
  final int frameCount;

  /// How many times [dispose] ran.
  int disposals = 0;

  @override
  int get repetitionCount => 0;

  @override
  Future<ui.FrameInfo> getNextFrame() => throw UnimplementedError();

  @override
  void dispose() => disposals++;
}

/// What a load of [bytes] ended in: its error, or null once a frame arrived;
/// a load that does neither in time ends in a [TimeoutException].
/// A multi-frame picture shows its first frame only on a frame callback, so
/// the test pumps while the engine decodes.
Future<Object?> _animatedOutcome(
  WidgetTester tester,
  Uint8List bytes,
  Size? box,
) async {
  var hasFrame = false;
  Object? error;
  final stream = GuardedImage(
    MemoryImage(bytes),
    maxAnimatedSize: box,
  ).resolve(ImageConfiguration.empty);
  final listener = ImageStreamListener((info, _) {
    info.image.dispose();
    hasFrame = true;
  }, onError: (exception, _) => error = exception);
  stream.addListener(listener);
  for (var turn = 0; turn < 500 && !hasFrame && error == null; turn++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  stream.removeListener(listener);
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  return error ?? (hasFrame ? null : TimeoutException('no frame arrived'));
}

void main() {
  testWidgets('a header over the decoded-size budget decodes nothing', (
    tester,
  ) async {
    final (decode, calls) = countingDecode();
    final png = hostilePng(16000, 16000);

    final outcome = await tester.runAsync(
      () => loadOutcome(GuardedImage(MemoryImage(png)), decode),
    );

    expect(png.length, lessThan(300));
    expect(calls(), 0);
    expect(outcome, isA<StateError>());
  });

  testWidgets('a header exactly at the budget still decodes', (tester) async {
    final (decode, calls) = countingDecode();
    final png = hostilePng(16384, 4096);
    expect(16384 * 4096 * 4, kMaxDecodedPictureBytes);

    final outcome = await tester.runAsync(
      () => loadOutcome(GuardedImage(MemoryImage(png)), decode),
    );

    expect(calls(), 1);
    expect(outcome, isA<Decoded>());
  });

  testWidgets('an 8000 by 8000 header is under the budget and decodes', (
    tester,
  ) async {
    final (decode, calls) = countingDecode();
    final png = hostilePng(8000, 8000);

    final outcome = await tester.runAsync(
      () => loadOutcome(GuardedImage(MemoryImage(png)), decode),
    );

    expect(calls(), 1);
    expect(outcome, isA<Decoded>());
  });

  testWidgets('a header cut short fails the load', (tester) async {
    final (decode, calls) = countingDecode();
    final bytes = hostilePng(10, 10).sublist(0, 20);

    final outcome = await tester.runAsync(
      () => loadOutcome(GuardedImage(MemoryImage(bytes)), decode),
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
        () => loadOutcome(GuardedImage(MemoryImage(bytes)), decode),
      );

      expect(calls(), 0);
      expect(outcome, isNotNull);
      expect(outcome, isNot(isA<Decoded>()));
    },
    skip: kIsWeb,
  );

  testWidgets('a picture that is not a memory picture is read by the engine, '
      'which the web has not', (tester) async {
    final (decode, calls) = countingDecode();

    final outcome = await tester.runAsync(
      () => loadOutcome(
        GuardedImage(_BytesImage(hostilePng(16000, 16000))),
        decode,
      ),
    );

    expect(calls(), kIsWeb ? 1 : 0);
    expect(outcome, kIsWeb ? isA<Decoded>() : isA<StateError>());
  });

  test(
    'a header whose sides multiply past 64 bits is still over the budget',
    () {
      expect(
        isRefusedHeader(const PictureSize(0xFFFFFFFF, 0xFFFFFFFF)),
        isTrue,
      );
      expect(isRefusedHeader(const PictureSize(0xFFFFFFFF, 1)), isTrue);
      expect(isRefusedHeader(const PictureSize(16384, 4096)), isFalse);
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

    final png = (await tester.runAsync(() => realPng(64, 48)))!;
    final outcome = await tester.runAsync(
      () => loadOutcome(GuardedImage(MemoryImage(png)), decode),
    );

    expect(calls, 1);
    expect(outcome, isNull);
  });

  group('with a box for an animated picture', () {
    const box = Size(1200, 900);

    Future<ui.Codec> realDecode(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) => ui.instantiateImageCodecFromBuffer(buffer);

    testWidgets('a multi-frame picture bigger than the box decodes nothing', (
      tester,
    ) async {
      final outcome = await tester.runAsync(
        () => loadOutcome(
          GuardedImage(
            MemoryImage(animatedGif(5000, 5000)),
            maxAnimatedSize: box,
          ),
          realDecode,
        ),
      );

      expect(outcome, isA<StateError>());
    });

    testWidgets('a multi-frame picture one pixel over the box is refused and '
        'one at the box decodes, inside one ladder step', (tester) async {
      final over = await _animatedOutcome(tester, animatedGif(1201, 400), box);
      final under = await _animatedOutcome(tester, animatedGif(1200, 400), box);

      expect(over, isA<StateError>());
      expect(under, isNull);
    });

    testWidgets('a multi-frame picture within the box decodes', (tester) async {
      final outcome = await _animatedOutcome(
        tester,
        animatedGif(600, 400),
        box,
      );

      expect(outcome, isNull);
    });

    testWidgets('a single-frame picture bigger than the box still decodes', (
      tester,
    ) async {
      final png = (await tester.runAsync(() => realPng(2000, 1500)))!;

      final outcome = await tester.runAsync(
        () => loadOutcome(
          GuardedImage(MemoryImage(png), maxAnimatedSize: box),
          realDecode,
        ),
      );

      expect(outcome, isNull);
    });

    testWidgets('a multi-frame picture with no box decodes as before', (
      tester,
    ) async {
      final outcome = await _animatedOutcome(
        tester,
        animatedGif(5000, 5000),
        null,
      );

      expect(outcome, isNull);
    });

    testWidgets('a multi-frame refusal disposes its codec', (tester) async {
      final codec = _CountingCodec(frameCount: 2);
      Future<ui.Codec> decode(
        ui.ImmutableBuffer buffer, {
        ui.TargetImageSizeCallback? getTargetSize,
      }) async {
        buffer.dispose();
        return codec;
      }

      final outcome = await tester.runAsync(
        () => loadOutcome(
          GuardedImage(
            MemoryImage(animatedGif(5000, 5000)),
            maxAnimatedSize: box,
          ),
          decode,
        ),
      );

      expect(outcome, isA<StateError>());
      expect(codec.disposals, 1);
    });

    test(
      'a box within one ladder step is one cache key, another step is not',
      () async {
        final inner = MemoryImage(Uint8List(8));
        final one = GuardedImage(inner, maxAnimatedSize: const Size(1250, 900));
        final same = GuardedImage(inner, maxAnimatedSize: box);
        final other = GuardedImage(
          inner,
          maxAnimatedSize: const Size(1300, 900),
        );

        expect(one, same);
        expect(one.hashCode, same.hashCode);
        expect(
          await one.obtainKey(ImageConfiguration.empty),
          await same.obtainKey(ImageConfiguration.empty),
        );
        expect(one, isNot(other));
        expect(
          await one.obtainKey(ImageConfiguration.empty),
          isNot(await other.obtainKey(ImageConfiguration.empty)),
        );
        expect(one, isNot(GuardedImage(inner)));
      },
    );
  });

  test(
    'a HEIC photo over the budget is refused before the engine reads it',
    () async {
      final bytes = tiledHeic(16384, 16384);
      for (final inner in <ImageProvider>[
        MemoryImage(bytes),
        HeldImage(HeldBytes(bytes)),
      ]) {
        final (decode, calls) = countingDecode();

        final outcome = await loadOutcome(GuardedImage(inner), decode);

        expect(calls(), 0);
        expect(
          outcome,
          isA<StateError>(),
          reason: 'the engine rejects these bytes with another error',
        );
      }
    },
  );

  test('an AVIF file is refused, and an AVIF memory picture is left to the '
      'engine', () async {
    final avif = plainAvif(64, 32);
    Future<Object?> outcomeOf(ImageProvider inner) =>
        loadOutcome(GuardedImage(inner), countingDecode().$1);

    expect(await outcomeOf(HeldImage(HeldBytes(avif))), isA<StateError>());
    // Off the web the engine rejects a picture with no data of its own accord.
    expect(await outcomeOf(MemoryImage(avif)), isNot(isA<StateError>()));
  });

  test('guarding a guarded picture, resized or not, gives it back', () {
    final inner = MemoryImage(Uint8List(8));
    final guarded = GuardedImage(inner, maxAnimatedSize: const Size(640, 480));
    final resized = ResizeImage(guarded, width: 64);

    expect(GuardedImage.around(inner), GuardedImage(inner));
    expect(GuardedImage.around(guarded), same(guarded));
    expect(GuardedImage.around(resized), same(resized));
  });

  test('a resize under the guard does not hide held bytes from the header '
      'read', () async {
    final held = HeldImage(HeldBytes(plainAvif(64, 32)));

    final outcome = await loadOutcome(
      GuardedImage(ResizeImage(held, width: 64)),
      countingDecode().$1,
    );

    expect(
      outcome,
      isA<StateError>(),
      reason: 'the engine rejects these bytes with another error',
    );
  });

  test('two guards over one picture are one cache entry', () async {
    final inner = MemoryImage(Uint8List(8));
    final one = GuardedImage(inner);
    final other = GuardedImage(inner);
    final key = await one.obtainKey(ImageConfiguration.empty);

    expect(one, other);
    expect(one.hashCode, other.hashCode);
    expect(key, await other.obtainKey(ImageConfiguration.empty));
    expect(
      key,
      isNot(
        await GuardedImage(MemoryImage(Uint8List(9)))
            .obtainKey(ImageConfiguration.empty),
      ),
    );
  });

  group('a picture drawn from held bytes', () {
    HeldImage heldImage(Uint8List bytes) => HeldImage(HeldBytes(bytes));

    Future<ui.Codec> decode(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) async {
      buffer.dispose();
      throw const Decoded();
    }

    test('a header over the budget is refused with no decode', () async {
      final outcome = await loadOutcome(
        GuardedImage(heldImage(hostilePng(16000, 16000))),
        decode,
      );

      expect(outcome, isA<StateError>());
    });

    test('a header within the budget reaches the decode', () async {
      final outcome = await loadOutcome(
        GuardedImage(heldImage(hostilePng(64, 48))),
        decode,
      );

      expect(outcome, kIsWeb ? isA<Decoded>() : isNot(isA<StateError>()));
    });

    test(
      'a decode asked for after the bytes are cleared fails to load',
      () async {
        final picture = heldImage(hostilePng(64, 48));
        picture.held.clear();

        final outcome = await loadOutcome(GuardedImage(picture), decode);

        expect(outcome, isA<StateError>());
      },
    );

    test('bytes cleared once a load has started are refused, never decoded '
        'unchecked', () async {
      final picture = heldImage(hostilePng(16000, 16000));
      var decodes = 0;

      final outcome = await loadOutcome(GuardedImage(picture), (
        buffer, {
        getTargetSize,
      }) {
        decodes++;
        return decode(buffer);
      }, onStarted: picture.held.clear);

      expect(decodes, 0);
      expect(outcome, isA<StateError>());
    });

    test('a header cut short is refused by the header read', () async {
      final outcome = await loadOutcome(
        GuardedImage(heldImage(hostilePng(10, 10).sublist(0, 20))),
        decode,
      );

      expect(outcome, isA<StateError>());
    });

    test('bytes of no known format are refused, never decoded', () async {
      final (decode, calls) = countingDecode();

      final outcome = await loadOutcome(
        GuardedImage(heldImage(Uint8List.fromList('not a picture'.codeUnits))),
        decode,
      );

      expect(calls(), 0);
      expect(outcome, isA<StateError>());
    });

    test('the header of a file is read once, however often it loads', () async {
      final bytes = hostilePng(16000, 16000);
      final picture = heldImage(bytes);
      await loadOutcome(GuardedImage(picture), decode);

      // A second read would see the small size and pass it on.
      bytes.setAll(0, hostilePng(64, 48));
      final outcome = await loadOutcome(GuardedImage(picture), decode);

      expect(outcome, isA<StateError>());
    });

    test('its cache key is the holder, never the bytes', () async {
      final bytes = Uint8List(8);
      final one = heldImage(bytes);

      expect(one, HeldImage(one.held));
      expect(one, isNot(heldImage(bytes)));
    });
  });
}
