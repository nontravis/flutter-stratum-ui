import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A picture that shows at once, from a decoded [image].
class ReadyPicture extends ImageProvider<ReadyPicture> {
  const new(this.image);

  final ui.Image image;

  @override
  Future<ReadyPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<ReadyPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    ReadyPicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    SynchronousFuture<ImageInfo>(ImageInfo(image: image.clone())),
  );
}

/// A picture that stays in flight until the test completes it.
class PendingPicture extends ImageProvider<PendingPicture> {
  new();

  final Completer<ImageInfo> _completer = Completer<ImageInfo>();

  /// Ends the load with [image].
  void arrive(ui.Image image) => _completer.complete(ImageInfo(image: image));

  /// Ends the load with an error.
  void fail() => _completer.completeError(StateError('no picture'));

  @override
  Future<PendingPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<PendingPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    PendingPicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    // Each load disposes what it holds, and one picture can be loaded twice.
    _completer.future.then((info) => ImageInfo(image: info.image.clone())),
  );
}

/// A picture whose load fails.
class BrokenPicture extends ImageProvider<BrokenPicture> {
  const new();

  @override
  Future<BrokenPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<BrokenPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    BrokenPicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.error(StateError('no picture')),
  );
}

/// A decoded picture of [width] by [height] pixels.
Future<ui.Image> pictureOf(
  WidgetTester tester, {
  int width = 4,
  int height = 4,
}) async => (await tester.runAsync(
  () => createTestImage(width: width, height: height, cache: false),
))!;

/// A distinct picture whose fetch and decode take [latency], counting each
/// call of `loadImage` in [loads], one fetch plus one decode in a real
/// provider.
class SlowPicture extends ImageProvider<SlowPicture> {
  new(this.image, {this.latency = const Duration(milliseconds: 40)});

  final ui.Image image;
  final Duration latency;

  /// The calls of `loadImage` by every [SlowPicture] since the last reset.
  static int loads = 0;

  @override
  Future<SlowPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<SlowPicture>(this);

  @override
  ImageStreamCompleter loadImage(SlowPicture key, ImageDecoderCallback decode) {
    loads++;
    return OneFrameImageStreamCompleter(
      Future<ImageInfo>.delayed(latency, () => ImageInfo(image: image.clone())),
    );
  }
}

/// A picture whose key cannot be made.
class BrokenKeyPicture extends ImageProvider<BrokenKeyPicture> {
  const new();

  @override
  Future<BrokenKeyPicture> obtainKey(ImageConfiguration configuration) =>
      Future<BrokenKeyPicture>.error(StateError('no key'));

  @override
  ImageStreamCompleter loadImage(
    BrokenKeyPicture key,
    ImageDecoderCallback decode,
  ) => throw StateError('unreachable');
}

/// A picture whose provider throws when asked for its key, before it gives a
/// future.
class ThrowingKeyPicture extends ImageProvider<ThrowingKeyPicture> {
  const new();

  @override
  Future<ThrowingKeyPicture> obtainKey(ImageConfiguration configuration) =>
      throw StateError('no key');

  @override
  ImageStreamCompleter loadImage(
    ThrowingKeyPicture key,
    ImageDecoderCallback decode,
  ) => throw StateError('unreachable');
}
