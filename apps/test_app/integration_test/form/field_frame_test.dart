// Proves, on every engine, that a status message appearing under a field
// hands the engine one announcement of its text, with no error from the
// engine that receives it, and that pressing the same check again announces
// nothing more. The engine sends no reply and what it then says through a
// screen reader is out of reach of Dart, so the e2e leg owns that.
//
//   flutter test integration_test/form/field_frame_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/field_frame_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/field_frame.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the field frame fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: FieldFrameFixture()),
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

  testWidgets('a failed check shows the error under the field and announces '
      'it once', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final events = _record(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    expect(find.text(fieldFrameFixtureHelper), findsOneWidget);
    expect(events, isEmpty);

    await tester.tap(find.text(fieldFrameFixtureAction));
    await tester.pump();
    await tester.pump();

    expect(find.text(fieldFrameFixtureHelper), findsNothing);
    expect(find.text(fieldFrameFixtureError), findsOneWidget);
    expect(events, ['announce: $fieldFrameFixtureError']);

    await tester.tap(find.text(fieldFrameFixtureAction));
    await tester.pump();
    await tester.pump();

    expect(events, ['announce: $fieldFrameFixtureError']);
    expect(tester.takeException(), isNull);
  });
}
