// The test reaches the theme types, the Google fonts seam, and the package's
// Google font loader through package src paths, as perf_host_test.dart does: the benchmark app does
// not depend on google_fonts directly.
// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography_parser.dart'
    show patchedFamilySuffix;
import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/perf/perf_host.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadPerfTheme);

  // Italic recipes stay out: the benchmark app bundles no italic file, and an
  // italic face loads on first use.
  test('every type of '
      'the package default, with no weight and with each weight getter, mono '
      'too, and every Material text slot, loads only Google font files the '
      'benchmark app bundles, with fetching off', () async {
    final savedFamily = GoogleFontsLookup.family;
    final savedPending = GoogleFontsLookup.pending;
    addTearDown(() {
      GoogleFontsLookup.family = savedFamily;
      GoogleFontsLookup.pending = savedPending;
      GoogleFontLoader.reset();
    });
    GoogleFontsLookup.family = GoogleFontLoader.family;
    GoogleFontsLookup.pending = GoogleFontLoader.pending;
    final printed = <String>[];
    final drawnFamilies = <String?>{};
    final savedPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
    addTearDown(() => debugPrint = savedPrint);

    final text = await rootBundle.loadString(
      'packages/flutter_stratum_ui/assets/themes/default/theme.yaml',
    );
    final theme = StratumThemeSet.fromConfig(
      StratumThemeConfig.parse(
        base: StratumThemeSource(
          id: 'stratum-default',
          folder: 'packages/flutter_stratum_ui/assets/themes/default',
          yaml: text,
        ),
      ),
    ).light;
    for (final locale in const [Locale('en'), Locale('th')]) {
      for (final type in FontType.values) {
        final recipe = StratumTextStyle.type(type);
        for (final weighted in [
          recipe,
          recipe.light,
          recipe.regular,
          recipe.medium,
          recipe.semiBold,
          recipe.bold,
        ]) {
          for (final drawn in [weighted, weighted.mono]) {
            final style = TypographyResolver.resolve(
              drawn,
              theme: theme,
              locale: locale,
              windowSize: WindowSize.mobile,
              textScaler: TextScaler.noScaling,
            );
            drawnFamilies.add(style.fontFamily);
          }
        }
      }
      theme.toThemeData(
        locale: locale,
        windowSize: WindowSize.mobile,
        textScaler: TextScaler.noScaling,
      );
    }
    await GoogleFontLoader.pending();

    expect(drawnFamilies, anyElement(endsWith(patchedFamilySuffix)));
    expect(printed.where((line) => line.contains('did not load')), isEmpty);
  });
}
