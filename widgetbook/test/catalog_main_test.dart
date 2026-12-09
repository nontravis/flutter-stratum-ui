// ignore_for_file: implementation_imports
import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/main.dart' as catalog;

void main() {
  testWidgets(
    'the catalog turns the always-visible slot switch on as it starts',
    (tester) async {
      addTearDown(() => StratumSlot.alwaysVisible = false);

      await tester.runAsync(catalog.main);
      await tester.pump();

      expect(StratumSlot.alwaysVisible, isTrue);
    },
  );

  testWidgets(
    'the catalog hooks the keyboard-only focus ring rule as it starts',
    (tester) async {
      addTearDown(() => StratumSlot.alwaysVisible = false);

      await tester.runAsync(catalog.main);
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.down(const Offset(2, 2)));
      await tester.sendEventToBinding(pointer.up());

      expect(FocusVisibility.instance.value, isFalse);
    },
  );
}
