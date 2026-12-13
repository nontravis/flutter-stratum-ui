import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/comment.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumCommentComponent];

final _page = _catalog.singleWhere((component) => component.name == 'Comment');

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Comment page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param but the callbacks, '
      'then the editable helper', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'comment',
        'level',
        'replyToAuthor',
        'showActions',
        'showLike',
        'showDislike',
        'showReply',
        'likeLabel',
        'dislikeLabel',
        'replyLabel',
        'editLabel',
        'deleteLabel',
        'saveLabel',
        'cancelLabel',
        'editFieldLabel',
        'editedLabel',
        'highlightLabel',
        'replyToLabel',
        'customStyle',
        'editable',
      ],
    );
  });

  testWidgets('the editable knob shows and hides Edit on an own comment', (
    tester,
  ) async {
    await openStory<StratumComment>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await pickKnob(tester, 'comment', 'Your own comment');
    expect(find.text('Edit'), findsOneWidget);
    await pickKnob(tester, 'editable', 'false');
    expect(find.text('Edit'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tap on Reply in the Playground reports onReplyPressed', (
    tester,
  ) async {
    await openStory<StratumComment>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.text('Reply'));
    await tester.pump();

    expect(find.text('onReplyPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every level', (tester) async {
    await openStory<StratumComment>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final levels = tester
        .widgetList<StratumComment>(find.byType(StratumComment))
        .map((comment) => comment.level)
        .toSet();
    expect(levels, StratumCommentLevel.values.toSet());
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the comment', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumComment>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumComment>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Liked by you · A filled thumb icon and the raised count',
      'Highlighted · The Highlighted text label under the time',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'News - a reader replies under an article',
    'Cooking - a cook rates a recipe',
    'Social - a highlighted comment in a preview',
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
        'comment', (tester) async {
      await openScenario<StratumComment>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumComment), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
