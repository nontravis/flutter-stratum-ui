@TestOn('browser')
library;

import 'package:flutter_stratum_ui_media/src/web_activation_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media/src/web_activation_web.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a page nobody pressed reports no activation', () {
    expect(hasPageActivation(), isFalse);
  });
}
