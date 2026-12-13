import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_status.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/chat_status.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumChatStatusComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Chat status',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the ChatStatus page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param and the helpers', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'status',
        'statusLabel',
        'retryLabel',
        'discardLabel',
        'failedAnnouncement',
        'customStyle',
        'retryable',
        'discardable',
      ],
    );
  });

  testWidgets('the status knob picks the look and the helpers show the '
      'actions', (tester) async {
    await openStory<StratumChatStatus>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.byType(StratumButton), findsNothing);
    await pickKnob(tester, 'status', 'failed');
    expect(find.byType(StratumButton), findsOneWidget);
    expect(find.byType(StratumIconButton), findsOneWidget);
    await pickKnob(tester, 'discardable', 'false');
    expect(find.byType(StratumIconButton), findsNothing);
    await pickKnob(tester, 'retryable', 'false');
    expect(find.byType(StratumButton), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every status', (tester) async {
    await openStory<StratumChatStatus>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final drawn = tester
        .widgetList<StratumChatStatus>(find.byType(StratumChatStatus))
        .map((status) => status.status)
        .toSet();
    expect(drawn, StratumChatSendStatus.values.toSet());
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the status', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumChatStatus>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Messaging - a message the other person read',
    'Support - a message that failed to send',
    'Assistant - a question on its way',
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
        'status', (tester) async {
      await openScenario<StratumChatStatus>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumChatStatus), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
