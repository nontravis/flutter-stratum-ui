import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_addon.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_caption_place.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/divider.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumDividerComponent;
final _catalog = [_page];

void main() {
  test('the Divider page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Divider Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Divider Example story holds three scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every Divider Example scenario draws a divider', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumDivider>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(find.byType(StratumDivider), findsWidgets, reason: scenario.name);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Divider Accessibility scenario draws a divider', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumDivider>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws a divider on each axis', (
    tester,
  ) async {
    final set = await loadDefaultThemeSet();
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: set,
        themeMode: ThemeMode.light,
        child: Localizations(
          locale: const Locale('en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(1200, 4000)),
              child: Builder(
                builder: (context) => stories.$Variants.setup(
                  context,
                  const SizedBox.shrink(),
                  stories.$Variants.args,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect({
      for (final divider in tester.widgetList<StratumDivider>(
        find.byType(StratumDivider),
      ))
        divider.axis,
    }, Axis.values.toSet());
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Variants story draws every addon on each axis', (
    tester,
  ) async {
    final set = await loadDefaultThemeSet();
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: set,
        themeMode: ThemeMode.light,
        child: Localizations(
          locale: const Locale('en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(1200, 4000)),
              child: Builder(
                builder: (context) => stories.$Variants.setup(
                  context,
                  const SizedBox.shrink(),
                  stories.$Variants.args,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    for (final axis in Axis.values) {
      final addons = [
        for (final divider in tester.widgetList<StratumDivider>(
          find.byType(StratumDivider),
        ))
          if (divider.axis == axis) divider.addon,
      ];
      expect(addons, hasLength(5), reason: axis.name);
      expect(addons.whereType<StratumDividerSlot>(), hasLength(1));
      expect({
        for (final caption in addons.whereType<StratumDividerCaption>())
          caption.place,
      }, StratumDividerCaptionPlace.values.toSet());
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground passes its axis knob to the divider', (
    tester,
  ) async {
    await openStory<StratumDivider>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'axis': 'vertical'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumDivider>(find.byType(StratumDivider)).axis,
      Axis.vertical,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its addon knob to the divider', (
    tester,
  ) async {
    await openStory<StratumDivider>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'addon': 'Caption start'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumDivider>(find.byType(StratumDivider)).addon,
      isA<StratumDividerCaption>().having(
        (caption) => caption.place,
        'place',
        StratumDividerCaptionPlace.start,
      ),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its slot addon to the divider', (
    tester,
  ) async {
    await openStory<StratumDivider>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'addon': 'Slot'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumDivider>(find.byType(StratumDivider)).addon,
      isA<StratumDividerSlot>(),
    );
    expect(find.byType(StratumSlot), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
