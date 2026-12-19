@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tools/gen_default_theme_yaml_fake.dart';

void main() {
  for (final target in fakeTargets) {
    test('the committed ${target.path} equals the generator output', () {
      final generated = generateDefaultThemeYamlFake(
        File(themePath).readAsStringSync(),
        target,
      );

      expect(
        File(target.path).readAsStringSync() == generated,
        isTrue,
        reason: 'run dart run tools/gen_default_theme_yaml_fake.dart',
      );
    });
  }

  test('a yaml holding the raw string delimiter is refused', () {
    expect(
      () => generateDefaultThemeYamlFake('a: """', fakeTargets.first),
      throwsArgumentError,
    );
  });
}
