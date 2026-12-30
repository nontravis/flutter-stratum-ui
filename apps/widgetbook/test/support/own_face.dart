import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show FontStyle, FontWeight;
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_test/flutter_test.dart';

/// Draws the Google face [face] in the font [files] for the calling file's
/// tests, loaded under [family].
///
/// The engine keeps a loaded font for every later test file of a shard, so
/// [family] must be a name no theme or other test asks for.
void drawFaceAs(
  String face, {
  required String family,
  required List<String> files,
}) {
  late String Function(
    String name, {
    required FontWeight weight,
    required FontStyle? style,
    required bool opticalCenter,
  })
  saved;
  setUpAll(() async {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File(file).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
    // Read here, not at the call, so a second face wraps the first.
    saved = GoogleFontsLookup.family;
    GoogleFontsLookup.family =
        (name, {required weight, required style, required opticalCenter}) =>
            name == face
            ? family
            : saved(
                name,
                weight: weight,
                style: style,
                opticalCenter: opticalCenter,
              );
    // Drops the styles resolved before the swap, and below those it resolved.
    PatchedFontMetrics.clear();
  });
  tearDownAll(() {
    GoogleFontsLookup.family = saved;
    PatchedFontMetrics.clear();
  });
}
