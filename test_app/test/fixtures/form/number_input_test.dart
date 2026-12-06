import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/number_input.dart';

void main() {
  testWidgets('stepping with a chip and typing both reach the echo line and '
      'the field node reads as an adjustable value', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/number_input', themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(find.text('$numberInputFixtureValuePrefix 5'), findsOneWidget);

    tester.semantics.tap(
      find.semantics.byLabel('Increase $numberInputFixtureLabel'),
    );
    await tester.pumpAndSettle();
    expect(find.text('$numberInputFixtureValuePrefix 6'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), '9');
    await tester.pumpAndSettle();
    expect(find.text('$numberInputFixtureValuePrefix 9'), findsOneWidget);

    final data = tester
        .getSemantics(find.bySemanticsLabel(numberInputFixtureLabel))
        .getSemanticsData();
    expect(data.increasedValue, '10');
    expect(data.decreasedValue, '8');
    expect(data.hasAction(SemanticsAction.increase), isTrue);
    expect(data.hasAction(SemanticsAction.decrease), isTrue);
    handle.dispose();
  });
}
