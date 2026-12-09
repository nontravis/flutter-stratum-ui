import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_status_indicator_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_indicator.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/status_indicator.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumStatusIndicatorComponent;
final _catalog = [_page];

void main() {
  test('the Status indicator page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Status indicator Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test(
    'the Status indicator Example story holds three scenarios of different app '
    'types',
    () {
      final story = _page.stories.singleWhere(
        (story) => story.name == StoryNames.example,
      );

      expect(story.scenarios, hasLength(3));
    },
  );

  testWidgets(
    'each Status indicator Accessibility scenario draws an indicator',
    (tester) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await openAccessibilityScenario<StratumStatusIndicator>(
          tester,
          _page,
          name,
        );
        expect(tester.takeException(), isNull, reason: name);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'the Status indicator High contrast scenario shows each state with '
    'its cue',
    (tester) async {
      await openAccessibilityScenario<StratumStatusIndicator>(
        tester,
        _page,
        StoryNames.highContrast,
      );

      for (final label in [
        'Online · The word Online beside a green dot',
        'Away · The word Away beside an amber dot',
        'Payment failed · The words Payment failed beside a red dot',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('the Variants story draws an indicator in every hue', (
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
      for (final indicator in tester.widgetList<StratumStatusIndicator>(
        find.byType(StratumStatusIndicator),
      ))
        indicator.color,
    }, containsAll(ColorEnum.values));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground draws an indicator', (tester) async {
    await openStory<StratumStatusIndicator>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(find.byType(StratumStatusIndicator), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its metrics and statusDotMetrics knobs '
      'to the status indicator', (tester) async {
    await openStory<StratumStatusIndicator>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'metrics': 'Tall box', 'statusDotMetrics': 'Side 16'},
      catalog: _catalog,
    );

    final indicator = tester.widget<StratumStatusIndicator>(
      find.byType(StratumStatusIndicator),
    );
    expect(
      indicator.metrics,
      StratumStatusIndicatorMetrics.of(WidgetSize.large).copyWith(height: 44),
    );
    expect(
      indicator.statusDotMetrics,
      StratumStatusDotMetrics.of(WidgetSize.medium).copyWith(side: 16),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
