import 'dart:io' show File;

import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart' show YamlMap, loadYaml;

import 'fake_stratum_theme.dart';

/// Names each Google face `<font> patched` or `<font> plain` and loads none,
/// for the running test.
void fakeGoogleFaces() {
  PatchedFontMetrics.clear();
  final savedExists = GoogleFontsLookup.exists;
  final savedFamily = GoogleFontsLookup.family;
  final savedPending = GoogleFontsLookup.pending;
  addTearDown(() {
    GoogleFontsLookup.exists = savedExists;
    GoogleFontsLookup.family = savedFamily;
    GoogleFontsLookup.pending = savedPending;
    PatchedFontMetrics.clear();
  });
  GoogleFontsLookup.exists = (name) => true;
  GoogleFontsLookup.pending = () async {};
  GoogleFontsLookup.family = (
    name, {
    required weight,
    required style,
    required opticalCenter,
  }) => '$name ${opticalCenter ? 'patched' : 'plain'}';
}

/// The fake theme with every type in the Google font [font], centered; a
/// 14 px text sits in a 24 px line.
StratumThemeData centeredGoogleTheme(String font) {
  const type =
      '{ weight: 400, sizes: { s14: { spaceHeight: 10 }, '
      's16: { spaceHeight: 8 } } }';
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(
      loadYaml('''
fonts:
  late: { family: "Google/$font", opticalCenter: true }
families:
  default:
    header: late
    paragraph: late
    number: late
    code: late
    body: late
    table: late
types:
  header: $type
  paragraph: $type
  number: $type
  code: $type
  body: $type
''') as YamlMap,
    ),
  );
}

/// Records both faces of [font] as registered, with the metrics that draw a
/// 14 px text in the plain face.
void registerBothFaces(String font) {
  PatchedFontMetrics.record(
    '$font patched',
    const FontVerticalMetrics(
      ascender: 1891,
      descender: -587,
      unitsPerEm: 2048,
    ),
  );
  PatchedFontMetrics.recordPlain('$font plain');
}

/// Registers a real font under [family], whose text drew in the test font
/// until now, and tells the theme.
///
/// The engine keeps the font for every later test file of the shard, so a
/// family the default theme draws in throws an [ArgumentError].
Future<void> registerRealFace(WidgetTester tester, String family) async {
  final themed = defaultThemeSet.light.typography.fonts.values;
  if (themed.any((font) => font.family == family)) {
    throw ArgumentError.value(
      family,
      'family',
      'a theme draws in it, so every later test would measure this font; '
          'call registerInter and pass inInter(theme) of inter_theme.dart, '
          'or pass a family no theme names',
    );
  }
  final bytes = File('test/fixtures/fonts/Inter-Regular.ttf').readAsBytesSync();
  await tester.runAsync(
    () => (FontLoader(
      family,
    )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load(),
  );
  PatchedFontMetrics.recordPlain(family);
}
