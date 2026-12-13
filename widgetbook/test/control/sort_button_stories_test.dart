import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/sort_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumSortButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Sort button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _styles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

const _sizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

void main() {
  test('the Sort button page sits in the Control section', () {
    expect(_page.path, CatalogFolder.buttons);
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
          'semanticLabel',
          'count',
          'showLeadingSpace',
          'showTrailingSpace',
          'tooltip',
          'style',
          'size',
          'customSize',
          'state',
          'disabled',
          'themeMode',
          'customStyle',
          'metrics',
        ],
      );
    },
  );

  test('the style knob lists only the three styles the Figma set draws', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'style');

    expect(knob, isA<EnumArg<StratumButtonStyle>>());
    expect((knob as EnumArg<StratumButtonStyle>).values, _styles);
  });

  test('the size knob lists the three sizes the Figma set draws', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'size');

    expect(knob, isA<NullableEnumArg<WidgetSize>>());
    expect((knob as NullableEnumArg<WidgetSize>).values, _sizes);
  });

  testWidgets('a tap on the Playground button reports onPressed', (
    tester,
  ) async {
    await openStory<StratumSortButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumSortButton));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground count knob reaches the button', (tester) async {
    await openStory<StratumSortButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'count': '5'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumSortButton>(find.byType(StratumSortButton)).count,
      5,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style at every size with and '
      'without a count', (tester) async {
    await openStory<StratumSortButton>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final buttons = tester.widgetList<StratumSortButton>(
      find.byType(StratumSortButton),
    );
    expect(
      {
        for (final button in buttons)
          (button.style, button.size, button.count > 0),
      },
      {
        for (final style in _styles)
          for (final size in _sizes)
            for (final counted in [false, true]) (style, size, counted),
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the button', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumSortButton>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumSortButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Counted · The number in the counter and the button name',
      'Disabled · Half opacity and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumSortButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the button'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Shopping - ordering a product list',
    'Social - ordering comments',
    'Tasks - ordering a to-do list',
  ];

  test('the Example story holds at least three scenarios from different app '
      'types', () {
    final names = [
      for (final scenario in _story(StoryNames.example).scenarios)
        scenario.name,
    ];
    expect(names, exampleScenarios);
    expect({for (final name in names) name.split(' - ').first}, hasLength(3));
  });

  for (final name in exampleScenarios) {
    testWidgets('the Example scenario "$name" draws its own screen with a '
        'sort button', (tester) async {
      await openScenario<StratumSortButton>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
