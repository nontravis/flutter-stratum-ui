import 'package:flutter_stratum_ui/src/components/control/chat/chat_divider.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/chat_divider.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumChatDividerComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Chat divider',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the ChatDivider page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      ['day', 'now', 'showDivider', 'label', 'customStyle'],
    );
  });

  testWidgets('the day knob words the divider as today, yesterday, or a date', (
    tester,
  ) async {
    Finder inDivider(String text) => find.descendant(
      of: find.byType(StratumChatDivider),
      matching: find.text(text),
    );
    await openStory<StratumChatDivider>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(inDivider('Today'), findsOneWidget);
    await pickKnob(tester, 'day', 'Yesterday');
    expect(inDivider('Yesterday'), findsOneWidget);
    await pickKnob(tester, 'day', 'Five days ago');
    expect(inDivider('Today'), findsNothing);
    expect(inDivider('Yesterday'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the showDivider knob hides the side lines', (tester) async {
    await openStory<StratumChatDivider>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.byType(StratumDivider), findsNWidgets(2));
    await pickKnob(tester, 'showDivider', 'false');
    expect(find.byType(StratumDivider), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws the lines on and off', (tester) async {
    await openStory<StratumChatDivider>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final shown = tester
        .widgetList<StratumChatDivider>(find.byType(StratumChatDivider))
        .map((divider) => divider.showDivider)
        .toSet();
    expect(shown, {true, false});
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the divider', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumChatDivider>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Messaging - a thread opens on today',
    'Support - an older conversation reads a date',
    'Assistant - a new session starts with its own label',
    'Team - the day label alone above a pinned message',
  ];

  test('the Example story holds scenarios from different app types', () {
    final names = [
      for (final scenario in _story(StoryNames.example).scenarios)
        scenario.name,
    ];
    expect(names, exampleScenarios);
    expect({for (final name in names) name.split(' - ').first}, hasLength(4));
  });

  for (final name in exampleScenarios) {
    testWidgets('the Example scenario "$name" draws its own screen with a '
        'divider', (tester) async {
      await openScenario<StratumChatDivider>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumChatDivider), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
