import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/bottom_actions.stories.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumBottomActionsComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Bottom actions',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

Arg<Object?> _knob(String name) =>
    _story(StoryNames.playground).args.safeList
        .firstWhere((arg) => arg.name == name);

List<String> _presetNames(String knob) => [
  for (final preset in (_knob(knob) as PresetArg<Object?>).values) preset.name,
];

const _exampleScenarios = [
  'Banking - confirm a transfer',
  'Shopping - checkout in a bottom sheet',
  'Settings - discard or save',
];

void main() {
  test('the Bottom actions page sits in the Buttons folder', () {
    expect(_page.path, CatalogFolder.buttons);
  });

  test('the Playground has one knob per constructor param', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'primaryButton',
        'secondaryButton',
        'tertiaryButton',
        'negativeButton',
        'slot',
        'position',
        'reverse',
        'safeArea',
        'windowSize',
        'size',
        'customWidth',
        'customHeight',
        'disabled',
        'themeMode',
        'customStyle',
      ],
    );
  });

  test('each role knob lists none plus the button its role pairs with', () {
    expect(_presetNames('primaryButton'), ['None', 'Filled brand button']);
    expect(_presetNames('secondaryButton'), ['None', 'Outline button']);
    expect(_presetNames('tertiaryButton'), ['None', 'Ghost button']);
    expect(_presetNames('negativeButton'), ['None', 'Destructive button']);
    expect(_presetNames('slot'), ['None', 'Slot']);
  });

  test('the position knob lists the three positions', () {
    final knob = _knob('position');

    expect(knob, isA<EnumArg<StratumBottomActionsPosition>>());
    expect(
      (knob as EnumArg<StratumBottomActionsPosition>).values,
      StratumBottomActionsPosition.values,
    );
  });

  test('the size knob lists every widget size and opens on large', () {
    final knob = _knob('size');

    expect(knob, isA<EnumArg<WidgetSize>>());
    expect((knob as EnumArg<WidgetSize>).values, WidgetSize.values);
    expect(knob.value, WidgetSize.large);
  });

  test('the customStyle knob lists one preset per style field', () {
    expect(_presetNames('customStyle'), [
      'None',
      'Padding',
      'Spacing',
      'Run spacing',
      'Vertical spacing',
      'Narrow column',
    ]);
  });

  testWidgets('the Variants story draws one section per position of two '
      'reverse cells', (tester) async {
    await openStory<StratumBottomActions>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final sections = tester
        .widget<VariantsGrid>(find.byType(VariantsGrid))
        .sections;
    expect(
      [for (final section in sections) section.title],
      ['horizontal', 'vertical', 'slot'],
    );
    for (final section in sections) {
      expect(
        [for (final cell in section.cells) cell.caption],
        ['reverse false', 'reverse true'],
        reason: section.title,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the bar', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumBottomActions>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
      expect(find.byType(StratumBottomActions), findsWidgets, reason: name);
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
        'bottom actions bar', (tester) async {
      await openScenario<StratumBottomActions>(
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
