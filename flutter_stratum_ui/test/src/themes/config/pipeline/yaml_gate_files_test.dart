@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_stratum_ui/src/themes/config/pipeline/load_yaml_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final path in [
    'assets/themes/default/theme.yaml',
    '../apps/example/assets/remote_themes/ocean/theme.yaml',
    '../apps/example/assets/remote_themes/sunset/theme.yaml',
    'pubspec.yaml',
    '../apps/example/pubspec.yaml',
  ]) {
    test('the committed file $path passes the '
        'gate', () {
      expect(
        () => checkYamlGate(File(path).readAsStringSync()),
        returnsNormally,
      );
    });
  }
}
