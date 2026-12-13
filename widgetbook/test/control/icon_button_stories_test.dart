import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/icon_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumIconButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Icon button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Icon button page sits in the Control section', () {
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
          'icon',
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

  testWidgets('a tap on the Playground button reports onPressed', (
    tester,
  ) async {
    await openStory<StratumIconButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumIconButton));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style at every size and state', (
    tester,
  ) async {
    await openStory<StratumIconButton>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final buttons = tester.widgetList<StratumIconButton>(
      find.byType(StratumIconButton),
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
      {for (final button in buttons) (button.state.name, button.disabled)},
      {
        ('normal', false),
        ('hovered', false),
        ('pressed', false),
        ('normal', true),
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
      await openAccessibilityScenario<StratumIconButton>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumIconButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Destructive · The trash glyph and the action name',
      'Disabled · Half opacity and no focus ring',
      'Loading · The spinner shape in place of the glyph',
      'Progress · The bar filled to 40%',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumIconButton>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the button'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
