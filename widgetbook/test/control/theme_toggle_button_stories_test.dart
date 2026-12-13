import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/theme_toggle_button/theme_toggle_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/theme_toggle_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumThemeToggleButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Theme toggle button',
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
  test('the Theme toggle button page sits in the Control section', () {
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
          'mode',
          'semanticLabel',
          'lightModeLabel',
          'darkModeLabel',
          'systemModeLabel',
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

  testWidgets('a tap on the Playground button reports onChanged', (
    tester,
  ) async {
    await openStory<StratumThemeToggleButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumThemeToggleButton));
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground mode knob reaches the button', (tester) async {
    await openStory<StratumThemeToggleButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'mode': 'dark'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumThemeToggleButton>(
            find.byType(StratumThemeToggleButton),
          )
          .mode,
      ThemeMode.dark,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style at every size in every '
      'mode', (tester) async {
    await openStory<StratumThemeToggleButton>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final buttons = tester.widgetList<StratumThemeToggleButton>(
      find.byType(StratumThemeToggleButton),
    );
    expect(
      {for (final button in buttons) (button.style, button.size, button.mode)},
      {
        for (final style in _styles)
          for (final size in _sizes)
            for (final mode in ThemeMode.values) (style, size, mode),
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
      await openAccessibilityScenario<StratumThemeToggleButton>(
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
    await openAccessibilityScenario<StratumThemeToggleButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Light mode · The sun glyph',
      'Dark mode · The moon glyph',
      'System mode · The moon and sun glyph',
      'Disabled · Half opacity and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumThemeToggleButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Change the mode of the button'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Settings - choosing the app theme',
    'News - the feed header',
    'Productivity - the notes toolbar',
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
        'theme toggle button', (tester) async {
      await openScenario<StratumThemeToggleButton>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumThemeToggleButton), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a tap on the settings scenario button changes the glyph the '
      'way an app that saves the mode does', (tester) async {
    await openScenario<StratumThemeToggleButton>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Settings - choosing the app theme',
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumThemeToggleButton>(
            find.byType(StratumThemeToggleButton),
          )
          .mode,
      ThemeMode.light,
    );
    await tester.tap(find.byType(StratumThemeToggleButton));
    await tester.pump();

    expect(
      tester
          .widget<StratumThemeToggleButton>(
            find.byType(StratumThemeToggleButton),
          )
          .mode,
      ThemeMode.dark,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
