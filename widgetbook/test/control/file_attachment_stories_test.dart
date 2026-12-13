import 'package:flutter_stratum_ui/src/components/control/chat/file_attachment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/file_attachment.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumFileAttachmentComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'File attachment',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the FileAttachment page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param and the helpers', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'files',
        'visible',
        'fileLabel',
        'moreFilesLabel',
        'customStyle',
        'pressable',
        'expandable',
      ],
    );
  });

  testWidgets('the files knob lists the files and the visible knob counts '
      'the rest', (tester) async {
    await openStory<StratumFileAttachment>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.text('+ 3'), findsOneWidget);
    await pickKnob(tester, 'files', 'Two files');
    expect(find.textContaining('+'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the pressable and expandable helpers turn names and the count '
      'into links', (tester) async {
    await openStory<StratumFileAttachment>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    final attachment = find.byType(StratumFileAttachment);
    expect(
      tester.widget<StratumFileAttachment>(attachment).onFilePressed,
      isNotNull,
    );
    expect(
      tester.widget<StratumFileAttachment>(attachment).onOverflowPressed,
      isNotNull,
    );
    await pickKnob(tester, 'pressable', 'false');
    await pickKnob(tester, 'expandable', 'false');
    final plain = tester.widget<StratumFileAttachment>(attachment);
    expect(plain.onFilePressed, isNull);
    expect(plain.onOverflowPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws one, two, and five files', (
    tester,
  ) async {
    await openStory<StratumFileAttachment>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final lengths = tester
        .widgetList<StratumFileAttachment>(find.byType(StratumFileAttachment))
        .map((attachment) => attachment.files.length)
        .toSet();
    expect(lengths, containsAll([1, 2, 5]));
    await tester.pumpWidget(const SizedBox());
  });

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
      await openAccessibilityScenario<StratumFileAttachment>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Messaging - a contract sent as two files',
    'Support - a ticket with a bundle of screenshots',
    'Team - one spreadsheet shared in a thread',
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
      await openScenario<StratumFileAttachment>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumFileAttachment), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
