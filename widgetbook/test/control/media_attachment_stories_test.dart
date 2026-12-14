import 'package:flutter_stratum_ui/src/components/control/chat/media_attachment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/media_attachment.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumMediaAttachmentComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Media attachment',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the MediaAttachment page sits in the Control section', () {
    expect(_page.path, CatalogFolder.chat);
  });

  test('the Playground has one knob per constructor param and the helpers', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'media',
        'visible',
        'moreImagesLabel',
        'customStyle',
        'pressable',
        'expandable',
      ],
    );
  });

  testWidgets('the media knob lists the pictures and the visible knob counts '
      'the rest', (tester) async {
    await openStory<StratumMediaAttachment>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.text('+2'), findsOneWidget);
    await pickKnob(tester, 'media', 'Two pictures');
    expect(find.textContaining('+'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the media knob offers four pictures, one tall picture, and one '
      'wide picture', (tester) async {
    await openStory<StratumMediaAttachment>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    final attachment = find.byType(StratumMediaAttachment);
    await pickKnob(tester, 'media', 'Four pictures');
    expect(find.text('+1'), findsOneWidget);
    await pickKnob(tester, 'media', 'One tall picture');
    expect(
      tester
          .widget<StratumMediaAttachment>(attachment)
          .media
          .single
          .aspectRatio,
      lessThan(1),
    );
    await pickKnob(tester, 'media', 'One wide picture');
    expect(
      tester
          .widget<StratumMediaAttachment>(attachment)
          .media
          .single
          .aspectRatio,
      greaterThan(2),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the pressable and expandable helpers turn the pictures and the '
      'badge into buttons', (tester) async {
    await openStory<StratumMediaAttachment>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    final attachment = find.byType(StratumMediaAttachment);
    expect(
      tester.widget<StratumMediaAttachment>(attachment).onMediaPressed,
      isNotNull,
    );
    expect(
      tester.widget<StratumMediaAttachment>(attachment).onOverflowPressed,
      isNotNull,
    );
    await pickKnob(tester, 'pressable', 'false');
    await pickKnob(tester, 'expandable', 'false');
    final plain = tester.widget<StratumMediaAttachment>(attachment);
    expect(plain.onMediaPressed, isNull);
    expect(plain.onOverflowPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the Variants story draws one, two, three, four, and five pictures',
    (tester) async {
      await openStory<StratumMediaAttachment>(
        tester,
        '${_page.fullPath}/${StoryNames.variants}',
        catalog: _catalog,
      );
      final lengths = tester
          .widgetList<StratumMediaAttachment>(
            find.byType(StratumMediaAttachment),
          )
          .map((attachment) => attachment.media.length)
          .toSet();
      expect(lengths, containsAll([1, 2, 3, 4, 5]));
      await tester.pumpWidget(const SizedBox());
    },
  );

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the attachment', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumMediaAttachment>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Messaging - a photo from a trip',
    'Support - a ticket with screenshots',
    'Team - site photos from the field',
  ];

  test('the Example story holds scenarios from different app types', () {
    final names = [
      for (final scenario in _story(StoryNames.example).scenarios)
        scenario.name,
    ];
    expect(names, exampleScenarios);
    expect({for (final name in names) name.split(' - ').first}, hasLength(3));
  });

  for (final name in exampleScenarios) {
    testWidgets('the Example scenario "$name" draws its own screen with an '
        'attachment', (tester) async {
      await openScenario<StratumMediaAttachment>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumMediaAttachment), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
