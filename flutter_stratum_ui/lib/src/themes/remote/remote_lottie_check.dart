import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/picture_header.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_lottie_names.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart'
    show svgSliceBudget, yieldSlice;
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_zip_reader.dart';
import 'package:path/path.dart' as p;

/// Checks each lottie file of [paths] for a picture the player would decode
/// that is over the decode budget or whose header cannot be read, and for
/// pictures that pass the budget together; returns the first failure, else
/// null. A picture counts once per asset that names it, since the player keeps
/// one for each.
///
/// Follows the player: a file that starts as a zip is read as one, whatever its
/// extension, and a picture is a `data:` address, a file of that zip, or a
/// theme file of [entries] beside the animation, the theme serving under
/// [folder]. Each zip is read under [maxBytes] and [maxEntries]. Gives the
/// event loop back after each [sliceBudget], as the svg check does; a zip is
/// inflated whole.
Future<RemoteThemeFailure?> checkLottieFiles(
  Iterable<String> paths,
  Map<String, Uint8List> entries, {
  required String folder,
  required int maxBytes,
  required int maxEntries,
  Duration sliceBudget = svgSliceBudget,
}) async {
  final slice = Stopwatch()..start();
  for (final path in {...paths}.toList()..sort()) {
    var animation = entries[path]!;
    var packed = const <String, Uint8List>{};
    if (_isZip(animation)) {
      try {
        packed = readZipFiles(
          animation,
          maxBytes: maxBytes,
          maxEntries: maxEntries,
        );
      } on RemoteThemeFailure catch (failure) {
        return _unsafe(
          path,
          'is a zip the install cannot read: ${failure.message}',
          measured: failure.measured,
        );
      }
      final picked = _animationOf(packed);
      // With no animation the player draws nothing.
      if (picked == null) continue;
      animation = picked;
    }
    final names = LottieNameReader(animation);
    final pictures = _Pictures('$folder/$path', folder, entries, packed);
    Future<void> yieldWhenDue() async {
      if (slice.elapsed >= sliceBudget) await yieldSlice(slice);
    }

    var pixels = 0;
    try {
      while (!names.isDone) {
        final name = names.readOn();
        if (name != null) {
          final own = await pictures.pixelsOf(name, yieldWhenDue);
          if (own == null) {
            return _unsafe(
              path,
              'holds a picture whose header is over the decode budget or '
              'cannot be read',
            );
          }
          pixels += own;
          if (pixels > kMaxDecodedPicturePixels) {
            return _unsafe(
              path,
              'holds pictures that together are over the decode budget',
            );
          }
        }
        await yieldWhenDue();
      }
    } on UnreadableLottie catch (error) {
      return _unsafe(path, error.why);
    }
  }
  return null;
}

/// The pictures the player finds for the names in one animation.
final class _Pictures {
  /// Those of the [animation] the theme serves under [_folder], from the files
  /// of the theme, [_entries], and of the animation's own zip.
  new(
    String animation,
    this._folder,
    this._entries,
    Map<String, Uint8List> packed,
  ) : _directory = p.url.dirname(animation) {
    for (final MapEntry(:key, :value) in packed.entries) {
      (_packed[_packedName(key)] ??= []).add(value);
    }
  }

  final String _directory;
  final String _folder;
  final Map<String, Uint8List> _entries;
  final _packed = <String, List<Uint8List>>{};

  /// What each file takes, so one that many assets name is read once.
  final _pixels = Map<Uint8List, int?>.identity();

  /// The pixels the player may decode for [name], those of the largest when
  /// several files fit it and 0 when none does; null when the guard refuses
  /// one of them.
  Future<int?> pixelsOf(
    LottiePictureName name,
    Future<void> Function() yieldWhenDue,
  ) async {
    final LottiePictureName(:folder, :file) = name;
    // Normalizing a long `data:` address is slow, so only a zip pays for it.
    final packed = _packed.isEmpty
        ? null
        : _packed[_packedName(p.posix.join(folder, file))];
    var most = 0;
    for (final picture in packed ?? const <Uint8List>[]) {
      final pixels = _pixelsOfFile(picture);
      if (pixels == null) return null;
      most = math.max(most, pixels);
    }
    final int? own;
    if (file.startsWith('data:')) {
      final bytes = await _bytesOf(file, yieldWhenDue);
      own = bytes == null ? null : _pixelsIn(bytes);
    } else {
      final beside = _besideOf(folder, file);
      own = beside == null ? 0 : _pixelsOfFile(beside);
    }
    return own == null ? null : math.max(most, own);
  }

  /// The theme file the player finds beside the animation, or null.
  Uint8List? _besideOf(String folder, String file) {
    final key = p.url.join(_directory, folder, file);
    if (!key.startsWith('$_folder/')) return null;
    return _entries[key.substring(_folder.length + 1)];
  }

  int? _pixelsOfFile(Uint8List file) =>
      _pixels.putIfAbsent(file, () => _pixelsIn(file));
}

/// The pixels [file] decodes to, 0 for a sound, or null when the guard refuses
/// it.
int? _pixelsIn(Uint8List file) => switch (readPictureHeader(file)) {
  final PictureSize size when !isRefusedHeader(size) => size.decodedPixels,
  PictureUnknown() when _isSound(file) => 0,
  _ => null,
};

/// Whether [bytes] start as an MP3, AAC, Ogg, FLAC, or WAV file does, which no
/// picture does. The player decodes every asset as a picture, whatever type
/// the asset names, so only the bytes tell a sound.
bool _isSound(Uint8List bytes) {
  // The first 11 bits of an MP3 or AAC frame are set.
  final isFrame =
      bytes.length > 1 && bytes[0] == 0xFF && bytes[1] & 0xE0 == 0xE0;
  return isFrame ||
      _hasTextAt(bytes, 0, 'ID3') ||
      _hasTextAt(bytes, 0, 'OggS') ||
      _hasTextAt(bytes, 0, 'fLaC') ||
      (_hasTextAt(bytes, 0, 'RIFF') && _hasTextAt(bytes, 8, 'WAVE'));
}

bool _hasTextAt(Uint8List bytes, int offset, String text) =>
    bytes.length >= offset + text.length &&
    String.fromCharCodes(bytes, offset, offset + text.length) == text;

bool _isZip(Uint8List bytes) =>
    bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B;

/// The animation the player picks from a zip of [files]: the first JSON file
/// under `animations/`, else the first that is no manifest.
Uint8List? _animationOf(Map<String, Uint8List> files) {
  final names = files.keys.where((name) => name.endsWith('.json'));
  final picked =
      names.where((name) => name.startsWith('animations/')).firstOrNull ??
      names
          .where((name) => p.posix.basename(name) != 'manifest.json')
          .firstOrNull;
  return files[picked];
}

/// The form the player compares a packed picture's name in.
String _packedName(String name) {
  final normalized = p.posix.normalize(name).toLowerCase();
  return normalized.startsWith('/') ? normalized.substring(1) : normalized;
}

/// The bytes of a `data:` [address], or null when it holds none that read.
///
/// Reads plain base64 in parts, with a [yieldWhenDue] after each.
Future<Uint8List?> _bytesOf(
  String address,
  Future<void> Function() yieldWhenDue,
) async {
  // Whole groups of 4 characters, each 3 bytes.
  const partLength = 64 * 1024;
  final start = address.indexOf(',') + 1;
  try {
    final isBase64 = Uri.parse(address.substring(0, start)).data?.isBase64;
    if (isBase64 != true) return _wholeBytesOf(address);
    final bytes = BytesBuilder(copy: false);
    for (var at = start; at < address.length; at += partLength) {
      final end = math.min(at + partLength, address.length);
      bytes.add(base64.decode(address.substring(at, end)));
      await yieldWhenDue();
    }
    return bytes.takeBytes();
  } on FormatException {
    // Escapes, or no padding, which the player reads too.
    return _wholeBytesOf(address);
  }
}

Uint8List? _wholeBytesOf(String address) {
  try {
    return Uri.parse(address).data?.contentAsBytes();
  } on FormatException {
    return null;
  }
}

RemoteThemeFailure _unsafe(String path, String why, {int? measured}) =>
    RemoteThemeFailure(
      StratumRemoteThemeErrorCode.unsafeLottie,
      'lottie file "${escapeZipText(path)}" $why',
      path: path,
      measured: measured,
    );
