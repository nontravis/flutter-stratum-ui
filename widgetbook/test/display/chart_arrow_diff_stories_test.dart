import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/chart_arrow_diff.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumChartArrowDiffComponent;
final _catalog = [_page];

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

void main() {
  test(
    'the Chart arrow diff page sits in the Chart & Graphs folder of Display',
    () {
      expect(_page.path, CatalogFolder.chartAndGraphs);
    },
  );

  test('the Chart arrow diff Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Chart arrow diff Example story holds three scenarios of different '
      'app types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every Chart arrow diff Example scenario draws the arrow diff', (
    tester,
  ) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumChartArrowDiff>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(
        find.byType(StratumChartArrowDiff),
        findsWidgets,
        reason: scenario.name,
      );
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'each Chart arrow diff Accessibility scenario draws the arrow diff',
    (tester) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await openAccessibilityScenario<StratumChartArrowDiff>(
          tester,
          _page,
          name,
        );
        expect(tester.takeException(), isNull, reason: name);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('the Variants story draws every direction and size', (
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

    expect(find.byType(StratumChartArrowDiff), findsNWidgets(3 + 2));
    expect(tester.takeException(), isNull);
  });

  for (final (knob, value, check)
      in <(String, String, bool Function(StratumChartArrowDiff))>[
        ('percent', '-3.2', (diff) => diff.percent == -3.2),
        (
          'upLabel',
          'From last month',
          (diff) => diff.upLabel == 'Up from last month',
        ),
        (
          'downLabel',
          'From last month',
          (diff) => diff.downLabel == 'Down from last month',
        ),
        (
          'noChangeLabel',
          'From last month',
          (diff) => diff.noChangeLabel == 'Same as last month',
        ),
      ]) {
    testWidgets('the Playground passes its $knob knob to the arrow diff', (
      tester,
    ) async {
      await openStory<StratumChartArrowDiff>(
        tester,
        _playground,
        knobs: {knob: value},
        catalog: _catalog,
      );

      expect(
        check(
          tester.widget<StratumChartArrowDiff>(
            find.byType(StratumChartArrowDiff),
          ),
        ),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
