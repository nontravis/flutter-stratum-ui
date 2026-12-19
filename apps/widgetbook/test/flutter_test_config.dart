import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_test/flutter_test.dart' show setUp, tearDown;
import 'package:stratum_ui_widgetbook/shell/catalog_focus_mode.dart';

/// Runs every catalog test with a Google Fonts family lookup that answers
/// the bare family name and starts no fetch, so no test reaches the
/// network; mirrored from the package's own test config.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFontsLookup.family = (
    name, {
    required weight,
    required style,
    required opticalCenter,
  }) => name;
  ThemeParse.run = (base, layers) async => parseThemeValues(
    base: base,
    layers: layers,
    googleFontExists: (name) => GoogleFontsLookup.exists(name),
  );
  // A test that runs the catalog's main installs the focus mode on the rule
  // it saw; drop both, or a later file's install stays on a disposed rule.
  setUp(() {
    CatalogFocusMode.uninstall();
    FocusVisibility.resetForTesting();
  });
  // The root bundle caches each asset's future process-wide; one first read
  // in a test's fake zone would hang a later real-zone read of that asset.
  tearDown(rootBundle.clear);
  await testMain();
}
