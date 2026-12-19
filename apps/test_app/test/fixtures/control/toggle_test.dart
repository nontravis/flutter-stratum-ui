import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/control/toggle.dart';

void main() {
  testWidgets('a tap switches the first toggle and the echo line follows, the '
      'mixed and loading toggles read their values, and the loading toggle '
      'reports no change', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'control/toggle', themeController: controller),
    );
    // The loading toggle's spinner never settles, so the test pumps frames.
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('$toggleFixtureSwitchPrefix off'), findsOneWidget);
    expect(find.semantics.byValue('Partly on'), findsOneWidget);
    expect(find.semantics.byValue('Saving'), findsOneWidget);

    tester.semantics.tap(find.semantics.byLabel(toggleFixtureSwitchLabel));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('$toggleFixtureSwitchPrefix on'), findsOneWidget);

    tester.semantics.tap(find.semantics.byValue('Saving'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('$toggleFixtureLoadingPrefix 0'), findsOneWidget);
    handle.dispose();
  });
}
