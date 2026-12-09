import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/line_chart.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumLineChartComponent;
final _catalog = [_page];

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

void main() {
  test('the Line chart page sits in the Chart & Graphs folder of Display', () {
    expect(_page.path, CatalogFolder.chartAndGraphs);
  });

  test('the Line chart Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Line chart Example story holds three scenarios of different '
      'app types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every Line chart Example scenario draws a chart', (
    tester,
  ) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumLineChart>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(
        find.byType(StratumLineChart),
        findsWidgets,
        reason: scenario.name,
      );
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Line chart Accessibility scenario draws a chart', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumLineChart>(tester, _page, name);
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

    expect(find.byType(StratumLineChart), findsNWidgets(19 + 8 + 5 + 2));
    final charts = tester.widgetList<StratumLineChart>(
      find.byType(StratumLineChart),
    );
    expect(charts.any((chart) => chart.compareValue != null), isTrue);
    expect(charts.any((chart) => chart.today != null), isTrue);
    expect(
      charts.any((chart) => chart.layout == StratumChartLayout.compact),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  for (final (knob, value, check)
      in <(String, String, bool Function(StratumLineChart))>[
        ('series', 'Two lines', (chart) => chart.series.length == 2),
        ('series', 'No points', (chart) => chart.series.single.points.isEmpty),
        ('to', '31 Jan 2026', (chart) => chart.to.day == 31),
        (
          'compareValue',
          'Below the last value',
          (chart) => chart.compareValue == 30,
        ),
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
        ('upLabel', 'Sample word', (chart) => chart.upLabel == 'Rising'),
        ('downLabel', 'Sample word', (chart) => chart.downLabel == 'Falling'),
      ]) {
    testWidgets('the Playground passes its $knob knob to the chart', (
      tester,
    ) async {
      await openStory<StratumLineChart>(
        tester,
        _playground,
        knobs: {knob: value},
        catalog: _catalog,
      );

      expect(
        check(tester.widget<StratumLineChart>(find.byType(StratumLineChart))),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
