import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/typography/google_font_cache_web.dart'
    if (dart.library.io) 'package:flutter_stratum_ui/src/themes/typography/google_font_cache_io.dart'
    as platform;

/// Keeps verified Google font files between app starts.
///
/// A file is identified by the family name it registers under and the
/// catalog hash of its original bytes.
abstract interface class GoogleFontCache {
  /// Returns the kept bytes, or null when none are kept or they cannot be read.
  ///
  /// The bytes are unchecked; the caller verifies their length and hash.
  Future<Uint8List?> read(String name, String hash);

  /// Keeps the verified original bytes.
  Future<void> write(String name, String hash, Uint8List bytes);
}

/// Creates the cache of this platform: a file store on the device, or one
/// that keeps nothing on web, where the browser caches the download.
GoogleFontCache createGoogleFontCache() => platform.createGoogleFontCache();
