import 'package:flutter_stratum_ui/src/components/control/chat/chat_tools.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/chat_tools.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumChatToolsComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Chat tools',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the ChatTools page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'showFile',
        'showCamera',
        'showMedia',
        'showEmoji',
        'canSend',
        'streaming',
        'attachFileLabel',
        'takePhotoLabel',
        'addMediaLabel',
        'addEmojiLabel',
        'sendLabel',
        'stopLabel',
        'disabled',
        'customStyle',
      ],
    );
  });

  testWidgets('the show knobs hide their tools and send stays', (tester) async {
    await openStory<StratumChatTools>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.byType(StratumIconButton), findsNWidgets(5));
    await pickKnob(tester, 'showFile', 'false');
    expect(find.byType(StratumIconButton), findsNWidgets(4));
    await pickKnob(tester, 'showCamera', 'false');
    await pickKnob(tester, 'showMedia', 'false');
    await pickKnob(tester, 'showEmoji', 'false');
    expect(find.byType(StratumIconButton), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws the tools, send, and disabled rows', (
    tester,
  ) async {
    await openStory<StratumChatTools>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final rows = tester.widgetList<StratumChatTools>(
      find.byType(StratumChatTools),
    );
    expect(rows.any((row) => row.streaming), isTrue);
    expect(rows.any((row) => !row.canSend), isTrue);
    expect(rows.any((row) => row.disabled), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the tools', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumChatTools>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Support - a chat with every tool',
    'Messaging - text and emoji only',
    'Assistant - a response streams',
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
    testWidgets('the Example scenario "$name" draws its own screen with '
        'tools', (tester) async {
      await openScenario<StratumChatTools>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumChatTools), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
