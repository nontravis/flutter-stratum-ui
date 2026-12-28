import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';

const _fixtureId = 'feedback/unsaved_changes_guard';
const _alertTitle = 'Leave without saving?';

Future<void> _openFixture(WidgetTester tester) async {
  // The theme preload reads assets, which needs real time, not fake async.
  final controller = await tester.runAsync(
    () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
  );
  addTearDown(controller!.dispose);
  await tester.pumpWidget(
    FixtureApp(fixtureId: _fixtureId, themeController: controller),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mark unsaved, then back, opens the alert', (tester) async {
    await _openFixture(tester);

    await tester.tap(find.text('Mark unsaved'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(_alertTitle), findsOneWidget);
  });

  testWidgets('mark saved after unsaved, then back, asks nothing', (
    tester,
  ) async {
    await _openFixture(tester);

    await tester.tap(find.text('Mark unsaved'));
    await tester.tap(find.text('Mark saved'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to save'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(_alertTitle), findsNothing);
  });
}
