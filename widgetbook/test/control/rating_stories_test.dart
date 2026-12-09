import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/rating.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumRatingComponent];

final _page = _catalog.singleWhere((component) => component.name == 'Rating');

/// The five symbol boxes of the Rating, each in its focus border.
Finder symbols() => find.descendant(
  of: find.byType(StratumRating),
  matching: find.byType(StratumFocusBorder),
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Rating page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param but the callback, '
      'then the helper that switches it', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'score',
        'label',
        'semanticLabel',
        'itemLabels',
        'style',
        'size',
        'customSize',
        'disabled',
        'themeMode',
        'customStyle',
        'metrics',
        'selectable',
      ],
    );
  });

  testWidgets('a tap on a Playground symbol reports onChanged and keeps the '
      'score it picks', (tester) async {
    await openStory<StratumRating>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'selectable': 'true', 'score': '1'},
      catalog: _catalog,
    );
    await tester.tap(symbols().at(3));
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    expect(tester.widget<StratumRating>(find.byType(StratumRating)).score, 4);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a medium dot Playground with selectable on takes a tap and '
      'raises no exception', (tester) async {
    await openStory<StratumRating>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'style': 'dot', 'size': 'medium', 'selectable': 'true'},
      catalog: _catalog,
    );

    expect(tester.takeException(), isNull);
    expect(symbols(), findsNWidgets(5));
    await tester.tap(symbols().at(2));
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a dot Playground with a custom size and a larger-box metrics '
      'collects exactly when the custom size is 24 px or more', (tester) async {
    await openStory<StratumRating>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {
        'style': 'dot',
        'selectable': 'true',
        'customSize': '20',
        'metrics': 'Larger box',
      },
      catalog: _catalog,
    );

    expect(tester.takeException(), isNull);
    expect(symbols(), findsNothing);

    await pickKnob(tester, 'customSize', '30');

    expect(tester.takeException(), isNull);
    expect(symbols(), findsNWidgets(5));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style at every size', (
    tester,
  ) async {
    await openStory<StratumRating>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final rows = tester.widgetList<StratumRating>(find.byType(StratumRating));
    expect(
      {for (final row in rows) (row.style, row.size)},
      {
        for (final style in StratumRatingStyle.values)
          for (final size in [
            WidgetSize.small,
            WidgetSize.medium,
            WidgetSize.large,
          ])
            (style, size),
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('the Example story holds the six scenarios', () {
    expect(
      [
        for (final scenario in _story(StoryNames.example).scenarios)
          scenario.name,
      ],
      [
        'Shopping - a product review average',
        'Marketplace - a score in a list row',
        'Reviews - a score field in a review form',
        'Recipes - a favorites score',
        'Fitness - a step score with no symbol meaning',
        'Booking - a score field not available now',
      ],
    );
  });

  testWidgets('each Example scenario draws the rating its row describes', (
    tester,
  ) async {
    const rows =
        <
          String,
          ({
            StratumRatingStyle style,
            WidgetSize size,
            int score,
            String? label,
            bool disabled,
          })
        >{
          'Shopping - a product review average': (
            style: StratumRatingStyle.star,
            size: WidgetSize.large,
            score: 4,
            label: '4.1',
            disabled: false,
          ),
          'Marketplace - a score in a list row': (
            style: StratumRatingStyle.star,
            size: WidgetSize.small,
            score: 4,
            label: '4.1',
            disabled: false,
          ),
          'Reviews - a score field in a review form': (
            style: StratumRatingStyle.star,
            size: WidgetSize.medium,
            score: 0,
            label: null,
            disabled: false,
          ),
          'Recipes - a favorites score': (
            style: StratumRatingStyle.heart,
            size: WidgetSize.medium,
            score: 3,
            label: '3.0',
            disabled: false,
          ),
          'Fitness - a step score with no symbol meaning': (
            style: StratumRatingStyle.dot,
            size: WidgetSize.medium,
            score: 5,
            label: null,
            disabled: false,
          ),
          'Booking - a score field not available now': (
            style: StratumRatingStyle.star,
            size: WidgetSize.medium,
            score: 2,
            label: null,
            disabled: true,
          ),
        };
    for (final MapEntry(key: name, value: row) in rows.entries) {
      await openScenario<StratumRating>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );
      final rating = tester.widget<StratumRating>(find.byType(StratumRating));
      expect(
        (
          rating.style,
          rating.size,
          rating.score,
          rating.label,
          rating.disabled,
        ),
        (row.style, row.size, row.score, row.label, row.disabled),
        reason: name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
