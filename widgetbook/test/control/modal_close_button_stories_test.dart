import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/modal_close_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumModalCloseButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Modal close button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _sizes = [WidgetSize.small, WidgetSize.medium];

const _states = [
  FullWidgetState.normal,
  FullWidgetState.hovered,
  FullWidgetState.pressed,
];

void main() {
  test('the Modal close button page sits in the Control section', () {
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
          'escLabel',
          'tooltip',
          'showEscHint',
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

  test('the size knob lists only the two sizes the Figma set draws', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'size');

    expect(knob, isA<NullableEnumArg<WidgetSize>>());
    expect((knob as NullableEnumArg<WidgetSize>).values, _sizes);
  });

  testWidgets('a tap on the Playground button reports onPressed', (
    tester,
  ) async {
    await openStory<StratumModalCloseButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumModalCloseButton));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (platform, glyph) in [
    (TargetPlatform.iOS, true),
    (TargetPlatform.macOS, false),
  ]) {
    testWidgets(
      'the Variants story draws both sizes in the normal, hovered, and '
      'pressed states with the ${glyph ? 'close glyph' : 'ESC hint'} on '
      '${platform.name}',
      (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await openStory<StratumModalCloseButton>(
          tester,
          '${_page.fullPath}/${StoryNames.variants}',
          catalog: _catalog,
        );

        final buttons = tester.widgetList<StratumModalCloseButton>(
          find.byType(StratumModalCloseButton),
        );
        expect(
          {for (final button in buttons) (button.size, button.state)},
          {
            for (final size in _sizes)
              for (final state in _states) (size, state),
          },
        );
        expect(
          find.byIcon(PhosphorIconsRegular.x),
          glyph ? findsNWidgets(6) : findsNothing,
        );
        expect(find.text('ESC'), glyph ? findsNothing : findsNWidgets(6));
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the button', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumModalCloseButton>(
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
    await openAccessibilityScenario<StratumModalCloseButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Hovered · The darker glyph on the light fill',
      'Disabled · Half opacity and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumModalCloseButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the button'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Settings - closing a preferences dialog',
    'Shopping - closing a size guide',
    'Banking - closing a payment confirmation',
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
    testWidgets('the Example scenario "$name" draws its own dialog with a '
        'close button', (tester) async {
      await openScenario<StratumModalCloseButton>(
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
