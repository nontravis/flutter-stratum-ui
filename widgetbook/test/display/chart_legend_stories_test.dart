import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/chart_legend.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumChartLegendComponent;
final _catalog = [_page];

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

void main() {
  test(
    'the Chart legend page sits in the Chart & Graphs folder of Display',
    () {
      expect(_page.path, CatalogFolder.chartAndGraphs);
    },
  );

  test('the Chart legend Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Chart legend Example story holds three scenarios of different '
      'app types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every Chart legend Example scenario draws legends', (
    tester,
  ) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumChartLegend>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(
        find.byType(StratumChartLegend),
        findsWidgets,
        reason: scenario.name,
      );
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Chart legend Accessibility scenario draws a legend', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumChartLegend>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every hue and look', (tester) async {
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

    expect(find.byType(StratumChartLegend), findsNWidgets(19 + 3));
    expect(tester.takeException(), isNull);
  });

  for (final (knob, value, check)
      in <(String, String, bool Function(StratumChartLegend))>[
        ('color', 'teal', (legend) => legend.color == ColorEnum.teal),
        ('label', 'Orders', (legend) => legend.label == 'Orders'),
        ('value', 'Count', (legend) => legend.value == '1,240'),
        ('loading', 'true', (legend) => legend.loading),
      ]) {
    testWidgets('the Playground passes its $knob knob to the legend', (
      tester,
    ) async {
      await openStory<StratumChartLegend>(
        tester,
        _playground,
        knobs: {knob: value},
        catalog: _catalog,
      );

      expect(
        check(
          tester.widget<StratumChartLegend>(find.byType(StratumChartLegend)),
        ),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
