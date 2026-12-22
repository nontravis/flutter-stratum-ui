import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/text_area.dart';

void main() {
  testWidgets('typing two lines counts two lines and the field node reads as '
      'a multiline text field', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/text_area', themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(find.text(textAreaFixturePlaceholder), findsOneWidget);
    expect(find.text('$textAreaFixtureLinesPrefix 1'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'one\ntwo');
    await tester.pumpAndSettle();

    expect(find.text(textAreaFixturePlaceholder), findsNothing);
    expect(find.text('$textAreaFixtureLinesPrefix 2'), findsOneWidget);
    final node = tester.getSemantics(
      find.bySemanticsLabel(textAreaFixtureLabel),
    );
    expect(node.getSemanticsData().flagsCollection.isMultiline, isTrue);
    handle.dispose();
  });
}
