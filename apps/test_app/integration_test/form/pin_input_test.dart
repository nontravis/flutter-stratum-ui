// Proves, on every engine, that focusing a code field hands the engine a
// number input client with one-time-code autofill, obscured only when the
// field is secure, that an edit of the engine that replaces the text fills the
// code, and that a new error hands the engine one announcement. The edit is
// the message an autofill makes the engine send; a paste by the keys needs a
// real browser, so the e2e leg owns that.
//
//   flutter test integration_test/form/pin_input_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/pin_input_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/pin_input.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the pin input fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: PinInputFixture()),
);

Future<void> _pumpFixture(WidgetTester tester) async {
  final controller = await StratumThemeController.preload();
  addTearDown(controller.dispose);
  await tester.pumpWidget(_app(controller));
  await tester.pump();
}

/// What the framework told the engine's text input, recorded by
/// [_recordInput].
class _InputTraffic {
  /// The id of the client the framework opened last.
  int? clientId;

  /// The configuration of each client the framework opened, in order.
  final List<Map<Object?, Object?>> configs = [];
}

/// Records each `TextInput.setClient` call of the text input channel, then
/// passes every message on to the engine, so the engine receives it itself.
_InputTraffic _recordInput(WidgetTester tester) {
  final traffic = _InputTraffic();
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == SystemChannels.textInput.name && message != null) {
      final call = SystemChannels.textInput.codec.decodeMethodCall(message);
      if (call.method == 'TextInput.setClient') {
        final arguments = call.arguments as List<Object?>;
        traffic.clientId = arguments[0]! as int;
        traffic.configs.add(arguments[1]! as Map<Object?, Object?>);
      }
    }
    return messenger.delegate.send(channel, message);
  };
  addTearDown(() => messenger.allMessagesHandler = null);
  return traffic;
}

/// Records each `announce` message of the accessibility channel into the
/// returned list, then passes every message on to the engine, so the engine
/// receives the announcement itself.
List<String> _recordAnnouncements(WidgetTester tester) {
  final events = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == SystemChannels.accessibility.name && message != null) {
      final map =
          SystemChannels.accessibility.codec.decodeMessage(message)! as Map;
      if (map['type'] == 'announce') {
        events.add((map['data'] as Map)['message'] as String);
      }
    }
    return messenger.delegate.send(channel, message);
  };
  addTearDown(() => messenger.allMessagesHandler = null);
  return events;
}

/// Delivers what the engine sends when its input's text becomes [text].
Future<void> _engineEdit(WidgetTester tester, int clientId, String text) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.textInput.name,
    SystemChannels.textInput.codec.encodeMethodCall(
      MethodCall('TextInputClient.updateEditingState', [
        clientId,
        {
          'text': text,
          'selectionBase': text.length,
          'selectionExtent': text.length,
          'selectionAffinity': 'TextAffinity.downstream',
          'selectionIsDirectional': false,
          'composingBase': -1,
          'composingExtent': -1,
        },
      ]),
    ),
    (_) {},
  );
  await tester.pump();
}

Future<void> _focus(WidgetTester tester, Finder field) async {
  await tester.tap(field);
  await tester.pump();
  await tester.pump();
}

/// The fixture's field that shows its digits.
Finder get _plainField => find.byType(StratumPinInput).first;

/// The fixture's field that hides its digits.
Finder get _secureField => find.byType(StratumPinInput).last;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('focusing a code field opens a number input with one-time-code '
      'autofill, obscured only when secure', (tester) async {
    final traffic = _recordInput(tester);
    await _pumpFixture(tester);
    expect(traffic.configs, isEmpty);

    for (final (field, isSecure) in [
      (_plainField, false),
      (_secureField, true),
    ]) {
      traffic.configs.clear();
      await _focus(tester, field);

      final config = traffic.configs.last;
      final inputType = config['inputType']! as Map<Object?, Object?>;
      expect(inputType['name'], 'TextInputType.number');
      final autofill = config['autofill']! as Map<Object?, Object?>;
      expect(autofill['hints'], [AutofillHints.oneTimeCode]);
      expect(config['obscureText'], isSecure);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('an engine edit that replaces the text fills the code', (
    tester,
  ) async {
    final traffic = _recordInput(tester);
    await _pumpFixture(tester);
    await _focus(tester, _plainField);

    await _engineEdit(tester, traffic.clientId!, '12');
    for (final digit in ['1', '2']) {
      expect(
        find.descendant(of: _plainField, matching: find.text(digit)),
        findsOneWidget,
      );
    }
    await _engineEdit(tester, traffic.clientId!, '654321');

    expect(find.text('$pinInputFixtureCompletedPrefix 654321'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new error reaches the engine as one announcement', (
    tester,
  ) async {
    final events = _recordAnnouncements(tester);
    await _pumpFixture(tester);
    expect(events, isEmpty);

    await tester.tap(find.text(pinInputFixtureAction));
    await tester.pump();
    await tester.pump();
    // The same error set again is not news.
    await tester.tap(find.text(pinInputFixtureAction));
    await tester.pump();
    await tester.pump();

    expect(events, [pinInputFixtureError]);
    expect(tester.takeException(), isNull);
  });
}
