import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/breadcrumb.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/open_story.dart';

final _page = stories.StratumBreadcrumbComponent;
final _catalog = [_page];

void main() {
  test('the Breadcrumb page sits directly under Navigation', () {
    expect(_page.path, CatalogSection.navigation.label);
  });

  testWidgets('the Breadcrumb Playground draws the label of each section', (
    tester,
  ) async {
    await openStory<StratumBreadcrumb>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Shoes'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Breadcrumb Variants draw each separator at each size', (
    tester,
  ) async {
    await openStory<StratumBreadcrumb>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final bars = tester.widgetList<StratumBreadcrumb>(
      find.byType(StratumBreadcrumb),
    );
    expect(
      {for (final bar in bars) (bar.separator, bar.size)},
      {
        for (final separator in const [
          StratumBreadcrumbSeparator.arrow(),
          StratumBreadcrumbSeparator.slash(),
          StratumBreadcrumbSeparator.text('•'),
        ])
          for (final size in [
            WidgetSize.small,
            WidgetSize.medium,
            WidgetSize.large,
          ])
            (separator, size),
        (const StratumBreadcrumbSeparator.arrow(), null),
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  for (final scenario in const [
    'E-commerce - browsing a product category',
    'Banking - a statement inside an account',
    'Learning - a lesson that is not open yet',
    'Real estate - a long trail in a narrow panel',
  ]) {
    testWidgets('the Example scenario "$scenario" ends its trail on the page '
        'shown', (tester) async {
      await openScenario<StratumBreadcrumb>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario,
        catalog: _catalog,
      );

      final items = tester
          .widget<StratumBreadcrumb>(find.byType(StratumBreadcrumb))
          .items;
      expect(items.length, greaterThanOrEqualTo(3));
      expect(items.last.onPressed, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
