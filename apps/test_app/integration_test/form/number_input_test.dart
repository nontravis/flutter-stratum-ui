// Proves, on every engine, that focusing the number input hands the engine a
// numeric text input client the engine accepts with no error, and that under
// a real `MaterialApp`, whose root text editing shortcuts own the arrow keys,
// the Up key still steps the number. What a person's key press then types is
// out of reach of Dart, so the e2e leg owns that.
//
//   flutter test integration_test/form/number_input_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/number_input_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/number_input.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the number input fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: NumberInputFixture()),
);

/// Records each `TextInput.setClient` configuration of the text input
/// channel into the returned list, then passes every message on to the
/// engine, so the engine receives the configuration itself.
List<Map<Object?, Object?>> _recordClients(WidgetTester tester) {
  final configs = <Map<Object?, Object?>>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == SystemChannels.textInput.name && message != null) {
      final call = SystemChannels.textInput.codec.decodeMethodCall(message);
      if (call.method == 'TextInput.setClient') {
        final arguments = call.arguments as List<Object?>;
        configs.add(arguments[1]! as Map<Object?, Object?>);
      }
    }
    return messenger.delegate.send(channel, message);
  };
  addTearDown(() => messenger.allMessagesHandler = null);
  return configs;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('focusing the number input opens a numeric text input and the '
      'Up key steps the number', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final configs = _recordClients(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    expect(configs, isEmpty);

    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.pump();

    expect(configs, hasLength(1));
    final inputType = configs.single['inputType']! as Map<Object?, Object?>;
    expect(inputType['name'], 'TextInputType.number');
    expect(inputType['decimal'], isFalse);
    expect(inputType['signed'], isFalse);

    expect(find.text('$numberInputFixtureValuePrefix 5'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(find.text('$numberInputFixtureValuePrefix 6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
