import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/display/tag.dart';

void main() {
  testWidgets('pressing the close button takes the tag out and shows the '
      'empty line', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'display/tag', themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Remove $tagFixtureName'), findsOneWidget);
    expect(find.text(tagFixtureEmptyLabel), findsNothing);

    await tester.tap(find.bySemanticsLabel('Remove $tagFixtureName'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Remove $tagFixtureName'), findsNothing);
    expect(find.text(tagFixtureEmptyLabel), findsOneWidget);
    handle.dispose();
  });
}
