import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/inline_editable_text.dart';

void main() {
  testWidgets('a tap edits the name, a screen-reader tap starts the same '
      'edit, and the commit reaches the echo line', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(
        fixtureId: 'form/inline_editable_text',
        themeController: controller,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        '$inlineEditableTextFixtureEchoPrefix $inlineEditableTextFixtureStart',
      ),
      findsOneWidget,
    );
    expect(find.byType(EditableText), findsNothing);

    tester.semantics.tap(
      find.semantics.byLabel(inlineEditableTextFixtureLabel),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'Launch plan');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(
      find.text('$inlineEditableTextFixtureEchoPrefix Launch plan'),
      findsOneWidget,
    );
    expect(find.byType(EditableText), findsNothing);
    handle.dispose();
  });
}
