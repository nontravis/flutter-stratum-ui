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
/// it is cheaper than spawning an isolate, and
/// the image is ready on the frame the provider is first resolved. A hash that
/// does not decode reports an error to the stream listener.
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

  /// Builds the preview image of [hash] from its decoded pixels, so a stream
  /// over it completes on the frame it mounts; a hash that does not decode
  /// gives a failed future. A test overrides it to hold the decode.
  @visibleForTesting
  FutureOr<ImageInfo> decodePreview() {
    final ThumbHashDecodeResult decoded;
    try {
      decoded = _parsed ?? decodeHash(hash);
      // The decoder reports a short or truncated hash, bad input and not a
      // bug, only as an ArgumentError.
      // ignore: avoid_catching_errors
    } on ArgumentError catch (error, stackTrace) {
      return Future<ImageInfo>.error(error, stackTrace);
    }
    return ImageInfo(image: _paint(decoded));
  }

  /// Draws each pixel of [decoded] as a 1 by 1 rect that replaces what lies
  /// under it, and turns the canvas into an image at once.
  ///
  /// `Picture.toImageSync` is the one synchronous way from pixels to an image
  /// that every renderer supports; `decodeImageFromPixelsSync` is Impeller
  /// only.
  static ui.Image _paint(ThumbHashDecodeResult decoded) {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final paint = ui.Paint()
      ..blendMode = ui.BlendMode.src
      ..isAntiAlias = false;
    final rgba = decoded.rgba;
    for (var y = 0; y < decoded.height; y++) {
      for (var x = 0; x < decoded.width; x++) {
        final i = (y * decoded.width + x) * 4;
        paint.color = ui.Color.fromARGB(
          rgba[i + 3],
          rgba[i],
          rgba[i + 1],
          rgba[i + 2],
        );
        canvas.drawRect(
          ui.Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1),
          paint,
        );
      }
    }
    final picture = recorder.endRecording();
    try {
      return picture.toImageSync(decoded.width, decoded.height);
    } finally {
      picture.dispose();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ThumbHashImage &&
      other.runtimeType == runtimeType &&
      listEquals(other.hash, hash);

  @override
  int get hashCode => Object.hashAll(hash);
}

/// Completes with one preview, like `OneFrameImageStreamCompleter`, at once
/// when it is ready and else when it lands; drops a preview that lands after
/// the stream is disposed, as the image cache does when it evicts an entry or
/// memory runs low mid-decode.
final class _PreviewStreamCompleter extends ImageStreamCompleter {
  new(FutureOr<ImageInfo> image) {
    if (image is Future<ImageInfo>) {
      unawaited(image.then(_complete, onError: _fail));
    } else {
      _complete(image);
    }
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
