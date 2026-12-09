import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/split_button/split_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/split_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumSplitButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Split button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _exampleScenarios = [
  'Document editor - saving a draft',
  'Email - sending a message',
  'File storage - uploading files',
];

void main() {
  test('the Split button page sits in the Control section', () {
    expect(_page.path, CatalogFolder.buttons);
  });

  test(
    'the Playground has one knob per constructor param but the callbacks',
    () {
      expect(
        [
          for (final arg in _story(StoryNames.playground).args.safeList)
            arg.name,
        ],
        [
          'label',
          'menuLabel',
          'semanticLabel',
          'style',
          'size',
          'customWidth',
          'customHeight',
          'leadingIcon',
          'trailingIcon',
          'badgeText',
          'state',
          'disabled',
          'loading',
          'loadingLabel',
          'progress',
          'themeMode',
          'customStyle',
          'metrics',
          'spinnerMetrics',
          'progressBarMetrics',
        ],
      );
    },
  );

  test('the style knob lists the six button styles', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'style');

    expect(knob, isA<EnumArg<StratumButtonStyle>>());
    expect((knob as EnumArg<StratumButtonStyle>).values, [
      StratumButtonStyle.filledBrand,
      StratumButtonStyle.outline,
      StratumButtonStyle.ghost,
      StratumButtonStyle.shaded,
      StratumButtonStyle.filled,
      StratumButtonStyle.destructive,
    ]);
  });

  testWidgets('a tap on each part of the Playground button reports its own '
      'callback', (tester) async {
    await openStory<StratumSplitButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tapAt(
      tester.getCenter(
        find.descendant(
          of: find.byType(StratumSplitButton),
          matching: find.byType(StratumCaret),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('onMenuPressed called'), findsOneWidget);
    expect(find.text('onPressed called'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(StratumSplitButton),
        matching: find.text('Save changes'),
      ),
    );
    await tester.pump();
    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style at every size and state', (
    tester,
  ) async {
    await openStory<StratumSplitButton>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final buttons = tester.widgetList<StratumSplitButton>(
      find.byType(StratumSplitButton, skipOffstage: false),
    );
    expect(
      {for (final button in buttons) (button.style, button.size)},
      {
        for (final style in StratumButtonStyle.values)
          for (final size in [
            WidgetSize.small,
            WidgetSize.medium,
            WidgetSize.large,
            WidgetSize.huge,
          ])
            (style, size),
      },
    );
    expect(
      {
        for (final button in buttons)
          (
            button.state.name,
            button.disabled,
            button.loading,
            button.progress != null,
          ),
      },
      {
        ('normal', false, false, false),
        ('hovered', false, false, false),
        ('pressed', false, false, false),
        ('normal', true, false, false),
        ('normal', false, true, false),
        ('normal', false, true, true),
      },
    );
    expect(buttons.any((button) => button.leadingIcon != null), isTrue);
    expect(buttons.any((button) => button.trailingIcon != null), isTrue);
    expect(buttons.any((button) => button.badgeText != null), isTrue);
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
      await openAccessibilityScenario<StratumSplitButton>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumSplitButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Destructive · The label and the object it removes',
      'Disabled · Half opacity and no focus ring',
      'Loading · The spinner shape in place of the label',
      'Progress · The bar filled to 40%',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumSplitButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the main part'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Example story holds at least three scenarios from different app '
      'types', () {
    final names = [
      for (final scenario in _story(StoryNames.example).scenarios)
        scenario.name,
    ];
    expect(names, _exampleScenarios);
    expect({for (final name in names) name.split(' - ').first}, hasLength(3));
  });

  for (final name in _exampleScenarios) {
    testWidgets('the Example scenario "$name" draws its own screen with a '
        'split button', (tester) async {
      await openScenario<StratumSplitButton>(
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
