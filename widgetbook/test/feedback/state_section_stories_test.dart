import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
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

const _watch = {
  'viewport': {'name': 'watch'},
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

  test('the center knob starts on', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'center');

    expect((knob as BoolArg).initialValue, isTrue);
  });

  testWidgets('offers the least width of the medium and small sizes as a '
      'width preset', (tester) async {
    await openStory<StratumStateSection>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'customWidth': '216'},
      toolbar: _mobile,
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumStateSection>(find.byType(StratumStateSection))
          .customWidth,
      216,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opens the Playground with the primary and secondary buttons', (
    tester,
  ) async {
    await openStory<StratumStateSection>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      toolbar: _mobile,
      catalog: _catalog,
    );

    expect(find.byType(StratumButton), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opens the Playground on the default texts and the no-messages '
      'illustration', (tester) async {
    await openStory<StratumStateSection>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      toolbar: _mobile,
      catalog: _catalog,
    );

    final section = tester.widget<StratumStateSection>(
      find.byType(StratumStateSection),
    );
    expect(section.title, 'Nothing found');
    expect(
      section.description,
      'In a perfect world, content stays brief. Yet, when more words are '
      'essential, it unfolds like this.',
    );
    expect(
      tester.widget<StratumIllustration>(find.byType(StratumIllustration)).name,
      StratumIllustrationName.noMessages,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows the whole state icon ring in the Playground', (
    tester,
  ) async {
    await openStory<StratumStateSection>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'customWidth': '216', 'type': 'icon'},
      toolbar: _watch,
      catalog: _catalog,
    );

    // The watch stage is shorter than the section, so layout reports an
    // overflow; the ring is the only thing this test reads.
    tester.takeException();
    final ring = tester.getRect(find.byType(StateIcon)).inflate(8);
    final frame = tester.getRect(find.byType(PlaygroundFrame));
    expect(ring.left, greaterThanOrEqualTo(frame.left));
    expect(ring.top, greaterThanOrEqualTo(frame.top));
    expect(ring.right, lessThanOrEqualTo(frame.right));
    expect(ring.bottom, lessThanOrEqualTo(frame.bottom));
    await tester.pumpWidget(const SizedBox());
  });
}
