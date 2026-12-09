import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/emoji_rating.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/emoji_rating.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumEmojiRatingComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Emoji rating',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Emoji rating page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param but the callback, '
      'then the helper that switches it', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'score',
        'semanticLabel',
        'itemLabels',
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

  testWidgets('a tap on a Playground face reports onChanged and keeps the '
      'face it picks', (tester) async {
    await openStory<StratumEmojiRating>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'selectable': 'true', 'score': '1'},
      catalog: _catalog,
    );
    await tester.tap(
      find
          .descendant(
            of: find.byType(StratumEmojiRating),
            matching: find.byType(StratumInkWell),
          )
          .at(3),
    );
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    expect(
      tester.widget<StratumEmojiRating>(find.byType(StratumEmojiRating)).score,
      4,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every size', (tester) async {
    await openStory<StratumEmojiRating>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final rows = tester.widgetList<StratumEmojiRating>(
      find.byType(StratumEmojiRating),
    );
    expect(
      {for (final row in rows) row.size},
      {WidgetSize.small, WidgetSize.medium, WidgetSize.large},
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('the Example story holds the four scenarios', () {
    expect(
      [
        for (final scenario in _story(StoryNames.example).scenarios)
          scenario.name,
      ],
      [
        'Shopping - a feedback question after checkout',
        'Support - the answer picked after a chat',
        'Orders - a past answer in a history row',
        'Onboarding - a feedback question not available now',
      ],
    );
  });

  testWidgets('each Example scenario draws the faces its row describes', (
    tester,
  ) async {
    const rows = <String, ({WidgetSize size, int score, bool disabled})>{
      'Shopping - a feedback question after checkout': (
        size: WidgetSize.large,
        score: 0,
        disabled: false,
      ),
      'Support - the answer picked after a chat': (
        size: WidgetSize.large,
        score: 4,
        disabled: false,
      ),
      'Orders - a past answer in a history row': (
        size: WidgetSize.small,
        score: 2,
        disabled: false,
      ),
      'Onboarding - a feedback question not available now': (
        size: WidgetSize.medium,
        score: 0,
        disabled: true,
      ),
    };
    for (final MapEntry(key: name, value: row) in rows.entries) {
      await openScenario<StratumEmojiRating>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );
      final rating = tester.widget<StratumEmojiRating>(
        find.byType(StratumEmojiRating),
      );
      expect(
        (rating.size, rating.score, rating.disabled),
        (row.size, row.score, row.disabled),
        reason: name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
