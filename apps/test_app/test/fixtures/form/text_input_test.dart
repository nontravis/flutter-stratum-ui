import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/text_input.dart';

Finder get _email => find.byType(EditableText).first;

Finder get _password => find.byType(EditableText).at(1);
Finder get _notes => find.byType(EditableText).at(2);

void main() {
  testWidgets('submitting the value, pressing an item, and clearing the field '
      'each update the fixture', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/text_input', themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(find.text(textInputFixturePlaceholder), findsOneWidget);
    expect(find.text('$textInputFixtureSubmittedPrefix -'), findsOneWidget);
    expect(find.text('$textInputFixturePressedPrefix -'), findsOneWidget);

    await tester.enterText(_email, 'ann@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(
      find.text('$textInputFixtureSubmittedPrefix ann@example.com'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel(textInputFixtureRightLabel));
    await tester.pumpAndSettle();
    expect(
      find.text('$textInputFixturePressedPrefix $textInputFixtureRightLabel'),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel(textInputFixtureLeftLabel));
    await tester.pumpAndSettle();
    expect(
      find.text('$textInputFixturePressedPrefix $textInputFixtureLeftLabel'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Clear $textInputFixtureLabel'));
    await tester.pumpAndSettle();
    expect(find.text(textInputFixturePlaceholder), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the password field hides its text and the email field does '
      'not', (tester) async {
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/text_input', themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<EditableText>(_email).obscureText, isFalse);
    expect(tester.widget<EditableText>(_password).obscureText, isTrue);
  });

  testWidgets('Enter in the notes field wraps nothing and sends the value to '
      'its line', (tester) async {
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/text_input', themeController: controller),
    );
    await tester.pumpAndSettle();
    expect(find.text('$textInputFixtureNotesSentPrefix -'), findsOneWidget);

    await tester.enterText(_notes, 'a note');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(
      find.text('$textInputFixtureNotesSentPrefix a note'),
      findsOneWidget,
    );
    expect(tester.widget<EditableText>(_notes).controller.text, 'a note');
  });
}
