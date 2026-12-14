import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_first_load.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/chat_view.stories.dart';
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
    Future<void> openPlayground(WidgetTester tester) =>
        openStory<StratumChatView>(
          tester,
          '${_page.fullPath}/${StoryNames.playground}',
          catalog: _catalog,
        );

    List<StratumChatMessageData> messages(WidgetTester tester) =>
        tester.widget<StratumChatView>(find.byType(StratumChatView)).messages;

    List<Object?> typing(WidgetTester tester) => tester
        .widget<StratumChatView>(find.byType(StratumChatView))
        .typingUsers;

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
          (widget) =>
              widget is StratumIconButton && widget.semanticLabel == 'Send',
        ),
      );
      await tester.pump();
    }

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
}
