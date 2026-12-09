import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/status_dot.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumStatusDotComponent;
final _catalog = [_page];

void main() {
  test('the Status dot page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Status dot Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Status dot Example story holds three scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every dot in an Example scenario has its status word as '
      'visible text, so no hue carries the meaning alone', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );
    final words = RegExp(r', (Online|Away|Offline|Busy)$');

    for (final scenario in story.scenarios) {
      await openScenario<StratumStatusDot>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      final dots = tester.widgetList(find.byType(StratumStatusDot)).length;
      final labeled = tester
          .widgetList<Text>(find.byType(Text))
          .where((text) => words.hasMatch(text.data ?? ''))
          .length;

      expect(labeled, dots, reason: scenario.name);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Status dot Accessibility scenario draws a dot', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumStatusDot>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Status dot High contrast scenario shows each state with '
      'its cue', (tester) async {
    await openAccessibilityScenario<StratumStatusDot>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Online · The word Online beside a green dot',
      'Away · The word Away beside an amber dot',
      'Offline · The word Offline beside a gray dot',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws a dot in every hue', (tester) async {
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
      for (final dot in tester.widgetList<StratumStatusDot>(
        find.byType(StratumStatusDot),
      ))
        dot.color,
    }, containsAll(ColorEnum.values));
    expect(tester.takeException(), isNull);
  });

  test('the Playground offers a size knob with the one step the dot '
      'draws, opening empty', () {
    final knob =
        _page.stories
                .singleWhere((story) => story.name == StoryNames.playground)
                .args
                .safeList
                .singleWhere((arg) => arg.name == 'size')
            as NullableEnumArg<WidgetSize>;

    expect(knob.value, isNull);
    expect(knob.values, [WidgetSize.medium]);
  });

  testWidgets('the Playground draws a dot', (tester) async {
    await openStory<StratumStatusDot>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(find.byType(StratumStatusDot), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its metrics knob to the status dot', (
    tester,
  ) async {
    await openStory<StratumStatusDot>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'metrics': 'Side 12'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumStatusDot>(find.byType(StratumStatusDot)).metrics,
      StratumStatusDotMetrics.of(WidgetSize.medium).copyWith(side: 12),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
