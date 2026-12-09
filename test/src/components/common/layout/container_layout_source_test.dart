@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the builder and its state warn against '
      'color-only state (WCAG 1.4.1)', () {
    for (final path in [
      'lib/src/components/common/layout/container_layout.dart',
      'lib/src/components/common/model/interaction_state.dart',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('(WCAG 1.4.1)'),
        reason: path,
      );
    }
  });
}
