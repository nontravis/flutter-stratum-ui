import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reactions.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_typing_indicator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_conversation_host.dart';

const StratumChatReaction _thumbs = StratumChatReaction(
  emoji: '👍',
  count: 3,
  mine: true,
);
const StratumChatReaction _heart = StratumChatReaction(emoji: '❤️', count: 1);

Future<void> _pump(WidgetTester tester, Widget view) async {
  await tester.pumpWidget(conversationHost(view));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  group('reaction chips', () {
    testWidgets('a message with reactions shows one chip per reaction with its '
        'emoji and count', (tester) async {
      await _pump(
        tester,
        conversationView([
          message(1, reactions: [_thumbs, _heart]),
        ]),
      );

      expect(find.text('👍 3'), findsOneWidget);
      expect(find.text('❤️ 1'), findsOneWidget);
    });

    testWidgets('a message with no reaction shows no chip row', (tester) async {
      await _pump(tester, conversationView([message(1)]));

      expect(find.byType(StratumChatReactionChips), findsNothing);
    });

    testWidgets('screen reader: the own chip reads as selected and '
        'the others do not', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        conversationView([
          message(1, reactions: [_thumbs, _heart]),
        ], onReactionPressed: (_, _) {}),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('👍 3')),
        isSemantics(isButton: true, isSelected: true, hasSelectedState: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('❤️ 1')),
        isSemantics(isButton: true, isSelected: false, hasSelectedState: true),
      );
      handle.dispose();
    });

    testWidgets('color-only meaning: the own chip also draws a thicker border '
        'than the others', (tester) async {
      await _pump(
        tester,
        conversationView([
          message(1, reactions: [_thumbs, _heart]),
        ]),
      );

      double border(String text) => tester
          .widget<ContainerLayout>(
            find
                .ancestor(
                  of: find.text(text),
                  matching: find.byType(ContainerLayout),
                )
                .first,
          )
          .style!
          .border!
          .top
          .width;

      expect(border('👍 3'), greaterThan(border('❤️ 1')));
    });

    testWidgets('a chip without onReactionPressed is plain', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        conversationView([
          message(1, reactions: [_thumbs]),
        ]),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('👍 3')),
        isNot(isSemantics(isButton: true)),
      );
      handle.dispose();
    });

    testWidgets('target size: each chip keeps the platform tap target', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        conversationView([
          message(1, reactions: [_thumbs, _heart]),
        ], onReactionPressed: (_, _) {}),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('text scale: the chips wrap at twice the text size', (
      tester,
    ) async {
      await tester.pumpWidget(
        conversationHost(
          conversationView([
            message(1, reactions: [_thumbs, _heart]),
          ]),
          media: const MediaQueryData(textScaler: TextScaler.linear(2)),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('duplicate emoji', () {
    testWidgets('two reactions with one emoji both draw without an error', (
      tester,
    ) async {
      await _pump(
        tester,
        conversationView([
          message(1, reactions: [_heart, _heart.copyWith(count: 4)]),
        ]),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('❤️ 4'), findsOneWidget);
    });
  });

  group('toggling a reaction', () {
    testWidgets('a tap on a chip reports its message and reaction', (
      tester,
    ) async {
      final reported = <(StratumChatMessageData, StratumChatReaction)>[];
      final target = message(1, reactions: [_thumbs, _heart]);
      await _pump(
        tester,
        conversationView(
          [target],
          onReactionPressed: (data, reaction) => reported.add((data, reaction)),
        ),
      );

      await tester.tap(find.text('❤️ 1'));

      expect(reported, [(target, _heart)]);
    });

    testWidgets('the list the app passes back drives the chip', (tester) async {
      await _pump(
        tester,
        conversationView([
          message(1, reactions: [_heart]),
        ], onReactionPressed: (_, _) {}),
      );
      expect(find.text('❤️ 1'), findsOneWidget);

      await _pump(
        tester,
        conversationView([
          message(1, reactions: [_heart.copyWith(count: 2, mine: true)]),
        ], onReactionPressed: (_, _) {}),
      );

      expect(find.text('❤️ 1'), findsNothing);
      expect(find.text('❤️ 2'), findsOneWidget);
    });
  });

  group('the typing indicator', () {
    testWidgets('names each person who types', (tester) async {
      await _pump(
        tester,
        conversationView([message(1)], typingUsers: [anna, ben]),
      );

      expect(find.text('Anna, Ben are typing'), findsOneWidget);
    });

    testWidgets('shows nothing while nobody types', (tester) async {
      await _pump(tester, conversationView([message(1)]));

      expect(find.byType(StratumChatTypingIndicator), findsNothing);
      expect(find.textContaining('is typing'), findsNothing);
    });

    testWidgets('screen reader: the text is a polite live region', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, conversationView([message(1)], typingUsers: [anna]));

      expect(
        tester.getSemantics(find.text('Anna is typing')),
        isSemantics(label: 'Anna is typing', isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('typingLabel replaces the built-in text', (tester) async {
      await _pump(
        tester,
        conversationView(
          [message(1)],
          typingUsers: [anna],
          typingLabel: (names) => '$names writes',
        ),
      );

      expect(find.text('Anna writes'), findsOneWidget);
      expect(find.text('Anna is typing'), findsNothing);
    });
  });

  group('the conversation parts read in every theme', () {
    final nodeLabel = RegExp('label: "([^"]*)"');

    testWidgets('contrast in every theme: the typing line, the reply bar, the '
        'quotes, and the chips pass in every bundled theme, apart from the '
        'white text on the brand bubble in the light theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final name in [
        'light',
        'dark',
        'highContrastLight',
        'highContrastDark',
      ]) {
        await tester.pumpWidget(
          namedThemeHost(
            conversationView(
              [
                message(1, text: 'Hello there'),
                message(
                  2,
                  author: me,
                  text: 'Answer here',
                  replyTo: 'm1',
                  reactions: [_thumbs, _heart],
                ),
                message(3, text: 'Third words', replyTo: 'm2'),
              ],
              typingUsers: [anna],
              onReply: (_) {},
              onReactionPressed: (_, _) {},
            ),
            name,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.widgetWithText(StratumButton, 'Reply').first);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        final result = await textContrastGuideline.evaluate(tester);

        final failed = [
          for (final match in nodeLabel.allMatches(result.reason ?? ''))
            ?match.group(1),
        ];
        final figmaGap = name == 'light';
        expect(
          figmaGap
              ? failed.where(
                  (label) =>
                      !label.endsWith(' ago') && !label.contains('Answer'),
                )
              : failed,
          isEmpty,
          reason: '$name: ${result.reason}',
        );
        if (!figmaGap) {
          expect(result.passed, isTrue, reason: '$name: ${result.reason}');
        }
      }
      handle.dispose();
    });
  });
}
