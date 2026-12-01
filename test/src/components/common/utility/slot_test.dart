import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/assertion_matchers.dart';
import '../fakes/fake_stratum_theme.dart';

void main() {
  group('StratumSlot', () {
    testWidgets('with no name the label reads ❖ Slot', (tester) async {
      await tester.pumpWidget(themedHost(const StratumSlot()));

      expect(find.text('❖ Slot'), findsOneWidget);
    });

    test('an empty name asserts in debug builds', () {
      var name = 'Avatar';
      name = '';
      expect(
        () => StratumSlot(name: name),
        throwsAssertionNaming('StratumSlot.name'),
      );
    });

    testWidgets('draws a 1 px 4-on 2-off dash inside its box, outer corner 6', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(const StratumSlot()));

      final options =
          tester.widget<DottedBorder>(find.byType(DottedBorder)).options
              as RoundedRectDottedBorderOptions;
      final halfStroke = options.strokeWidth / 2;

      expect(options.strokeWidth, 1);
      expect(options.dashPattern, [4, 2]);
      expect(options.borderPadding, EdgeInsets.all(halfStroke));
      expect(options.radius.x + halfStroke, 6);
    });
  });
}
