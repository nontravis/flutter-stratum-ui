import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';

/// How many times a side of the box a decoded side may be, which every shape a
/// thumbnail draws stays within.
const int _longestSide = 2;

/// Decodes [inner] to cover [box], with neither side longer than twice the
/// box's, so a picture long as a ribbon decodes softer instead of whole.
///
/// It never scales a picture up. A decoder may ignore the size for a picture of
/// more than one frame.
@immutable
class MediaViewerStripImage extends ImageProvider<MediaViewerStripImageKey>
    implements DecodeSizeImage {
  /// Decodes [inner] for a thumbnail of [box] device pixels.
  const new(this.inner, {required this.box});

  @override
  final ImageProvider inner;
  final Size box;

  @override
  Future<MediaViewerStripImageKey> obtainKey(
    ImageConfiguration configuration,
  ) => inner
      .obtainKey(configuration)
      .then((innerKey) => MediaViewerStripImageKey(innerKey, box));

  @override
  ImageStreamCompleter loadImage(
    MediaViewerStripImageKey key,
    ImageDecoderCallback decode,
  ) {
    return inner.loadImage(
      key.innerKey,
      (buffer, {getTargetSize}) => decode(buffer, getTargetSize: _targetOf),
    )..addEphemeralErrorListener(
      (_, _) => scheduleMicrotask(
        () => PaintingBinding.instance.imageCache.evict(key),
      ),
    );
  }

  ui.TargetImageSize _targetOf(int width, int height) {
    final across = box.width.ceil() / width;
    final down = box.height.ceil() / height;
    final scale = [
      1.0,
      math.max(across, down),
      across * _longestSide,
      down * _longestSide,
    ].reduce(math.min);
    return ui.TargetImageSize(
      width: math.max(1, (width * scale).round()),
      height: math.max(1, (height * scale).round()),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MediaViewerStripImage &&
      other.inner == inner &&
      other.box == box;

  @override
  int get hashCode => Object.hash(MediaViewerStripImage, inner, box);
}

/// What the image cache keys a [MediaViewerStripImage] by.
@immutable
class MediaViewerStripImageKey {
  /// Creates a key over the inner provider's own.
  const new(this.innerKey, this.box);

  final Object innerKey;
  final Size box;

  @override
  bool operator ==(Object other) =>
      other is MediaViewerStripImageKey &&
      other.innerKey == innerKey &&
      other.box == box;

  @override
  int get hashCode => Object.hash(MediaViewerStripImageKey, innerKey, box);
}
