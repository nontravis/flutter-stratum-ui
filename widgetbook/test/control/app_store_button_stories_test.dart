import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_app_store.dart';
import 'package:flutter_stratum_ui/src/components/control/app_store_button/app_store_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/app_store_button.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumAppStoreButtonComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'App store button',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

const _exampleScenarios = [
  'Marketing - footer download row',
  'Onboarding - get the app on your phone',
  'Regional - stores by market',
];

void main() {
  test('the App store button page sits in the Control section', () {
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
          'store',
          'semanticLabel',
          'style',
          'size',
          'customHeight',
          'disabled',
          'themeMode',
          'metrics',
        ],
      );
    },
  );

  test('the style knob lists the two badge styles and the size knob the three '
      'drawn sizes', () {
    final knobs = _story(StoryNames.playground).args.safeList;
    final style = knobs.firstWhere((arg) => arg.name == 'style');
    final size = knobs.firstWhere((arg) => arg.name == 'size');

    expect(style, isA<EnumArg<StratumAppStoreBadgeStyle>>());
    expect((style as EnumArg<StratumAppStoreBadgeStyle>).values, [
      StratumAppStoreBadgeStyle.brand,
      StratumAppStoreBadgeStyle.outline,
    ]);
    expect((size as NullableEnumArg<WidgetSize>).values, [
      WidgetSize.medium,
      WidgetSize.large,
      WidgetSize.huge,
    ]);
  });

  testWidgets('a tap on the Playground badge reports onPressed', (
    tester,
  ) async {
    await openStory<StratumAppStoreButton>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumAppStoreButton));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every store at every style and size '
      'in the light and the dark mode', (tester) async {
    await openStory<StratumAppStoreButton>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final badges = tester.widgetList<StratumAppStoreButton>(
      find.byType(StratumAppStoreButton, skipOffstage: false),
    );
    expect(
      {
        for (final badge in badges)
          (badge.store, badge.style, badge.size, badge.themeMode),
      },
      {
        for (final store in StratumAppStore.values)
          for (final style in StratumAppStoreBadgeStyle.values)
            for (final size in [
              WidgetSize.medium,
              WidgetSize.large,
              WidgetSize.huge,
            ])
              for (final mode in [ThemeMode.light, ThemeMode.dark])
                (store, style, size, mode),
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

  testWidgets('each Accessibility scenario draws the badge', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumAppStoreButton>(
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
    await openAccessibilityScenario<StratumAppStoreButton>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Brand · The store icon and words draw as a shape on the plate',
      'Outline · A visible border around the badge',
      'Disabled · Half opacity and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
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
        'badge', (tester) async {
      await openScenario<StratumAppStoreButton>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(find.byType(StratumAppStoreButton), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the footer scenario puts two badges in one row', (tester) async {
    await openScenario<StratumAppStoreButton>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      _exampleScenarios.first,
      catalog: _catalog,
    );

    final badges = find.byType(StratumAppStoreButton);
    expect(badges, findsNWidgets(2));
    expect(
      tester.getCenter(badges.at(0)).dy,
      closeTo(tester.getCenter(badges.at(1)).dy, 0.5),
    );
    expect(
      tester.getCenter(badges.at(0)).dx,
      isNot(closeTo(tester.getCenter(badges.at(1)).dx, 1)),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
