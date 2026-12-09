import 'package:flutter_stratum_ui/src/components/common/layout/setting_layout_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/layout/setting_layout_item.stories.dart'
    as setting;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/open_story.dart';

final _page = '${CatalogSection.layout.label}/SettingLayoutItem';
final _playground = '$_page/Playground';

final _catalog = [setting.SettingLayoutItemComponent];

const _desktop = {
  'viewport': {'name': 'desktop'},
};

/// The slot placeholder named [name].
Finder _slot(String name) => find.text('❖ $name', skipOffstage: false);

SettingLayoutItem _item(WidgetTester tester) =>
    tester.widget<SettingLayoutItem>(find.byType(SettingLayoutItem).first);

Future<SettingLayoutItem> _openPlayground(
  WidgetTester tester, {
  Map<String, String> knobs = const {},
}) async {
  await openStory<SettingLayoutItem>(
    tester,
    _playground,
    catalog: _catalog,
    toolbar: _desktop,
    knobs: knobs,
  );
  expect(tester.takeException(), isNull);
  return _item(tester);
}

void main() {
  test('the Playground has one knob per constructor param, in order', () {
    expect(
      [for (final arg in setting.$Playground.args.list) arg?.name],
      [
        'title',
        'description',
        'body',
        'layout',
        'fillsWidth',
        'isRequired',
        'requiredLabel',
        'customStyle',
      ],
    );
  });

  test('the page sits under Layout with the component story set', () {
    expect(setting.SettingLayoutItemComponent.path, 'Layout');
    expect(storySetProblems(setting.SettingLayoutItemComponent), isEmpty);
  });

  testWidgets('the Playground shows a titled row with a control slot', (
    tester,
  ) async {
    final item = await _openPlayground(tester);
    expect(_slot('control'), findsOneWidget);
    expect(item.title, isNotEmpty);
    expect(item.description, isNotNull);
    expect(item.layout, SettingLayoutItemLayout.responsive);
    expect(item.fillsWidth, isFalse);
    expect(item.isRequired, isFalse);
    expect(item.requiredLabel, isNull);
    expect(item.customStyle, isNull);
  });

  testWidgets('switching the layout, fillsWidth, and isRequired knobs '
      'rebuilds the row with them', (tester) async {
    final item = await _openPlayground(
      tester,
      knobs: {'layout': 'vertical', 'fillsWidth': 'true', 'isRequired': 'true'},
    );
    expect(item.layout, SettingLayoutItemLayout.vertical);
    expect(item.fillsWidth, isTrue);
    expect(item.isRequired, isTrue);
  });

  testWidgets('switching the description, requiredLabel, and customStyle '
      'knobs rebuilds the row with them', (tester) async {
    final item = await _openPlayground(
      tester,
      knobs: {
        'description': 'None',
        'requiredLabel': 'Sample',
        'customStyle': 'Description above 4.5:1',
      },
    );
    expect(item.description, isNull);
    expect(item.requiredLabel, isNotNull);
    expect(item.customStyle!.description, isNotNull);
  });

  testWidgets('switching the body knob to none leaves no control slot', (
    tester,
  ) async {
    await _openPlayground(tester, knobs: {'body': 'none'});
    expect(_slot('control'), findsNothing);
  });

  testWidgets('the Variants story draws the five Figma combinations and the '
      'required row', (tester) async {
    await openStory<SettingLayoutItem>(
      tester,
      '$_page/${StoryNames.variants}',
      catalog: _catalog,
      toolbar: _desktop,
    );
    expect(tester.takeException(), isNull);
    final items = tester
        .widgetList<SettingLayoutItem>(find.byType(SettingLayoutItem))
        .toList();
    expect(
      {for (final item in items) (item.layout, item.fillsWidth)},
      {
        (SettingLayoutItemLayout.responsive, false),
        (SettingLayoutItemLayout.horizontal, false),
        (SettingLayoutItemLayout.horizontal, true),
        (SettingLayoutItemLayout.responsive, true),
        (SettingLayoutItemLayout.vertical, true),
      },
    );
    expect(items.where((item) => item.isRequired), hasLength(1));
  });

  testWidgets('every story of the page opens without an error', (tester) async {
    for (final story in setting.SettingLayoutItemComponent.stories) {
      await openStory<Directionality>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
        toolbar: _desktop,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  testWidgets('each Example scenario draws its own rows in Thai', (
    tester,
  ) async {
    const scenes = {
      'Music streaming - playback settings': 'คุณภาพเสียง',
      'Banking - card controls': 'ระงับบัตรชั่วคราว',
      'Food delivery - delivery preferences': 'จุดส่งอาหาร',
    };
    for (final MapEntry(key: name, value: thai) in scenes.entries) {
      await openLayoutScenario<SettingLayoutItem>(
        tester,
        setting.SettingLayoutItemComponent,
        name,
      );
      expect(find.textContaining(thai), findsOneWidget, reason: name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('the delivery scenario marks its required row', (tester) async {
    await openLayoutScenario<SettingLayoutItem>(
      tester,
      setting.SettingLayoutItemComponent,
      'Food delivery - delivery preferences',
    );
    final required = tester
        .widgetList<SettingLayoutItem>(find.byType(SettingLayoutItem))
        .where((item) => item.isRequired);
    expect(required, hasLength(1));
  });

  testWidgets('each Accessibility scenario opens without an error', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openLayoutAccessibilityScenario<SettingLayoutItem>(
        tester,
        setting.SettingLayoutItemComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
