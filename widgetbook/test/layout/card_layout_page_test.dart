import 'package:flutter_stratum_ui/src/components/common/layout/card_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/card_layout/card_layout_type.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/layout/card_layout.stories.dart'
    as card_layout;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/open_story.dart';

final _page = '${CatalogSection.layout.label}/CardLayout';
final _playground = '$_page/Playground';

final _catalog = [card_layout.CardLayoutComponent];

const _desktop = {
  'viewport': {'name': 'desktop'},
};

/// The slot placeholder named [name].
Finder _slot(String name) => find.text('❖ $name', skipOffstage: false);

CardLayout _card(WidgetTester tester) =>
    tester.widget<CardLayout>(find.byType(CardLayout).first);

void main() {
  test('the Playground has one knob per constructor param, in order', () {
    expect(
      [for (final arg in card_layout.$Playground.args.list) arg?.name],
      ['top', 'tab', 'body', 'type', 'customStyle'],
    );
  });

  test('the page sits under Layout with the layout story set', () {
    expect(card_layout.CardLayoutComponent.path, 'Layout');
    expect(storySetProblems(card_layout.CardLayoutComponent), isEmpty);
  });

  testWidgets('the Playground shows a top and a body slot and no tab slot', (
    tester,
  ) async {
    await openStory<StratumSlot>(
      tester,
      _playground,
      catalog: _catalog,
      toolbar: _desktop,
    );
    expect(_slot('top navigation'), findsOneWidget);
    expect(_slot('body'), findsOneWidget);
    expect(_slot('tab'), findsNothing);
    expect(_card(tester).type, CardLayoutType.round);
  });

  testWidgets('switching the type knob builds a rectangle card', (
    tester,
  ) async {
    await openStory<StratumSlot>(
      tester,
      _playground,
      catalog: _catalog,
      toolbar: _desktop,
      knobs: {'type': 'rectangle'},
    );
    expect(tester.takeException(), isNull);
    expect(_card(tester).type, CardLayoutType.rectangle);
  });

  testWidgets('switching the tab knob to slot adds the tab slot', (
    tester,
  ) async {
    await openStory<StratumSlot>(
      tester,
      _playground,
      catalog: _catalog,
      toolbar: _desktop,
      knobs: {'tab': 'slot'},
    );
    expect(_slot('tab'), findsOneWidget);
  });

  testWidgets('every story of the page opens without an error', (tester) async {
    for (final story in card_layout.CardLayoutComponent.stories) {
      await openStory<Directionality>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
        toolbar: _desktop,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  testWidgets('each Example scenario draws its own card in Thai', (
    tester,
  ) async {
    const scenes = {
      'Banking - account balance with its history tabs': '฿48,250.75',
      'Food delivery - no orders yet': 'ยังไม่มีออเดอร์',
      'Project management - sprint progress panel': 'สปรินต์ 24',
    };
    for (final MapEntry(key: name, value: thai) in scenes.entries) {
      await openLayoutScenario<CardLayout>(
        tester,
        card_layout.CardLayoutComponent,
        name,
      );
      expect(find.text(thai), findsOneWidget, reason: name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('the empty-orders scenario shows its empty state as the body', (
    tester,
  ) async {
    await openLayoutScenario<CardLayout>(
      tester,
      card_layout.CardLayoutComponent,
      'Food delivery - no orders yet',
    );
    final card = _card(tester);
    expect(card.tab, isNull);
    expect(
      find.descendant(
        of: find.byType(CardLayout),
        matching: find.text('ยังไม่มีออเดอร์'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('each Accessibility scenario opens without an error', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openLayoutAccessibilityScenario<CardLayout>(
        tester,
        card_layout.CardLayoutComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
