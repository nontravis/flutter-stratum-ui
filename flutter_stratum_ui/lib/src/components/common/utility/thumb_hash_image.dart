import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:act_thumbhash/act_thumbhash.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Decodes a ThumbHash into its blurred preview image.
///
/// The image cache keys each provider by its hash bytes, so one hash decodes
/// once however many widgets show it. The decode runs on the calling isolate:
/// it takes under a tenth of a millisecond, less than spawning an isolate. A
/// hash that does not decode reports an error to the stream listener.
@immutable
class ThumbHashImage extends ImageProvider<ThumbHashImage> {
  /// Creates a provider over the ThumbHash [hash] bytes, which stay unmodified.
  const new(this.hash) : _parsed = null;

  const new _parsed(this.hash, ThumbHashDecodeResult this._parsed);

  /// The ThumbHash bytes.
  final Uint8List hash;

  /// The decode [tryParse] already made, so the load does not decode again;
  /// the cache key never holds it.
  final ThumbHashDecodeResult? _parsed;

  /// Decodes ThumbHash bytes into the preview's pixels; a test wraps it to
  /// count the decodes.
  @visibleForTesting
  static ThumbHashDecodeResult Function(Uint8List hash) decodeHash =
      ThumbHash.decodeSync;

  /// How many hash strings [tryParse] remembers; each holds a preview of at
  /// most 32 by 32 pixels, 4 KiB.
  static const _parsedCapacity = 256;

  /// What [tryParse] gave for each recent hash string, least recent first.
  static final _parsedByText = <String, ThumbHashImage?>{};

  /// Parses and decodes a base64 ThumbHash, or returns null for a null,
  /// empty, or non-base64 [base64], or for bytes that do not decode.
  ///
  /// Remembers the result for the most recent hash strings, so a widget that
  /// parses on every build decodes each string once.
  static ThumbHashImage? tryParse(String? base64) {
    if (base64 == null || base64.isEmpty) return null;
    if (_parsedByText.containsKey(base64)) {
      // Moves the string to the most recent end.
      return _parsedByText[base64] = _parsedByText.remove(base64);
    }
    if (_parsedByText.length >= _parsedCapacity) {
      _parsedByText.remove(_parsedByText.keys.first);
    }
    return _parsedByText[base64] = _parse(base64);
  }

  static ThumbHashImage? _parse(String base64) {
    final Uint8List hash;
    try {
      hash = base64Decode(base64Url.normalize(base64));
    } on FormatException {
      return null;
    }
    try {
      return ThumbHashImage._parsed(hash, decodeHash(hash));
      // The decoder reports a short or truncated hash, bad input and not a
      // bug, only as an ArgumentError.
      // ignore: avoid_catching_errors
    } on ArgumentError {
      return null;
    }
  }

  @override
  Future<ThumbHashImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<ThumbHashImage>(
        _parsed == null ? this : ThumbHashImage(hash),
      );

  @override
  ImageStreamCompleter loadImage(
    ThumbHashImage key,
    ImageDecoderCallback decode,
  ) => _PreviewStreamCompleter(decodePreview());

  /// Decodes the preview image of [hash]; a test overrides it to hold the
  /// decode.
  @visibleForTesting
  Future<ImageInfo> decodePreview() async {
    final decoded = _parsed ?? decodeHash(hash);
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      _premultiply(decoded.rgba),
    );
    try {
      final descriptor = ui.ImageDescriptor.raw(
        buffer,
        width: decoded.width,
        height: decoded.height,
        pixelFormat: ui.PixelFormat.rgba8888,
      );
      try {
        final codec = await descriptor.instantiateCodec();
        try {
          final frame = await codec.getNextFrame();
          return ImageInfo(image: frame.image);
        } finally {
          codec.dispose();
        }
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }

  /// `PixelFormat.rgba8888` expects premultiplied alpha; ThumbHash decodes
  /// straight alpha.
  static Uint8List _premultiply(Uint8List straight) {
    final out = Uint8List.fromList(straight);
    for (var i = 0; i < out.length; i += 4) {
      final alpha = out[i + 3];
      if (alpha == 255) continue;
      for (var c = 0; c < 3; c++) {
        out[i + c] = (out[i + c] * alpha / 255).round();
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is ThumbHashImage &&
      other.runtimeType == runtimeType &&
      listEquals(other.hash, hash);

  @override
  int get hashCode => Object.hashAll(hash);
}

/// Completes with one decoded preview, like `OneFrameImageStreamCompleter`,
/// but drops a preview that lands after the stream is disposed, as the image
/// cache does when it evicts an entry or memory runs low mid-decode.
final class _PreviewStreamCompleter extends ImageStreamCompleter {
  new(Future<ImageInfo> image) {
    unawaited(image.then(_complete, onError: _fail));
  }

  bool _isDisposed = false;

  void _complete(ImageInfo info) {
    if (_isDisposed) {
      info.dispose();
      return;
    }
    setImage(info);
  }

  void _fail(Object error, StackTrace stackTrace) {
    if (_isDisposed) return;
    reportError(
      context: ErrorDescription('resolving a ThumbHash preview'),
      exception: error,
      stack: stackTrace,
      silent: true,
    );
  }

  @override
  void onDisposed() {
    _isDisposed = true;
    super.onDisposed();
  }
}
