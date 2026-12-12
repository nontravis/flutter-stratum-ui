import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/state_section.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/state_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumStateSectionComponent];

final _page = _catalog.single;

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _mobile = {
  'viewport': {'name': 'mobile'},
};

void main() {
  test('the State section page sits in the Feedback section', () {
    expect(_page.path, CatalogSection.feedback.label);
  });

  test('the page shows the four stories in the story-set order', () {
    expect(
      [for (final story in _page.stories) story.name],
      [
        StoryNames.playground,
        StoryNames.variants,
        StoryNames.accessibility,
        StoryNames.example,
      ],
    );
  });

  test('the Playground has one knob per constructor param', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'title',
        'description',
        'illustration',
        'center',
        'accent',
        'stateKind',
        'stateIconColor',
        'brandMark',
        'actions',
        'type',
        'size',
        'customWidth',
        'customHeight',
        'themeMode',
        'customStyle',
      ],
    );
  });

  test('the docs open on the Figma link, usage examples, and notes', () {
    final blocks = StratumStateSectionComponent.docsBuilder!([]);

    expect(blocks.map((block) => block.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DescriptionDocBlock,
      UsageDocBlock,
      DoDontDocBlock,
      AccessibilityNotesDocBlock,
      PropsDocBlock,
    ]);
    expect((blocks[1] as FigmaLinkDocBlock).figma, isNotNull);
    expect((blocks[3] as UsageDocBlock).docs.usage, isNotEmpty);
  });

  for (final story in [StoryNames.playground, StoryNames.variants]) {
    testWidgets('the $story story draws at the mobile window size with no '
        'overflow', (tester) async {
      await openStory<StratumStateSection>(
        tester,
        '${_page.fullPath}/$story',
        toolbar: _mobile,
        catalog: _catalog,
      );

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the Variants story draws every type, accent, kind, and size', (
    tester,
  ) async {
    await openStory<StratumStateSection>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      toolbar: _mobile,
      catalog: _catalog,
    );

    final sections = tester.widgetList<StratumStateSection>(
      find.byType(StratumStateSection),
    );
    expect(
      {for (final section in sections) section.type},
      {...StratumStateSectionType.values},
    );
    expect(
      {for (final section in sections) section.accent},
      {...StratumStateSectionAccent.values},
    );
    expect(
      {for (final section in sections) section.stateKind},
      {...StratumStateKind.values},
    );
    expect(
      {for (final section in sections) section.size},
      {null, ...stateSizes},
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a button the actions knob picks reports its slot', (
    tester,
  ) async {
    await openStory<StratumStateSection>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'actions': 'Primary'},
      toolbar: _mobile,
      catalog: _catalog,
    );
    await tester.tap(find.text('Add item'));
    await tester.pump();

    expect(find.text('primary called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the state section', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumStateSection>(
        tester,
        _page,
        name,
        toolbar: _mobile,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario names each kind with its icon '
      'shape', (tester) async {
    await openAccessibilityScenario<StratumStateSection>(
      tester,
      _page,
      StoryNames.highContrast,
      toolbar: _mobile,
    );

    for (final label in [
      'Positive · A check mark',
      'Info · A letter i',
      'Warning · An exclamation mark in a diamond',
      'Negative · An exclamation mark in a triangle',
      'Search · A magnifier',
      'Brand · The brand logo',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'E-commerce - empty cart',
    'Banking - transactions failed to load',
    'Food delivery - no dish matches the search',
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
    testWidgets('the Example scenario "$name" draws a state section on its '
        'own screen at the mobile window size', (tester) async {
      await openScenario<StratumStateSection>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        toolbar: _mobile,
        catalog: _catalog,
      );

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  test('the size knob lists the three sizes the Figma set draws', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'size');

    expect((knob as NullableEnumArg<WidgetSize>).values, stateSizes);
  });
}
