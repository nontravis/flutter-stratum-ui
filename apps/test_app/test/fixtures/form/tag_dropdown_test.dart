import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumTagDropdown, StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/tag_dropdown.dart';

void main() {
  testWidgets('the button picks the next skill and the field shows one more '
      'picked skill', (tester) async {
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/tag_dropdown', themeController: controller),
    );
    await tester.pumpAndSettle();

    int picked() => tester
        .widget<StratumTagDropdown<int>>(find.byType(StratumTagDropdown<int>))
        .value
        .length;
    expect(picked(), 1);

    await tester.tap(find.text(tagDropdownFixtureAction));
    await tester.pumpAndSettle();
    expect(picked(), 2);
  });
}
