@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/item_icon_probes.dart';

void main() {
  test('no part of the tree view is exported from the package', () {
    final exportsOfPart = exportLinesMatching(
      RegExp(
        r"['/](tree_view_row|tree_view_keys|tree_view_refocus|tree_expand_button|tree_level_space)\.dart'",
      ),
    );
    expect(exportsOfPart, isEmpty);
  });
}
