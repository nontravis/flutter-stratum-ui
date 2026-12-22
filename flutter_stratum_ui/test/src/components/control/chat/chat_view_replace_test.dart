import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_conversation_host.dart';

/// How far a row may sit from its place, in logical px: layout rounds no
/// further than this.
const double _placeTolerance = 0.5;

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

/// The top of each message text the list builds, by its words.
Map<String, double> _tops(WidgetTester tester) => {
  for (final element in find.byType(RichText).evaluate())
    if ((element.widget as RichText).text.toPlainText().contains(' message '))
      (element.widget as RichText).text.toPlainText(): tester
          .getTopLeft(find.byWidget(element.widget))
          .dy,
};

Future<void> _scrollUp(WidgetTester tester) async {
  for (var step = 0; step < 2; step++) {
    await tester.drag(_list, const Offset(0, _dragStep));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  group('StratumChatView when the messages change below the reader', () {
    final all = _thread('a', 40);
    final cases = <String, List<StratumChatMessageData>>{
      'the newest message goes': all.sublist(0, 39),
      'a message under the view goes': [
        ...all.sublist(0, 37),
        ...all.sublist(38),
      ],
    };

    for (final MapEntry(key: name, value: next) in cases.entries) {
      testWidgets('$name, the rows in view keep their places', (tester) async {
        await tester.pumpWidget(_host(all));
        await tester.pumpAndSettle();
        await _scrollUp(tester);
        final before = _tops(tester);

        await tester.pumpWidget(_host(next));
        await tester.pumpAndSettle();

        final after = _tops(tester);
        final shared = before.keys.where(after.containsKey).toList();
        expect(shared.length, greaterThanOrEqualTo(3));
        for (final key in shared) {
          expect(
            after[key],
            closeTo(before[key]!, _placeTolerance),
            reason: key,
          );
        }
      });
    }

    testWidgets(
      'a message arrives out of order under the view, the rows in view keep '
      'their places',
      (tester) async {
        final gap = [...all.sublist(0, 37), ...all.sublist(38)];
        await tester.pumpWidget(_host(gap));
        await tester.pumpAndSettle();
        await _scrollUp(tester);
        final before = _tops(tester);

        await tester.pumpWidget(_host(all));
        await tester.pumpAndSettle();

        final after = _tops(tester);
        final shared = before.keys.where(after.containsKey).toList();
        expect(shared.length, greaterThanOrEqualTo(3));
        for (final key in shared) {
          expect(
            after[key],
            closeTo(before[key]!, _placeTolerance),
            reason: key,
          );
        }
      },
    );
  });

  group('StratumChatView with two messages of one id', () {
    testWidgets('a first list that repeats an id names it', (tester) async {
      await tester.pumpWidget(
        _host([_message('a', 1), _message('a', 2), _message('a', 1)]),
      );

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          contains('"a1"'),
        ),
      );
    });

    testWidgets('a later list that repeats an id names it', (tester) async {
      await tester.pumpWidget(_host([_message('a', 1), _message('a', 2)]));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _host([_message('a', 1), _message('a', 2), _message('a', 1)]),
      );

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          contains('"a1"'),
        ),
      );
      // The aborted update leaves the tree half-swapped, so unmounting it
      // raises the framework's own errors; they are not what the test checks.
      await tester.pumpWidget(const SizedBox());
      tester.takeException();
    });
  });
}
