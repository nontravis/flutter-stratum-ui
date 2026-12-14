import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/callout.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/message_knobs.dart';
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

final _catalog = <Component>[StratumCalloutComponent];

final _page = _catalog.single;

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _mobile = {
  'viewport': {'name': 'mobile'},
};

const _desktop = {
  'viewport': {'name': 'desktop'},
};

void main() {
  test('the Callout page sits in the Feedback section', () {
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

  test('the Playground has one knob per constructor param but the callback, '
      'then the closable helper', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'description',
        'title',
        'closeLabel',
        'showIcon',
        'primaryAction',
        'secondaryAction',
        'link',
        'accent',
        'size',
        'customWidth',
        'customHeight',
        'themeMode',
        'customStyle',
        'closable',
      ],
    );
  });

  test('the docs open on the Figma link, usage examples, and notes', () {
    final blocks = StratumCalloutComponent.docsBuilder!([]);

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
      await openStory<StratumCallout>(
        tester,
        '${_page.fullPath}/$story',
        toolbar: _mobile,
        catalog: _catalog,
      );

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the Variants story draws every accent and size', (tester) async {
    await openStory<StratumCallout>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      toolbar: _mobile,
      catalog: _catalog,
    );

    final callouts = tester.widgetList<StratumCallout>(
      find.byType(StratumCallout),
    );
    expect(
      {for (final callout in callouts) callout.accent},
      {...StratumFeedbackAccent.values},
    );
    expect(
      {for (final callout in callouts) callout.size},
      {null, WidgetSize.small, WidgetSize.medium},
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the Variants story draws each kind and accent at the Figma frame '
    'width with every part on',
    (tester) async {
      await openStory<StratumCallout>(
        tester,
        '${_page.fullPath}/${StoryNames.variants}',
        toolbar: _desktop,
        catalog: _catalog,
      );

      final alerts = tester
          .widgetList<StratumCallout>(find.byType(StratumCallout))
          .toList();

      void expectFigmaCell(
        Iterable<StratumCallout> cells, {
        required String reason,
      }) {
        final full = cells.where(
          (alert) =>
              alert.size == null &&
              alert.title == blockFigmaText.title.en &&
              alert.description == blockFigmaText.description.en &&
              alert.primaryAction != null &&
              alert.secondaryAction != null &&
              alert.link != null &&
              alert.onClose != null,
        );
        expect(full, isNotEmpty, reason: reason);
        expect(
          tester.getSize(find.byWidget(full.first)).width,
          560,
          reason: reason,
        );
      }

      for (final accent in StratumFeedbackAccent.values) {
        expectFigmaCell(
          alerts.where((alert) => alert.accent == accent),
          reason: accent.name,
        );
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the callout', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumCallout>(
        tester,
        _page,
        name,
        toolbar: _mobile,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Banking - new transfer fee',
    'Travel - visa rules before booking',
    'E-commerce - return policy of sale items',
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
    testWidgets('the Example scenario "$name" draws a callout on its own '
        'screen at the mobile window size', (tester) async {
      await openScenario<StratumCallout>(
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

  testWidgets('the closable knob adds the close button that reports onClose', (
    tester,
  ) async {
    await openStory<StratumCallout>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'closable': 'true'},
      toolbar: _mobile,
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumCallout>(find.byType(StratumCallout)).onClose,
      isNotNull,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
