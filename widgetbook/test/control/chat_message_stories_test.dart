import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/chat_message.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumChatMessageComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Chat message',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the ChatMessage page sits in the Control section', () {
    expect(_page.path, CatalogFolder.chat);
  });

  test('the Playground has one knob per constructor param and the helper', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'sender',
        'avatar',
        'title',
        'text',
        'textBuilder',
        'attachments',
        'time',
        'now',
        'status',
        'badge',
        'cover',
        'actions',
        'above',
        'below',
        'outgoing',
        'edited',
        'deleted',
        'showAvatar',
        'showTime',
        'semanticsLabel',
        'editedLabel',
        'deletedLabel',
        'replyLabel',
        'messageOptionsLabel',
        'customStyle',
        'pressable',
      ],
    );
  });

  testWidgets('the outgoing knob switches the message to the end side', (
    tester,
  ) async {
    await openStory<StratumChatMessage>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    final message = find.byType(StratumChatMessage);
    expect(tester.widget<StratumChatMessage>(message).outgoing, isFalse);
    await pickKnob(tester, 'outgoing', 'true');
    expect(tester.widget<StratumChatMessage>(message).outgoing, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the attachments knob offers four pictures, one tall picture, '
      'and one wide picture', (tester) async {
    await openStory<StratumChatMessage>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    final message = find.byType(StratumChatMessage);
    List<double> ratios() => [
      for (final attachment
          in tester.widget<StratumChatMessage>(message).attachments)
        (attachment as StratumChatAttachmentMedia).aspectRatio,
    ];
    await pickKnob(tester, 'attachments', 'Four pictures');
    expect(ratios(), hasLength(4));
    expect(find.text('+1'), findsOneWidget);
    await pickKnob(tester, 'attachments', 'One tall picture');
    expect(ratios(), [lessThan(1)]);
    await pickKnob(tester, 'attachments', 'One wide picture');
    expect(ratios(), [greaterThan(2)]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the pressable helper sets the four callbacks', (tester) async {
    await openStory<StratumChatMessage>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    final message = find.byType(StratumChatMessage);
    final pressable = tester.widget<StratumChatMessage>(message);
    expect(pressable.onMediaPressed, isNotNull);
    expect(pressable.onFilePressed, isNotNull);
    expect(pressable.onRetryPressed, isNotNull);
    expect(pressable.onDiscardPressed, isNotNull);
    await pickKnob(tester, 'pressable', 'false');
    final plain = tester.widget<StratumChatMessage>(message);
    expect(plain.onMediaPressed, isNull);
    expect(plain.onFilePressed, isNull);
    expect(plain.onRetryPressed, isNull);
    expect(plain.onDiscardPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws incoming and outgoing messages', (
    tester,
  ) async {
    await openStory<StratumChatMessage>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final sides = tester
        .widgetList<StratumChatMessage>(find.byType(StratumChatMessage))
        .map((message) => message.outgoing)
        .toSet();
    expect(sides, {true, false});
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the message', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumChatMessage>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Messaging - a received text message',
    'Support - a message with a title, a cover, and actions',
    'Shop - a message with a file and pictures',
    'Team chat - a message the user sent',
    'Booking - a message that failed to send',
  ];

  test('the Example story holds scenarios from different app types', () {
    final names = [
      for (final scenario in _story(StoryNames.example).scenarios)
        scenario.name,
    ];
    expect(names, exampleScenarios);
    expect({
      for (final name in names) name.split(' - ').first,
    }, hasLength(names.length));
  });

  for (final name in exampleScenarios) {
    testWidgets('the Example scenario "$name" draws its own screen with a '
        'message', (tester) async {
      await openScenario<StratumChatMessage>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumChatMessage), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
