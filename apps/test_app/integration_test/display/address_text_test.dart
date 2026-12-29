// Proves that a press on a code puts the whole code on the system's clipboard,
// and, on every engine, that a copy hands the engine one announcement of how it
// ended, with no error from the engine that receives it. The engine sends no
// reply to an announcement, so what a live screen reader says is out of reach
// of Dart.
//
// A browser takes a copy only from a real key or click, never from a tap made in
// Dart, so on the web the first test is skipped and the second may hear
// "Copy failed"; test_e2e/display/test_address_text.py clicks there and reads
// the browser's clipboard.
//
//   flutter test integration_test/display/address_text_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/address_text_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _code = '0x6885f05b7DD75c45812Bb8828c0F3E5592a74123';

/// How the copies of one test ended, in order.
class _Outcomes {
  int copies = 0;
  final List<Object> errors = [];

  bool get isAnswered => copies + errors.length > 0;
}

/// A real `MaterialApp`, holding one short [StratumAddressText].
Widget _app(StratumThemeController controller, _Outcomes outcomes) =>
    MaterialApp(
      builder: (context, child) => StratumThemeApplication.controlled(
        controller: controller,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Material(
        child: Center(
          child: StratumAddressText(
            _code,
            prefix: '0x',
            onCopied: () => outcomes.copies++,
            onCopyFailed: outcomes.errors.add,
          ),
        ),
      ),
    );

/// Records each `announce` message of the accessibility channel into the
/// returned list, then passes every message on to the engine, so the engine
/// receives the announcement itself.
List<String> _record(WidgetTester tester) {
  final events = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == SystemChannels.accessibility.name) {
      final map =
          SystemChannels.accessibility.codec.decodeMessage(message)! as Map;
      if (map['type'] == 'announce') {
        events.add('announce: ${(map['data'] as Map)['message']}');
      }
    }
    return messenger.delegate.send(channel, message);
  };
  addTearDown(() => messenger.allMessagesHandler = null);
  return events;
}

/// Presses the code and waits for the platform's clipboard to answer.
Future<void> _copy(WidgetTester tester, _Outcomes outcomes) async {
  await tester.tap(find.byType(StratumAddressText));
  for (var frame = 0; frame < 100 && !outcomes.isAnswered; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a press puts the whole code on the system clipboard', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final outcomes = _Outcomes();
    await tester.pumpWidget(_app(controller, outcomes));
    await tester.pumpAndSettle();

    await _copy(tester, outcomes);

    expect(outcomes.errors, isEmpty);
    expect(outcomes.copies, 1);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    expect(data?.text, _code);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  }, skip: kIsWeb);

  testWidgets('a copy hands the engine one announcement of how it ended', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final outcomes = _Outcomes();
    final events = _record(tester);
    await tester.pumpWidget(_app(controller, outcomes));
    await tester.pumpAndSettle();
    expect(events, isEmpty);

    await _copy(tester, outcomes);
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final word = outcomes.copies == 1 ? 'Copied' : 'Copy failed';
    expect(outcomes.copies + outcomes.errors.length, 1);
    expect(events, ['announce: $word']);
    expect(tester.takeException(), isNull);
  });
}
