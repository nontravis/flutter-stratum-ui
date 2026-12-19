@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/item_icon_probes.dart';

void main() {
  test('no part of the breadcrumb is exported from the package', () {
    final exportsOfPart = exportLinesMatching(
      RegExp(r"['/]breadcrumb_(section|separator)\.dart'"),
    );
    expect(exportsOfPart, isEmpty);
  });
}
