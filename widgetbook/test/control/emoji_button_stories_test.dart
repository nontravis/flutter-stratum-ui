import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/emoji_button/emoji_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/emoji_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumEmojiButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Emoji button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Emoji button page sits in the Control section', () {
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
          'emoji',
          'semanticLabel',
          'loadingLabel',
          'progress',
          'tooltip',
          'style',
          'size',
          'customSize',
          'state',
          'disabled',
          'loading',
          'themeMode',
          'customStyle',
          'metrics',
          'spinnerMetrics',
          'progressBarMetrics',
        ],
      );
    },
  );

  test('the style knob lists the three styles of the Figma set', () {
    final knob = _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == 'style');

    expect(knob, isA<EnumArg<StratumButtonStyle>>());
    expect((knob as EnumArg<StratumButtonStyle>).values, [
      StratumButtonStyle.ghost,
      StratumButtonStyle.outline,
      StratumButtonStyle.shaded,
    ]);
  });

  testWidgets('a tap on the Playground button reports onPressed', (
    tester,
  ) async {
    await openStory<StratumEmojiButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumEmojiButton));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the Variants story draws three styles at three sizes in six states',
    (tester) async {
      await openStory<StratumEmojiButton>(
        tester,
        '${_page.fullPath}/${StoryNames.variants}',
        catalog: _catalog,
      );

      final buttons = tester.widgetList<StratumEmojiButton>(
        find.byType(StratumEmojiButton),
      );
      expect(
        {for (final button in buttons) (button.style, button.size)},
        {
          for (final style in [
            StratumButtonStyle.ghost,
            StratumButtonStyle.outline,
            StratumButtonStyle.shaded,
          ])
            for (final size in [
              WidgetSize.small,
              WidgetSize.medium,
              WidgetSize.large,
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
              button.progress,
            ),
        },
        {
          ('normal', false, false, null),
          ('hovered', false, false, null),
          ('pressed', false, false, null),
          ('normal', false, true, null),
          ('normal', false, true, 0.4),
          ('normal', true, false, null),
        },
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  const exampleScenarios = [
    'Chat - reacting to a message',
    'Social - reacting to a post',
    'Live stream - tipping the host',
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
    testWidgets('the Example scenario "$name" draws its own screen with an '
        'emoji button', (tester) async {
      await openScenario<StratumEmojiButton>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the button', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumEmojiButton>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumEmojiButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Disabled · Half opacity and no focus ring',
      'Loading · The spinner shape in place of the emoji',
      'Progress · The bar filled to 40%',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumEmojiButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the button'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
