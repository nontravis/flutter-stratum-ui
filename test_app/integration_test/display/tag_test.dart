// Proves, on every engine, that removing a tag hands the engine one
// announcement of the removed label before the app's callback runs, by tap and
// by key, with no error from the engine that receives it. The engine sends no
// reply and what it then says through a screen reader is out of reach of Dart,
// so the e2e leg owns that.
//
//   flutter test integration_test/display/tag_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/tag_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../common/support/physical_key.dart';

const _name = 'Jane Cooper';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding one removable [StratumTag].
Widget _app(StratumThemeController controller, VoidCallback onRemove) =>
    MaterialApp(
      builder: (context, child) => StratumThemeApplication.controlled(
        controller: controller,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Material(
        child: Center(
          child: StratumTag(label: _name, onRemove: onRemove),
        ),
      ),
    );

/// Records each `announce` message of the accessibility channel into the
/// returned list, then passes every message on to the engine, so the engine
/// receives the announcement itself; the test also adds each `onRemove` call.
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

  testWidgets('a tap on the close button announces the removed label once, '
      'then calls onRemove', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final events = _record(tester);
    await tester.pumpWidget(_app(controller, () => events.add('onRemove')));
    await tester.pump();

    final tag = tester.getRect(find.byType(StratumTag));
    // The close glyph sits one end padding and half its width in from the end.
    await tester.tapAt(Offset(tag.right - 12, tag.center.dy));
    await tester.pump();

    expect(events, ['announce: Removed $_name', 'onRemove']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete on the focused close button announces the removed '
      'label once, then calls onRemove', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final events = _record(tester);
    await tester.pumpWidget(_app(controller, () => events.add('onRemove')));
    await tester.pump();

    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.delete);
    await tester.pump();

    expect(events, ['announce: Removed $_name', 'onRemove']);
    expect(tester.takeException(), isNull);
  });
}
