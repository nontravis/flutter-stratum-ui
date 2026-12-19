// Proves, on every engine, that a code the app sets expired hands the engine
// one announcement of the expired text, with no error from the engine that
// receives it. The engine sends no reply, so what a live screen reader says is
// out of reach of Dart; the device round checks that by ear.
//
//   flutter test integration_test/display/qr_code_and_barcode_test.dart \
//     -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/qr_code_and_barcode_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// A real `MaterialApp`, holding one [StratumQrCode] that is expired or not.
Widget _app(StratumThemeController controller, {required bool expired}) =>
    MaterialApp(
      builder: (context, child) => StratumThemeApplication.controlled(
        controller: controller,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Material(
        child: Center(
          child: StratumQrCode(data: 'https://example.com', expired: expired),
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('setting expired hands the engine one announcement of the '
      'expired text', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final events = _record(tester);
    await tester.pumpWidget(_app(controller, expired: false));
    await tester.pump();
    expect(events, isEmpty);

    await tester.pumpWidget(_app(controller, expired: true));
    await tester.pumpAndSettle();

    expect(events, ['announce: Code expired']);
    expect(tester.takeException(), isNull);
  });
}
