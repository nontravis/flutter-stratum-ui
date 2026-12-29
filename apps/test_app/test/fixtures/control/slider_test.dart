import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/control/slider.dart';

void main() {
  testWidgets('the slider starts at 40 and an increase moves it to 50', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'control/slider', themeController: controller),
    );
    await tester.pumpAndSettle();
    final slider = find.semantics.byLabel(sliderFixtureLabel);
    expect(slider.evaluate().single.value, '40');

    tester.semantics.increase(slider);
    await tester.pumpAndSettle();

    expect(slider.evaluate().single.value, '50');
    handle.dispose();
  });
}
