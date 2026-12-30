import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/picture_header.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_zip_reader.dart';
import 'package:path/path.dart' as p;

/// Checks each lottie file of [paths] for a picture the player would decode
/// that is over the decode budget or whose header cannot be read; returns the
/// first failure, else null.
///
/// Follows the player: a file that starts as a zip is read as one, whatever its
/// extension, and a picture is a `data:` address, a file of that zip, or a
/// theme file of [entries] beside the animation, the theme serving under
/// [folder]. Each zip is read under [maxBytes] and [maxEntries].
RemoteThemeFailure? checkLottieFiles(
  Iterable<String> paths,
  Map<String, Uint8List> entries, {
  required String folder,
  required int maxBytes,
  required int maxEntries,
}) {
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
    final addresses = <String>{};
    final packedNames = <String>{};
    final themeNames = <String>{};
    var isNamedOtherwise = false;
    void read(Object? asset) {
      if (asset is! Map<String, Object?>) return;
      final name = asset['p'];
      if (name == null) return;
      final under = asset['u'] ?? '';
      // The player takes a number as written, which the decode here loses.
      if (name is! String || under is! String) {
        isNamedOtherwise = true;
        return;
      }
      packedNames.add(_packedName(p.posix.join(under, name)));
      if (name.startsWith('data:')) {
        addresses.add(name);
        return;
      }
      final key = p.url.join(p.url.dirname('$folder/$path'), under, name);
      if (key.startsWith('$folder/')) {
        themeNames.add(key.substring(folder.length + 1));
      }
    }

    try {
      jsonDecode(
        utf8.decode(animation),
        // Sees every list, one a later duplicate key replaces included, since
        // the player reads each.
        reviver: (key, value) {
          if (key == 'assets' && value is List) value.forEach(read);
          return value;
        },
      );
    } on FormatException {
      return _unsafe(path, 'is no JSON the install can read');
    }
    if (isNamedOtherwise) {
      return _unsafe(path, 'names a picture with something but text');
    }
    final pictures = addresses
        .map(_bytesOf)
        .followedBy([
          for (final MapEntry(:key, :value) in packed.entries)
            if (packedNames.contains(_packedName(key))) value,
        ])
        .followedBy(themeNames.map((name) => entries[name]).nonNulls);
    if (!pictures.every(
      (picture) => picture != null && isDecodablePicture(picture),
    )) {
      return _unsafe(
        path,
        'holds a picture whose header is over the decode budget or cannot be '
        'read',
      );
    }
  }
  return null;
}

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
Uint8List? _bytesOf(String address) {
  try {
    return Uri.parse(address).data?.contentAsBytes();
  } on FormatException {
    return null;
  }
}

RemoteThemeFailure _unsafe(String path, String why, {int? measured}) =>
    RemoteThemeFailure(
      StratumRemoteThemeErrorCode.unsafeSvg,
      'lottie file "${escapeZipText(path)}" $why',
      path: path,
      measured: measured,
    );
