// Proves, on every engine, that focusing the combobox hands the engine a
// plain text input client the engine accepts with no error, and that under a
// real `MaterialApp`, whose root text editing shortcuts own the arrow keys,
// the Down key still opens the list. What a
// person's key press then types is out of reach of Dart, so the e2e leg owns
// that.
//
//   flutter test integration_test/form/combobox_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/combobox_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/combobox.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the combobox fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: ComboboxFixture()),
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

  testWidgets('focusing the combobox hands the engine a plain text input '
      'client', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final configs = _recordClients(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    expect(configs, isEmpty);

    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();

    expect(configs, hasLength(1));
    final inputType = configs.single['inputType']! as Map<Object?, Object?>;
    expect(inputType['name'], 'TextInputType.text');
    expect(tester.takeException(), isNull);
  });

  testWidgets('under a real MaterialApp the Down key opens a closed list', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'be');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Berlin'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(find.text('Berlin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
