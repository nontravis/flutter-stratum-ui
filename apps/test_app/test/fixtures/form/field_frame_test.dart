import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/field_frame.dart';

void main() {
  testWidgets('pressing the check swaps the helper text for the error and '
      'the field node reads the error as its hint', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/field_frame', themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(find.text(fieldFrameFixtureHelper), findsOneWidget);
    expect(find.text(fieldFrameFixtureError), findsNothing);

    await tester.tap(find.text(fieldFrameFixtureAction));
    await tester.pumpAndSettle();

    expect(find.text(fieldFrameFixtureHelper), findsNothing);
    expect(find.text(fieldFrameFixtureError), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel(fieldFrameFixtureLabel)).hint,
      fieldFrameFixtureError,
    );
    handle.dispose();
  });
}
