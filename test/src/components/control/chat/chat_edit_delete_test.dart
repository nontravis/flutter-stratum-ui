import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reactions.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reply_bar.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_conversation_host.dart';

final DateTime _edited = DateTime(2026, 12, 12, 9, 59);

Future<void> _pump(WidgetTester tester, Widget view) async {
  await tester.pumpWidget(conversationHost(view));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  group('edited and deleted messages', () {
    testWidgets('an edited message shows the edited word beside its time', (
      tester,
    ) async {
      await _pump(
        tester,
        conversationView([message(1, editedAt: _edited), message(2)]),
      );

      expect(find.textContaining('Edited'), findsOneWidget);
    });

    testWidgets('a deleted message shows the deleted word in place of its '
        'text', (tester) async {
      await _pump(
        tester,
        conversationView([message(1, text: 'Secret words', deleted: true)]),
      );

      expect(find.text('Message deleted'), findsOneWidget);
      expect(find.text('Secret words'), findsNothing);
    });

    testWidgets('a deleted message shows none of its attachments, reactions, '
        'or actions', (tester) async {
      final deleted =
          message(
            1,
            deleted: true,
            reactions: const [StratumChatReaction(emoji: '👍', count: 2)],
          ).copyWith(
            attachments: const [
              StratumChatAttachmentFile(id: 'f0', name: 'Report.pdf'),
            ],
          );
      await _pump(
        tester,
        conversationView(
          [deleted],
          onReply: (_) {},
          onReactionPressed: (_, _) {},
        ),
      );

      expect(find.text('Report.pdf'), findsNothing);
      expect(find.byType(StratumChatReactionChips), findsNothing);
      expect(find.widgetWithText(StratumButton, 'Reply'), findsNothing);
    });

    testWidgets('a deleted message draws nothing in its below slot', (
      tester,
    ) async {
      await tester.pumpWidget(
        conversationHost(
          const StratumChatMessage(
            sender: 'Anna',
            text: 'Gone',
            deleted: true,
            below: Text('Chips'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chips'), findsNothing);
    });

    testWidgets('typingLabel, replyLabel, editedLabel, and deletedLabel each '
        'replace their built-in word', (tester) async {
      await _pump(
        tester,
        conversationView(
          [message(1, editedAt: _edited), message(2, deleted: true)],
          typingUsers: [anna],
          typingLabel: (names) => '$names writes',
          replyLabel: 'Answer',
          editedLabel: 'Changed',
          deletedLabel: 'Gone',
          onReply: (_) {},
        ),
      );

      expect(find.text('Anna writes'), findsOneWidget);
      expect(find.widgetWithText(StratumButton, 'Answer'), findsOneWidget);
      expect(find.textContaining('Changed'), findsOneWidget);
      expect(find.text('Gone'), findsOneWidget);
      expect(find.text('Anna is typing'), findsNothing);
      expect(find.widgetWithText(StratumButton, 'Reply'), findsNothing);
      expect(find.textContaining('Edited'), findsNothing);
      expect(find.text('Message deleted'), findsNothing);
    });
  });

  group('editing in the composer', () {
    final draft = message(2, author: me, text: 'Draft words');

    testWidgets('a message in edit mode loads its text into the composer', (
      tester,
    ) async {
      await _pump(
        tester,
        conversationView([message(1), draft], editing: draft),
      );

      expect(composerText(tester), 'Draft words');
    });

    testWidgets('a send in edit mode reports the new text as an edit, not as a '
        'message', (tester) async {
      final edits = <String>[];
      final sent = <String>[];
      await _pump(
        tester,
        conversationView(
          [message(1), draft],
          editing: draft,
          onEditSubmitted: edits.add,
          onSend: sent.add,
        ),
      );

      await typeInComposer(tester, 'Fixed words');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));

      expect(edits, ['Fixed words']);
      expect(sent, isEmpty);
    });

    testWidgets('a submitted edit ends edit mode, so the next send is a plain '
        'message', (tester) async {
      final edits = <String>[];
      final sent = <String>[];
      await _pump(
        tester,
        conversationView(
          [message(1), draft],
          editing: draft,
          onEditSubmitted: edits.add,
          onSend: sent.add,
        ),
      );
      await typeInComposer(tester, 'Fixed words');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));
      await tester.pump();

      await typeInComposer(tester, 'Next');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));

      expect(edits, ['Fixed words']);
      expect(sent, ['Next']);
    });

    testWidgets('Esc clears the composer, keeps the message, and ends the '
        'edit', (tester) async {
      final edits = <String>[];
      final sent = <String>[];
      await _pump(
        tester,
        conversationView(
          [message(1), draft],
          editing: draft,
          onEditSubmitted: edits.add,
          onSend: sent.add,
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(composerText(tester), isEmpty);
      expect(find.text('Draft words'), findsOneWidget);

      await typeInComposer(tester, 'New message');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));

      expect(sent, ['New message']);
      expect(edits, isEmpty);
    });

    testWidgets('another message in edit mode loads its text, and none '
        'empties the composer', (tester) async {
      final other = message(1, author: me, text: 'Other words');
      await _pump(tester, conversationView([other, draft], editing: draft));

      await _pump(tester, conversationView([other, draft], editing: other));
      expect(composerText(tester), 'Other words');

      await _pump(tester, conversationView([other, draft]));
      expect(composerText(tester), isEmpty);
    });

    testWidgets('send stays disabled in edit mode without onEditSubmitted', (
      tester,
    ) async {
      final sent = <String>[];
      await _pump(
        tester,
        conversationView([draft], editing: draft, onSend: sent.add),
      );

      await tester.tap(
        find.byIcon(PhosphorIconsFill.paperPlaneRight),
        warnIfMissed: false,
      );

      expect(sent, isEmpty);
    });
  });

  group('the message menu callbacks', () {
    testWidgets('a long press reports the message and where it was pressed, '
        'and draws no menu', (tester) async {
      final target = message(1);
      final reported = <(StratumChatMessageData, Offset)>[];
      await _pump(
        tester,
        conversationView([
          target,
        ], onLongPress: (data, at) => reported.add((data, at))),
      );

      final at = tester.getCenter(find.text('Message 1'));
      await tester.longPressAt(at);
      await tester.pumpAndSettle();

      expect(reported, [(target, at)]);
      expect(find.byType(ModalBarrier), findsNothing);
    });

    testWidgets('a click with the secondary button reports the message and '
        'where it was clicked, and draws no menu', (tester) async {
      final target = message(1);
      final reported = <(StratumChatMessageData, Offset)>[];
      await _pump(
        tester,
        conversationView([
          target,
        ], onSecondaryTap: (data, at) => reported.add((data, at))),
      );

      final at = tester.getCenter(find.text('Message 1'));
      await tester.tapAt(at, buttons: kSecondaryButton);
      await tester.pumpAndSettle();

      expect(reported, [(target, at)]);
      expect(find.byType(ModalBarrier), findsNothing);
    });

    testWidgets('the message keeps one semantics node under the gestures', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        conversationView(
          [message(1)],
          onLongPress: (_, _) {},
          onSecondaryTap: (_, _) {},
        ),
      );

      expect(find.bySemanticsLabel('Anna: Message 1'), findsOneWidget);
      handle.dispose();
    });
  });

  group('ending an edit tells the app', () {
    final draft = message(2, author: me, text: 'Draft words');

    testWidgets('Esc reports the cancel, and the app passing the message '
        'again loads its text again', (tester) async {
      var cancelled = 0;
      final editing = ValueNotifier<StratumChatMessageData?>(draft);
      await tester.pumpWidget(
        conversationHost(
          ValueListenableBuilder<StratumChatMessageData?>(
            valueListenable: editing,
            builder: (context, message, _) => conversationView(
              [draft],
              editing: message,
              onEditSubmitted: (_) {},
              onEditCancelled: () {
                cancelled++;
                editing.value = null;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(cancelled, 1);
      expect(composerText(tester), isEmpty);

      editing.value = draft;
      await tester.pump();

      expect(composerText(tester), 'Draft words');
    });

    testWidgets('an equal message passed again with no null between does not '
        'reload the edit', (tester) async {
      Widget view(StratumChatMessageData editing) => conversationHost(
        conversationView([draft], editing: editing, onEditSubmitted: (_) {}),
      );
      await tester.pumpWidget(view(draft));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      await tester.pumpWidget(view(draft.copyWith()));
      await tester.pump();

      expect(composerText(tester), isEmpty);
    });

    testWidgets('starting a reply ends the edit and tells the app', (
      tester,
    ) async {
      var cancelled = 0;
      await _pump(
        tester,
        conversationView(
          [message(1), draft],
          editing: draft,
          onReply: (_) {},
          onEditCancelled: () => cancelled++,
        ),
      );

      await tester.tap(find.widgetWithText(StratumButton, 'Reply').first);
      await tester.pump();

      expect(cancelled, 1);
      expect(composerText(tester), isEmpty);
      expect(find.byType(StratumChatReplyBar), findsOneWidget);
    });
  });

  group('the new strings each take an override', () {
    testWidgets('replyToLabel, closeLabel, originalMessageLabel, and '
        'messageOptionsLabel replace their built-in words', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        conversationView(
          [message(1), message(2, replyTo: 'm999')],
          onReply: (_) {},
          onLongPress: (_, _) {},
          replyToLabel: (author) => 'Answering $author',
          closeLabel: 'Dismiss',
          originalMessageLabel: 'Source',
          messageOptionsLabel: 'Options',
        ),
      );
      await tester.tap(find.widgetWithText(StratumButton, 'Reply').first);
      await tester.pump();

      expect(find.text('Answering Anna'), findsOneWidget);
      expect(find.bySemanticsLabel('Dismiss'), findsOneWidget);
      expect(find.textContaining('Source'), findsOneWidget);
      expect(
        _actionLabels(tester, find.bySemanticsLabel('Anna: Message 1')),
        contains('Options'),
      );
      handle.dispose();
    });

    testWidgets('an unloaded quote reads the original-message word, never '
        'Reply', (tester) async {
      await _pump(tester, conversationView([message(1, replyTo: 'm999')]));

      expect(
        find.descendant(
          of: find.byType(StratumChatQuote),
          matching: find.text('Original message'),
        ),
        findsOneWidget,
      );
      expect(find.text('Reply'), findsNothing);
    });
  });

  group('the app menu opens at the bubble', () {
    for (final (name, author) in [('incoming', anna), ('outgoing', me)]) {
      testWidgets('a short $name message reports an offset inside its '
          'bubble, by the screen reader action and by Shift+F10', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final reported = <Offset>[];
        await _pump(
          tester,
          conversationView([
            message(1, author: author, text: 'Hi'),
          ], onLongPress: (_, at) => reported.add(at)),
        );
        final bubble = tester.getRect(find.text('Hi')).inflate(16);
        final node = tester.getSemantics(find.bySemanticsLabel(RegExp('Hi')));
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(
            const CustomSemanticsAction(label: 'Message options'),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.f10);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

        expect(reported, hasLength(2));
        for (final at in reported) {
          expect(bubble.contains(at), isTrue, reason: '$at in $bubble');
        }
        handle.dispose();
      });
    }
  });

  group('the app menu by keyboard and screen reader', () {
    Future<List<(StratumChatMessageData, Offset)>> pumpMenu(
      WidgetTester tester,
    ) async {
      final reported = <(StratumChatMessageData, Offset)>[];
      await _pump(
        tester,
        conversationView([
          message(1),
        ], onLongPress: (data, at) => reported.add((data, at))),
      );
      return reported;
    }

    testWidgets('screen reader: the Message options action reports the '
        'message and the centre of the bubble', (tester) async {
      final handle = tester.ensureSemantics();
      final reported = await pumpMenu(tester);
      final node = tester.getSemantics(
        find.bySemanticsLabel('Anna: Message 1'),
      );

      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Message options'),
        ),
      );

      expect(reported.single.$1.id, 'm1');
      expect(reported.single.$2.dy, greaterThan(0));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Shift+F10 and the context-menu key '
        'report the focused message and an offset', (tester) async {
      final reported = await pumpMenu(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);

      expect(reported.map((entry) => entry.$1.id), ['m1', 'm1']);
      expect(reported.every((entry) => entry.$2.dx > 0), isTrue);
    });

    testWidgets('keyboard and focus: the focused message draws a ring that '
        'the idle one does not', (tester) async {
      await pumpMenu(tester);
      final ring = find.descendant(
        of: find.byType(FocusableActionDetector),
        matching: find.byType(DecoratedBox),
      );
      DecoratedBox box() => tester.widget<DecoratedBox>(ring.first);
      expect((box().decoration as BoxDecoration).border, isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect((box().decoration as BoxDecoration).border, isNotNull);
    });
  });
}

Set<String?> _actionLabels(WidgetTester tester, Finder node) => {
  for (final id
      in tester
              .getSemantics(node)
              .getSemanticsData()
              .customSemanticsActionIds ??
          <int>[])
    CustomSemanticsAction.getAction(id)?.label,
};
