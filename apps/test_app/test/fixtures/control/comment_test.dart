import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/control/comment.dart';

void main() {
  testWidgets('a like tap sets the own reaction and the echo line follows, a '
      'second tap clears it', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'control/comment', themeController: controller),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('$commentFixtureReactionPrefix none'), findsOneWidget);
    final like = find.semantics.byLabel(
      "Like $commentFixtureAuthor's comment, 10 likes",
    );
    tester.semantics.tap(like);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('$commentFixtureReactionPrefix like'), findsOneWidget);

    tester.semantics.tap(
      find.semantics.byLabel("Like $commentFixtureAuthor's comment, 11 likes"),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('$commentFixtureReactionPrefix none'), findsOneWidget);
    handle.dispose();
  });
}
