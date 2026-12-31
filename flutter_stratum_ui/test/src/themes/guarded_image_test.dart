import 'dart:async';
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride, kIsWeb;
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/held_image.dart';
import 'package:flutter_stratum_ui/src/themes/picture_header.dart';
import 'package:flutter_test/flutter_test.dart';

import 'guarded_picture_fixtures.dart';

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

/// The decode a real load runs.
Future<ui.Codec> _engineDecode(
  ui.ImmutableBuffer buffer, {
  ui.TargetImageSizeCallback? getTargetSize,
}) => PaintingBinding.instance.instantiateImageCodecWithSize(
  buffer,
  getTargetSize: getTargetSize,
);

/// The width and height of the first frame of [provider].
Future<(int, int)?> _frameSize(WidgetTester tester, ImageProvider provider) =>
    tester.runAsync(() {
      final size = Completer<(int, int)>();
      final stream = provider.resolve(ImageConfiguration.empty);
      late final ImageStreamListener listener;
      listener = ImageStreamListener((info, _) {
        size.complete((info.image.width, info.image.height));
        info.image.dispose();
        stream.removeListener(listener);
      }, onError: size.completeError);
      stream.addListener(listener);
      return size.future;
    });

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
    final bytes = hostilePng(10, 10).sublist(0, 20);

    final outcome = await tester.runAsync(
      () => loadOutcome(GuardedImage(MemoryImage(bytes)), _engineDecode),
    );

    expect(outcome, isNotNull);
  });

  test('an unreadable header is refused only where nothing reads the size '
      'before the decode', () {
    final heic = movingHeic();
    final gif = oddGif();
    bool refuses(
      Uint8List bytes,
      TargetPlatform platform, {
      bool isWeb = false,
    }) => refusesUnreadableHeader(bytes, isWeb: isWeb, platform: platform);

    for (final platform in TargetPlatform.values) {
      expect(refuses(gif, platform, isWeb: true), isTrue, reason: '$platform');
      expect(refuses(heic, platform, isWeb: true), isTrue, reason: '$platform');
      expect(refuses(gif, platform), isFalse, reason: '$platform');
      expect(
        refuses(heic, platform),
        platform == TargetPlatform.android,
        reason: '$platform',
      );
    }
  });

  testWidgets('an unreadable in-memory picture goes on to the engine, but not '
      'a HEIF one on Android', (tester) async {
    Future<int> decodesOf(Uint8List bytes, TargetPlatform platform) async {
      debugDefaultTargetPlatformOverride = platform;
      final (decode, calls) = countingDecode();
      await tester.runAsync(
        () => loadOutcome(GuardedImage(MemoryImage(bytes)), decode),
      );
      debugDefaultTargetPlatformOverride = null;
      return calls();
    }

    expect(await decodesOf(oddGif(), TargetPlatform.android), kIsWeb ? 0 : 1);
    expect(await decodesOf(movingHeic(), TargetPlatform.iOS), kIsWeb ? 0 : 1);
    expect(await decodesOf(movingHeic(), TargetPlatform.android), 0);
  });

  testWidgets(
    'bytes of no known format fail the load when the engine reads them',
    (tester) async {
      final bytes = Uint8List.fromList('not a picture'.codeUnits);

      final outcome = await tester.runAsync(
        () => loadOutcome(GuardedImage(MemoryImage(bytes)), _engineDecode),
      );

      expect(outcome, isNotNull);
    },
    skip: kIsWeb,
  );

  testWidgets('the one decode is told to refuse a size over the budget, and '
      "to keep the picture's own size when nothing asks for another", (
    tester,
  ) async {
    ui.TargetImageSizeCallback? asked;
    Future<ui.Codec> decode(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) async {
      asked = getTargetSize;
      buffer.dispose();
      throw const Decoded();
    }

    // Bytes no engine reads: the guard hands them on with no read of its own.
    final outcome = await tester.runAsync(
      () => loadOutcome(
        GuardedImage(BytesImage(Uint8List.fromList('unread'.codeUnits))),
        decode,
      ),
    );

    expect(outcome, isA<Decoded>());
    if (kIsWeb) {
      expect(asked, isNull);
    } else {
      expect(() => asked!(16000, 16000), throwsStateError);
      final target = asked!(16384, 4096);
      expect((target.width, target.height), (null, null));
    }
  });

  testWidgets('a picture the header read cannot see is refused over the budget '
      'by the decode, resized or not', (tester) async {
    final picture = BytesImage(hostilePng(16000, 16000));
    for (final inner in <ImageProvider>[
      picture,
      ResizeImage(picture, width: 64),
      CoverResizeImage(picture, box: const Size(64, 64), devicePixelRatio: 1),
    ]) {
      final outcome = await tester.runAsync(
        () => loadOutcome(GuardedImage(inner), _engineDecode),
      );

      expect(outcome, isA<StateError>(), reason: '${inner.runtimeType}');
    }
  }, skip: kIsWeb);

  testWidgets('a picture decodes at the size it did before, its own or the one '
      'asked for', (tester) async {
    final png = (await tester.runAsync(() => realPng(40, 30)))!;

    for (final (inner, size) in <(ImageProvider, (int, int))>[
      (BytesImage(png), (40, 30)),
      (ResizeImage(BytesImage(png), width: 20), (20, 15)),
    ]) {
      expect(await _frameSize(tester, GuardedImage(inner)), size);
    }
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

    testWidgets('a multi-frame picture bigger than the box decodes nothing', (
      tester,
    ) async {
      final outcome = await tester.runAsync(
        () => loadOutcome(
          GuardedImage(
            MemoryImage(animatedGif(5000, 5000)),
            maxAnimatedSize: box,
          ),
          _engineDecode,
        ),
      );

      expect(outcome, isA<StateError>());
    });

    testWidgets('an animated picture is measured by its own size, not by the '
        'size it is resized to', (tester) async {
      final outcome = await tester.runAsync(
        () => loadOutcome(
          GuardedImage(
            ResizeImage(BytesImage(animatedGif(2000, 2000)), width: 64),
            maxAnimatedSize: box,
          ),
          _engineDecode,
        ),
      );

      expect(outcome, isA<StateError>());
    }, skip: kIsWeb);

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
          _engineDecode,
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

  test('an in-memory AVIF over the budget, or a HEIC that names the AVIF '
      'brand, is refused before the engine reads it', () async {
    final pictures = {
      'AVIF': plainAvif(16384, 16384),
      'HEIC': plainHeic(16384, 16384, compatible: ['mif1', 'heic', 'avif']),
    };
    for (final MapEntry(:key, :value) in pictures.entries) {
      final (decode, calls) = countingDecode();

      final outcome = await loadOutcome(
        GuardedImage(MemoryImage(value)),
        decode,
      );

      expect(calls(), 0, reason: key);
      expect(outcome, isA<PictureRefusedError>(), reason: key);
    }
  });

  test('an in-memory AVIF within the budget, and an AVIF sequence, reach the '
      'decode on every platform', () async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      for (final avif in [plainAvif(16384, 4096), movingAvif()]) {
        final (decode, calls) = countingDecode();

        await loadOutcome(GuardedImage(MemoryImage(avif)), decode);

        expect(calls(), 1, reason: '$platform');
      }
    }
  });

  test('an AVIF file is refused, and an AVIF memory picture is left to the '
      'engine', () async {
    final avif = plainAvif(64, 32);
    Future<Object?> outcomeOf(ImageProvider inner) =>
        loadOutcome(GuardedImage(inner), countingDecode().$1);

    expect(await outcomeOf(HeldImage(HeldBytes(avif))), isA<StateError>());
    expect(await outcomeOf(MemoryImage(avif)), isA<Decoded>());
  });

  test('guarding a guarded picture gives it back, and a resize goes under its '
      'guard', () {
    final inner = MemoryImage(Uint8List(8));
    final guarded = GuardedImage(inner, maxAnimatedSize: const Size(640, 480));

    expect(GuardedImage.around(inner), GuardedImage(inner));
    expect(GuardedImage.around(guarded), same(guarded));
    final resized = GuardedImage.around(
      guarded,
      resize: (picture) => ResizeImage(picture, width: 64),
    );
    expect(resized.maxAnimatedSize, const Size(640, 480));
    expect((resized.inner as ResizeImage).imageProvider, same(inner));
  });

  test('a resize under the guard does not hide held bytes from the header '
      'read', () async {
    final held = HeldImage(HeldBytes(plainAvif(64, 32)));
    for (final inner in <ImageProvider>[
      ResizeImage(held, width: 64),
      CoverResizeImage(held, box: const Size(64, 64), devicePixelRatio: 1),
    ]) {
      final (decode, calls) = countingDecode();

      final outcome = await loadOutcome(GuardedImage(inner), decode);

      expect(calls(), 0, reason: '${inner.runtimeType}');
      expect(outcome, isA<StateError>(), reason: '${inner.runtimeType}');
    }
  });

  test('with no animated box the guard keys a picture by its own key, so an '
      "app's precache and evict reach it", () async {
    final inner = MemoryImage(Uint8List(8));
    for (final picture in <ImageProvider>[
      inner,
      ResizeImage(inner, width: 64),
    ]) {
      final own = await picture.obtainKey(ImageConfiguration.empty);

      expect(
        await GuardedImage(picture).obtainKey(ImageConfiguration.empty),
        own,
        reason: '${picture.runtimeType}',
      );
      expect(
        await GuardedImage(
          picture,
          maxAnimatedSize: const Size(64, 64),
        ).obtainKey(ImageConfiguration.empty),
        isNot(own),
        reason: '${picture.runtimeType}',
      );
    }
  });

  testWidgets('a guard with a box never takes the entry a guard with none '
      'decoded', (tester) async {
    final bytes = animatedGif(2000, 2000);

    final plain = await _animatedOutcome(tester, bytes, null);
    final boxed = await _animatedOutcome(tester, bytes, const Size(100, 100));

    expect(plain, isNull);
    expect(boxed, isA<StateError>());
  });

  testWidgets(
    'the engine reads the frames of an animated PNG the guard passes',
    (tester) async {
      var frames = 0;
      Future<ui.Codec> decode(
        ui.ImmutableBuffer buffer, {
        ui.TargetImageSizeCallback? getTargetSize,
      }) async {
        final codec = await _engineDecode(buffer, getTargetSize: getTargetSize);
        frames = codec.frameCount;
        codec.dispose();
        throw const Decoded();
      }

      final png = animatedPng(const [wholeCanvas, wholeCanvas]);
      await tester.runAsync(
        () => loadOutcome(GuardedImage(MemoryImage(png)), decode),
      );

      expect(frames, 2);
    },
  );

  test('an animated PNG with a frame outside its canvas is never decoded, in '
      'memory or held', () async {
    final png = animatedPng(const [
      wholeCanvas,
      (width: 12000, height: 10000, x: 0, y: 0),
    ]);
    for (final inner in <ImageProvider>[
      MemoryImage(png),
      HeldImage(HeldBytes(png)),
    ]) {
      final (decode, calls) = countingDecode();

      final outcome = await loadOutcome(GuardedImage(inner), decode);

      expect(png.length, lessThan(300));
      expect(calls(), 0, reason: '${inner.runtimeType}');
      expect(outcome, isA<StateError>(), reason: '${inner.runtimeType}');
    }
  });

  testWidgets('a picture that fails to decode ends in no refusal', (
    tester,
  ) async {
    final outcome = await tester.runAsync(
      () => loadOutcome(
        GuardedImage(BytesImage(Uint8List.fromList('not one'.codeUnits))),
        _engineDecode,
      ),
    );

    expect(outcome, isNot(isA<PictureRefusedError>()));
    expect(outcome, isNotNull);
  });

  testWidgets('every refusal of the guard is told apart from a picture that '
      'fails to decode', (tester) async {
    final huge = hostilePng(16000, 16000);
    for (final guard in [
      GuardedImage(MemoryImage(huge)),
      GuardedImage(BytesImage(huge)),
      GuardedImage(
        MemoryImage(animatedGif(2000, 2000)),
        maxAnimatedSize: const Size(100, 100),
      ),
    ]) {
      if (kIsWeb && guard.inner is BytesImage) continue;

      final outcome = await tester.runAsync(
        () => loadOutcome(guard, _engineDecode),
      );

      expect(
        outcome,
        isA<PictureRefusedError>(),
        reason: '${guard.inner.runtimeType}',
      );
    }
  });

  test('an animated PNG whose frames together pass the budget is never '
      'decoded, in memory or held', () async {
    const frame = (width: 4000, height: 4000, x: 0, y: 0);
    final png = animatedPng(List.filled(13, frame), canvas: frame);
    for (final inner in <ImageProvider>[
      MemoryImage(png),
      HeldImage(HeldBytes(png)),
    ]) {
      final (decode, calls) = countingDecode();

      final outcome = await loadOutcome(GuardedImage(inner), decode);

      expect(calls(), 0, reason: '${inner.runtimeType}');
      expect(outcome, isA<PictureRefusedError>());
    }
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
