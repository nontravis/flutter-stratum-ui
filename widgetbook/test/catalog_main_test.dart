import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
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
}
