import 'package:flutter_stratum_ui/src/components/control/link/linkified_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/linkified_text.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[LinkifiedTextComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Linkified text',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

final _arabic = RegExp('[\u0600-\u06FF]');

/// The running texts on screen that sit under [direction] and hold Arabic
/// letters.
List<String> _arabicTexts(WidgetTester tester, TextDirection direction) => [
  for (final element in find.byType(LinkifiedText).evaluate())
    if (Directionality.of(element) == direction &&
        _arabic.hasMatch((element.widget as LinkifiedText).text))
      (element.widget as LinkifiedText).text,
];

void main() {
  test('the Linkified text page sits in the Link folder of the Control '
      'section', () {
    expect(_page.path, CatalogFolder.link);
    expect(CatalogFolder.link.split('/').first, CatalogSection.control.label);
  });

  test(
    'the Playground has one knob per constructor param but the callback',
    () {
      expect(
        [
          for (final arg in _story(StoryNames.playground).args.safeList)
            arg.name,
        ],
        [
          'text',
          'isExternal',
          'externalLabel',
          'style',
          'disabled',
          'themeMode',
        ],
      );
    },
  );

  testWidgets('a tap on a Playground link reports onLinkPressed', (
    tester,
  ) async {
    await openStory<LinkifiedText>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.text('conditions'));
    await tester.pump();

    expect(find.text('onLinkPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every link syntax, the external rule, '
      'disabled, a long link, and right to left', (tester) async {
    await openStory<LinkifiedText>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final texts = tester.widgetList<LinkifiedText>(find.byType(LinkifiedText));
    expect(texts, hasLength(8));
    expect(texts.where((text) => text.disabled), hasLength(1));
    expect(texts.where((text) => text.isExternal != null), hasLength(1));
    expect([
      for (final element in find.byType(LinkifiedText).evaluate())
        Directionality.of(element),
    ], contains(TextDirection.rtl));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the right to left variant reads an Arabic sentence and the '
      'left to right ones do not', (tester) async {
    await openStory<LinkifiedText>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(_arabicTexts(tester, TextDirection.rtl), hasLength(1));
    expect(_arabicTexts(tester, TextDirection.ltr), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Right to left scenario draws the Arabic sentence on its '
      'right to left stage only', (tester) async {
    await openAccessibilityScenario<LinkifiedText>(
      tester,
      _page,
      StoryNames.rightToLeft,
    );

    expect(_arabicTexts(tester, TextDirection.rtl), hasLength(1));
    expect(_arabicTexts(tester, TextDirection.ltr), isEmpty);
    expect(find.byType(LinkifiedText), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the running text', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<LinkifiedText>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<LinkifiedText>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Enabled · The underline',
      'External · The outside-link icon',
      'Disabled · Fainter words and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<LinkifiedText>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Disable the links'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Example story holds three scenarios from different apps', () {
    expect(
      [
        for (final scenario in _story(StoryNames.example).scenarios)
          scenario.name,
      ],
      [
        'Banking - agreeing to the terms',
        'Support - reading a reply',
        'Messaging - reading a pasted message',
      ],
    );
  });

  testWidgets('the Messaging scenario draws a pasted message with its links', (
    tester,
  ) async {
    await openScenario<LinkifiedText>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Messaging - reading a pasted message',
      catalog: _catalog,
    );

    expect(
      tester.widget<LinkifiedText>(find.byType(LinkifiedText)).text,
      contains('help@example.com'),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
