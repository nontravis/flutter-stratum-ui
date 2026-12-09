import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_variant.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/tag.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumTagComponent;
final _catalog = [_page];

void main() {
  test('the Tag page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Tag Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Tag Example story holds three scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('pressing a tag close button in an Example scene removes that '
      'tag', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );
    for (final scenario in story.scenarios) {
      await openScenario<StratumTag>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      final before = tester.widgetList(find.byType(StratumTag)).length;
      final tag = find.byType(StratumTag).first;
      final end = tester.getRect(tag);

      await tester.tapAt(Offset(end.right - 12, end.center.dy));
      await tester.pumpAndSettle();

      expect(
        tester.widgetList(find.byType(StratumTag)).length,
        before - 1,
        reason: scenario.name,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Tag Accessibility scenario draws a tag', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumTag>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Tag High contrast scenario shows each state with its '
      'cue', (tester) async {
    await openAccessibilityScenario<StratumTag>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Jane Cooper · The name on the tag and the outline of the outline look',
      'Remove Jane · A × glyph at the end of the tag',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every variant, size, and slot', (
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

    final tags = tester.widgetList<StratumTag>(find.byType(StratumTag));
    for (final variant in StratumTagVariant.values) {
      final ofVariant = tags.where((item) => item.variant == variant);
      expect(
        {for (final item in ofVariant) item.size},
        containsAll(const [
          WidgetSize.small,
          WidgetSize.medium,
          WidgetSize.large,
        ]),
        reason: variant.name,
      );
      expect(
        ofVariant.where((item) => item.avatar != null),
        isNotEmpty,
        reason: variant.name,
      );
      expect(
        ofVariant.where((item) => item.icon != null),
        isNotEmpty,
        reason: variant.name,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground without removable draws no close button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openStory<StratumTag>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(find.byType(StratumTag), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Remove ')), findsNothing);
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports onRemove when its close button is '
      'pressed', (tester) async {
    final handle = tester.ensureSemantics();
    await openStory<StratumTag>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'removable': 'true'},
      catalog: _catalog,
    );

    await tester.tap(find.bySemanticsLabel(RegExp('^Remove ')));
    await tester.pump();

    expect(find.text('onRemove called'), findsOneWidget);
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its metrics and closeButtonMetrics knobs '
      'to the tag', (tester) async {
    await openStory<StratumTag>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {
        'metrics': 'Wide padding',
        'closeButtonMetrics': 'Large glyph',
        'removable': 'true',
      },
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumTag>(find.byType(StratumTag)).metrics,
      StratumTagMetrics.of(WidgetSize.medium)
          .copyWith(labelPaddingStart: 10, labelPaddingEnd: 10),
    );
    expect(
      tester.widget<StratumTag>(find.byType(StratumTag)).closeButtonMetrics,
      StratumBadgeCloseButtonMetrics.of(WidgetSize.medium).copyWith(glyph: 10),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
