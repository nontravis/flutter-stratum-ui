import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_first_load.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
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
    expect(_page.path, CatalogSection.control.label);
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
}
