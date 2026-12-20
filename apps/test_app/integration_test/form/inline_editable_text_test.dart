// Proves, on every engine, that under a real `MaterialApp`, whose root
// shortcuts own Enter and Escape, a double tap on the text hands the engine a
// single-line text input client with a done action, Enter commits the typed
// text, Esc cancels an edit and restores the text, and the engine accepts the
// semantics tree with no error. What a screen reader then says is out of
// reach of Dart, so the e2e leg owns that.
//
//   flutter test integration_test/form/inline_editable_text_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/inline_editable_text_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/inline_editable_text.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the inline editable text fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: InlineEditableTextFixture()),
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

/// Double taps [target]: two taps inside the double tap window.
Future<void> _doubleTap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pump(kDoubleTapMinTime);
  await tester.tap(target);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a double tap opens a single-line text input with a done action, Enter '
    'commits the text, and Esc restores it',
    (tester) async {
      final controller = await StratumThemeController.preload();
      addTearDown(controller.dispose);
      final configs = _recordClients(tester);
      await tester.pumpWidget(_app(controller));
      await tester.pump();
      expect(configs, isEmpty);

      await _doubleTap(tester, find.text(inlineEditableTextFixtureStart));
      await tester.pump();
      await tester.pump();
      expect(configs, hasLength(1));
      final inputType = configs.single['inputType']! as Map<Object?, Object?>;
      expect(inputType['name'], 'TextInputType.text');
      expect(configs.single['inputAction'], 'TextInputAction.done');
      tester.binding.defaultBinaryMessenger.allMessagesHandler = null;

      await tester.enterText(find.byType(EditableText), 'Launch plan');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(
        find.text('$inlineEditableTextFixtureEchoPrefix Launch plan'),
        findsOneWidget,
      );
      expect(find.byType(EditableText), findsNothing);

      await _doubleTap(tester, find.text('Launch plan'));
      await tester.pump();
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'Other');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.byType(EditableText), findsNothing);
      expect(
        find.text('$inlineEditableTextFixtureEchoPrefix Launch plan'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
