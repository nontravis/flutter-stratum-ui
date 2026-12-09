import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/disclosure/accordion_group.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumAccordionGroupComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Accordion group',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Accordion group page sits in the Accordion folder of the Disclosure section', () {
    expect(_page.path, CatalogFolder.accordion);
  });

  test('the Playground has one knob per constructor param', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'children',
        'windowSize',
        'style',
        'size',
        'customWidth',
        'customHeight',
        'disabled',
        'themeMode',
      ],
    );
  });

  testWidgets('the Playground draws three rows with the first open', (
    tester,
  ) async {
    await openStory<StratumAccordionGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(find.byType(StratumAccordion), findsNWidgets(3));
    expect(
      find.text('Yes, until the parcel leaves the warehouse.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Six rows preset draws six rows', (tester) async {
    await openStory<StratumAccordionGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await pickKnob(tester, 'children', 'Six rows');

    expect(find.byType(StratumAccordion), findsNWidgets(6));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style at every size', (
    tester,
  ) async {
    await openStory<StratumAccordionGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final drawn = {
      for (final group in tester.widgetList<StratumAccordionGroup>(
        find.byType(StratumAccordionGroup),
      ))
        (style: group.style, size: group.size),
    };
    expect(drawn, {
      for (final style in StratumAccordionStyle.values)
        for (final size in [
          WidgetSize.large,
          WidgetSize.medium,
          WidgetSize.small,
        ])
          (style: style, size: size),
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('every Variants row carries the check icon and helper text of '
      'the Figma set', (tester) async {
    await openStory<StratumAccordionGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final rows = tester.widgetList<StratumAccordion>(
      find.byType(StratumAccordion),
    );
    expect(rows, isNotEmpty);
    expect(rows.every((row) => row.helperText != null), isTrue);
    expect(rows.every((row) => row.icon != null), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the group', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumAccordionGroup>(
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
    await openAccessibilityScenario<StratumAccordionGroup>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Closed · The carets point to the end and no answer shows',
      'Open · The caret of the open row points down and its answer shows',
      'Disabled · Half opacity and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumAccordionGroup>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Open the first row'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Example story holds three scenarios from different apps', () {
    expect(
      [
        for (final scenario in _story(StoryNames.example).scenarios)
          scenario.name,
      ],
      [
        'Support - reading frequently asked questions',
        'Settings - browsing a category',
        'Shop - reading the delivery policy',
      ],
    );
  });

  testWidgets('the delivery policy scenario joins its rows in one outline '
      'group', (tester) async {
    await openScenario<StratumAccordionGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Shop - reading the delivery policy',
      catalog: _catalog,
    );

    final group = tester.widget<StratumAccordionGroup>(
      find.byType(StratumAccordionGroup),
    );
    expect(group.style, StratumAccordionStyle.outline);
    expect(group.children, hasLength(4));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
