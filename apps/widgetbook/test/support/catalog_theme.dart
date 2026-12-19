import 'dart:io';

import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';

/// Reads the package's embedded default `theme.yaml` and the catalog's own
/// `default` layer from disk and returns the merged four theme data, so
/// catalog pages render the theme the catalog app loads at start.
///
/// Parses on the first call in the isolate and returns that one set after, so
/// a test file parses the theme once; a test must not mutate the set.
///
/// Uses `dart:io`, so it runs on the VM only; Chrome-run tests never
/// import this file.
Future<StratumThemeSet> loadDefaultThemeSet() async =>
    _defaultThemeSet ??= _parseDefaultThemeSet();

StratumThemeSet? _defaultThemeSet;

StratumThemeSet _parseDefaultThemeSet() {
  final yaml = File('../../flutter_stratum_ui/assets/themes/default/theme.yaml')
      .readAsStringSync();
  return StratumThemeSet.fromConfig(
    StratumThemeConfig.parse(
      base: StratumThemeSource(
        id: 'stratum-default',
        folder: 'packages/flutter_stratum_ui/assets/themes/default',
        yaml: yaml,
      ),
      layers: [
        StratumThemeSource(
          id: 'default',
          folder: 'assets/themes/default',
          yaml: File('assets/themes/default/theme.yaml').readAsStringSync(),
        ),
      ],
    ),
  );
}
