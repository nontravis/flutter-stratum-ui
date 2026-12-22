import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The bytes of one load of a file, which [clear] lets go of.
///
/// A picture decoded from them is keyed by this holder, so no cache key keeps
/// the bytes after the clear.
class MediaViewerHeldBytes {
  /// Holds [bytes].
  new(Uint8List bytes) : _bytes = bytes;

  Uint8List? _bytes;

  /// The bytes, or null after [clear].
  Uint8List? get bytes => _bytes;

  /// Lets go of the bytes.
  void clear() => _bytes = null;
}

/// Draws the picture in [held]; two providers over one holder are one cache
/// entry.
///
/// A decode asked for after the holder is cleared fails with a [StateError].
@immutable
class MediaViewerHeldImage extends ImageProvider<MediaViewerHeldImage> {
  /// Draws from [held].
  const new(this.held);

  /// The holder of the encoded picture.
  final MediaViewerHeldBytes held;

  @override
  Future<MediaViewerHeldImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<MediaViewerHeldImage>(this);

  @override
  ImageStreamCompleter loadImage(
    MediaViewerHeldImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _load(decode),
    scale: 1,
    debugLabel: 'MediaViewerHeldImage(${describeIdentity(held)})',
  );

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final bytes = held.bytes;
    if (bytes == null) {
      throw StateError('The bytes of the picture were let go.');
    }
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is MediaViewerHeldImage && identical(other.held, held);

  @override
  int get hashCode => identityHashCode(held);
}
