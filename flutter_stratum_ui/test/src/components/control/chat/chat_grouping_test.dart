import 'package:flutter_stratum_ui/src/components/common/l10n/date_words.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_grouping.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

final DateTime _now = DateTime(2026, 12, 13, 10);

const StratumChatUser _me = StratumChatUser(id: 'me', name: 'Me');
const StratumChatUser _anna = StratumChatUser(id: 'anna', name: 'Anna');
const StratumChatUser _ben = StratumChatUser(id: 'ben', name: 'Ben');

const Locale _thai = Locale('th');

StratumChatMessageData _message(
  String id,
  DateTime time, {
  StratumChatUser author = _anna,
}) => StratumChatMessageData(
  id: id,
  author: author,
  time: time,
  text: 'Text $id',
);

/// A message [age] before [_now].
StratumChatMessageData _ago(
  String id,
  Duration age, {
  StratumChatUser author = _anna,
}) => _message(id, _now.subtract(age), author: author);

StratumChatView _view(List<StratumChatMessageData> messages, {DateTime? now}) =>
    StratumChatView(
      messages: messages,
      currentUser: _me,
      thread: 'Support',
      now: now,
    );

Widget _host(Widget child, {Locale? locale}) {
  Widget content = SizedBox(width: 400, height: 700, child: child);
  if (locale != null) {
    content = Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: content,
    );
  }
  return MediaQuery(
    data: const MediaQueryData(),
    child: themedHost(Overlay.wrap(child: content)),
  );
}

Future<void> _show(
  WidgetTester tester,
  List<StratumChatMessageData> messages, {
  Locale? locale,
}) async {
  await tester.pumpWidget(_host(_view(messages, now: _now), locale: locale));
  await tester.pumpAndSettle();
}

List<bool> _avatars(List<ChatRow> rows) => [
  for (final row in rows) row.showAvatar,
];

void main() {
  group('groupMessages', () {
    test('messages from one sender within 5 minutes form one group, with '
        'the avatar and the time on the last', () {
      final rows = groupMessages([
        _ago('a', const Duration(minutes: 30)),
        _ago('b', const Duration(minutes: 28)),
        _ago('c', const Duration(minutes: 24)),
      ]);

      expect(_avatars(rows), [false, false, true]);
      expect([for (final row in rows) row.showTime], [false, false, true]);
    });

    test('another sender starts a new group', () {
      final rows = groupMessages([
        _ago('a', const Duration(minutes: 30)),
        _ago('b', const Duration(minutes: 29), author: _ben),
        _ago('c', const Duration(minutes: 28)),
      ]);

      expect(_avatars(rows), [true, true, true]);
    });

    test('a gap of more than 5 minutes starts a new group, and exactly 5 '
        'keeps the group', () {
      final kept = groupMessages([
        _ago('a', const Duration(minutes: 30)),
        _ago('b', const Duration(minutes: 25)),
      ]);
      final split = groupMessages([
        _ago('a', const Duration(minutes: 30)),
        _ago('b', const Duration(minutes: 25, seconds: -1)),
      ]);

      expect(_avatars(kept), [false, true]);
      expect(_avatars(split), [true, true]);
    });

    test('the gap counts from the message before, not from the first of the '
        'group', () {
      final rows = groupMessages([
        _ago('a', const Duration(minutes: 30)),
        _ago('b', const Duration(minutes: 26)),
        _ago('c', const Duration(minutes: 22)),
      ]);

      expect(_avatars(rows), [false, false, true]);
    });

    test('a new day starts a new group and carries a day break; the first '
        'message and a message of the same day carry none', () {
      final rows = groupMessages([
        _message('a', DateTime(2026, 12, 11, 23, 58)),
        _message('b', DateTime(2026, 12, 11, 23, 59)),
        _message('c', DateTime(2026, 12, 12, 0, 1)),
        _message('d', DateTime(2026, 12, 12, 0, 2)),
      ]);

      expect(
        [for (final row in rows) row.dayBreak],
        [null, null, DateTime(2026, 12, 12, 0, 1), null],
      );
      expect(_avatars(rows), [false, true, false, true]);
    });

    test('an empty list gives no rows', () {
      expect(groupMessages(const []), isEmpty);
    });
  });

  group('untilWordingChanges', () {
    test('a message under an hour old waits for its next whole minute', () {
      final time = _now.subtract(const Duration(minutes: 5, seconds: 20));

      expect(untilWordingChanges(time, _now), const Duration(seconds: 40));
    });

    test('a message under a day old waits for its next whole hour', () {
      final time = _now.subtract(const Duration(hours: 3, minutes: 10));

      expect(untilWordingChanges(time, _now), const Duration(minutes: 50));
    });

    test('a message of a day or more has no change left', () {
      expect(
        untilWordingChanges(_now.subtract(const Duration(days: 1)), _now),
        isNull,
      );
    });

    test('the next day label waits for local midnight', () {
      expect(untilNextDay(_now), const Duration(hours: 14));
    });
  });

  group('StratumChatView day breaks', () {
    testWidgets('a divider reads Today, Yesterday, or a short date where '
        'the day changes', (tester) async {
      await _show(tester, [
        _message('a', DateTime(2026, 12, 1, 9)),
        _message('b', DateTime(2026, 12, 11, 9)),
        _message('c', DateTime(2026, 12, 12, 9)),
        _message('d', DateTime(2026, 12, 13, 9)),
      ]);

      expect(find.text('Dec 11, 2026'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('the divider labels read in Thai', (tester) async {
      await _show(tester, [
        _message('a', DateTime(2026, 12, 1, 9)),
        _message('b', DateTime(2026, 12, 12, 9)),
        _message('c', DateTime(2026, 12, 13, 9)),
      ], locale: _thai);

      expect(find.text('เมื่อวาน'), findsOneWidget);
      expect(find.text('วันนี้'), findsOneWidget);
      expect(find.text('Yesterday'), findsNothing);
    });

    testWidgets('a conversation inside one day shows no divider', (
      tester,
    ) async {
      await _show(tester, [
        _ago('a', const Duration(hours: 3)),
        _ago('b', const Duration(hours: 2)),
      ]);

      expect(find.text('Today'), findsNothing);
    });
  });

  group('StratumChatView grouping', () {
    testWidgets('a group shows its avatar and its time on the last message '
        'only', (tester) async {
      await _show(tester, [
        _ago('a', const Duration(minutes: 30)),
        _ago('b', const Duration(minutes: 28)),
        _ago('c', const Duration(minutes: 27), author: _ben),
      ]);

      expect(find.byType(StratumCircleAvatar), findsNWidgets(2));
      expect(find.text('30 min ago'), findsNothing);
      expect(find.text('28 min ago'), findsOneWidget);
      expect(find.text('27 min ago'), findsOneWidget);
    });

    testWidgets('a message that joins a group takes the avatar and the time '
        'from the one before it', (tester) async {
      final first = _ago('a', const Duration(minutes: 30));
      await _show(tester, [first]);
      expect(find.text('30 min ago'), findsOneWidget);

      await _show(tester, [first, _ago('b', const Duration(minutes: 29))]);

      expect(find.byType(StratumCircleAvatar), findsOneWidget);
      expect(find.text('30 min ago'), findsNothing);
      expect(find.text('29 min ago'), findsOneWidget);
    });
  });

  group('StratumChatView message time', () {
    testWidgets('a recent time reads relative and an old one reads absolute', (
      tester,
    ) async {
      await _show(tester, [
        _ago('a', const Duration(days: 2), author: _ben),
        _ago('b', const Duration(minutes: 5)),
      ]);

      expect(find.text('5 min ago'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'^Dec 11, 2026 10:00\s*AM$')),
        findsOneWidget,
      );
    });

    testWidgets('the relative words read in Thai', (tester) async {
      await _show(tester, [
        _ago('a', const Duration(minutes: 5)),
        _ago('b', const Duration(hours: 3), author: _ben),
      ], locale: _thai);

      expect(find.text('5 นาทีที่แล้ว'), findsOneWidget);
      expect(find.text('3 ชั่วโมงที่แล้ว'), findsOneWidget);
    });

    testWidgets('a time with no passed now words again when its minute '
        'turns, on the view clock', (tester) async {
      final time = DateTime.now().subtract(
        const Duration(minutes: 59, seconds: 59, milliseconds: 400),
      );
      await tester.pumpWidget(_host(_view([_message('a', time)])));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('59 min ago'), findsOneWidget);

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 800)),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(find.text('1 hr ago'), findsOneWidget);
    });

    testWidgets('a passed now never refreshes by itself, and a new one '
        'words again', (tester) async {
      final messages = [_ago('a', const Duration(minutes: 5))];
      await tester.pumpWidget(_host(_view(messages, now: _now)));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(hours: 2));
      expect(find.text('5 min ago'), findsOneWidget);

      await tester.pumpWidget(
        _host(_view(messages, now: _now.add(const Duration(minutes: 10)))),
      );
      await tester.pumpAndSettle();
      expect(find.text('15 min ago'), findsOneWidget);
    });

    testWidgets('the refresh timer ends with the view', (tester) async {
      final time = DateTime.now().subtract(const Duration(minutes: 5));
      await tester.pumpWidget(_host(_view([_message('a', time)])));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
    });
  });
}
