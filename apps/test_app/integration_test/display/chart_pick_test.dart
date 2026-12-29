// Proves, on every engine, what the platform decides of picking on a chart:
// that under a real `MaterialApp`, whose root shortcuts own Tab, the arrow
// keys, and Enter, the keys reach the chart, and that the pick shows on the
// legend entry tied to it. What a browser then says of the entry is out of
// reach of Dart, so the e2e leg owns that.
//
//   flutter test integration_test/display/chart_pick_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/chart_pick_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/display/chart_pick.dart';

import '../common/support/physical_key.dart';

/// The border that only the legend entry of the picked item draws.
Finder _entryBorder(String label) => find.descendant(
  of: find.widgetWithText(StratumChartLegend, label),
  matching: find.byWidgetPredicate(
    (widget) => switch (widget) {
      DecoratedBox(decoration: BoxDecoration(border: _?)) => true,
      _ => false,
    },
  ),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('under a real app Enter picks, and the entry shows it', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload(
      googleFontsTimeout: Duration.zero,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'display/chart_pick', themeController: controller),
    );
    await tester.pumpAndSettle();
    expect(_entryBorder(chartPickFixtureDayEntry), findsNothing);

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
    for (var day = 0; day <= chartPickFixtureEntryDay; day++) {
      await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      find.text(
        '$chartPickFixturePickedPrefix '
        '${chartPickFixtureWords(chartPickFixtureEntryDay)}',
      ),
      findsOneWidget,
    );
    expect(_entryBorder(chartPickFixtureDayEntry), findsOneWidget);
    expect(_entryBorder(chartPickFixtureLine), findsNothing);
  });
}
