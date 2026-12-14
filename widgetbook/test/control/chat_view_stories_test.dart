import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_first_load.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/chat_view.stories.dart';
import 'package:stratum_ui_widgetbook/control/chat_view_message_menu.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumChatViewComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Chat view',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

Future<void> openPlayground(WidgetTester tester) => openStory<StratumChatView>(
  tester,
  '${_page.fullPath}/${StoryNames.playground}',
  catalog: _catalog,
);

List<StratumChatMessageData> messages(WidgetTester tester) =>
    tester.widget<StratumChatView>(find.byType(StratumChatView)).messages;

List<Object?> typing(WidgetTester tester) =>
    tester.widget<StratumChatView>(find.byType(StratumChatView)).typingUsers;

Future<void> send(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(StratumChatView),
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.pump();
  await tester.tap(
    find.byWidgetPredicate(
      (widget) => widget is StratumIconButton && widget.semanticLabel == 'Send',
    ),
  );
  await tester.pump();
}

/// Pumps [duration] in frames of 100 ms, so the list's scroll and animations
/// run as they do on a device.
Future<void> pumpFor(WidgetTester tester, Duration duration) async {
  for (var left = duration; left > Duration.zero;) {
    const frame = Duration(milliseconds: 100);
    await tester.pump(left < frame ? left : frame);
    left -= frame;
  }
}

/// Sends [text] and lets its bubble fly in, so the message sits in the list.
Future<void> sendAndLand(WidgetTester tester, String text) async {
  await send(tester, text);
  await pumpFor(tester, const Duration(seconds: 1));
}

void main() {
  test('the ChatView page sits in the Control section', () {
    expect(_page.path, CatalogFolder.chat);
  });

  test('the Playground has one knob per constructor param and the helper', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'messages',
        'currentUser',
        'thread',
        'uploads',
        'typingUsers',
        'editing',
        'firstLoad',
        'hasOlder',
        'now',
        'errorText',
        'placeholder',
        'fieldLabel',
        'emptyLabel',
        'loadErrorText',
        'retryLabel',
        'jumpToLatestLabel',
        'newMessagesLabel',
        'typingLabel',
        'replyLabel',
        'editedLabel',
        'deletedLabel',
        'replyToLabel',
        'closeLabel',
        'originalMessageLabel',
        'messageOptionsLabel',
        'stopLabel',
        'copyLabel',
        'regenerateLabel',
        'alertNoteLabel',
        'alertTipLabel',
        'alertImportantLabel',
        'alertWarningLabel',
        'alertCautionLabel',
        'customStyle',
        'pressable',
      ],
    );
  });

  testWidgets('the firstLoad knob switches the view to its skeleton', (
    tester,
  ) async {
    await openStory<StratumChatView>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.byType(StratumSkeleton), findsNothing);
    await pickKnob(tester, 'firstLoad', 'loading');
    expect(find.byType(StratumSkeleton), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the pressable helper sets the four callbacks of a message', (
    tester,
  ) async {
    await openStory<StratumChatView>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    final view = find.byType(StratumChatView);
    final pressable = tester.widget<StratumChatView>(view);
    expect(pressable.onMediaPressed, isNotNull);
    expect(pressable.onFilePressed, isNotNull);
    expect(pressable.onRetryPressed, isNotNull);
    expect(pressable.onDiscardPressed, isNotNull);
    await pickKnob(tester, 'pressable', 'false');
    final plain = tester.widget<StratumChatView>(view);
    expect(plain.onMediaPressed, isNull);
    expect(plain.onFilePressed, isNull);
    expect(plain.onRetryPressed, isNull);
    expect(plain.onDiscardPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws the first-load states and a thread', (
    tester,
  ) async {
    await openStory<StratumChatView>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final loads = tester
        .widgetList<StratumChatView>(find.byType(StratumChatView))
        .map((view) => view.firstLoad)
        .toSet();
    expect(loads, containsAll(StratumChatFirstLoad.values));
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the view', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumChatView>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Support - a customer writes and loads older messages',
    'Marketplace - the first load fails and recovers',
    'Orders - a message fails to send',
  ];

  test('the Example story holds scenarios from different app types', () {
    final names = [
      for (final scenario in _story(StoryNames.example).scenarios)
        scenario.name,
    ];
    expect(names, exampleScenarios);
    expect({for (final name in names) name.split(' - ').first}, hasLength(3));
  });

  for (final name in exampleScenarios) {
    testWidgets('the Example scenario "$name" draws its own screen with a '
        'view', (tester) async {
      await openScenario<StratumChatView>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumChatView), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Retry of the failed first load in the Marketplace scenario '
      'brings the thread in', (tester) async {
    await openScenario<StratumChatView>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Marketplace - the first load fails and recovers',
      catalog: _catalog,
    );
    expect(find.widgetWithText(StratumButton, 'Retry'), findsOneWidget);

    await tester.tap(find.widgetWithText(StratumButton, 'Retry'));
    await tester.pump();
    expect(find.byType(StratumSkeleton), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(StratumSkeleton), findsNothing);
    expect(find.widgetWithText(StratumButton, 'Retry'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  group('the Playground answers a send like an app', () {
    testWidgets('a send adds the message, then a typing line, then a streamed '
        'reply that finishes', (tester) async {
      await openPlayground(tester);
      final before = messages(tester).length;

      await send(tester, 'Where is my order?');
      expect(messages(tester), hasLength(before + 1));
      expect(messages(tester).last.text, 'Where is my order?');
      expect(messages(tester).last.status, StratumChatSendStatus.sending);

      await tester.pump(const Duration(milliseconds: 500));
      expect(messages(tester).last.status, StratumChatSendStatus.sent);
      await tester.pump(const Duration(milliseconds: 600));
      expect(messages(tester).last.status, StratumChatSendStatus.read);
      expect(typing(tester), hasLength(1));

      await tester.pump(const Duration(seconds: 1));
      expect(typing(tester), isEmpty);
      final reply = messages(tester).last;
      expect(reply.isAssistant, isTrue);
      expect(reply.streaming, isTrue);
      final partial = reply.text!.length;

      await tester.pump(const Duration(milliseconds: 500));
      expect(messages(tester).last.text!.length, greaterThan(partial));

      await tester.pump(const Duration(seconds: 2));
      expect(messages(tester).last.streaming, isFalse);
      expect(messages(tester), hasLength(before + 2));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Reset conversation starts over and stops a reply in flight', (
      tester,
    ) async {
      await openPlayground(tester);
      final before = messages(tester).length;
      await send(tester, 'Hello');
      await tester.pump(const Duration(milliseconds: 1500));
      expect(typing(tester), hasLength(1));

      await tester.tap(
        find.widgetWithText(StratumButton, 'Reset conversation'),
      );
      await tester.pump();
      expect(messages(tester), hasLength(before));
      expect(typing(tester), isEmpty);

      await tester.pump(const Duration(seconds: 5));
      expect(messages(tester), hasLength(before));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Stop ends only the streaming reply and leaves the status '
        'timers of another sent message running', (tester) async {
      await openPlayground(tester);
      await send(tester, 'First');
      await tester.pump(const Duration(milliseconds: 1500));
      await send(tester, 'Second');
      await tester.pump(const Duration(milliseconds: 600));
      expect(messages(tester).last.isAssistant, isTrue);
      expect(messages(tester).last.streaming, isTrue);

      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Stop',
        ),
      );
      await tester.pump();
      expect(messages(tester).any((message) => message.streaming), isFalse);

      await tester.pump(const Duration(seconds: 6));
      final second = messages(tester)
          .singleWhere((message) => message.text == 'Second');
      expect(second.status, StratumChatSendStatus.read);
      expect(
        messages(tester).where((message) => message.isAssistant),
        hasLength(2),
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('leaving the story mid-reply leaves no timer pending', (
      tester,
    ) async {
      await openPlayground(tester);
      await send(tester, 'Hello');
      await tester.pump(const Duration(milliseconds: 2500));
      expect(messages(tester).last.streaming, isTrue);

      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the Playground shows every capability of the view', () {
    const mine = 'Hello menu';

    StratumChatMessageData byText(WidgetTester tester, String text) =>
        messages(tester).singleWhere((message) => message.text == text);

    Finder menuItem(String label) => find.descendant(
      of: find.byType(ChatMessageMenu),
      matching: find.widgetWithText(StratumButton, label),
    );

    Future<void> openMenuByLongPress(WidgetTester tester) async {
      await openPlayground(tester);
      await sendAndLand(tester, mine);
      await tester.longPress(find.text(mine));
      await tester.pump();
    }

    testWidgets('a long press opens the menu and its items act', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await openMenuByLongPress(tester);

      expect(menuItem('Copy'), findsOneWidget);
      expect(menuItem('Edit'), findsOneWidget);
      expect(menuItem('Delete'), findsOneWidget);
      expect(menuItem('React'), findsOneWidget);

      await tester.tap(menuItem('Copy'));
      await tester.pump();
      expect(copied, mine);
      expect(find.byType(ChatMessageMenu), findsNothing);
      expect(find.text('Copied to the clipboard'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a right click opens the same menu and a tap outside closes '
        'it', (tester) async {
      await openPlayground(tester);
      await sendAndLand(tester, mine);
      await tester.tap(find.text(mine), buttons: kSecondaryButton);
      await tester.pump();
      expect(menuItem('Delete'), findsOneWidget);

      await tester.tapAt(
        tester.getTopLeft(find.byType(ChatMessageMenu)) + const Offset(2, 2),
      );
      await tester.pump();
      expect(find.byType(ChatMessageMenu), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a streaming reply offers Copy and React but no Delete, which '
        'the next tick would undo', (tester) async {
      await openPlayground(tester);
      await send(tester, 'Hello');
      await pumpFor(tester, const Duration(milliseconds: 2500));
      expect(messages(tester).last.streaming, isTrue);

      await tester.longPress(
        find.descendant(
          of: find.byWidgetPredicate(
            (widget) =>
                widget is StratumChatMessage && widget.textBuilder != null,
          ),
          matching: find.byType(ChatMarkdown),
        ),
      );
      await tester.pump();

      expect(menuItem('Copy'), findsOneWidget);
      expect(menuItem('React'), findsOneWidget);
      expect(menuItem('Delete'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the Edit item loads the message into the composer and a send '
        'saves it as edited', (tester) async {
      await openMenuByLongPress(tester);
      await tester.tap(menuItem('Edit'));
      await tester.pump();
      expect(
        tester.widget<StratumChatView>(find.byType(StratumChatView)).editing,
        isNotNull,
      );

      await tester.enterText(
        find.descendant(
          of: find.byType(StratumChatView),
          matching: find.byType(EditableText),
        ),
        'Hello again',
      );
      await tester.pump();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Send',
        ),
      );
      await tester.pump();

      final edited = byText(tester, 'Hello again');
      expect(edited.editedAt, isNotNull);
      expect(
        tester.widget<StratumChatView>(find.byType(StratumChatView)).editing,
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the Delete item shows the deleted look', (tester) async {
      await openMenuByLongPress(tester);
      await tester.tap(menuItem('Delete'));
      await tester.pump();
      expect(messages(tester).where((m) => m.deleted), hasLength(1));
      expect(find.text(mine), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the React item adds a reaction and its chip removes it', (
      tester,
    ) async {
      await openMenuByLongPress(tester);
      await tester.tap(menuItem('React'));
      await tester.pump();
      List<StratumChatReaction> reactions() => byText(tester, mine).reactions;
      expect(reactions().map((r) => r.emoji), ['👍']);
      expect(reactions().single.mine, isTrue);

      await tester.tap(find.text('👍 1'));
      await tester.pump();
      expect(reactions(), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Fail next send fails one message, then Retry sends it and '
        'Discard drops another', (tester) async {
      await openPlayground(tester);
      final failNext = find.widgetWithText(StratumButton, 'Fail next send');
      await tester.tap(failNext);
      await tester.pump();
      expect(
        find.widgetWithText(StratumButton, 'Next send fails'),
        findsOneWidget,
      );

      await sendAndLand(tester, 'Will fail');
      expect(byText(tester, 'Will fail').status, StratumChatSendStatus.failed);
      expect(failNext, findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(messages(tester).where((m) => m.isAssistant), isEmpty);

      await tester.tap(find.widgetWithText(StratumButton, 'Retry'));
      await tester.pump();
      expect(byText(tester, 'Will fail').status, StratumChatSendStatus.sending);
      await tester.pump(const Duration(milliseconds: 500));
      expect(byText(tester, 'Will fail').status, StratumChatSendStatus.sent);

      await tester.tap(failNext);
      await tester.pump();
      await sendAndLand(tester, 'Drop me');
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Discard',
        ),
      );
      await tester.pump();
      expect(messages(tester).any((m) => m.text == 'Drop me'), isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('reaching the top loads older messages after a short wait', (
      tester,
    ) async {
      await openPlayground(tester);
      expect(
        tester.widget<StratumChatView>(find.byType(StratumChatView)).hasOlder,
        isTrue,
      );
      final before = messages(tester).length;
      for (
        var drag = 0;
        drag < 60 && messages(tester).length == before;
        drag++
      ) {
        await tester.drag(find.byType(StratumChatView), const Offset(0, 300));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await pumpFor(tester, const Duration(seconds: 1));
      expect(messages(tester).length, greaterThan(before));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Receive message adds an unread count while the list is '
        'scrolled up, with pictures and a file, then a quote of an unloaded '
        'message', (tester) async {
      await openPlayground(tester);
      await tester.drag(find.byType(StratumChatView), const Offset(0, 300));
      await tester.pump(const Duration(milliseconds: 500));
      final receive = find.widgetWithText(StratumButton, 'Receive message');
      await tester.tap(receive);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('1 new message'), findsOneWidget);

      await tester.tap(receive);
      await tester.pump();
      final attached = messages(tester).last.attachments;
      expect(attached.whereType<StratumChatAttachmentMedia>(), hasLength(2));
      expect(attached.whereType<StratumChatAttachmentFile>(), hasLength(1));

      await tester.tap(receive);
      await tester.pump();
      expect(messages(tester).last.replyTo, 'earlier');
      final view = tester.widget<StratumChatView>(find.byType(StratumChatView));
      view.onQuotedMessageRequested!('earlier');
      await tester.pump();
      expect(messages(tester).first.id, 'earlier');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a tap on a file of a message notes it in the story', (
      tester,
    ) async {
      await openPlayground(tester);
      final receive = find.widgetWithText(StratumButton, 'Receive message');
      await tester.tap(receive);
      await tester.pump();
      await tester.tap(receive);
      await pumpFor(tester, const Duration(seconds: 1));
      final file = messages(tester).last.attachments
          .whereType<StratumChatAttachmentFile>()
          .single;
      await tester.tap(find.text(file.name, findRichText: true));
      await tester.pump();
      expect(find.text('Opened ${file.name}'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the Copy and Regenerate buttons of an answer act', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await openPlayground(tester);
      await sendAndLand(tester, 'Hello');
      await pumpFor(tester, const Duration(seconds: 4));
      final answer = messages(tester).last;
      expect(answer.isAssistant && !answer.streaming, isTrue);

      final copy = find.widgetWithText(StratumButton, 'Copy');
      await tester.tap(copy.first);
      await tester.pump();
      expect(copied, answer.text);

      await tester.tap(find.widgetWithText(StratumButton, 'Regenerate').first);
      await pumpFor(tester, const Duration(milliseconds: 300));
      expect(messages(tester).last.id, answer.id);
      expect(messages(tester).last.streaming, isTrue);
      expect(messages(tester).last.text, isNot(answer.text));
      await pumpFor(tester, const Duration(seconds: 3));
      expect(messages(tester).last.streaming, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Clear chat shows the empty thread and Reset brings the '
        'messages back', (tester) async {
      await openPlayground(tester);
      final before = messages(tester).length;
      await tester.tap(find.widgetWithText(StratumButton, 'Clear chat'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(messages(tester), isEmpty);
      expect(
        tester.widget<StratumChatView>(find.byType(StratumChatView)).hasOlder,
        isFalse,
      );
      expect(find.byType(StratumChatMessage), findsNothing);

      await tester.tap(
        find.widgetWithText(StratumButton, 'Reset conversation'),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(messages(tester), hasLength(before));
      await tester.pumpWidget(const SizedBox());
    });
  });
}
