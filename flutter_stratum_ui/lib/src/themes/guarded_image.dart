import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/held_image.dart';
import 'package:flutter_stratum_ui/src/themes/picture_header.dart';

/// Whether the engine's header read gives a size: not on the web, where an
/// image descriptor holds only the bytes.
///
/// On the web a picture is guarded only when [GuardedImage.inner], under any
/// resize, is a [MemoryImage] or a [HeldImage] whose header
/// [readPictureHeader] reads; any other picture decodes as it would
/// unguarded.
bool engineReadsHeader({required bool isWeb}) => !isWeb;

/// Whether the guard refuses an in-memory picture whose header the Dart reader
/// cannot read: only where nothing reads its size before the decode, which is
/// the web, and Android for a HEIF picture, which it decodes in full to read
/// the header. Elsewhere the engine's own header read decides.
bool refusesUnreadableHeader(
  Uint8List bytes, {
  required bool isWeb,
  required TargetPlatform platform,
}) =>
    !engineReadsHeader(isWeb: isWeb) ||
    (platform == TargetPlatform.android && isIsoMediaFile(bytes));

/// The error a [GuardedImage] ends a load with when it refuses the picture,
/// apart from one that fails to decode: the bytes are what their source sent.
class PictureRefusedError extends StateError {
  /// Creates a refusal that [message] explains.
  new(super.message);
}

/// Refuses to decode a picture whose header declares more than
/// [kMaxDecodedPictureBytes] decoded bytes, one the Dart reader refuses for
/// what else it declares, and held bytes whose header it cannot read.
///
/// The header is read before any pixel is allocated: in Dart from the bytes
/// of a [MemoryImage] or a [HeldImage], then, off the web, where the decode
/// itself reads the size, through its `getTargetSize` callback, so the engine
/// stays the authority and reads each picture once. The Dart read comes first
/// since some platforms decode a HEIF or AVIF picture in full to read its
/// header. Held bytes of an AVIF, or of a format the Dart reader does not know,
/// are refused; a [MemoryImage] of an AVIF within the budget or of an unknown
/// format goes on to the engine, as does one of a known format whose header the
/// reader cannot read, unless [refusesUnreadableHeader]. A
/// refusal ends the load with a [PictureRefusedError], the error path a picture
/// that fails to decode takes.
///
/// With a [maxAnimatedSize], a picture of more than one frame whose header
/// is wider or taller than it is refused too, since a shrunk decode of it
/// still holds every frame. The header size is the one the Dart reader gave,
/// else the engine's; with neither, as for a picture of another provider on
/// the web, the animated rule is skipped. The guard goes outermost, over any
/// resize: see [around]. A provider that builds its codec without the
/// `decode` callback it is given is not guarded.
///
/// With no [maxAnimatedSize] the guard's cache key is the inner provider's own,
/// so an app's `precacheImage` and `evict` of that provider reach it, and the
/// app's own load of that key joins a guarded one still running, a refusal
/// included. With one, the key is a [GuardedImageKey], so no entry decoded
/// without the box stands in for it.
@immutable
class GuardedImage extends ImageProvider<Object> {
  /// Guards the decode of [inner].
  const new(this.inner, {this.maxAnimatedSize});

  /// [picture] under one guard, so guarding twice is guarding once, with its
  /// [resize] put under that guard.
  ///
  /// A [ResizeImage] fails over a guard, which hands the decode its own size
  /// callback.
  static GuardedImage around(
    ImageProvider picture, {
    ImageProvider Function(ImageProvider)? resize,
  }) {
    final guarded = picture is GuardedImage ? picture : GuardedImage(picture);
    if (resize == null) return guarded;
    return GuardedImage(
      resize(guarded.inner),
      maxAnimatedSize: guarded.maxAnimatedSize,
    );
  }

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
  Future<Object> obtainKey(ImageConfiguration configuration) {
    final boxStep = _boxStep;
    if (boxStep == null) return inner.obtainKey(configuration);
    Completer<GuardedImageKey>? completer;
    SynchronousFuture<GuardedImageKey>? result;
    unawaited(
      inner.obtainKey(configuration).then(
        (innerKey) {
          final key = GuardedImageKey(innerKey, boxStep);
          if (completer == null) {
            result = SynchronousFuture<GuardedImageKey>(key);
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
    completer = Completer<GuardedImageKey>();
    return completer.future;
  }

  @override
  ImageStreamCompleter loadImage(Object key, ImageDecoderCallback decode) {
    Future<ui.Codec> decodeWithinBudget(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) async {
      PictureSize? size;
      try {
        size = _refuseOverBudget();
      } on Object {
        buffer.dispose();
        rethrow;
      }
      final codec = await decode(
        buffer,
        getTargetSize: engineReadsHeader(isWeb: kIsWeb)
            ? (width, height) {
                final read = PictureSize(width, height);
                if (isRefusedHeader(read)) throw _overBudget();
                size ??= read;
                return getTargetSize?.call(width, height) ??
                    const ui.TargetImageSize();
              }
            : getTargetSize,
      );
      final box = maxAnimatedSize;
      final own = size;
      if (box != null &&
          own != null &&
          codec.frameCount > 1 &&
          (own.width > box.width || own.height > box.height)) {
        codec.dispose();
        throw _overAnimatedBox();
      }
      return codec;
    }

    final completer = inner.loadImage(
      maxAnimatedSize == null ? key : (key as GuardedImageKey).innerKey,
      decodeWithinBudget,
    );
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
  PictureSize? _refuseOverBudget() {
    final source = _sourceOf(inner);
    final header = switch (source) {
      MemoryImage(:final bytes) => readPictureHeader(bytes),
      // Bytes let go since the load began must not reach the decode unread.
      HeldImage(:final held) =>
        held.header ??
            (throw StateError('The bytes of the picture were let go.')),
      _ => null,
    };
    if (header == null) return null;
    if (source case MemoryImage(:final bytes)
        when header is PictureUnreadable &&
            !refusesUnreadableHeader(
              bytes,
              isWeb: kIsWeb,
              platform: defaultTargetPlatform,
            )) {
      return null;
    }
    final isUndrawnFile =
        source is HeldImage &&
        (header is PictureUnknown || header is PictureAvif);
    if (isUndrawnFile || isRefusedHeader(header)) throw _overBudget();
    return header is PictureSize ? header : null;
  }

  /// The provider under every resize of [picture].
  static ImageProvider _sourceOf(ImageProvider picture) => switch (picture) {
    ResizeImage(:final imageProvider) => _sourceOf(imageProvider),
    DecodeSizeImage(:final inner) => _sourceOf(inner),
    _ => picture,
  };

  static PictureRefusedError _overAnimatedBox() => PictureRefusedError(
    'The picture has more than one frame and its header is bigger than the '
    'box it is given.',
  );

  static PictureRefusedError _overBudget() => PictureRefusedError(
    'The picture declares more than $kMaxDecodedPicturePixels pixels, over the '
    '$kMaxDecodedPictureBytes byte decode budget, or its header cannot '
    'be read.',
  );

  @override
  bool operator ==(Object other) =>
      other is GuardedImage &&
      other.runtimeType == runtimeType &&
      other.inner == inner &&
      other._boxStep == _boxStep;

  @override
  int get hashCode => Object.hash(GuardedImage, inner, _boxStep);
}

/// What the image cache keys a [GuardedImage] with an animated box by: the
/// inner provider's own key and that box as ladder steps.
@immutable
class GuardedImageKey {
  /// Creates a key over [innerKey].
  const new(this.innerKey, this.boxStep);

  /// The key the inner provider gave.
  final Object innerKey;

  /// The animated box of the guard, as a ladder step per side.
  final Size boxStep;

  @override
  bool operator ==(Object other) =>
      other is GuardedImageKey &&
      other.innerKey == innerKey &&
      other.boxStep == boxStep;

  @override
  int get hashCode => Object.hash(GuardedImageKey, innerKey, boxStep);
}
