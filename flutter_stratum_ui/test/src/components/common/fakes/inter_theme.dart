import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_stratum_ui/src/themes/font_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// A family no theme names, since a loaded font stays for every later test
/// file of the shard.
const _family = 'InterTextFit';

/// Registers the Inter fixture, off the web, where the fixture file can be
/// read; on the web the test font stays.
Future<void> registerInter(WidgetTester tester) async {
  if (kIsWeb) return;
  await tester.runAsync(() async {
    final bytes = File('test/fixtures/fonts/Inter-Regular.ttf')
        .readAsBytesSync();
    await (FontLoader(
      _family,
    )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
  });
}

/// [theme] with each font that is Inter drawn in the registered fixture.
StratumThemeData inInter(StratumThemeData theme) {
  final typography = theme.typography;
  final fonts = {
    for (final MapEntry(:key, :value) in typography.fonts.entries)
      key: value.family == 'Inter'
          ? value.copyWith(family: _family, source: StratumFontSource.app)
          : value,
  };
  expect(fonts.values.any((font) => font.family == _family), isTrue);
  return theme.copyWith(typography: typography.copyWith(fonts: fonts));
}
