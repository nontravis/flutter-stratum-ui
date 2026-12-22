import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_image_header.dart';

/// The most bytes a picture may decode to: width x height x 4.
const int kMediaViewerMaxDecodedBytes = 256 * 1024 * 1024;

const int _bytesPerPixel = 4;
const int _pixelBudget = kMediaViewerMaxDecodedBytes ~/ _bytesPerPixel;

/// Whether the engine's header read gives a size: not on the web, where an
/// image descriptor holds only the bytes.
///
/// On the web a picture is guarded only when [MediaViewerGuardedImage.inner]
/// is a [MemoryImage] whose header [readMediaViewerImageHeader] reads; any
/// other picture decodes as it would unguarded.
bool engineReadsHeader({required bool isWeb}) => !isWeb;

/// Whether a picture of [header] decodes over the budget or cannot be
/// read, so the guard refuses it. An unknown format is never refused here.
bool isRefusedHeader(MediaViewerImageHeader header) => switch (header) {
  // A side over the budget alone settles it before the product can overflow.
  MediaViewerImageSize(:final width, :final height) =>
    width > _pixelBudget ||
        height > _pixelBudget ||
        width * height > _pixelBudget,
  MediaViewerImageUnreadable() => true,
  MediaViewerImageUnknown() => false,
};

/// Refuses to decode a picture whose header declares more than
/// [kMediaViewerMaxDecodedBytes] decoded bytes, and one whose header it
/// cannot read.
///
/// The header is read before any pixel is allocated: in Dart from the bytes
/// of a [MemoryImage], then, off the web, by the engine, which stays the
/// authority. A small file that declares a huge picture never reaches the
/// allocation. A refusal ends the load with a [StateError], the error path a
/// picture that fails to decode takes. Wrap the picture innermost, inside any
/// [ResizeImage], so every decode of it is guarded. A provider that builds
/// its codec without the `decode` callback it is given is not guarded.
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
        _refuseOverBudget();
        if (engineReadsHeader(isWeb: kIsWeb)) {
          final descriptor = await ui.ImageDescriptor.encoded(buffer);
          final pixels = descriptor.width * descriptor.height;
          descriptor.dispose();
          if (pixels > _pixelBudget) throw _overBudget();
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

  /// Throws when the bytes of [inner] show a header the guard refuses.
  void _refuseOverBudget() {
    final inner = this.inner;
    if (inner is! MemoryImage) return;
    if (isRefusedHeader(readMediaViewerImageHeader(inner.bytes))) {
      throw _overBudget();
    }
  }

  static StateError _overBudget() => StateError(
    'The picture declares more than $_pixelBudget pixels, over the '
    '$kMediaViewerMaxDecodedBytes byte decode budget, or its header cannot '
    'be read.',
  );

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
