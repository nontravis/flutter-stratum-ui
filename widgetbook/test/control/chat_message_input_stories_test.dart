import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/chat_message_input.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumChatMessageInputComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Chat message input',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Chat message input page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test('the Playground has one knob per constructor param but the controller, '
      'the focus node, and the callbacks', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'thread',
        'uploads',
        'above',
        'placeholder',
        'fieldLabel',
        'errorText',
        'attachFileLabel',
        'takePhotoLabel',
        'addMediaLabel',
        'addEmojiLabel',
        'sendLabel',
        'stopLabel',
        'removeUploadLabel',
        'uploadingLabel',
        'streaming',
        'disabled',
        'customStyle',
        'removable',
      ],
    );
  });

  testWidgets('the uploads knob draws one chip for each upload', (
    tester,
  ) async {
    await openStory<StratumChatMessageInput>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'uploads': 'Finished and file'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumChatMessageInput>(find.byType(StratumChatMessageInput))
          .uploads,
      hasLength(2),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the removable knob hides every remove button', (tester) async {
    await openStory<StratumChatMessageInput>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'uploads': 'One finished', 'removable': 'false'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumChatMessageInput>(find.byType(StratumChatMessageInput))
          .onUploadRemoved,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tap on a tool reports its callback', (tester) async {
    await openStory<StratumChatMessageInput>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.bySemanticsLabel('Attach file'));
    await tester.pump();

    expect(find.text('onAttachFilePressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws the empty, error, streaming, and '
      'disabled composers', (tester) async {
    await openStory<StratumChatMessageInput>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    final inputs = tester.widgetList<StratumChatMessageInput>(
      find.byType(StratumChatMessageInput),
    );
    expect(inputs.any((input) => input.errorText != null), isTrue);
    expect(inputs.any((input) => input.streaming), isTrue);
    expect(inputs.any((input) => input.disabled), isTrue);
    expect(inputs.any((input) => input.uploads.isNotEmpty), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the composer', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumChatMessageInput>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Support - a customer writes to a team',
    'Marketplace - a photo is still uploading',
    'Assistant - a response streams',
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
    testWidgets('the Example scenario "$name" draws its own screen with a '
        'composer', (tester) async {
      await openScenario<StratumChatMessageInput>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumChatMessageInput), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
