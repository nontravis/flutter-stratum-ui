import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_conversation_host.dart';

/// The minutes between two messages: over 5, so each message is a group of
/// its own and every row is as tall as the others.
const int _gapMinutes = 6;

/// How far the finger drags toward older messages on each step.
const double _dragStep = 300;

StratumChatMessageData _message(String prefix, int number) =>
    StratumChatMessageData(
      id: '$prefix$number',
      author: anna,
      time: hostNow.subtract(Duration(minutes: (100 - number) * _gapMinutes)),
      text: '$prefix message $number',
    );

List<StratumChatMessageData> _thread(String prefix, int to) => [
  for (var number = 1; number <= to; number++) _message(prefix, number),
];

Widget _host(
  List<StratumChatMessageData> messages, {
  String thread = 'Support',
}) => conversationHost(
  StratumChatView(
    messages: messages,
    currentUser: me,
    thread: thread,
    now: hostNow,
    onSend: (text) {},
  ),
);

Finder get _list => find.byType(CustomScrollView);

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: _list, matching: find.byType(Scrollable)).first,
    )
    .position;

/// Pumps long enough for the list's motion to end; a focused field blinks its
/// caret for ever, so the pump never settles.
Future<void> _settle(WidgetTester tester) async {
  for (var step = 0; step < 30; step++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _scrollUp(WidgetTester tester) async {
  for (var step = 0; step < 2; step++) {
    await tester.drag(_list, const Offset(0, _dragStep));
    await tester.pump();
  }
  await _settle(tester);
}

void main() {
  group('StratumChatView when the thread changes', () {
    testWidgets('a new thread opens at its newest message', (tester) async {
      await tester.pumpWidget(_host(_thread('a', 40)));
      await _settle(tester);
      await _scrollUp(tester);
      expect(_position(tester).extentBefore, greaterThan(0));

      await tester.pumpWidget(_host(_thread('b', 40), thread: 'Billing'));
      await _settle(tester);

      expect(_position(tester).extentBefore, 0);
      expect(find.text('b message 40'), findsOneWidget);
    });

    testWidgets('a new thread drops the draft and the unread pill', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_thread('a', 40)));
      await _settle(tester);
      await typeInComposer(tester, 'half a thought');
      await _scrollUp(tester);
      await tester.pumpWidget(_host(_thread('a', 42)));
      await _settle(tester);
      expect(find.textContaining('new message'), findsOneWidget);

      await tester.pumpWidget(_host(_thread('b', 40), thread: 'Billing'));
      await _settle(tester);

      expect(composerText(tester), isEmpty);
      expect(find.textContaining('new message'), findsNothing);
    });

    testWidgets('the same thread keeps the draft and the place while its '
        'messages change', (tester) async {
      await tester.pumpWidget(_host(_thread('a', 40)));
      await _settle(tester);
      await typeInComposer(tester, 'half a thought');
      await _scrollUp(tester);
      final before = _position(tester).extentBefore;

      await tester.pumpWidget(_host(_thread('a', 41)));
      await _settle(tester);

      expect(composerText(tester), 'half a thought');
      expect(_position(tester).extentBefore, greaterThan(0));
      expect(before, greaterThan(0));
    });
  });
}
