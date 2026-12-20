import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/overlay/select_tooltip_input.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Runs every test of the package with a Google Fonts family lookup that
/// answers the bare family name and starts no fetch, and a fresh in-memory
/// `shared_preferences` platform store so one test's writes never leak into
/// the next, and a select tooltip input record that has seen no input.
///
/// The package default theme names its fonts as Google fonts, and
/// `GoogleFonts.getFont` would load each one over HTTP. A test that checks
/// the lookup replaces it and restores this fake in `tearDown`.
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
  useInertFileDropBridge();
  setUp(FocusVisibility.resetForTesting);
  setUp(SelectTooltipInputRecord.debugReset);
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  await testMain();
}
