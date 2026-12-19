import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const double _hostWidth = 400;
const double _fullHeight = 700;
const double _keyboardHeight = 300;
const double _dragStep = 300;

/// One frame of a fling.
const Duration _frame = Duration(milliseconds: 16);

/// How far the finger moves on each frame of a slow drag, in logical px.
const double _fingerStep = 10;

/// How far the finger moves on each frame of a fast drag, in logical px.
const double _bigFingerStep = 150;

/// How many finger steps the drag takes after the message arrives.
const int _stepsAfter = 2;

/// How far a message may sit from its place, in logical px: layout rounds no
/// further than this.
const double _placeTolerance = 0.5;

/// How near the composer the text of the newest message sits at most, in
/// logical px: the time line under it, its padding, and the list's padding.
const double _nearComposer = 100;

final DateTime _now = DateTime(2026, 12, 12, 10);

/// The minutes between two messages: over 5, so each message is a group of
/// its own and every row is as tall as the others.
const int _gapMinutes = 6;

const StratumChatUser _me = StratumChatUser(id: 'me', name: 'Me');
const StratumChatUser _anna = StratumChatUser(id: 'anna', name: 'Anna');

StratumChatMessageData _message(int number, {StratumChatUser author = _anna}) =>
    StratumChatMessageData(
      id: 'm$number',
      author: author,
      time: _now.subtract(Duration(minutes: (100 - number) * _gapMinutes)),
      text: 'Message $number',
    );

List<StratumChatMessageData> _thread(int to) => [
  for (var i = 1; i <= to; i++) _message(i),
];

/// A message of one sender's unbroken run, a minute after the one before it,
/// with a day break after the twentieth: the time line shows on the last
/// message only, so the rows differ in height.
StratumChatMessageData _run(int number) => StratumChatMessageData(
  id: 'm$number',
  author: _anna,
  time: DateTime(2026, 12, number <= 20 ? 11 : 12, 0, number),
  text: 'Message $number',
);

/// A picture whose load fails, so its row holds the picture's box at once
/// and shows no loading motion.
const BrokenPicture _picture = BrokenPicture();

/// A message of one sender's run with a day break after the twentieth, as
/// [_run] builds, where every fourth message also shows a picture: the rows
/// differ in height more than a run of text alone.
StratumChatMessageData _mixed(int number) => StratumChatMessageData(
  id: 'm$number',
  author: _anna,
  time: DateTime(2026, 12, number <= 20 ? 11 : 12, 0, number),
  text: 'Message $number',
  attachments: [
    if (number % 4 == 0)
      StratumChatAttachmentMedia(
        id: 'p$number',
        image: _picture,
        aspectRatio: 2,
      ),
  ],
);

/// A message several lines tall, so its extent differs from the average.
StratumChatMessageData _tall(int number) => StratumChatMessageData(
  id: 'm$number',
  author: _anna,
  time: _now.subtract(Duration(minutes: (100 - number) * _gapMinutes)),
  text: 'Message $number ${List.filled(40, 'a long line of words').join(' ')}',
);

StratumChatView _view(List<StratumChatMessageData> messages) => StratumChatView(
  messages: messages,
  currentUser: _me,
  thread: 'Support',
  now: _now,
  onSend: (text) {},
);

/// [messages] in a window [height] tall, as an app that resizes for the
/// keyboard gives it, with the motion setting [reduced].
Widget _host(
  List<StratumChatMessageData> messages, {
  double height = _fullHeight,
  bool reduced = false,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: themedHost(
    Overlay.wrap(
      child: ColoredBox(
        color: defaultThemeSet.light.color.background.defaults.normal,
        child: SizedBox(
          width: _hostWidth,
          height: height,
          child: _view(messages),
        ),
      ),
    ),
    theme: defaultThemeSet.light,
  ),
);

Finder get _list => find.byType(CustomScrollView);

double _listBottom(WidgetTester tester) => tester.getBottomLeft(_list).dy;

/// How far the message with [text] sits above the bottom of the list.
double _above(WidgetTester tester, String text) =>
    _listBottom(tester) - tester.getBottomLeft(find.text(text)).dy;

/// Whether the message with [text] is built and shows inside the list.
bool _shows(WidgetTester tester, String text) {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) return false;
  final top = tester.getTopLeft(finder).dy;
  return top < _listBottom(tester) &&
      tester.getBottomLeft(finder).dy > tester.getTopLeft(_list).dy;
}

Future<void> _scrollUp(WidgetTester tester, double distance) async {
  for (var left = distance; left > 0; left -= _dragStep) {
    await tester.drag(_list, Offset(0, left < _dragStep ? left : _dragStep));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Where each built message text sits, by its first words.
Map<String, double> _tops(WidgetTester tester) => {
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    if ((text.data ?? '').startsWith('Message '))
      text.data!.split(' ').take(2).join(' '): tester
          .getTopLeft(find.text(text.data!))
          .dy,
};

/// How far each message built in both [from] and [to] moved between them.
List<double> _moves(Map<String, double> from, Map<String, double> to) => [
  for (final key in from.keys.where(to.containsKey)) to[key]! - from[key]!,
];

void _expectHeld(Map<String, double> before, Map<String, double> after) {
  final shared = before.keys.where(after.containsKey).toList();
  expect(shared.length, greaterThanOrEqualTo(3));
  for (final key in shared) {
    expect(after[key], closeTo(before[key]!, _placeTolerance), reason: key);
  }
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  group('StratumChatView keeps the reader in place', () {
    testWidgets('the keyboard opening keeps the newest message in view at '
        'once under reduced motion', (tester) async {
      await tester.pumpWidget(_host(_thread(40), reduced: true));
      await tester.pumpAndSettle();

      tester.view.viewInsets = const FakeViewPadding(bottom: _keyboardHeight);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        _host(
          _thread(40),
          height: _fullHeight - _keyboardHeight,
          reduced: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 16));

      expect(_shows(tester, 'Message 40'), isTrue);
      expect(_above(tester, 'Message 40'), inInclusiveRange(0, _nearComposer));
    });

    testWidgets('the keyboard opening leaves a reader who scrolled up the same '
        'distance above the composer', (tester) async {
      await tester.pumpWidget(_host(_thread(40)));
      await tester.pumpAndSettle();
      await _scrollUp(tester, 600);
      final distance = _above(tester, 'Message 33');

      tester.view.viewInsets = const FakeViewPadding(bottom: _keyboardHeight);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        _host(_thread(40), height: _fullHeight - _keyboardHeight),
      );
      await _settle(tester);

      expect(_above(tester, 'Message 33'), closeTo(distance, 1));
    });

    testWidgets('a drag during the follow animation is kept, not taken back '
        'to the newest message', (tester) async {
      await tester.pumpWidget(_host(_thread(40)));
      await tester.pumpAndSettle();
      await _scrollUp(tester, 600);

      await tester.pumpWidget(
        _host([..._thread(40), _message(41, author: _me)]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.drag(_list, const Offset(0, _dragStep));
      await _settle(tester);

      expect(_shows(tester, 'Message 41'), isFalse);
    });

    testWidgets('one update that adds older and newer messages keeps what the '
        'reader looks at in place', (tester) async {
      await tester.pumpWidget(_host(_thread(40)));
      await tester.pumpAndSettle();
      await _scrollUp(tester, 600);
      final before = _tops(tester);

      await tester.pumpWidget(
        _host([
          _message(-2),
          _message(-1),
          _message(0),
          ..._thread(40),
          _message(41),
          _message(42),
        ]),
      );
      await _settle(tester);

      _expectHeld(before, _tops(tester));
    });

    testWidgets('a run of one sender with a day break keeps what the reader '
        'looks at in place when messages arrive', (tester) async {
      List<StratumChatMessageData> run(int to) => [
        for (var i = 1; i <= to; i++) _run(i),
      ];
      await tester.pumpWidget(_host(run(40)));
      await tester.pumpAndSettle();
      await _scrollUp(tester, 600);
      final before = _tops(tester);

      await tester.pumpWidget(_host(run(43)));
      await _settle(tester);

      _expectHeld(before, _tops(tester));
    });

    for (final distance in [40.0, 150.0, 600.0]) {
      testWidgets('one frame after messages arrive over rows of unequal '
          'height, $distance px above the newest, what the reader looks at '
          'has not moved', (tester) async {
        List<StratumChatMessageData> mixed(int to) => [
          for (var i = 1; i <= to; i++) _mixed(i),
        ];
        await tester.pumpWidget(_host(mixed(40)));
        await tester.pumpAndSettle();
        await _scrollUp(tester, distance);
        final before = _tops(tester);

        await tester.pumpWidget(_host(mixed(43)));
        _expectHeld(before, _tops(tester));
        await tester.pump();

        _expectHeld(before, _tops(tester));
        await _settle(tester);
        _expectHeld(before, _tops(tester));
      });
    }

    for (final (toward, step, arrived) in [
      ('older', _fingerStep, [_message(41)]),
      ('newest', -_bigFingerStep, [_tall(41), _tall(42), _tall(43)]),
    ]) {
      testWidgets('a drag toward the $toward message across an arrival keeps '
          'following the finger', (tester) async {
        await tester.pumpWidget(_host(_thread(40)));
        await tester.pumpAndSettle();
        await _scrollUp(tester, 600);
        final gesture = await tester.startGesture(tester.getCenter(_list));
        await gesture.moveBy(Offset(0, 4 * step.sign * _fingerStep));
        await tester.pump();
        await gesture.moveBy(Offset(0, step.sign * _fingerStep));
        await tester.pump();
        final before = _tops(tester);

        await tester.pumpWidget(_host([..._thread(40), ...arrived]));
        for (var count = 0; count < _stepsAfter; count++) {
          await gesture.moveBy(Offset(0, step));
          await tester.pump();
        }
        final after = _tops(tester);
        await gesture.up();
        await _settle(tester);

        _expectHeld({
          for (final entry in before.entries)
            entry.key: entry.value + _stepsAfter * step,
        }, after);
      });
    }

    for (final distance in [300.0, 600.0]) {
      testWidgets('a tall message that arrives while the reader is scrolled '
          'up $distance px keeps what the reader looks at in place', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_thread(40)));
        await tester.pumpAndSettle();
        await _scrollUp(tester, distance);
        final before = _tops(tester);

        await tester.pumpWidget(_host([..._thread(40), _tall(41)]));
        await tester.pump();

        _expectHeld(before, _tops(tester));
        await _settle(tester);
        _expectHeld(before, _tops(tester));
      });
    }

    testWidgets('a fling goes on when a message arrives, and the frame that '
        'lays the message out moves the content by the fling alone', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_thread(40)));
      await tester.pumpAndSettle();
      await _scrollUp(tester, 300);
      await tester.fling(_list, const Offset(0, 300), 1500);
      await tester.pump(const Duration(milliseconds: 50));

      final start = _tops(tester);
      await tester.pump(_frame);
      final beforeArrival = _tops(tester);
      await tester.pumpWidget(_host([..._thread(40), _message(41)]));
      await tester.pump(_frame);
      final arrival = _tops(tester);
      await tester.pump(_frame);
      final afterArrival = _tops(tester);

      final before = _moves(start, beforeArrival).first;
      final after = _moves(arrival, afterArrival).first;
      expect(after.abs(), greaterThan(1));
      final moves = _moves(beforeArrival, arrival);
      expect(moves, isNotEmpty);
      for (final move in moves) {
        expect(move, closeTo((before + after) / 2, _placeTolerance));
      }
      await _settle(tester);
    });

    testWidgets('a message that arrives while the list follows the reader own '
        'send does not count as unread', (tester) async {
      await tester.pumpWidget(_host(_thread(40)));
      await tester.pumpAndSettle();
      await _scrollUp(tester, 600);

      await tester.pumpWidget(
        _host([..._thread(40), _message(41, author: _me)]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(
        _host([..._thread(40), _message(41, author: _me), _message(42)]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.textContaining('new message'), findsNothing);
      await _settle(tester);
      expect(find.textContaining('new message'), findsNothing);
      expect(_shows(tester, 'Message 42'), isTrue);
    });
  });

  group('StratumChatView anchors a short conversation at the composer', () {
    testWidgets('two messages sit directly above the composer', (tester) async {
      await tester.pumpWidget(_host(_thread(2)));
      await tester.pumpAndSettle();

      final composer = tester.getTopLeft(find.byType(StratumChatMessageInput));
      expect(
        composer.dy - tester.getBottomLeft(find.text('Message 2')).dy,
        lessThan(_nearComposer),
      );
      expect(
        tester.getTopLeft(find.text('Message 1')).dy,
        lessThan(tester.getTopLeft(find.text('Message 2')).dy),
      );
    });

    testWidgets('a message that arrives in a short conversation joins the '
        'bottom', (tester) async {
      await tester.pumpWidget(_host(_thread(2)));
      await tester.pumpAndSettle();

      await tester.pumpWidget(_host(_thread(3)));
      await _settle(tester);

      expect(_above(tester, 'Message 3'), lessThan(_nearComposer));
      expect(_shows(tester, 'Message 2'), isTrue);
    });
  });
}
