import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_test/flutter_test.dart' show setUp;

/// Runs every benchmark app test with a Google Fonts family lookup that answers
/// the bare family name, a font wait that ends at once, and the theme
/// stages on the test's own isolate: the package default theme the scenes
/// load names its fonts as Google fonts, and `fakeAsync` cannot wait on an
/// isolate.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFontsLookup.family = (
    name, {
    required weight,
    required style,
    required opticalCenter,
  }) => name;
  GoogleFontsLookup.pending = () async {};
  ThemeParse.run = (base, layers) async => parseThemeValues(
    base: base,
    layers: layers,
    googleFontExists: (name) => GoogleFontsLookup.exists(name),
  );
  setUp(FocusVisibility.resetForTesting);
  await testMain();
}
