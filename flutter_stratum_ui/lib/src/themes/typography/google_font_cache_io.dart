import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/typography/google_font_cache.dart';
import 'package:path_provider/path_provider.dart';

GoogleFontCache createGoogleFontCache() => const _DeviceGoogleFontCache();

/// Stores each file as `<name>_<hash>.ttf` in the application support
/// folder, the place and name `google_fonts` uses, so a file it kept earlier
/// loads here.
class _DeviceGoogleFontCache implements GoogleFontCache {
  const new();

  @override
  Future<Uint8List?> read(String name, String hash) async {
    try {
      final bytes = await (await _file(name, hash)).readAsBytes();
      return bytes.isEmpty ? null : bytes;
    } on Object {
      return null;
    }
  }

  /// Writes through a `.part` file and a rename, with no flush: a torn file
  /// fails its length and hash check at read time and is fetched again, so
  /// the first start never waits on a disk sync.
  @override
  Future<void> write(String name, String hash, Uint8List bytes) async {
    final file = await _file(name, hash);
    final partial = File('${file.path}.part');
    try {
      await partial.writeAsBytes(bytes);
      await partial.rename(file.path);
    } on Object {
      await _discard(partial);
      rethrow;
    }
  }

  Future<void> _discard(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      // Nothing was written, so nothing is left to remove.
    }
  }

  Future<File> _file(String name, String hash) async {
    final folder = await getApplicationSupportDirectory();
    return File('${folder.path}/${name}_$hash.ttf');
  }
}
