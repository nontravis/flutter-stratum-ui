import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The most bytes a picture may decode to: width x height x 4.
const int kMediaViewerMaxDecodedBytes = 256 * 1024 * 1024;

const int _bytesPerPixel = 4;
const int _pixelBudget = kMediaViewerMaxDecodedBytes ~/ _bytesPerPixel;

/// Refuses to decode a picture whose header declares more than
/// [kMediaViewerMaxDecodedBytes] decoded bytes, and one whose header it
/// cannot read.
///
/// The engine reads the header without allocating the pixels, so a small
/// file that declares a huge picture never reaches the allocation. A refusal
/// ends the load with a [StateError], the error path a picture that fails to
/// decode takes. Wrap the picture innermost, inside any [ResizeImage], so
/// every decode of it is guarded.
@immutable
class MediaViewerGuardedImage
    extends ImageProvider<MediaViewerGuardedImageKey> {
  /// Guards the decode of [inner].
  const new(this.inner);

  /// The provider that fetches and decodes the picture.
  final ImageProvider inner;

  @override
  Future<MediaViewerGuardedImageKey> obtainKey(
    ImageConfiguration configuration,
  ) {
    Completer<MediaViewerGuardedImageKey>? completer;
    SynchronousFuture<MediaViewerGuardedImageKey>? result;
    unawaited(
      inner.obtainKey(configuration).then(
        (innerKey) {
          final key = MediaViewerGuardedImageKey(innerKey);
          if (completer == null) {
            result = SynchronousFuture<MediaViewerGuardedImageKey>(key);
          } else {
            completer.complete(key);
          }
        },
        // A synchronous future never fails, so the completer exists here.
        onError: (Object error, StackTrace stackTrace) =>
            completer!.completeError(error, stackTrace),
      ),
    );
    if (result != null) return result!;
    completer = Completer<MediaViewerGuardedImageKey>();
    return completer.future;
  }

  @override
  ImageStreamCompleter loadImage(
    MediaViewerGuardedImageKey key,
    ImageDecoderCallback decode,
  ) {
    Future<ui.Codec> decodeWithinBudget(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) async {
      try {
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        final pixels = descriptor.width * descriptor.height;
        descriptor.dispose();
        if (pixels > _pixelBudget) {
          throw StateError(
            'The picture declares more than $_pixelBudget pixels, over the '
            '$kMediaViewerMaxDecodedBytes byte decode budget.',
          );
        }
      } on Object {
        buffer.dispose();
        rethrow;
      }
      return decode(buffer, getTargetSize: getTargetSize);
    }

    final completer = inner.loadImage(key.innerKey, decodeWithinBudget);
    if (!kReleaseMode) {
      completer.debugLabel = '${completer.debugLabel} - Guarded';
    }
    completer.addEphemeralErrorListener((exception, stackTrace) {
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
    });
    return completer;
  }

  @override
  bool operator ==(Object other) =>
      other is MediaViewerGuardedImage &&
      other.runtimeType == runtimeType &&
      other.inner == inner;

  @override
  int get hashCode => Object.hash(MediaViewerGuardedImage, inner);
}

/// What the image cache keys a [MediaViewerGuardedImage] by: the inner
/// provider's own key.
@immutable
class MediaViewerGuardedImageKey {
  /// Creates a key over [innerKey].
  const new(this.innerKey);

  /// The key the inner provider gave.
  final Object innerKey;

  @override
  bool operator ==(Object other) =>
      other is MediaViewerGuardedImageKey && other.innerKey == innerKey;

  @override
  int get hashCode => Object.hash(MediaViewerGuardedImageKey, innerKey);
}
