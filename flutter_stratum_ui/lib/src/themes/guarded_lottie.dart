import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:archive/archive.dart' show ArchiveFile, ZipDecoder;
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/lottie_zip.dart';
import 'package:flutter_stratum_ui/src/themes/picture_header.dart';
import 'package:lottie/lottie.dart'
    show AssetLottie, LottieComposition, LottieDecoder, LottieImageAsset;
import 'package:path/path.dart' as p;

/// A Lottie asset whose pictures together decode within
/// [kMaxDecodedPictureBytes]; any other ends its load with a
/// [PictureRefusedError].
///
/// The player decodes whatever the system's decoders read, so off the web the
/// engine gives each picture's size, before any pixel is allocated. On the web,
/// where it gives none, only the size [readPictureHeader] reads counts. A file
/// that is no picture is left out of the animation, as the player leaves it.
@immutable
class GuardedLottie extends AssetLottie {
  /// Guards the animation at an asset path of a bundle.
  new(super.assetName, {super.bundle});

  @override
  LottieDecoder get decoder => _decode;

  Future<LottieComposition?> _decode(List<int> file) async {
    final bytes = file is Uint8List ? file : Uint8List.fromList(file);
    final budget = _PictureBudget();
    final animation = isLottieZip(bytes)
        ? await _unzip(bytes, budget)
        : LottieComposition.parseJsonBytes(bytes);
    for (final picture in animation?.images.values ?? <LottieImageAsset>[]) {
      // The player looks elsewhere for a picture the zip did not give.
      if (picture.loadedImage != null) continue;
      final found = await _bytesOf(picture);
      if (found != null) await budget.take(found);
    }
    return animation;
  }

  /// Reads the zip twice, since only the player's own read loads its fonts, and
  /// that one decodes the pictures too.
  Future<LottieComposition?> _unzip(
    Uint8List bytes,
    _PictureBudget budget,
  ) async {
    final files = ZipDecoder().decodeBytes(bytes).files;
    final path = pickLottieAnimation(files.map((file) => file.name));
    if (path == null) throw StateError('The zip holds no animation.');
    final animation = LottieComposition.parseJsonBytes(
      files.firstWhere((file) => file.name == path).content,
    );
    final packed = <String, ArchiveFile>{};
    for (final file in files) {
      packed.putIfAbsent(packedLottieName(file.name), () => file);
    }
    for (final LottieImageAsset(:dirName, :fileName)
        in animation.images.values) {
      final file = packed[packedLottieName(p.posix.join(dirName, fileName))];
      if (file != null) await budget.take(file.content);
    }
    return LottieComposition.decodeZip(bytes);
  }

  /// The bytes the player decodes for a [picture] outside a zip, or null when
  /// there is no such file.
  Future<Uint8List?> _bytesOf(LottieImageAsset picture) async {
    final LottieImageAsset(:dirName, :fileName) = picture;
    if (fileName.startsWith('data:')) {
      return Uri.parse(fileName).data?.contentAsBytes();
    }
    final path = p.url.join(p.dirname(assetName), dirName, fileName);
    try {
      // The image picks the file of the screen's density.
      final key = await AssetImage(
        path,
        bundle: bundle,
      ).obtainKey(ImageConfiguration.empty);
      return Uint8List.sublistView(await key.bundle.load(key.name));
    } on Object {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is GuardedLottie &&
      other.keyName == keyName &&
      other.bundle == bundle;

  @override
  int get hashCode => Object.hash(GuardedLottie, keyName, bundle);
}

/// The pixels the pictures of one animation take together. The player keeps one
/// for each asset, so a file that two assets name counts twice.
final class _PictureBudget {
  int _pixels = 0;

  /// Counts the picture [bytes] hold, if any; throws a [PictureRefusedError]
  /// when it passes the budget with those before it.
  Future<void> take(Uint8List bytes) async {
    _pixels += await _decodedPixelsOf(bytes);
    if (_pixels > kMaxDecodedPicturePixels) throw _refusal();
  }
}

/// The pixels [bytes] decode to, 0 when they hold no picture; throws a
/// [PictureRefusedError] for a header the guard refuses.
///
/// The Dart read comes first, since some platforms decode a HEIF picture in
/// full to read its size.
Future<int> _decodedPixelsOf(Uint8List bytes) async {
  final header = readPictureHeader(bytes);
  final isRefused = header is PictureUnreadable
      ? refusesUnreadableHeader(
          bytes,
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
        )
      : isRefusedHeader(header);
  if (isRefused) throw _refusal();
  final declared = switch (header) {
    PictureSize(:final decodedPixels) => decodedPixels,
    PictureAvif(:final size) => size.decodedPixels,
    _ => 0,
  };
  if (!engineReadsHeader(isWeb: kIsWeb)) return declared;
  return math.max(declared, await _enginePixelsOf(bytes));
}

Future<int> _enginePixelsOf(Uint8List bytes) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final picture = await ui.ImageDescriptor.encoded(buffer);
    final pixels = picture.width * picture.height;
    picture.dispose();
    return pixels;
  } on Exception {
    return 0;
  } finally {
    buffer.dispose();
  }
}

PictureRefusedError _refusal() => PictureRefusedError(
  'The pictures of the animation decode to more than '
  '$kMaxDecodedPictureBytes bytes, or the header of one cannot be read.',
);
