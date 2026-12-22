import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/control/chat_message_input.dart';

void main() {
  testWidgets('sending a typed message adds it to the echo line and clears '
      'the field', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(
        fixtureId: 'control/chat_message_input',
        themeController: controller,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('$chatMessageInputFixtureSentPrefix 0'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'hello');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Send'));
    await tester.pumpAndSettle();

    expect(
      find.text('$chatMessageInputFixtureSentPrefix 1 hello'),
      findsOneWidget,
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      isEmpty,
    );
    handle.dispose();
  });
}
