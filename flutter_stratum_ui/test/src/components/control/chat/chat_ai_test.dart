import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_conversation_host.dart';

const StratumChatUser _assistant = StratumChatUser(id: 'ai', name: 'Assistant');

const String _answer = '**Bold** words\n\n```dart\nprint(1);\n```';

const Duration _morph = Duration(seconds: 1);

StratumChatMessageData _reply(
  int number, {
  String text = 'An answer',
  bool streaming = false,
  bool isAssistant = true,
}) => StratumChatMessageData(
  id: 'a$number',
  author: _assistant,
  time: hostNow.subtract(Duration(minutes: 300 - number)),
  text: text,
  streaming: streaming,
  isAssistant: isAssistant,
);

StratumChatView _view(
  List<StratumChatMessageData> messages, {
  String? stopLabel,
  String? copyLabel,
  String? regenerateLabel,
  String? alertNoteLabel,
  String? alertTipLabel,
  String? alertImportantLabel,
  String? alertWarningLabel,
  String? alertCautionLabel,
  VoidCallback? onStopPressed,
  ValueChanged<StratumChatMessageData>? onCopyPressed,
  ValueChanged<StratumChatMessageData>? onRegeneratePressed,
  ValueChanged<String>? onCodeCopyPressed,
  ValueChanged<String>? onLinkOpened,
}) => StratumChatView(
  messages: messages,
  currentUser: me,
  thread: 'Support',
  now: hostNow,
  onSend: (_) {},
  stopLabel: stopLabel,
  copyLabel: copyLabel,
  regenerateLabel: regenerateLabel,
  alertNoteLabel: alertNoteLabel,
  alertTipLabel: alertTipLabel,
  alertImportantLabel: alertImportantLabel,
  alertWarningLabel: alertWarningLabel,
  alertCautionLabel: alertCautionLabel,
  onStopPressed: onStopPressed,
  onCopyPressed: onCopyPressed,
  onRegeneratePressed: onRegeneratePressed,
  onCodeCopyPressed: onCodeCopyPressed,
  onLinkOpened: onLinkOpened,
);

Future<void> _pump(WidgetTester tester, Widget view) async {
  await tester.pumpWidget(conversationHost(view));
  await tester.pumpAndSettle();
}

Finder _iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is StratumIconButton && widget.semanticLabel == label,
);

Finder _barButton(String label) => find.widgetWithText(StratumButton, label);

void main() {
  group('send and stop', () {
    testWidgets('send turns into Stop while a response streams, tells the app '
        'on a tap, and turns back when the response ends', (tester) async {
      var stops = 0;
      await _pump(
        tester,
        _view([_reply(1, streaming: true)], onStopPressed: () => stops++),
      );

      expect(_iconButton('Stop'), findsOneWidget);
      expect(_iconButton('Send'), findsNothing);
      await tester.tap(_iconButton('Stop'));
      expect(stops, 1);

      await tester.pumpWidget(
        conversationHost(_view([_reply(1)], onStopPressed: () => stops++)),
      );
      await tester.pump(_morph);
      expect(_iconButton('Send'), findsOneWidget);
      expect(_iconButton('Stop'), findsNothing);
    });

    testWidgets('keeps Send while a response streams and no Stop callback is '
        'set', (tester) async {
      await _pump(tester, _view([_reply(1, streaming: true)]));

      expect(_iconButton('Send'), findsOneWidget);
      expect(_iconButton('Stop'), findsNothing);
    });
  });

  group('markdown and code', () {
    testWidgets('renders the markdown of an assistant message and reports the '
        'code of a code block whose copy button is pressed', (tester) async {
      final copied = <String>[];
      await _pump(
        tester,
        _view([
          _reply(1, text: _answer),
          _reply(2, text: '**Plain** words', isAssistant: false),
        ], onCodeCopyPressed: copied.add),
      );

      expect(find.byType(ChatMarkdown), findsOneWidget);
      expect(find.text('**Plain** words'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(ChatMarkdown),
          matching: find.byType(StratumIconButton),
        ),
      );
      expect(copied, ['print(1);']);
    });

    testWidgets('reports the URL of a link that is activated', (tester) async {
      final opened = <String>[];
      await _pump(
        tester,
        _view([
          _reply(1, text: 'See [the docs](https://example.com/docs).'),
        ], onLinkOpened: opened.add),
      );

      await tester.tap(find.byType(LinkSurface));
      expect(opened, ['https://example.com/docs']);
    });

    testWidgets('draws each alert title in the built-in words, in Thai or '
        'English, and replaces it with its own prop', (tester) async {
      const kinds = ['NOTE', 'TIP', 'IMPORTANT', 'WARNING', 'CAUTION'];
      const english = ['Note', 'Tip', 'Important', 'Warning', 'Caution'];
      const thai = ['หมายเหตุ', 'เคล็ดลับ', 'สำคัญ', 'คำเตือน', 'ระวัง'];
      final answer = _reply(
        1,
        text: [for (final kind in kinds) '> [!$kind]\n> Mind this\n']
            .join('\n'),
      );

      await _pump(tester, _view([answer]));
      for (final word in english) {
        expect(find.textContaining(word), findsOneWidget);
      }

      await tester.pumpWidget(
        conversationHost(
          Localizations(
            locale: const Locale('th'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: _view([answer]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final word in thai) {
        expect(find.textContaining(word), findsOneWidget);
      }

      await _pump(
        tester,
        _view(
          [answer],
          alertNoteLabel: 'A1',
          alertTipLabel: 'A2',
          alertImportantLabel: 'A3',
          alertWarningLabel: 'A4',
          alertCautionLabel: 'A5',
        ),
      );
      for (final word in ['A1', 'A2', 'A3', 'A4', 'A5']) {
        expect(find.textContaining(word), findsOneWidget);
      }
      for (final word in english) {
        expect(find.textContaining(word), findsNothing);
      }
    });
  });

  group('copy and regenerate', () {
    testWidgets('a finished assistant message offers Copy and Regenerate, and '
        'each tells the app which message', (tester) async {
      final copied = <String>[];
      final regenerated = <String>[];
      await _pump(
        tester,
        _view(
          [_reply(1)],
          onCopyPressed: (data) => copied.add(data.id),
          onRegeneratePressed: (data) => regenerated.add(data.id),
        ),
      );

      await tester.tap(_barButton('Copy'));
      await tester.tap(_barButton('Regenerate'));
      expect(copied, ['a1']);
      expect(regenerated, ['a1']);
    });

    testWidgets('a message that still streams shows no Regenerate', (
      tester,
    ) async {
      await _pump(
        tester,
        _view(
          [_reply(1, streaming: true)],
          onCopyPressed: (_) {},
          onRegeneratePressed: (_) {},
        ),
      );

      expect(_barButton('Regenerate'), findsNothing);
    });

    testWidgets('a message that is not from the assistant shows no bar, and '
        'each action shows only with its callback', (tester) async {
      await _pump(
        tester,
        _view(
          [_reply(1, isAssistant: false)],
          onCopyPressed: (_) {},
          onRegeneratePressed: (_) {},
        ),
      );
      expect(_barButton('Copy'), findsNothing);
      expect(_barButton('Regenerate'), findsNothing);

      await _pump(tester, _view([_reply(1)], onCopyPressed: (_) {}));
      expect(_barButton('Copy'), findsOneWidget);
      expect(_barButton('Regenerate'), findsNothing);
    });
  });

  group('labels', () {
    testWidgets('stopLabel, copyLabel, and regenerateLabel each replace their '
        'built-in entry', (tester) async {
      await _pump(
        tester,
        _view(
          [_reply(1, text: _answer), _reply(2, streaming: true)],
          stopLabel: 'Halt',
          copyLabel: 'Duplicate',
          regenerateLabel: 'Again',
          onStopPressed: () {},
          onCopyPressed: (_) {},
          onRegeneratePressed: (_) {},
          onCodeCopyPressed: (_) {},
        ),
      );

      expect(_iconButton('Halt'), findsOneWidget);
      expect(_iconButton('Duplicate'), findsOneWidget);
      expect(_barButton('Duplicate'), findsNWidgets(2));
      expect(_barButton('Again'), findsOneWidget);
      expect(_iconButton('Stop'), findsNothing);
      expect(_iconButton('Copy'), findsNothing);
      expect(_barButton('Copy'), findsNothing);
      expect(_barButton('Regenerate'), findsNothing);
    });
  });

  group('a message that grows while the reader looks back', () {
    testWidgets('keeps the messages the reader looks at in place', (
      tester,
    ) async {
      final thread = [for (var i = 1; i <= 30; i++) message(i)];
      List<StratumChatMessageData> withReply(String text) => [
        ...thread,
        _reply(31, text: text, streaming: true),
      ];
      await _pump(tester, _view(withReply('Start')));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 80));
      await tester.pumpAndSettle();
      final seen = [
        for (var i = 1; i <= 30; i++)
          if (find.text('Message $i').evaluate().isNotEmpty) i,
      ];
      expect(seen, isNotEmpty);
      final watched = find.text('Message ${seen.first}');
      final before = tester.getTopLeft(watched).dy;

      await tester.pumpWidget(
        conversationHost(_view(withReply(List.filled(80, 'word').join(' ')))),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.getTopLeft(watched).dy, closeTo(before, 0.5));
      }
    });
  });

  group('a streamed reply that leaves the list and returns', () {
    testWidgets('carries on from its revealed text, never from nothing', (
      tester,
    ) async {
      final thread = [for (var i = 1; i <= 30; i++) message(i)];
      final long = List.filled(400, 'word').join(' ');
      await _pump(
        tester,
        _view([...thread, _reply(31, text: long, streaming: true)]),
      );
      await tester.pump(const Duration(milliseconds: 400));
      int shown() =>
          tester.widget<ChatMarkdown>(find.byType(ChatMarkdown)).text.length;
      final before = shown();
      expect(before, greaterThan(0));

      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
        await tester.pump();
      }
      expect(find.byType(ChatMarkdown), findsNothing);
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 16));

      expect(find.byType(ChatMarkdown), findsOneWidget);
      expect(shown(), greaterThanOrEqualTo(before));
    });
  });

  group('the arrival announcement of an assistant message', () {
    testWidgets('screen reader: speaks the words, with no markup, link '
        'address, or code', (tester) async {
      final announced = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
            message,
          ) async {
            final map = message! as Map;
            if (map['type'] == 'announce') {
              announced.add((map['data'] as Map)['message'] as String);
            }
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility,
              null,
            ),
      );
      await _pump(tester, _view([message(1)]));

      await tester.pumpWidget(
        conversationHost(
          _view([
            message(1),
            _reply(
              2,
              text:
                  '## Plan\n\nUse **bold** and [the docs](https://x.y/z).\n\n'
                  '```dart\nprint(1);\n```\n\n- Done',
            ),
          ]),
        ),
      );
      await tester.pumpAndSettle();

      expect(announced, ['Assistant: Plan Use bold and the docs. Done']);
    });
  });

  group('assistant message gate', () {
    final finished = [_reply(1, text: _answer)];

    testWidgets('screen reader: Copy and Regenerate read as buttons, and the '
        'markdown reads as text nodes', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _view(finished, onCopyPressed: (_) {}, onRegeneratePressed: (_) {}),
      );

      for (final label in ['Copy', 'Regenerate']) {
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        expect(node.flagsCollection.isButton, isTrue, reason: label);
      }
      expect(find.bySemanticsLabel(RegExp('Bold words')), findsWidgets);
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches Copy, then Regenerate', (
      tester,
    ) async {
      await _pump(
        tester,
        _view(finished, onCopyPressed: (_) {}, onRegeneratePressed: (_) {}),
      );

      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final button = FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumButton>();
        if (button != null && !order.contains(button.label)) {
          order.add(button.label);
        }
      }

      expect(order, ['Copy', 'Regenerate']);
    });

    testWidgets('target size: Copy and Regenerate meet the platform minimum', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _view(finished, onCopyPressed: (_) {}, onRegeneratePressed: (_) {}),
      );

      final minimum = TapTargetSize.minimumFor(
        TargetPlatform.android,
        web: false,
      );
      for (final label in ['Copy', 'Regenerate']) {
        final size = tester
            .getSemantics(find.bySemanticsLabel(label))
            .rect
            .size;
        expect(size.width, greaterThanOrEqualTo(minimum.width), reason: label);
        expect(size.height, greaterThanOrEqualTo(minimum.height));
      }
      handle.dispose();
    });

    testWidgets('text scale: twice the text size wraps with no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        conversationHost(
          _view(
            finished,
            onCopyPressed: (_) {},
            onRegeneratePressed: (_) {},
            onCodeCopyPressed: (_) {},
          ),
          media: const MediaQueryData(textScaler: TextScaler.linear(2)),
        ),
      );
      await tester.pumpAndSettle();

      final error = tester.takeException();
      expect(error, isNull, reason: error.toString());
      expect(_barButton('Copy'), findsOneWidget);
      expect(_barButton('Regenerate'), findsOneWidget);
    });
  });
}
