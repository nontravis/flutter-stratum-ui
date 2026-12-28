import 'dart:async';
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_guarded_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_image_header.dart';
import 'package:flutter_test/flutter_test.dart';

import 'guarded_picture_fixtures.dart';

/// A codec whose frames never arrive until [frame] completes, and which
/// counts its disposals.
class _FakeCodec implements ui.Codec {
  new({this.frameCount = 2});

  @override
  final int frameCount;

  @override
  int get repetitionCount => -1;

  final frame = Completer<ui.FrameInfo>();

  int disposals = 0;

  @override
  Future<ui.FrameInfo> getNextFrame() => frame.future;

  @override
  void dispose() => disposals++;
}

void main() {
  late MediaViewerHeldBytes held;

  setUp(() => held = MediaViewerHeldBytes(Uint8List(8)));

  test('clearing the holder drops the header with the bytes', () {
    final picture = MediaViewerHeldBytes(hostilePng(64, 48));
    expect(picture.header, isA<MediaViewerImageSize>());

    picture.clear();

    expect(picture.header, isNull);
  });

  group('the codecs made from held bytes', () {
    test('clearing the holder disposes an animated codec', () {
      final codec = _FakeCodec();
      final owned = held.own(codec);

      held.clear();

      expect(codec.disposals, 1);
      expect(held.liveCodecs, 0);
      expect(owned.frameCount, 2);
      expect(owned.repetitionCount, -1);
    });

    test('a second dispose does nothing', () {
      final codec = _FakeCodec();
      final owned = held.own(codec);

      held.clear();
      owned.dispose();

      expect(codec.disposals, 1);
    });

    test('a codec its stream disposed is not disposed again by a clear', () {
      final codec = _FakeCodec();
      held.own(codec).dispose();

      held.clear();

      expect(codec.disposals, 1);
    });

    test('a frame asked for after the clear fails', () async {
      final owned = held.own(_FakeCodec());
      held.clear();

      await expectLater(owned.getNextFrame(), throwsStateError);
    });

    test('a frame in flight when the holder clears ends quietly', () async {
      final codec = _FakeCodec();
      final owned = held.own(codec);
      var ended = false;
      owned
          .getNextFrame()
          .then((_) => ended = true, onError: (_) => ended = true)
          .ignore();

      held.clear();
      codec.frame.completeError(StateError('disposed'));
      await pumpEventQueue();

      expect(ended, isFalse);
    });

    test('a codec that arrives after the clear is disposed at once', () {
      final codec = _FakeCodec();
      held
        ..clear()
        ..own(codec);

      expect(codec.disposals, 1);
      expect(held.liveCodecs, 0);
    });

    test('a still picture codec is left to its stream', () {
      final codec = _FakeCodec(frameCount: 1);

      expect(held.own(codec), same(codec));
      expect(held.liveCodecs, 0);
    });
  });

  testWidgets('a still picture still decoding when its holder clears never '
      'reaches the image cache', (tester) async {
    final png = await tester.runAsync(() async {
      final picture = await createTestImage(width: 64, height: 48);
      final data = await picture.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    });
    final holder = MediaViewerHeldBytes(png!);
    final image = ResizeImage(MediaViewerHeldImage(holder), width: 8);
    final key = await image.obtainKey(ImageConfiguration.empty);
    final cache = PaintingBinding.instance.imageCache;
    final stream = image.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (info, _) => info.dispose(),
      onError: (_, _) {},
    );
    stream.addListener(listener);
    expect(cache.containsKey(key), isTrue);

    holder.clear();
    // The decode ends off the test's clock.
    for (var i = 0; i < 500 && cache.containsKey(key); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }

    expect(cache.containsKey(key), isFalse);
    expect(tester.takeException(), isNull);
    stream.removeListener(listener);
  });

  testWidgets('an animated picture drawn while its holder clears ends in a '
      'load error, never an unhandled one', (tester) async {
    final gif = animatedGif(40, 30, loops: true);
    final holder = MediaViewerHeldBytes(gif);
    final errors = <Object>[];
    var frames = 0;
    final stream = MediaViewerGuardedImage(MediaViewerHeldImage(holder))
        .resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener((info, _) {
      info.image.dispose();
      frames++;
    }, onError: (error, _) => errors.add(error));
    stream.addListener(listener);
    Future<void> tick() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    // A browser decoder takes longer than the engine to reach a second frame.
    for (var i = 0; i < 500 && frames < 2; i++) {
      await tick();
    }
    expect(frames, greaterThan(1));
    expect(holder.liveCodecs, 1);

    holder.clear();
    final before = frames;
    for (var i = 0; i < 5; i++) {
      await tick();
    }

    expect(tester.takeException(), isNull);
    expect(errors, everyElement(isA<StateError>()));
    expect(frames - before, lessThan(2));
    stream.removeListener(listener);
  });
}
