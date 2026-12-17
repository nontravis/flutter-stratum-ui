// Proves, on every engine, that picking another skill in the tag dropdown
// hands the engine one announcement of the picked count, with no error from
// the engine that receives it. The engine sends no reply and what it then says
// through a screen reader is out of reach of Dart, so the e2e leg owns that.
//
//   flutter test integration_test/form/tag_dropdown_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/tag_dropdown_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/form/tag_dropdown.dart';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the tag dropdown fixture.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: TagDropdownFixture()),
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
        events.add((map['data'] as Map)['message'] as String);
      }
    }
    return messenger.delegate.send(channel, message);
  };
  addTearDown(() => messenger.allMessagesHandler = null);
  return events;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('picking another skill announces the picked count once', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final events = _record(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    expect(events, isEmpty);

    await tester.tap(find.text(tagDropdownFixtureAction));
    await tester.pump();
    await tester.pump();

    expect(events, ['2 selected']);
    expect(tester.takeException(), isNull);
  });
}
