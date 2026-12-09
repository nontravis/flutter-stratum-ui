import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/bar_chart.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumBarChartComponent;
final _catalog = [_page];

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

void main() {
  test('the Bar chart page sits in the Chart & Graphs folder of Display', () {
    expect(_page.path, CatalogFolder.chartAndGraphs);
  });

  test('the Bar chart Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Bar chart Example story holds three scenarios of different '
      'app types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every Bar chart Example scenario draws a chart', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumBarChart>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(find.byType(StratumBarChart), findsWidgets, reason: scenario.name);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Bar chart Accessibility scenario draws a chart', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumBarChart>(tester, _page, name);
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

    expect(find.byType(StratumBarChart), findsNWidgets(19 + 3 + 5 + 2));
    expect({
      for (final chart in tester.widgetList<StratumBarChart>(
        find.byType(StratumBarChart),
      ))
        chart.bars.length,
    }, containsAll([7, 12, 24]));
    expect(tester.takeException(), isNull);
  });

  for (final (knob, value, check)
      in <(String, String, bool Function(StratumBarChart))>[
        ('bars', 'With negative', (chart) => chart.bars[1].value < 0),
        ('bars', 'No bars', (chart) => chart.bars.isEmpty),
        ('color', 'amber', (chart) => chart.color == ColorEnum.amber),
        ('to', '31 Jan 2026', (chart) => chart.to.day == 31),
        ('customHeight', '200', (chart) => chart.customHeight == 200),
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
      await openStory<StratumBarChart>(
        tester,
        _playground,
        knobs: {knob: value},
        catalog: _catalog,
      );

      expect(
        check(tester.widget<StratumBarChart>(find.byType(StratumBarChart))),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
