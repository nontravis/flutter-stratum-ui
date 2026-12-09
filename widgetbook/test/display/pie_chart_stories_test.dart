import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/pie_chart.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumPieChartComponent;
final _catalog = [_page];

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

void main() {
  test('the Pie chart page sits in the Chart & Graphs folder of Display', () {
    expect(_page.path, CatalogFolder.chartAndGraphs);
  });

  test('the Pie chart Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Pie chart Example story holds three scenarios of different '
      'app types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every Pie chart Example scenario draws a chart', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumPieChart>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(find.byType(StratumPieChart), findsWidgets, reason: scenario.name);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Pie chart Accessibility scenario draws a chart', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumPieChart>(tester, _page, name);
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
              data: const MediaQueryData(size: Size(1200, 6000)),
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

    expect(find.byType(StratumPieChart), findsNWidgets(19 + 5));
    expect(tester.takeException(), isNull);
  });

  for (final (knob, value, check)
      in <(String, String, bool Function(StratumPieChart))>[
        ('slices', 'One slice', (chart) => chart.slices.length == 1),
        ('slices', 'No slices', (chart) => chart.slices.isEmpty),
        ('customSize', '200', (chart) => chart.customSize == 200),
        ('loading', 'true', (chart) => chart.loading),
        (
          'loadingLabel',
          'Sample word',
          (chart) => chart.loadingLabel == 'Please wait',
        ),
        (
          'noDataLabel',
          'Sample word',
          (chart) => chart.noDataLabel == 'Nothing to show',
        ),
        (
          'chartTypeLabel',
          'Sample word',
          (chart) => chart.chartTypeLabel == 'Graph',
        ),
        (
          'semanticsLabel',
          'Sample word',
          (chart) => chart.semanticsLabel == 'Weekly trend summary',
        ),
      ]) {
    testWidgets('the Playground passes its $knob knob to the chart', (
      tester,
    ) async {
      await openStory<StratumPieChart>(
        tester,
        _playground,
        knobs: {knob: value},
        catalog: _catalog,
      );

      expect(
        check(tester.widget<StratumPieChart>(find.byType(StratumPieChart))),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
