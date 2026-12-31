import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A provider that changes only the size [inner] decodes at, so what the bytes
/// of [inner] declare holds for it too.
abstract interface class DecodeSizeImage {
  /// The provider whose picture this one resizes.
  ImageProvider get inner;
}

/// Decodes [inner]'s picture at the size that covers a box, never at the
/// file's full size.
///
/// The decode scales both sides of the picture by the larger of the two
/// ratios of the box to the picture, in device pixels, so the picture still
/// covers the box on both sides when it is drawn cropped to cover. It never
/// scales a picture up.
///
/// Each side of the box rounds up on its own ladder, which starts at 64
/// device pixels and grows by 1.125 a step, rounded up to a whole pixel. A
/// box resized inside one step on both sides keeps its provider and its
/// cache key, so it loads nothing again. The decode is never smaller than the
/// box. Each of its sides is at most 1.125 times the side of the exact cover
/// decode plus that rounding, so 1 / 64 more at worst, about 1.14 times; a
/// box side under 64 device pixels decodes for 64.
///
/// A box with an empty side asks for the first step, and one over 16384
/// device pixels a side for the step at that size. A box with an infinite or
/// not-a-number side throws an [ArgumentError] from `obtainKey`, `==`, and
/// `hashCode`: wrap no box that has no size.
@immutable
class CoverResizeImage extends ImageProvider<CoverResizeImageKey>
    implements DecodeSizeImage {
  /// Wraps [inner] for a picture drawn in [box] logical pixels at
  /// [devicePixelRatio].
  const new(this.inner, {required this.box, required this.devicePixelRatio});

  /// The provider that fetches and decodes the picture.
  @override
  final ImageProvider inner;

  /// The laid-out size the picture covers, in logical pixels.
  final Size box;

  /// Device pixels per logical pixel.
  final double devicePixelRatio;

  static const _ladderStart = 64;
  static const _ladderFactor = 1.125;

  /// The largest side, in device pixels, any engine decodes; a larger box
  /// asks for the step at it.
  static const _ladderCap = 16384.0;

  /// The first ladder step at or above [px], or at the cap for a larger
  /// [px].
  ///
  /// Throws an [ArgumentError] for a [px] that is infinite or not a number:
  /// no step covers it, and a loop toward it would never end.
  static int stepAtLeast(double px) {
    if (!px.isFinite) throw ArgumentError.value(px, 'px', 'is not finite');
    final target = math.min(px, _ladderCap);
    var step = _ladderStart;
    while (step < target) {
      step = (step * _ladderFactor).ceil();
    }
    return step;
  }

  /// The ladder step of the box width, in device pixels.
  int get widthPx => stepAtLeast(box.width * devicePixelRatio);

  /// The ladder step of the box height, in device pixels.
  int get heightPx => stepAtLeast(box.height * devicePixelRatio);

  @override
  Future<CoverResizeImageKey> obtainKey(ImageConfiguration configuration) {
    final keyWidthPx = widthPx;
    final keyHeightPx = heightPx;
    Completer<CoverResizeImageKey>? completer;
    SynchronousFuture<CoverResizeImageKey>? result;
    unawaited(
      inner.obtainKey(configuration).then(
        (innerKey) {
          final key = CoverResizeImageKey(innerKey, keyWidthPx, keyHeightPx);
          if (completer == null) {
            result = SynchronousFuture<CoverResizeImageKey>(key);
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
    completer = Completer<CoverResizeImageKey>();
    return completer.future;
  }

  @override
  ImageStreamCompleter loadImage(
    CoverResizeImageKey key,
    ImageDecoderCallback decode,
  ) {
    Future<ui.Codec> decodeCovering(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) {
      assert(
        getTargetSize == null,
        'CoverResizeImage cannot be composed with another ImageProvider that '
        'applies getTargetSize.',
      );
      return decode(
        buffer,
        getTargetSize: (intrinsicWidth, intrinsicHeight) {
          final scale = math.min(
            1.0,
            math.max(
              key.widthPx / intrinsicWidth,
              key.heightPx / intrinsicHeight,
            ),
          );
          return ui.TargetImageSize(
            width: math.max(1, (intrinsicWidth * scale).ceil()),
            height: math.max(1, (intrinsicHeight * scale).ceil()),
          );
        },
      );
    }

    final completer = inner.loadImage(key.innerKey, decodeCovering);
    if (!kReleaseMode) {
      completer.debugLabel =
          '${completer.debugLabel} - Covering(${key.widthPx}×${key.heightPx})';
    }
    completer.addEphemeralErrorListener((exception, stackTrace) {
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
    });
    return completer;
  }

  @override
  bool operator ==(Object other) =>
      other is CoverResizeImage &&
      other.runtimeType == runtimeType &&
      other.inner == inner &&
      other.widthPx == widthPx &&
      other.heightPx == heightPx;

  @override
  int get hashCode => Object.hash(inner, widthPx, heightPx);
}

/// What the image cache keys a [CoverResizeImage] by: the inner provider's
/// own key and the box in device pixels.
@immutable
class CoverResizeImageKey {
  /// Creates a key over [innerKey] and a box of [widthPx] by [heightPx].
  const new(this.innerKey, this.widthPx, this.heightPx);

  /// The key the inner provider gave.
  final Object innerKey;

  /// The box width in device pixels, a ladder step.
  final int widthPx;

  /// The box height in device pixels, a ladder step.
  final int heightPx;

  @override
  bool operator ==(Object other) =>
      other is CoverResizeImageKey &&
      other.innerKey == innerKey &&
      other.widthPx == widthPx &&
      other.heightPx == heightPx;

  @override
  int get hashCode => Object.hash(innerKey, widthPx, heightPx);
}
