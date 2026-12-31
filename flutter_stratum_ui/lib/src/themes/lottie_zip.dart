import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// Whether the player reads [bytes] as a zip, whatever the file's extension.
bool isLottieZip(Uint8List bytes) =>
    bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B;

/// The animation the player picks from a zip of files called [names]: the first
/// JSON file under `animations/`, else the first that is no manifest, or null.
String? pickLottieAnimation(Iterable<String> names) {
  final animations = names.where((name) => name.endsWith('.json'));
  return animations
          .where((name) => name.startsWith('animations/'))
          .firstOrNull ??
      animations
          .where((name) => p.posix.basename(name) != 'manifest.json')
          .firstOrNull;
}

/// The form the player compares a packed picture's [name] in.
String packedLottieName(String name) {
  final normalized = p.posix.normalize(name).toLowerCase();
  return normalized.startsWith('/') ? normalized.substring(1) : normalized;
}
