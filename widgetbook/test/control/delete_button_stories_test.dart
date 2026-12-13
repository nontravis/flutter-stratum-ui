import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/delete_button/stratum_delete_button_type.dart';
import 'package:flutter_stratum_ui/src/components/control/delete_button/delete_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/delete_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumDeleteButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Delete button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _styles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
  StratumButtonStyle.destructive,
];

void main() {
  test('the Delete button page sits in the Control section', () {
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
          'showLeadingSpace',
          'showTrailingSpace',
          'tooltip',
          'style',
          'type',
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

  test('the style knob lists only the four styles the Figma set draws', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'style');

    expect(knob, isA<EnumArg<StratumButtonStyle>>());
    expect((knob as EnumArg<StratumButtonStyle>).values, _styles);
  });

  test('the type knob lists the trash and cross glyphs', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'type');

    expect(knob, isA<EnumArg<StratumDeleteButtonType>>());
    expect(
      (knob as EnumArg<StratumDeleteButtonType>).values,
      StratumDeleteButtonType.values,
    );
  });

  testWidgets('a tap on the Playground button reports onPressed', (
    tester,
  ) async {
    await openStory<StratumDeleteButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumDeleteButton));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws both types in every style in the '
      'normal, hovered, and pressed states', (tester) async {
    await openStory<StratumDeleteButton>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final buttons = tester.widgetList<StratumDeleteButton>(
      find.byType(StratumDeleteButton),
    );
    expect(
      {for (final button in buttons) (button.type, button.style, button.state)},
      {
        for (final type in StratumDeleteButtonType.values)
          for (final style in _styles)
            for (final state in [
              FullWidgetState.normal,
              FullWidgetState.hovered,
              FullWidgetState.pressed,
            ])
              (type, style, state),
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
      await openAccessibilityScenario<StratumDeleteButton>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumDeleteButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Destructive · The trash glyph and the item name',
      'Disabled · Half opacity and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumDeleteButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the button'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Social - deleting a comment',
    'Documents - removing an uploaded file',
    'Payments - removing a saved card',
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
        'delete button', (tester) async {
      await openScenario<StratumDeleteButton>(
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
