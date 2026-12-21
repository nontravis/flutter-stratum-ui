// Proves, on every engine, that focusing the combobox hands the engine a
// plain text input client the engine accepts with no error, and that under a
// real `MaterialApp`, whose root text editing shortcuts own the arrow keys,
// the Down key still opens the list, and that on a phone window the Tab key
// moves focus between the sheet's text field and its drag handle and never
// closes the sheet, and the arrow keys, Enter, and Esc still work in the
// sheet's text field. What a person's key press then types is out of reach of
// Dart, so the e2e leg owns that.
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

/// The id of the text input client the engine holds, as the framework last
/// handed it over.
class _ClientTracker {
  int? id;
}

/// Tracks the client id of each `TextInput.setClient` message of the text
/// input channel, then passes every message on to the engine. Never use it
/// with [_recordClients] in one test: both own the messenger's handler.
_ClientTracker _trackClient(WidgetTester tester) {
  final tracker = _ClientTracker();
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == SystemChannels.textInput.name && message != null) {
      final call = SystemChannels.textInput.codec.decodeMethodCall(message);
      if (call.method == 'TextInput.setClient') {
        tracker.id = (call.arguments as List<Object?>)[0]! as int;
      }
    }
    return messenger.delegate.send(channel, message);
  };
  addTearDown(() => messenger.allMessagesHandler = null);
  return tracker;
}

/// Presses Escape. On macOS the framework maps Escape in a text field to an
/// intent that waits for the engine's `cancelOperation:` selector, which a
/// real key press sends and `sendKeyEvent` does not, so the selector is
/// delivered here, as `MacOSTestTextInputKeyHandler` does for a widget test.
Future<void> _pressEscape(WidgetTester tester, _ClientTracker client) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.textInput.name,
      SystemChannels.textInput.codec.encodeMethodCall(
        MethodCall('TextInputClient.performSelectors', <Object?>[
          client.id,
          <String>['cancelOperation:'],
        ]),
      ),
      (_) {},
    );
  }
  await tester.pumpAndSettle();
}

/// A window of [size] logical px, restored when the test ends.
void _window(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _tablet = Size(900, 700);
const _phone = Size(390, 844);

/// The text fields that hold primary focus.
Iterable<EditableText> _focusedFields(WidgetTester tester) => tester
    .widgetList<EditableText>(find.byType(EditableText))
    .where((field) => field.focusNode.hasFocus);

/// The focus node of the open sheet's drag handle, the one focusable node
/// under the control that dismisses the sheet.
FocusNode _handleNode(WidgetTester tester) {
  final handle = find.byWidgetPredicate(
    (widget) =>
        widget is ContainerLayout && widget.semantics?.label == 'Dismiss',
  );
  return tester
      .widgetList<Focus>(
        find.descendant(of: handle, matching: find.byType(Focus)),
      )
      .map((focus) => focus.focusNode)
      .whereType<FocusNode>()
      .firstWhere((node) => node.canRequestFocus);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('focusing the combobox hands the engine a plain text input '
      'client', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    _window(tester, _tablet);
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
    _window(tester, _tablet);
    final client = _trackClient(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'be');
    await tester.pumpAndSettle();
    await _pressEscape(tester, client);
    expect(find.text('Berlin'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(find.text('Berlin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone window a tap on the field raises the keyboard only '
      'for the sheet field', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    _window(tester, _phone);
    final configs = _recordClients(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();

    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();

    expect(find.byType(EditableText), findsNWidgets(2));
    expect(_focusedFields(tester), hasLength(1));
    expect(_focusedFields(tester).single.readOnly, isFalse);
    // The engine may take a client for a read-only field too; only the
    // sheet's field asks for editing.
    expect(configs.where((config) => config['readOnly'] != true), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone window a typed character opens the sheet holding '
      'it', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    _window(tester, _phone);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyB, character: 'b');
    await tester.pumpAndSettle();

    expect(find.byType(EditableText), findsNWidgets(2));
    expect(_focusedFields(tester).single.controller.text, 'b');
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone window under a real MaterialApp the Tab key cycles '
      'the sheet text field and its drag handle and keeps the sheet open', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    _window(tester, _phone);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsNWidgets(2));
    expect(_focusedFields(tester), hasLength(1));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(find.byType(EditableText), findsNWidgets(2));
    expect(_handleNode(tester).hasPrimaryFocus, isTrue);
    expect(_focusedFields(tester), isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(find.byType(EditableText), findsNWidgets(2));
    expect(_focusedFields(tester), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone window under a real MaterialApp Down moves the '
      'highlight, Enter picks, and Esc closes the sheet', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    _window(tester, _phone);
    final client = _trackClient(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(ModalLayout),
        matching: find.byType(EditableText),
      ),
      'be',
    );
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.byType(EditableText), findsOneWidget);
    expect(find.text('$comboboxFixturePickedPrefix Bern'), findsOneWidget);

    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsNWidgets(2));

    await _pressEscape(tester, client);

    expect(find.byType(EditableText), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
