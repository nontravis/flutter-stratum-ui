import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/counter.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumCounterComponent;
final _catalog = [_page];

void main() {
  test('the Counter page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Counter Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Counter Example story holds three scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('each Counter Accessibility scenario draws a counter', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumCounter>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Counter High contrast scenario shows each state with its '
      'cue', (tester) async {
    await openAccessibilityScenario<StratumCounter>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Unread · The digits 12 in a red counter',
      'Pending approvals · The digit 5 and the outline of the counter',
      'Past the shown max · The text 99+ in a subtle counter',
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

    final counters = tester.widgetList<StratumCounter>(
      find.byType(StratumCounter),
    );
    for (final variant in StratumCounterVariant.values) {
      final ofVariant = counters.where((item) => item.variant == variant);
      expect(
        {for (final item in ofVariant) item.badgeColor},
        containsAll(StratumBadgeColor.values),
        reason: variant.name,
      );
    }
    final brand = set.light.color.brand.normal;
    for (final counter in counters.where(
      (item) =>
          item.badgeColor == StratumBadgeColor.white &&
          item.variant != StratumCounterVariant.filled,
    )) {
      expect(
        find.ancestor(
          of: find.byWidget(counter),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ContainerLayout &&
                widget.style?.backgroundColor == brand,
          ),
        ),
        findsOneWidget,
        reason: 'white ${counter.variant.name} sits on the brand surface',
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
          widget is StratumCounter &&
          widget.badgeColor == StratumBadgeColor.white &&
          widget.variant != StratumCounterVariant.filled,
    );

    await openStory<StratumCounter>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'variant': 'subtle', 'color': 'white'},
      catalog: _catalog,
    );
    expect(whiteLight(), findsOneWidget);
    expect(onBrand(whiteLight()), findsOneWidget);

    await openScenario<StratumCounter>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'E-commerce - items in the cart',
      catalog: _catalog,
    );
    expect(whiteLight(), findsWidgets);
    for (var i = 0; i < whiteLight().evaluate().length; i++) {
      expect(onBrand(whiteLight().at(i)), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground draws a counter with its count', (tester) async {
    await openStory<StratumCounter>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(
      find.descendant(
        of: find.byType(StratumCounter),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its metrics knob to the counter', (
    tester,
  ) async {
    await openStory<StratumCounter>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'metrics': 'Tall box'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumCounter>(find.byType(StratumCounter)).metrics,
      StratumCounterMetrics.of(WidgetSize.large).copyWith(height: 32),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
