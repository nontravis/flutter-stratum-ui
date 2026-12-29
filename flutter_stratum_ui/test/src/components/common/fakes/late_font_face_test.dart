import 'package:flutter_test/flutter_test.dart';

import 'late_font_face.dart';

void main() {
  testWidgets('a family a theme draws in is refused, so no font outlives its '
      'test into the widths of the next', (tester) async {
    await expectLater(registerRealFace(tester, 'Inter'), throwsArgumentError);
  });
}
