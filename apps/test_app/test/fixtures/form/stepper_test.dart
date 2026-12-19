import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumThemeController;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_test_app/fixture_app.dart';
import 'package:stratum_ui_test_app/fixtures/form/stepper.dart';

void main() {
  testWidgets('stepping with a button and a screen-reader action both reach '
      'the echo line and the value node reads the unit', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await tester.runAsync(
      () => StratumThemeController.preload(googleFontsTimeout: Duration.zero),
    );
    addTearDown(controller!.dispose);
    await tester.pumpWidget(
      FixtureApp(fixtureId: 'form/stepper', themeController: controller),
    );
    await tester.pumpAndSettle();

    expect(find.text('$stepperFixtureValuePrefix 2'), findsOneWidget);

    tester.semantics.tap(
      find.semantics.byLabel('Increase $stepperFixtureUnit'),
    );
    await tester.pumpAndSettle();
    expect(find.text('$stepperFixtureValuePrefix 3'), findsOneWidget);

    final data = find.semantics
        .byValue('3 $stepperFixtureUnit')
        .evaluate()
        .single
        .getSemanticsData();
    expect(data.increasedValue, '4 $stepperFixtureUnit');
    expect(data.decreasedValue, '2 $stepperFixtureUnit');
    expect(data.hasAction(SemanticsAction.increase), isTrue);
    expect(data.hasAction(SemanticsAction.decrease), isTrue);

    tester.semantics.increase(find.semantics.byValue('3 $stepperFixtureUnit'));
    await tester.pumpAndSettle();
    expect(find.text('$stepperFixtureValuePrefix 4'), findsOneWidget);
    handle.dispose();
  });
}
