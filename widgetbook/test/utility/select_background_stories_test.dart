import 'package:flutter_stratum_ui/src/components/common/model/select_background/stratum_select_background_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/select_background.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/utility/select_background.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

const _page = 'Utility/SelectBackground';
final _catalog = <Component>[StratumSelectBackgroundComponent];

const _thai = {
  'locale': {'name': 'th'},
};

/// Each Example scenario with the Thai text its scene draws once.
const _exampleScenes = {
  'Subscriptions - choose a plan': 'รายเดือน ฿199',
  'Photo picker - choose a cover photo': 'ชายหาด',
  'Settings - a side menu on a neutral surface': 'บัญชี',
};

StratumSelectBackground _surface(WidgetTester tester) => tester
    .widget<StratumSelectBackground>(find.byType(StratumSelectBackground));

Future<StratumSelectBackground> _openPlayground(
  WidgetTester tester, {
  Map<String, String> knobs = const {},
}) async {
  await openStory<StratumSelectBackground>(
    tester,
    '$_page/${StoryNames.playground}',
    catalog: _catalog,
    knobs: knobs,
  );
  expect(tester.takeException(), isNull);
  return _surface(tester);
}

void main() {
  test('the Playground has one knob per constructor param, in order', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['isSelected', 'child', 'style', 'color', 'themeMode', 'customStyle'],
    );
  });

  test('the color knob offers Brand and Gray, never Active', () {
    final arg = $Playground.args.colorArg;

    expect(arg, isA<RequiredPresetArg<ColorEnum>>());
    expect(
      [
        for (final preset in (arg as RequiredPresetArg<ColorEnum>).values)
          preset.name,
      ],
      ['Brand', 'Gray'],
    );
  });

  test('the page sits under Utility with the component story set', () {
    expect(StratumSelectBackgroundComponent.path, 'Utility');
    expect(storySetProblems(StratumSelectBackgroundComponent), isEmpty);
  });

  testWidgets('the Playground shows a chosen solid brand surface', (
    tester,
  ) async {
    final surface = await _openPlayground(tester);

    expect(surface.isSelected, isTrue);
    expect(surface.style, StratumSelectBackgroundStyle.solid);
    expect(surface.color, ColorEnum.brand);
    expect(surface.customStyle, isNull);
    expect(find.text('❖ item', skipOffstage: false), findsOneWidget);
  });

  testWidgets('the isSelected, style, and color knobs rebuild the surface', (
    tester,
  ) async {
    final surface = await _openPlayground(
      tester,
      knobs: {'isSelected': 'false', 'style': 'outline', 'color': 'Gray'},
    );

    expect(surface.isSelected, isFalse);
    expect(surface.style, StratumSelectBackgroundStyle.outline);
    expect(surface.color, ColorEnum.gray);
  });

  testWidgets('the customStyle and child knobs rebuild the surface', (
    tester,
  ) async {
    final surface = await _openPlayground(
      tester,
      knobs: {'customStyle': 'Orange fill', 'child': 'none'},
    );

    expect(surface.customStyle!.backgroundColor, isNotNull);
    expect(find.text('❖ item', skipOffstage: false), findsNothing);
  });

  testWidgets('the Variants story draws every style and color, chosen and '
      'not chosen', (tester) async {
    await openStory<StratumSelectBackground>(
      tester,
      '$_page/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(tester.takeException(), isNull);
    final surfaces = tester.widgetList<StratumSelectBackground>(
      find.byType(StratumSelectBackground),
    );
    expect(
      {
        for (final surface in surfaces)
          (surface.style, surface.color, surface.isSelected),
      },
      {
        for (final style in StratumSelectBackgroundStyle.values)
          for (final color in [ColorEnum.brand, ColorEnum.gray])
            for (final isSelected in [true, false]) (style, color, isSelected),
      },
    );
  });

  testWidgets('every story of the page opens without an error', (tester) async {
    for (final story in StratumSelectBackgroundComponent.stories) {
      await openStory<StratumSelectBackground>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  for (final MapEntry(key: name, value: text) in _exampleScenes.entries) {
    testWidgets('each Example scenario draws its own scene in Thai: $name', (
      tester,
    ) async {
      await openScenario<StratumSelectBackground>(
        tester,
        '$_page/Example',
        name,
        toolbar: _thai,
        catalog: _catalog,
      );

      expect(find.textContaining(text), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a tap in the plan scene moves the chosen surface to that row', (
    tester,
  ) async {
    await openScenario<StratumSelectBackground>(
      tester,
      '$_page/Example',
      'Subscriptions - choose a plan',
      toolbar: _thai,
      catalog: _catalog,
    );
    List<bool> chosen() => [
      for (final surface in tester.widgetList<StratumSelectBackground>(
        find.byType(StratumSelectBackground),
      ))
        surface.isSelected,
    ];
    expect(chosen(), [true, false, false]);

    await tester.tap(find.textContaining('รายปี'));
    await tester.pump();

    expect(chosen(), [false, true, false]);
  });

  test('the Accessibility story holds the nine scenarios', () {
    final story = StratumSelectBackgroundComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the surface', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumSelectBackground>(
        tester,
        StratumSelectBackgroundComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('the High contrast scenario names the selected state and the '
      'outline border as cues', (tester) async {
    await openAccessibilityScenario<StratumSelectBackground>(
      tester,
      StratumSelectBackgroundComponent,
      StoryNames.highContrast,
    );

    expect(find.textContaining('Selected, solid'), findsOneWidget);
    expect(find.textContaining('Selected, outline'), findsOneWidget);
    expect(find.textContaining('selected state'), findsWidgets);
    expect(find.textContaining('outline border'), findsOneWidget);
  });

  testWidgets('the Reduced motion trigger chooses the row', (tester) async {
    await openAccessibilityScenario<StratumSelectBackground>(
      tester,
      StratumSelectBackgroundComponent,
      StoryNames.reducedMotion,
      toolbar: _thai,
    );
    expect(_surface(tester).isSelected, isFalse);

    await tester.tap(find.text('เลือกแถว'));
    await tester.pump();

    expect(_surface(tester).isSelected, isTrue);
  });
}
