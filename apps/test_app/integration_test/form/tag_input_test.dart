// Proves, on every engine, that a tag input keeps one zero-width character in
// its empty input and takes the engine's deletion of it as a Backspace: the
// first selects the last tag, the second removes it, and each hands the
// engine the character back. The deletion is the message a soft keyboard's
// Backspace makes the engine send; which keys a person's finger presses on
// that keyboard is out of reach of Dart, so the e2e leg owns that. It also
// proves, on the engine's own accessibility tree and channel, that the field
// reads its label, each tag, then one text field, and that each outcome and
// each tag selection hands the engine one announcement.
//
//   flutter test integration_test/form/tag_input_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/form/tag_input_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// The zero-width character the input keeps while it holds no typed text.
const _sentinel = '​';

/// A real `MaterialApp`, so the platform's default shortcuts and actions
/// apply, holding the tag input.
Widget _app(StratumThemeController controller) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: const Material(child: _Host()),
);

/// A tag input with two tags whose app keeps the list it is handed.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  List<String> _tags = const ['a', 'b'];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 300,
        child: StratumTagInput(
          label: 'Emails',
          value: _tags,
          onChanged: (next) => setState(() => _tags = next),
        ),
      ),
    );
  }
}

/// What the framework told the engine's text input, recorded by
/// [_recordInput].
class _InputTraffic {
  /// The id of the client the framework opened last.
  int? clientId;

  /// The text of each editing state the framework set, in order.
  final List<String> editingTexts = [];
}

/// Records each `TextInput.setClient` id and `TextInput.setEditingState` text
/// of the text input channel, then passes every message on to the engine, so
/// the engine receives them itself.
_InputTraffic _recordInput(WidgetTester tester) {
  final traffic = _InputTraffic();
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel == SystemChannels.textInput.name && message != null) {
      final call = SystemChannels.textInput.codec.decodeMethodCall(message);
      if (call.method == 'TextInput.setClient') {
        traffic.clientId = (call.arguments as List<Object?>)[0]! as int;
      } else if (call.method == 'TextInput.setEditingState') {
        final state = call.arguments as Map<Object?, Object?>;
        traffic.editingTexts.add(state['text']! as String);
      }
    }
    return messenger.delegate.send(channel, message);
  };
  addTearDown(() => messenger.allMessagesHandler = null);
  return traffic;
}

/// Delivers what the engine sends when a soft keyboard's Backspace deletes
/// the one character the empty input holds.
Future<void> _deleteSentinel(WidgetTester tester, int clientId) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.textInput.name,
    SystemChannels.textInput.codec.encodeMethodCall(
      MethodCall('TextInputClient.updateEditingState', [
        clientId,
        {
          'text': '',
          'selectionBase': 0,
          'selectionExtent': 0,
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('soft keyboard: two Backspaces on an empty input select, then '
      'remove, the last tag', (tester) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final traffic = _recordInput(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();

    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.pump();

    expect(traffic.clientId, isNotNull);
    expect(traffic.editingTexts.last, _sentinel);
    expect(find.text('b'), findsOneWidget);

    traffic.editingTexts.clear();
    await _deleteSentinel(tester, traffic.clientId!);

    expect(find.text('b'), findsOneWidget);
    expect(traffic.editingTexts.last, _sentinel);

    traffic.editingTexts.clear();
    await _deleteSentinel(tester, traffic.clientId!);

    expect(find.text('b'), findsNothing);
    expect(find.text('a'), findsOneWidget);
    expect(traffic.editingTexts.last, _sentinel);
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen reader: the engine reads the label, each tag, then one '
      'text field', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller));
    await tester.pump();

    final frame = tester
        .getSemantics(find.bySemanticsLabel('Remove a'))
        .parent!;
    final nodes = frame.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    );

    expect(frame.label, 'Emails');
    expect(nodes.map((node) => node.label), [
      'a',
      'Remove a',
      'b',
      'Remove b',
      'Emails',
    ]);
    expect(
      nodes.last,
      isSemantics(label: 'Emails', isTextField: true, isMultiline: false),
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('screen reader: one paste hands the engine one announcement', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final events = _recordAnnouncements(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();

    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'c, a');
    await tester.pump();
    await tester.pump();

    expect(events, ['Added c, a already added']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen reader: a selected tag hands the engine its hint once', (
    tester,
  ) async {
    final controller = await StratumThemeController.preload();
    addTearDown(controller.dispose);
    final events = _recordAnnouncements(tester);
    await tester.pumpWidget(_app(controller));
    await tester.pump();

    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    await tester.pump();

    expect(events, ['b, press Backspace to remove']);
    expect(tester.takeException(), isNull);
  });
}
