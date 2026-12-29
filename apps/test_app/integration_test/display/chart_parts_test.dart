// Proves, on every engine, what the platform decides of the parts of a chart:
// that a finger in the strip above a low share bar, outside its box, reaches
// the bar, and that under a real `MaterialApp`, whose root shortcuts own Tab
// and the arrow keys, Down moves from a slice of a pie to a part of it.
//
//   flutter test integration_test/display/chart_parts_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/chart_parts_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/display/chart_parts.dart';

import '../common/support/physical_key.dart';

/// The words in the center of the pie, which name what it reads.
Finder _inPie(String words) => find.descendant(
  of: find.byType(StratumPieChart),
  matching: find.text(words),
);

Finder _readLine(String words) =>
    find.text('$chartPartsFixtureReadPrefix $words');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a finger above the low bar reads its part on this engine, and Down moves '
    'to a part',
    (tester) async {
      final controller = await StratumThemeController.preload(
        googleFontsTimeout: Duration.zero,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        FixtureApp(
          fixtureId: 'display/chart_parts',
          themeController: controller,
        ),
      );
      await tester.pumpAndSettle();

      final bar = tester.getRect(find.byType(StratumShareBar));
      expect(bar.height, 8);
      expect(_readLine(chartPartsFixtureNothingRead), findsOneWidget);
      // Inside the strip of every platform, the narrowest being 24 px high.
      await tester.tapAt(bar.topLeft + const Offset(40, -6));
      await tester.pumpAndSettle();
      expect(_readLine(chartPartsFixtureShare), findsOneWidget);

      // A browser with semantics on focuses the first stop of a new page, the
      // pie, so Tab would go on to the bar.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_inPie(chartPartsFixtureSlice), findsOneWidget);

      await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_inPie(chartPartsFixtureSlicePart), findsOneWidget);
    },
  );
}
