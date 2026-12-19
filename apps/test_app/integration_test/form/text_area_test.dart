// Proves, on every engine, that focusing the text area hands the engine a
// text input client that is multiline with a newline action, and that the
// engine accepts it with no error, so a soft keyboard offers a line break
// and Enter never reads as a submit. What a person's key press then types
// is out of reach of Dart, so the e2e leg owns that.
//
//   flutter test integration_test/form/text_area_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/text_area_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/text_area.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the text area fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: TextAreaFixture()),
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

  testWidgets('focusing the text area opens a multiline text input with a '
      'newline action', (tester) async {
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
    expect(inputType['name'], 'TextInputType.multiline');
    expect(configs.single['inputAction'], 'TextInputAction.newline');
    expect(tester.takeException(), isNull);
  });
}
