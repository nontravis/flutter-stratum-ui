import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_image_header.dart';

/// The bytes of one load of a file, with the animated codecs and the image
/// cache entries made from them, which [clear] lets go of.
///
/// A picture decoded from them is keyed by this holder, so no cache key keeps
/// the bytes after the clear, and no later load can hit its entries. An
/// animated codec keeps its own copy of them for as long as the image cache
/// keeps its stream, so the holder disposes it.
class MediaViewerHeldBytes {
  /// Holds [bytes].
  new(Uint8List bytes) : _bytes = bytes;

  Uint8List? _bytes;
  MediaViewerImageHeader? _header;
  final _codecs = <_HeldCodec>{};
  final _streams = <_HeldStream>{};

  /// The bytes, or null after [clear].
  Uint8List? get bytes => _bytes;

  /// What the header of the bytes says, read once, or null after [clear].
  MediaViewerImageHeader? get header {
    final bytes = _bytes;
    if (bytes == null) return null;
    return _header ??= readMediaViewerImageHeader(bytes);
  }

  /// How many animated codecs made from the bytes are not disposed.
  @visibleForTesting
  int get liveCodecs => _codecs.length;

  /// Returns [codec] as one that [clear] can dispose; a codec of one frame
  /// comes back unchanged, since its stream disposes it after that frame.
  ///
  /// A codec that arrives after the clear is disposed at once.
  ui.Codec own(ui.Codec codec) {
    if (codec.frameCount <= 1) return codec;
    final owned = _HeldCodec(codec, _codecs.remove);
    if (_bytes == null) {
      owned.dispose();
    } else {
      _codecs.add(owned);
    }
    return owned;
  }

  /// Lets go of the bytes, disposes every animated codec made from them, and
  /// drops every picture decoded from them from the image cache.
  void clear() {
    _bytes = null;
    _header = null;
    for (final codec in _codecs.toList()) {
      codec.dispose();
    }
    for (final stream in _streams.toList()) {
      stream.evict();
    }
  }
}

/// The stream of one decode of held bytes, which can leave the image cache.
class _HeldStream extends MultiFrameImageStreamCompleter {
  new(this._held, {required super.codec, super.debugLabel}) : super(scale: 1) {
    _held._streams.add(this);
  }

  final MediaViewerHeldBytes _held;
  final _evictors = <ImageErrorListener>[];

  /// Keeps [listener] past the first frame, when the framework drops it: each
  /// provider that wraps this one listens here for a failed load, to evict the
  /// key only it knows.
  @override
  void addEphemeralErrorListener(ImageErrorListener listener) {
    _evictors.add(listener);
    super.addEphemeralErrorListener(listener);
  }

  /// Has each provider over the bytes evict its key, as for a failed load.
  void evict() {
    for (final evictor in _evictors) {
      evictor(_letGo(), null);
    }
  }

  @override
  void onDisposed() {
    _held._streams.remove(this);
    super.onDisposed();
  }
}

StateError _letGo() => StateError('The bytes of the picture were let go.');

/// An animated codec that may be disposed by its holder while its stream
/// still has it.
class _HeldCodec implements ui.Codec {
  new(ui.Codec codec, this._onDisposed)
    : _codec = codec,
      frameCount = codec.frameCount,
      repetitionCount = codec.repetitionCount;

  ui.Codec? _codec;
  final void Function(_HeldCodec) _onDisposed;

  // The stream reads both after each frame, past a dispose.
  @override
  final int frameCount;

  @override
  final int repetitionCount;

  /// The next frame; fails with a [StateError] after [dispose], and never
  /// completes when [dispose] runs while the frame decodes.
  @override
  Future<ui.FrameInfo> getNextFrame() async {
    final codec = _codec;
    if (codec == null) throw StateError('The codec was let go.');
    try {
      final frame = await codec.getNextFrame();
      if (_codec != null) return frame;
      frame.image.dispose();
    } on Object {
      if (_codec != null) rethrow;
    }
    return Completer<ui.FrameInfo>().future;
  }

  @override
  void dispose() {
    final codec = _codec;
    if (codec == null) return;
    _codec = null;
    codec.dispose();
    _onDisposed(this);
  }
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
  ) =>
      _HeldStream(
        held,
        codec: _load(decode),
        debugLabel: 'MediaViewerHeldImage(${describeIdentity(held)})',
      )..addEphemeralErrorListener(
        (_, _) => scheduleMicrotask(
          () => PaintingBinding.instance.imageCache.evict(key),
        ),
      );

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final bytes = held.bytes;
    if (bytes == null) throw _letGo();
    return held.own(
      await decode(await ui.ImmutableBuffer.fromUint8List(bytes)),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MediaViewerHeldImage && identical(other.held, held);

  @override
  int get hashCode => identityHashCode(held);
}
