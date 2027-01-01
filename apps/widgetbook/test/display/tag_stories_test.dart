import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_variant.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/tag.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumTagComponent;
final _catalog = [_page];

Future<void> _openGallery(WidgetTester tester) => openScenario<StratumTag>(
  tester,
  '${_page.fullPath}/${StoryNames.example}',
  figmaExamplesScenarioName,
  catalog: _catalog,
);

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      [
        'A person in a field',
        'A skill on a profile',
        'A recipient of an email',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each tag is removed by its button and comes back', (
    tester,
  ) async {
    await _openGallery(tester);

    for (final label in ['Jane Cooper', 'Photography', 'malee@example.com']) {
      final tag = find.widgetWithText(StratumTag, label);
      await tester.tap(find.bySemanticsLabel('Remove $label'));
      await tester.pumpAndSettle();
      expect(tag, findsNothing, reason: label);

      await tester.tap(find.text('Show again'));
      await tester.pumpAndSettle();
      expect(tag, findsOneWidget, reason: label);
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

  testWidgets('the Variants story draws every variant, size, and lead', (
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
        ofVariant.where((item) => item.lead is StratumIconCircleAvatar),
        isNotEmpty,
        reason: variant.name,
      );
      expect(
        ofVariant.where((item) => item.lead is StratumIconGlyph),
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
    try {
      await openStory<StratumTag>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        catalog: _catalog,
      );

      expect(find.byType(StratumTag), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Remove ')), findsNothing);
    } finally {
      handle.dispose();
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground reports onRemove when its close button is '
      'pressed', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await openStory<StratumTag>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: {'removable': 'true'},
        catalog: _catalog,
      );

      await tester.tap(find.bySemanticsLabel(RegExp('^Remove ')));
      await tester.pump();

      expect(find.text('onRemove called'), findsOneWidget);
    } finally {
      handle.dispose();
    }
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
