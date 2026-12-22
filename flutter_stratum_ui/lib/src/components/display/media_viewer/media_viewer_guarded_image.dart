import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_image_header.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';

/// The most bytes a picture may decode to: width x height x 4.
const int kMediaViewerMaxDecodedBytes = 256 * 1024 * 1024;

const int _bytesPerPixel = 4;
const int _pixelBudget = kMediaViewerMaxDecodedBytes ~/ _bytesPerPixel;

/// Whether the engine's header read gives a size: not on the web, where an
/// image descriptor holds only the bytes.
///
/// On the web a picture is guarded only when [MediaViewerGuardedImage.inner]
/// is a [MemoryImage] or a [MediaViewerHeldImage] whose header
/// [readMediaViewerImageHeader] reads; any other picture decodes as it would
/// unguarded.
bool engineReadsHeader({required bool isWeb}) => !isWeb;

/// Whether a picture of [header] decodes over the budget or cannot be
/// read, so the guard refuses it. An unknown format is not refused here; the
/// guard itself refuses it for a [MediaViewerHeldImage].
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
/// of a [MemoryImage] or a [MediaViewerHeldImage], then, off the web, by the
/// engine, which stays the authority. The Dart read comes first since some
/// platforms decode a HEIF or AVIF picture in full to read its header. Held
/// bytes of a format the Dart reader does not know are refused; a
/// [MemoryImage] of one goes on to the engine. A refusal ends the load with a
/// [StateError], the error path a picture that fails to decode takes.
///
/// With a [maxAnimatedSize], a picture of more than one frame whose header
/// is wider or taller than it is refused too, since a shrunk decode of it
/// still holds every frame. The header size is the one the Dart reader gave,
/// else the engine's; with neither, as for a picture of another provider on
/// the web, the animated rule is skipped. Wrap the picture innermost,
/// inside any [ResizeImage], so every decode of it is guarded. A provider
/// that builds its codec without the `decode` callback it is given is not
/// guarded.
@immutable
class MediaViewerGuardedImage
    extends ImageProvider<MediaViewerGuardedImageKey> {
  /// Guards the decode of [inner].
  const new(this.inner, {this.maxAnimatedSize});

  /// The provider that fetches and decodes the picture.
  final ImageProvider inner;

  /// The widest and tallest, in device pixels, a picture of more than one
  /// frame may be; null leaves such a picture unrestricted.
  final Size? maxAnimatedSize;

  /// The box as a ladder step per side, so a window drag one pixel at a
  /// time keeps one cache entry; a load still compares the exact box.
  Size? get _boxStep {
    final box = maxAnimatedSize;
    if (box == null) return null;
    return Size(
      CoverResizeImage.stepAtLeast(box.width).toDouble(),
      CoverResizeImage.stepAtLeast(box.height).toDouble(),
    );
  }

  @override
  Future<MediaViewerGuardedImageKey> obtainKey(
    ImageConfiguration configuration,
  ) {
    Completer<MediaViewerGuardedImageKey>? completer;
    SynchronousFuture<MediaViewerGuardedImageKey>? result;
    unawaited(
      inner.obtainKey(configuration).then(
        (innerKey) {
          final key = MediaViewerGuardedImageKey(innerKey, _boxStep);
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
      MediaViewerImageSize? size;
      try {
        size = _refuseOverBudget();
        if (engineReadsHeader(isWeb: kIsWeb)) {
          final descriptor = await ui.ImageDescriptor.encoded(buffer);
          final pixels = descriptor.width * descriptor.height;
          size ??= MediaViewerImageSize(descriptor.width, descriptor.height);
          descriptor.dispose();
          if (pixels > _pixelBudget) throw _overBudget();
        }
      } on Object {
        buffer.dispose();
        rethrow;
      }
      final codec = await decode(buffer, getTargetSize: getTargetSize);
      final box = maxAnimatedSize;
      if (box != null &&
          size != null &&
          codec.frameCount > 1 &&
          (size.width > box.width || size.height > box.height)) {
        codec.dispose();
        throw _overAnimatedBox();
      }
      return codec;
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

  /// Throws when the bytes of [inner] show a header the guard refuses, else
  /// returns the size they declare, if any.
  MediaViewerImageSize? _refuseOverBudget() {
    final bytes = switch (inner) {
      MemoryImage(:final bytes) => bytes,
      // Bytes let go since the load began must not reach the decode unread.
      MediaViewerHeldImage(:final held) =>
        held.bytes ??
            (throw StateError('The bytes of the picture were let go.')),
      _ => null,
    };
    if (bytes == null) return null;
    final header = readMediaViewerImageHeader(bytes);
    final isUnknownFile =
        inner is MediaViewerHeldImage && header is MediaViewerImageUnknown;
    if (isUnknownFile || isRefusedHeader(header)) throw _overBudget();
    return header is MediaViewerImageSize ? header : null;
  }

  static StateError _overAnimatedBox() => StateError(
    'The picture has more than one frame and its header is bigger than the '
    'zoom range needs.',
  );

  static StateError _overBudget() => StateError(
    'The picture declares more than $_pixelBudget pixels, over the '
    '$kMediaViewerMaxDecodedBytes byte decode budget, or its header cannot '
    'be read.',
  );

  @override
  bool operator ==(Object other) =>
      other is MediaViewerGuardedImage &&
      other.runtimeType == runtimeType &&
      other.inner == inner &&
      other._boxStep == _boxStep;

  @override
  int get hashCode => Object.hash(MediaViewerGuardedImage, inner, _boxStep);
}

/// What the image cache keys a [MediaViewerGuardedImage] by: the inner
/// provider's own key and its animated box as ladder steps.
@immutable
class MediaViewerGuardedImageKey {
  /// Creates a key over [innerKey].
  const new(this.innerKey, this.boxStep);

  /// The key the inner provider gave.
  final Object innerKey;

  /// The animated box of the guard, as a ladder step per side.
  final Size? boxStep;

  @override
  bool operator ==(Object other) =>
      other is MediaViewerGuardedImageKey &&
      other.innerKey == innerKey &&
      other.boxStep == boxStep;

  @override
  int get hashCode =>
      Object.hash(MediaViewerGuardedImageKey, innerKey, boxStep);
}
