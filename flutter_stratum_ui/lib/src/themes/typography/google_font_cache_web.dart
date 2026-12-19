import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/typography/google_font_cache.dart';

GoogleFontCache createGoogleFontCache() => const _NoGoogleFontCache();

class _NoGoogleFontCache implements GoogleFontCache {
  const new();

  @override
  Future<Uint8List?> read(String name, String hash) async => null;

  @override
  Future<void> write(String name, String hash, Uint8List bytes) async {}
}
