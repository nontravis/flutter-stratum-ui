import 'package:flutter_stratum_ui/src/components/control/comment/comment_form.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/comments_block.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumCommentsBlockComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Comments block',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Comments block page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param but the callbacks, '
      'then the loadable helper', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'comments',
        'form',
        'totalCount',
        'sort',
        'countLabel',
        'emptyLabel',
        'loadMoreLabel',
        'showMoreRepliesLabel',
        'replyingToPath',
        'postedCommentPath',
        'postedAnnouncement',
        'commentBuilder',
        'replyFormBuilder',
        'sortControlBuilder',
        'customStyle',
        'loadable',
      ],
    );
  });

  testWidgets('the loadable knob shows and hides Load more comments', (
    tester,
  ) async {
    await openStory<StratumCommentsBlock>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.text('Load more comments'), findsOneWidget);
    await pickKnob(tester, 'loadable', 'false');
    expect(find.text('Load more comments'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the replyingToPath knob opens a reply form under its comment', (
    tester,
  ) async {
    await openStory<StratumCommentsBlock>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.byType(StratumCommentForm), findsOneWidget);
    await pickKnob(tester, 'replyingToPath', 'Jane Cooper');
    expect(find.byType(StratumCommentForm), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws a block in each thread state', (
    tester,
  ) async {
    await openStory<StratumCommentsBlock>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(find.byType(StratumCommentsBlock), findsNWidgets(7));
    expect(find.text('No comments yet'), findsOneWidget);
    expect(find.text('Load more comments'), findsOneWidget);
    expect(find.text('Show 3 more replies'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the block', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumCommentsBlock>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumCommentsBlock>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'No comments yet · The No comments yet text above the form',
      'More to load · The Load more comments button under the list',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'News - readers discuss an article',
    'Cooking - a recipe nobody has rated',
    'Social - a long thread loaded in pages',
  ];

  test('the Example story holds three scenarios from different app types', () {
    final names = [
      for (final scenario in _story(StoryNames.example).scenarios)
        scenario.name,
    ];
    expect(names, exampleScenarios);
    expect({for (final name in names) name.split(' - ').first}, hasLength(3));
  });

  for (final name in exampleScenarios) {
    testWidgets('the Example scenario "$name" draws its own screen with a '
        'comments block', (tester) async {
      await openScenario<StratumCommentsBlock>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumCommentsBlock), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
