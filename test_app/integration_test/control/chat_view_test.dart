// Proves, on every engine and with no test seam, that a chat view speaks to a
// screen reader once per change it sees after its first frame: a message from
// another person politely as sender and text, a send that turned failed
// assertively, and nothing for the reader's own message or for the messages it
// first shows.
//
//   flutter test integration_test/control/chat_view_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/control/chat_view_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// One `announce` message sent on the accessibility channel.
typedef _Heard = ({String message, int? assertiveness});

const _me = StratumChatUser(id: 'me', name: 'Me');
const _anna = StratumChatUser(id: 'anna', name: 'Anna');

/// The words the view speaks for a send that turned failed, which offers Retry.
const _sendFailed = 'Message not sent. Retry';

final _now = DateTime(2026, 12, 13, 10);

StratumChatMessageData _message(
  int number, {
  StratumChatUser author = _anna,
  StratumChatSendStatus? status,
}) => StratumChatMessageData(
  id: 'm$number',
  author: author,
  time: _now.subtract(Duration(minutes: 600 - number)),
  text: 'Text $number',
  status: status,
);

/// Records every `announce` message sent on the accessibility channel.
List<_Heard> _announceRecorder(WidgetTester tester) {
  final announced = <_Heard>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        final data = map['data'] as Map;
        announced.add((
          message: data['message'] as String,
          assertiveness: data['assertiveness'] as int?,
        ));
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

/// The messages the opened view shows; set it to pass the view a new list.
typedef _Thread = ValueNotifier<List<StratumChatMessageData>>;

/// Opens a chat view on [first] at a window that holds it, and returns the
/// notifier that passes it later lists.
Future<_Thread> _open(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  List<StratumChatMessageData> first,
) async {
  await binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => binding.setSurfaceSize(null));
  final controller = await StratumThemeController.preload(
    googleFontsTimeout: Duration.zero,
  );
  addTearDown(controller.dispose);
  final thread = _Thread(first);
  addTearDown(thread.dispose);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => StratumThemeApplication.controlled(
        controller: controller,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Scaffold(
        body: SafeArea(
          child: ValueListenableBuilder(
            valueListenable: thread,
            builder: (context, messages, _) => StratumChatView(
              messages: messages,
              currentUser: _me,
              thread: 'Support',
              now: _now,
              onRetryPressed: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await binding.waitUntilFirstFrameRasterized;
  await tester.pump(const Duration(seconds: 1));
  return thread;
}

/// Passes the view [messages] and lets the frame and its motion run.
Future<void> _show(
  WidgetTester tester,
  _Thread thread,
  List<StratumChatMessageData> messages,
) async {
  thread.value = messages;
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a message from another person is announced once, politely, as '
      'sender and text', (tester) async {
    final announced = _announceRecorder(tester);
    final thread = await _open(binding, tester, [_message(1)]);

    await _show(tester, thread, [_message(1), _message(2)]);

    expect(announced.map((heard) => heard.message), ['Anna: Text 2']);
    expect(
      announced.single.assertiveness ?? Assertiveness.polite.index,
      Assertiveness.polite.index,
    );
  });

  testWidgets("the reader's own message is not announced", (tester) async {
    final announced = _announceRecorder(tester);
    final thread = await _open(binding, tester, [_message(1)]);

    await _show(tester, thread, [_message(1), _message(2, author: _me)]);

    expect(announced, isEmpty);
  });

  testWidgets('a send that turned failed is announced once, assertively', (
    tester,
  ) async {
    final announced = _announceRecorder(tester);
    final sending = _message(
      2,
      author: _me,
      status: StratumChatSendStatus.sending,
    );
    final thread = await _open(binding, tester, [_message(1), sending]);

    await _show(tester, thread, [
      _message(1),
      sending.copyWith(status: StratumChatSendStatus.failed),
    ]);

    expect(announced.map((heard) => heard.message), [_sendFailed]);
    expect(announced.single.assertiveness, Assertiveness.assertive.index);
  });
}
