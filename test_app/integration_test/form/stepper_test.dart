// Proves, on every engine, that under a real `MaterialApp`, whose root
// shortcuts own Tab and the arrow keys, Tab reaches the stepper, the Up, End,
// and Down keys still step the number, a button press steps it, and the engine
// accepts the stepper's semantics tree with no error. What a screen
// reader then says is out of reach of Dart, so the e2e leg owns that.
//
//   flutter test integration_test/form/stepper_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/stepper_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/stepper.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the stepper fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: StepperFixture()),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Tab reaches the stepper and the Up, End, and Down keys and a '
      'button press step the number', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    expect(find.text('$stepperFixtureValuePrefix 2'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(find.text('$stepperFixtureValuePrefix 3'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(find.text('$stepperFixtureValuePrefix 10'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(find.text('$stepperFixtureValuePrefix 9'), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is Icon && widget.icon == PhosphorIconsRegular.minus,
      ),
    );
    await tester.pump();
    expect(find.text('$stepperFixtureValuePrefix 8'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
