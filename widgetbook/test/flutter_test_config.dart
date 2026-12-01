// ignore_for_file: implementation_imports
import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_test/flutter_test.dart' show setUp;

/// Runs every catalog test with a Google Fonts family lookup that answers
/// the bare family name and starts no fetch, so no test reaches the
/// network; mirrored from the package's own test config.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFontsLookup.family = (name, {required weight, required style}) => name;
  ThemeParse.run = (base, layers) async => parseThemeValues(
    base: base,
    layers: layers,
    googleFontExists: (name) => GoogleFontsLookup.exists(name),
  );
  setUp(FocusVisibility.resetForTesting);
  await testMain();
}
