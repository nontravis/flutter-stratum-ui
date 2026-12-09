import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/badge.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumBadgeComponent;
final _catalog = [_page];

void main() {
  test('the Badge page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Badge Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Badge Example story holds three scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('each Badge Accessibility scenario draws a badge', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumBadge>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Badge High contrast scenario shows each state with its '
      'cue', (tester) async {
    await openAccessibilityScenario<StratumBadge>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Blocked · The word "Blocked" in a red badge',
      'In review · The words "In review" and the outline of the badge',
      'Clear filter · A × glyph at the end of the badge',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every variant in every hue and the '
      'black and white looks', (tester) async {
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

    final badges = tester.widgetList<StratumBadge>(find.byType(StratumBadge));
    for (final variant in StratumBadgeVariant.values) {
      final ofVariant = badges.where((item) => item.variant == variant);
      expect(
        {for (final item in ofVariant) item.badgeColor},
        containsAll(StratumBadgeColor.values),
        reason: variant.name,
      );
    }
    final brand = set.light.color.brand.normal;
    for (final badge in badges.where(
      (item) =>
          item.badgeColor == StratumBadgeColor.white &&
          item.variant != StratumBadgeVariant.filled,
    )) {
      expect(
        find.ancestor(
          of: find.byWidget(badge),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ContainerLayout &&
                widget.style?.backgroundColor == brand,
          ),
        ),
        findsOneWidget,
        reason: 'white ${badge.variant.name} sits on the brand surface',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground and the Example scene put a white light look '
      'on the brand surface', (tester) async {
    Finder onBrand(Finder of) => find.ancestor(
      of: of,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ContainerLayout &&
            widget.style?.backgroundColor ==
                StratumTheme.of(tester.element(of)).color.brand.normal,
      ),
    );
    Finder whiteLight() => find.byWidgetPredicate(
      (widget) =>
          widget is StratumBadge &&
          widget.badgeColor == StratumBadgeColor.white &&
          widget.variant != StratumBadgeVariant.filled,
    );

    await openStory<StratumBadge>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'variant': 'subtle', 'color': 'white'},
      catalog: _catalog,
    );
    expect(whiteLight(), findsOneWidget);
    expect(onBrand(whiteLight()), findsOneWidget);

    await openScenario<StratumBadge>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Food delivery - order progress',
      catalog: _catalog,
    );
    expect(whiteLight(), findsWidgets);
    for (var i = 0; i < whiteLight().evaluate().length; i++) {
      expect(onBrand(whiteLight().at(i)), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground without removable draws no close button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openStory<StratumBadge>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(find.byType(StratumBadge), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Remove ')), findsNothing);
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports onRemove when its close button is '
      'pressed', (tester) async {
    final handle = tester.ensureSemantics();
    await openStory<StratumBadge>(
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
      'to the badge', (tester) async {
    await openStory<StratumBadge>(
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
      tester.widget<StratumBadge>(find.byType(StratumBadge)).metrics,
      StratumBadgeMetrics.of(WidgetSize.medium)
          .copyWith(labelPadding: 8, ghostIconSpace: 8),
    );
    expect(
      tester.widget<StratumBadge>(find.byType(StratumBadge)).closeButtonMetrics,
      StratumBadgeCloseButtonMetrics.of(WidgetSize.medium).copyWith(glyph: 10),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
