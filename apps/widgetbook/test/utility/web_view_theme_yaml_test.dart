@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'web_view_theme_yaml.g.dart';

void main() {
  test('defaultThemeYaml equals the package default theme.yaml', () {
    expect(
      defaultThemeYaml,
      File('../../flutter_stratum_ui/assets/themes/default/theme.yaml')
          .readAsStringSync(),
    );
  });
}
