import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';

/// How a sample picture arrives in a Playground, so the loading look and the
/// ThumbHash preview have a moment to show.
enum SampleLoad {
  /// The picture shows at once, so no loading look ever shows.
  instant,

  /// The picture shows after [slowDelay].
  slow,

  /// The picture never arrives.
  never,

  /// The load fails at once.
  fails;

  /// How long a [slow] picture takes.
  static const slowDelay = Duration(seconds: 3);
}

/// Hands the open Playground one [LoadingPicture] for each choice of picture
/// and [SampleLoad], so a rebuild, a resize, or a theme switch keeps the load
/// in flight, and a new choice starts a new load.
///
/// The catalog shows one Playground at a time, so the Image and Video pages
/// share [sampleLoads].
class SampleLoadTracker {
  LoadingPicture? _current;

  /// [picture] as it arrives under [load]; a null or instant picture comes
  /// back as it is.
  ImageProvider? apply(SampleLoad load, ImageProvider? picture) {
    if (picture == null || load == SampleLoad.instant) {
      reset();
      return picture;
    }
    final current = _current;
    if (current != null && current.picture == picture && current.load == load) {
      return current;
    }
    reset();
    return _current = LoadingPicture(picture, load);
  }

  /// Forgets the load in flight, so the next choice starts a new one, and
  /// evicts its picture from the image cache: a [SampleLoad.never] picture
  /// would stay pending there for the rest of the process.
  void reset() {
    final current = _current;
    if (current != null) imageCache.evict(current);
    _current = null;
  }
}

/// The tracker of the open Playground.
final sampleLoads = SampleLoadTracker();

/// A picture whose arrival [load] changes: it delays, withholds, or fails the
/// load of [picture].
///
/// The wait of a [SampleLoad.slow] picture starts at its first load and is
/// shared by every later load of the same provider, so the picture decoding
/// again at another size, as a resize or a screen density change makes it,
/// does not wait again.
class LoadingPicture extends ImageProvider<LoadingPicture> {
  LoadingPicture(this.picture, this.load);

  final ImageProvider<Object> picture;
  final SampleLoad load;

  late final Future<void> _wait = Future<void>.delayed(SampleLoad.slowDelay);

  @override
  Future<LoadingPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<LoadingPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    LoadingPicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(switch (load) {
    SampleLoad.instant => _firstImage(decode),
    SampleLoad.slow => _wait.then((_) => _firstImage(decode)),
    SampleLoad.never => Completer<ImageInfo>().future,
    SampleLoad.fails => Future<ImageInfo>.error(
      StateError('The sample picture failed to load'),
    ),
  });

  /// The first frame [picture] loads, a copy this provider owns, under the
  /// size guard, which cannot see the bytes through this provider.
  Future<ImageInfo> _firstImage(ImageDecoderCallback decode) async {
    final source = GuardedImage.around(picture);
    final key = await source.obtainKey(ImageConfiguration.empty);
    final completer = source.loadImage(key, decode);
    final first = Completer<ImageInfo>();
    final listener = ImageStreamListener(
      (info, _) {
        if (!first.isCompleted) first.complete(info.clone());
      },
      onError: (error, stack) {
        if (!first.isCompleted) first.completeError(error, stack);
      },
    );
    completer.addListener(listener);
    try {
      return await first.future;
    } finally {
      completer.removeListener(listener);
    }
  }
}
