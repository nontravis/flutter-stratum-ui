@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/item_icon_probes.dart';

void main() {
  test('no part of the tab bar is exported from the package', () {
    final exportsOfPart = exportLinesMatching(
      RegExp(r"['/](tab_part|tab_close_button|tabs_indicator)\.dart'"),
    );
    expect(exportsOfPart, isEmpty);
  });
}
