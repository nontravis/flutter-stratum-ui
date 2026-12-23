@TestOn('browser')
library;

import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

Widget _button(VoidCallback onPressed) => themedHost(
  ClearButton(
    label: 'Clear',
    onPressed: onPressed,
    size: WidgetSize.large,
    side: 36,
    glyphSize: 24,
    boxHeight: 48,
  ),
);

void main() {
  group('ClearButton on web', () {
    testWidgets('on web a press runs the clear one event-loop turn later, '
        "after the engine's pending blur", (tester) async {
      var presses = 0;
      await tester.pumpWidget(_button(() => presses++));

      await tester.tap(find.byType(ClearButton));
      expect(presses, 0);

      await tester.pump(Duration.zero);
      expect(presses, 1);
    });

    testWidgets('on web a press whose button leaves the tree before that turn '
        'clears nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(_button(() => presses++));

      await tester.tap(find.byType(ClearButton));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);

      expect(presses, 0);
      expect(tester.takeException(), isNull);
    });
  });
}
