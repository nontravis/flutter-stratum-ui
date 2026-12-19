import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' show TestWidgetsFlutterBinding;

import '../flutter_test_config.dart' as catalog;

const _kanitDirectory = '../example/assets/google_fonts/kanit';
const _kanitFiles = ['Kanit-Regular.ttf', 'Kanit-SemiBold.ttf'];
const _robotoDirectory = 'packages/widgetbook/assets/fonts/Roboto';
const _robotoFiles = [
  'Roboto-Light.ttf',
  'Roboto-Regular.ttf',
  'Roboto-Medium.ttf',
  'Roboto-Bold.ttf',
];

Future<void>? _fontsLoaded;

/// Runs the render tests in the catalog's real fonts, then under the catalog
/// test config.
///
/// flutter_test draws every glyph one em wide unless a font is loaded, which
/// measures Latin text about twice as wide as it is. Kanit loads under the
/// bare family name the catalog's test font lookup answers; Roboto is the font
/// of Widgetbook's own chrome.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await (_fontsLoaded ??= _loadFonts());
  await catalog.testExecutable(testMain);
}

Future<void> _loadFonts() => Future.wait([
  _load('Kanit', [
    for (final file in _kanitFiles)
      Future(
        () => ByteData.sublistView(
          File('$_kanitDirectory/$file').readAsBytesSync(),
        ),
      ),
  ]),
  _load('Roboto', [
    for (final file in _robotoFiles) rootBundle.load('$_robotoDirectory/$file'),
  ]),
]);

Future<void> _load(String family, List<Future<ByteData>> fonts) {
  final loader = FontLoader(family);
  fonts.forEach(loader.addFont);
  return loader.load();
}
