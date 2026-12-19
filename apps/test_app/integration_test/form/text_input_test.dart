// Proves, on every engine, that focusing a text input hands the engine a
// single-line text input client whose action key is done, and that a field
// that hides its text hands it one marked obscured, with no error, and so
// does a field that wraps its value over three lines. A soft keyboard then
// offers Done, not a line break, and a password keyboard opens for the hidden
// field. What a person's key press then types is out of
// reach of Dart, so the e2e leg owns that.
//
//   flutter test integration_test/form/text_input_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/text_input_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/text_input.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the text input fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: TextInputFixture()),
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

/// Opens the fixture, focuses the field [field] finds, and returns the
/// configuration the engine received for it.
Future<Map<Object?, Object?>> _focusedClient(
  WidgetTester tester,
  Finder field,
) async {
  final controller = await StratumThemeController.preload();
  addTearDown(controller.dispose);
  final configs = _recordClients(tester);
  await tester.pumpWidget(_app(controller));
  await tester.pump();
  expect(configs, isEmpty);

  await tester.tap(field);
  await tester.pump();
  await tester.pump();

  expect(configs, isNotEmpty);
  expect(tester.takeException(), isNull);
  return configs.last;
}

/// The fixture's first field, the one that shows its text.
Finder get _shownField => find.byType(EditableText).first;

/// The fixture's field that wraps its value over three lines.
Finder get _wrappingField => find.byType(EditableText).at(2);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('focusing a text input opens a single-line text input', (
    tester,
  ) async {
    final config = await _focusedClient(tester, _shownField);
    final inputType = config['inputType']! as Map<Object?, Object?>;
    expect(inputType['name'], 'TextInputType.text');
  });

  testWidgets('focusing a text input opens the text input with a done '
      'action', (tester) async {
    final config = await _focusedClient(tester, _shownField);
    expect(config['inputAction'], 'TextInputAction.done');
  });

  testWidgets('focusing a text input that shows its text opens the text '
      'input unobscured', (tester) async {
    final config = await _focusedClient(tester, _shownField);
    expect(config['obscureText'], isFalse);
  });

  testWidgets('focusing a text input that wraps its value opens a single-line '
      'text input with a done action', (tester) async {
    final config = await _focusedClient(tester, _wrappingField);
    final inputType = config['inputType']! as Map<Object?, Object?>;
    expect(inputType['name'], 'TextInputType.text');
    expect(config['inputAction'], 'TextInputAction.done');
  });

  testWidgets('focusing a text input that hides its text opens the text '
      'input obscured', (tester) async {
    final config = await _focusedClient(
      tester,
      find.byType(EditableText).at(1),
    );
    expect(config['obscureText'], isTrue);
  });
}
