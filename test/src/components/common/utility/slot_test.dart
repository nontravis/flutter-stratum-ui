import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';

void main() {
  group('StratumSlot', () {
    testWidgets('with no name the label reads ❖ Slot', (tester) async {
      await tester.pumpWidget(themedHost(const StratumSlot()));

      expect(find.text('❖ Slot'), findsOneWidget);
    });
  });
}
