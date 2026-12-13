import 'package:flutter_stratum_ui/src/components/control/comment/comment_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/comment_form.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumCommentFormComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Comment form',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Comment form page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param but the '
      'controller and the callbacks', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'avatar',
        'replyTo',
        'placeholder',
        'submitLabel',
        'fieldLabel',
        'errorText',
        'retryLabel',
        'cancelLabel',
        'postedAnnouncement',
        'disabled',
        'loading',
        'customStyle',
      ],
    );
  });

  testWidgets('the reply knob makes the Playground form a reply form', (
    tester,
  ) async {
    await openStory<StratumCommentForm>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'replyTo': 'Jane Cooper'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumCommentForm>(find.byType(StratumCommentForm))
          .replyTo,
      'Jane Cooper',
    );
    expect(find.text('Cancel'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tap on Cancel in a reply form reports onCancelled', (
    tester,
  ) async {
    await openStory<StratumCommentForm>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'replyTo': 'Jane Cooper'},
      catalog: _catalog,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pump();

    expect(find.text('onCancelled called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws a comment form and a reply form', (
    tester,
  ) async {
    await openStory<StratumCommentForm>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final forms = tester.widgetList<StratumCommentForm>(
      find.byType(StratumCommentForm),
    );
    expect(forms.any((form) => form.replyTo == null), isTrue);
    expect(forms.any((form) => form.replyTo != null), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the form', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumCommentForm>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumCommentForm>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Failed post · The ⚠ glyph, the error text, and the Retry button',
      'Posting · The post button shows a spinner and reads Loading',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'News - a reader comments on an article',
    'Cooking - a cook replies to a review',
    'Social - a post fails and keeps the text',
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
        'comment form', (tester) async {
      await openScenario<StratumCommentForm>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumCommentForm), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
