import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reactions.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reply_bar.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area_editor.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show enabledTapCursor, withCursorSentinel;
import 'chat_conversation_host.dart';

final Finder _bar = find.byType(StratumChatReplyBar);

Finder _bubbleOf(String text) => find.byWidgetPredicate(
  (widget) => widget is StratumChatMessage && widget.text == text,
);

Future<void> _swipe(WidgetTester tester, double dx) async {
  await tester.drag(find.text('Message 1'), Offset(dx, 0));
  await tester.pump();
}

Future<void> _pump(
  WidgetTester tester,
  StratumChatMessageData first, {
  void Function(StratumChatMessageData)? onReply,
  void Function(String)? onSend,
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    conversationHost(
      conversationView([first], onReply: onReply, onSend: onSend),
      direction: direction,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('a quoted reply', () {
    testWidgets('a tap on a quote jumps the list to the quoted message', (
      tester,
    ) async {
      final messages = [
        message(1, text: 'The first words'),
        for (var i = 2; i < 40; i++) message(i),
        message(40, replyTo: 'm1'),
      ];
      await tester.pumpWidget(conversationHost(conversationView(messages)));
      await tester.pumpAndSettle();
      expect(_bubbleOf('The first words'), findsNothing);

      await tester.tap(find.byType(StratumChatQuote));
      await tester.pumpAndSettle();

      expect(_bubbleOf('The first words'), findsOneWidget);
    });

    testWidgets('a quote of a message outside the list asks the app to load '
        'it by id', (tester) async {
      final requested = <String>[];
      await tester.pumpWidget(
        conversationHost(
          conversationView([
            message(1, replyTo: 'm999'),
          ], onQuotedMessageRequested: requested.add),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(StratumChatQuote));

      expect(requested, ['m999']);
    });

    testWidgets('a quote of a message outside the list is plain without a '
        'callback', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        conversationHost(conversationView([message(1, replyTo: 'm999')])),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.byType(StratumChatQuote)),
        isNot(matchesSemantics(isButton: true)),
      );
      handle.dispose();
    });
  });

  group('starting a reply', () {
    testWidgets('a long swipe toward the start opens the reply bar', (
      tester,
    ) async {
      await _pump(tester, message(1), onReply: (_) {});
      expect(_bar, findsNothing);

      await _swipe(tester, -120);
      await tester.pumpAndSettle();

      expect(_bar, findsOneWidget);
    });

    testWidgets('a short swipe settles back and opens no bar', (tester) async {
      await _pump(tester, message(1), onReply: (_) {});

      await _swipe(tester, -30);
      await tester.pumpAndSettle();

      expect(_bar, findsNothing);
    });

    testWidgets('a control inside a bubble that wins the tap while the bubble '
        'is still past the threshold asks for no second reply and lets the '
        'bubble settle', (tester) async {
      var replies = 0;
      var taps = 0;
      await tester.pumpWidget(
        conversationHost(
          StratumChatMessage(
            sender: 'Anna',
            text: 'Hello',
            outgoing: true,
            above: GestureDetector(
              onTap: () => taps++,
              child: const Text('Open'),
            ),
            onReplyPressed: () => replies++,
          ),
        ),
      );
      final rest = tester.getTopLeft(find.text('Hello')).dx;
      await tester.drag(find.text('Hello'), const Offset(-120, 0));
      await tester.pump();
      expect(replies, 1);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(replies, 1);
      expect(tester.getTopLeft(find.text('Hello')).dx, closeTo(rest, 0.5));
    });

    testWidgets(
      'an assistant message is quoted and replied to as plain words',
      (tester) async {
        final messages = [
          message(1, text: '**Bold** and `code`').copyWith(isAssistant: true),
          message(2, replyTo: 'm1'),
        ];
        await tester.pumpWidget(
          conversationHost(conversationView(messages, onReply: (_) {})),
        );
        await tester.pumpAndSettle();

        expect(
          tester.widget<StratumChatQuote>(find.byType(StratumChatQuote)).text,
          'Bold and code',
        );
        await tester.drag(find.byType(ChatMarkdown), const Offset(-120, 0));
        await tester.pumpAndSettle();
        expect(tester.widget<StratumChatReplyBar>(_bar).text, 'Bold and code');
      },
    );

    testWidgets('a swipe toward the end opens no bar', (tester) async {
      await _pump(tester, message(1), onReply: (_) {});

      await _swipe(tester, 120);
      await tester.pumpAndSettle();

      expect(_bar, findsNothing);
    });

    testWidgets('right to left mirrors the swipe toward the right', (
      tester,
    ) async {
      await _pump(
        tester,
        message(1),
        onReply: (_) {},
        direction: TextDirection.rtl,
      );
      await _swipe(tester, -120);
      await tester.pumpAndSettle();
      expect(_bar, findsNothing);

      await _swipe(tester, 120);
      await tester.pumpAndSettle();

      expect(_bar, findsOneWidget);
    });

    testWidgets('reduced motion: the bubble is back at once after a swipe', (
      tester,
    ) async {
      await tester.pumpWidget(
        conversationHost(
          conversationView([message(1)], onReply: (_) {}),
          media: const MediaQueryData(disableAnimations: true),
        ),
      );
      await tester.pumpAndSettle();
      final rest = tester.getTopLeft(_bubbleOf('Message 1')).dx;

      await _swipe(tester, -120);

      expect(tester.getTopLeft(_bubbleOf('Message 1')).dx, rest);
    });

    testWidgets('pointer and drag: the Reply button opens the bar with a tap', (
      tester,
    ) async {
      await _pump(tester, message(1), onReply: (_) {});

      await tester.tap(find.widgetWithText(StratumButton, 'Reply'));
      await tester.pump();

      expect(_bar, findsOneWidget);
      expect(
        find.descendant(of: _bar, matching: find.text('Reply to Anna')),
        findsOneWidget,
      );
    });

    testWidgets('screen reader: the Reply action opens the bar', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, message(1), onReply: (_) {});
      final node = tester.getSemantics(
        find.bySemanticsLabel('Anna: Message 1'),
      );

      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Reply'),
        ),
      );
      await tester.pump();

      expect(_bar, findsOneWidget);
      handle.dispose();
    });

    testWidgets('without onReply there is no button, no swipe, and no '
        'action', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, message(1));

      expect(find.widgetWithText(StratumButton, 'Reply'), findsNothing);
      await _swipe(tester, -120);
      await tester.pumpAndSettle();
      expect(_bar, findsNothing);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Anna: Message 1'))
            .getSemanticsData()
            .customSemanticsActionIds,
        anyOf(isNull, isEmpty),
      );
      handle.dispose();
    });

    testWidgets('a deleted message offers no reply', (tester) async {
      await _pump(tester, message(1, deleted: true), onReply: (_) {});

      expect(find.widgetWithText(StratumButton, 'Reply'), findsNothing);
    });

    testWidgets('replyLabel names the button and the action', (tester) async {
      await tester.pumpWidget(
        conversationHost(
          conversationView([message(1)], onReply: (_) {}, replyLabel: 'Answer'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(StratumButton, 'Answer'), findsOneWidget);
      expect(find.widgetWithText(StratumButton, 'Reply'), findsNothing);
    });
  });

  group('dropping a reply', () {
    Future<void> open(
      WidgetTester tester, {
      void Function(StratumChatMessageData)? onReply,
      void Function(String)? onSend,
    }) async {
      await _pump(
        tester,
        message(1),
        onReply: onReply ?? (_) {},
        onSend: onSend,
      );
      await tester.tap(find.widgetWithText(StratumButton, 'Reply'));
      await tester.pumpAndSettle();
      expect(_bar, findsOneWidget);
    }

    testWidgets('Esc closes the bar', (tester) async {
      await open(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(_bar, findsNothing);
    });

    testWidgets('the × closes the bar', (tester) async {
      await open(tester);

      await tester.tap(
        find.descendant(
          of: _bar,
          matching: find.byIcon(PhosphorIconsRegular.x),
        ),
      );
      await tester.pump();

      expect(_bar, findsNothing);
    });

    testWidgets('the next send after a drop reports no reply', (tester) async {
      final replies = <StratumChatMessageData>[];
      final sent = <String>[];
      await open(tester, onReply: replies.add, onSend: sent.add);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      await typeInComposer(tester, 'Plain');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));

      expect(sent, ['Plain']);
      expect(replies, isEmpty);
    });

    testWidgets('a send with the bar open reports the quoted message, then '
        'closes the bar', (tester) async {
      final calls = <String>[];
      await open(
        tester,
        onReply: (quoted) => calls.add('reply ${quoted.id}'),
        onSend: (text) => calls.add('send $text'),
      );

      await typeInComposer(tester, 'Thanks');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));
      await tester.pump();

      expect(calls, ['reply m1', 'send Thanks']);
      expect(_bar, findsNothing);
    });
  });

  group('the reply parts keep the platform target', () {
    testWidgets('target size: the Reply button, the quote, and the × keep the '
        'platform tap target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        conversationHost(
          conversationView([
            message(1),
            message(2, replyTo: 'm1'),
          ], onReply: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(StratumButton, 'Reply').first);
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets(
      'reduced motion: a quote tap jumps to the quoted message within '
      'four frames',
      (tester) async {
        final messages = [
          message(1, text: 'The first words'),
          for (var i = 2; i < 40; i++) message(i),
          message(40, replyTo: 'm1'),
        ];
        await tester.pumpWidget(
          conversationHost(
            conversationView(messages),
            media: const MediaQueryData(disableAnimations: true),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(StratumChatQuote));
        for (var frame = 0; frame < 4; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        expect(_bubbleOf('The first words'), findsOneWidget);
      },
    );
  });

  group('keyboard and pointer reach the reply parts', () {
    const thumbs = StratumChatReaction(emoji: '👍', count: 2);

    Future<void> pumpParts(
      WidgetTester tester, {
      Widget Function(Widget view)? around,
    }) async {
      final view = conversationView(
        [
          message(1),
          message(2, replyTo: 'm1', reactions: [thumbs]),
        ],
        onReply: (_) {},
        onReactionPressed: (_, _) {},
      );
      await tester.pumpWidget(
        conversationHost(around == null ? view : around(view)),
      );
      await tester.pumpAndSettle();
    }

    Color ringOf(WidgetTester tester, Finder target) {
      var color = const Color(0x00000000);
      expect(
        tester.renderObject(
          find
              .descendant(of: target, matching: find.byType(StratumFocusBorder))
              .first,
        ),
        paints..everything((method, arguments) {
          if (method == #drawDRRect) {
            color = arguments.whereType<Paint>().single.color;
          }
          return true;
        }),
      );
      return color;
    }

    bool focusIsIn(Finder target) {
      final element = target.evaluate().first;
      var inside = false;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
        ancestor,
      ) {
        if (ancestor == element) inside = true;
        return !inside;
      });
      return inside;
    }

    testWidgets('keyboard and focus: Tab reaches the quote, a chip, Reply, '
        'and the ×', (tester) async {
      await pumpParts(tester);
      await tester.tap(find.widgetWithText(StratumButton, 'Reply').first);
      await tester.pump();
      final targets = {
        'quote': find.byType(StratumChatQuote),
        'chip': find.byType(StratumChatReactionChips),
        'reply': find.widgetWithText(StratumButton, 'Reply').first,
        'close': find.byType(StratumChatReplyBar),
      };
      final reached = <String>{};

      for (var press = 0; press < 40; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        for (final MapEntry(:key, :value) in targets.entries) {
          if (focusIsIn(value)) reached.add(key);
        }
      }

      expect(reached, targets.keys.toSet());
    });

    testWidgets('keyboard and focus: the focused quote, chip, and × draw a '
        'ring that their idle look does not', (tester) async {
      await pumpParts(tester);
      await tester.tap(find.widgetWithText(StratumButton, 'Reply').first);
      await tester.pump();
      final targets = [
        find.byType(StratumChatQuote),
        find.byType(StratumChatReactionChips),
        find.descendant(of: _bar, matching: find.byType(StratumIconButton)),
      ];
      final idle = [for (final target in targets) ringOf(tester, target)];

      for (final (index, target) in targets.indexed) {
        for (var press = 0; press < 40 && !focusIsIn(target); press++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pumpAndSettle();
        expect(focusIsIn(target), isTrue);
        expect(ringOf(tester, target), isNot(isSameColorAs(idle[index])));
      }
    });

    testWidgets('keyboard and focus: Enter on the × drops the bar and keeps '
        'the focus in the field', (tester) async {
      await pumpParts(tester);
      await tester.tap(find.widgetWithText(StratumButton, 'Reply').first);
      await tester.pump();
      for (var press = 0; press < 40 && !focusIsIn(_bar); press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      expect(focusIsIn(_bar), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(_bar, findsNothing);
      final field = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(StratumTextAreaEditor),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets(
      'mouse cursor: the quote and a chip show the enabled tap cursor',
      (tester) async {
        await pumpParts(tester, around: withCursorSentinel);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        for (final target in [
          find.byType(StratumChatQuote),
          find.text('👍 2'),
        ]) {
          await mouse.moveTo(tester.getCenter(target));
          await tester.pump();
          expect(
            RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
            enabledTapCursor,
          );
        }
      },
    );
  });

  group('the reply bar follows its message', () {
    testWidgets('a bar whose message left the list does not come back when '
        'the message loads again', (tester) async {
      final all = [message(1), message(2)];
      Future<void> show(List<StratumChatMessageData> messages) async {
        await tester.pumpWidget(
          conversationHost(conversationView(messages, onReply: (_) {})),
        );
        await tester.pumpAndSettle();
      }

      await show(all);
      await tester.tap(
        find.descendant(
          of: _bubbleOf('Message 1'),
          matching: find.widgetWithText(StratumButton, 'Reply'),
        ),
      );
      await tester.pump();
      expect(_bar, findsOneWidget);

      await show([all[1]]);
      expect(_bar, findsNothing);
      await show(all);

      expect(_bar, findsNothing);
    });
  });

  group('the typing line keeps a reader in place', () {
    testWidgets('a reader scrolled up does not move when the typing line '
        'appears and goes', (tester) async {
      final thread = [for (var i = 1; i <= 40; i++) message(i)];
      Future<void> show(List<StratumChatUser> typing) async {
        await tester.pumpWidget(
          conversationHost(conversationView(thread, typingUsers: typing)),
        );
        await tester.pump(const Duration(seconds: 1));
      }

      await show(const []);
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();
      final target = _bubbleOf('Message ${_firstVisible(tester)}');
      final before = tester.getTopLeft(target).dy;

      await show([anna]);
      expect(tester.getTopLeft(target).dy, before);
      await show(const []);
      expect(tester.getTopLeft(target).dy, before);
    });
  });
}

/// The number of the message whose top sits nearest the middle of the list.
int _firstVisible(WidgetTester tester) {
  final middle = tester.getCenter(find.byType(CustomScrollView).first).dy;
  int? best;
  var gap = double.infinity;
  for (final element in find.byType(StratumChatMessage).evaluate()) {
    final widget = element.widget as StratumChatMessage;
    final box = element.renderObject! as RenderBox;
    final distance = (box.localToGlobal(Offset.zero).dy - middle).abs();
    if (distance < gap) {
      gap = distance;
      best = int.parse(widget.text!.split(' ').last);
    }
  }
  return best!;
}
