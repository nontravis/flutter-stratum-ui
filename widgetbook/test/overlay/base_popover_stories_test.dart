import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/base_popover.dart';
import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/base_popover.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.overlay.label}/Base popover';

final _catalog = <Component>[StratumBasePopoverComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
  'Design-System-4-by-Nonthawit?node-id=1283-24236',
);

/// Each Example scenario with the Thai text its scene draws once.
const _exampleScenes = {
  'Booking - pick a date range': 'เลือกวันเข้าพัก',
  'Messaging - reactions under a message': 'ถูกใจ 3 คน',
  'Shopping - suggestions under the search field': 'หูฟังครอบหู',
};

void main() {
  test('the Base popover Playground has one knob per constructor param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['child', 'tailSide', 'tailOffset', 'customWidth', 'themeMode'],
    );
  });

  test('the child and customWidth params take preset knobs', () {
    expect($Playground.args.childArg, isA<RequiredPresetArg<Widget>>());
    expect(
      [
        for (final p
            in ($Playground.args.customWidthArg as PresetArg<double>).values)
          p.name,
      ],
      ['None', '200', '320'],
    );
  });

  test('the Base popover docs open in the standard block order', () {
    final blocks = StratumBasePopoverComponent.docsBuilder!([]);

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DescriptionDocBlock,
      UsageDocBlock,
      DoDontDocBlock,
      AccessibilityNotesDocBlock,
      PropsDocBlock,
    ]);
    expect((blocks[1] as FigmaLinkDocBlock).figma, _figma);
  });

  test('the Base popover sits under Overlay', () {
    expect(StratumBasePopoverComponent.path, CatalogSection.overlay.label);
  });

  testWidgets('the tailSide knob draws the tail on that side', (tester) async {
    await openStory<StratumBasePopover>(
      tester,
      '$_page/Playground',
      knobs: {'tailSide': 'bottom'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumBasePopover>(find.byType(StratumBasePopover))
          .tailSide,
      StratumOverlaySide.bottom,
    );
  });

  testWidgets('the Variants story shows the shell with no tail, then each '
      'side at three tail positions', (tester) async {
    await openStory<StratumBasePopover>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final shells = tester
        .widgetList<StratumBasePopover>(find.byType(StratumBasePopover))
        .toList();
    expect(shells, hasLength(1 + StratumOverlaySide.values.length * 3));
    expect(shells.where((shell) => shell.tailSide == null), hasLength(1));
    for (final side in StratumOverlaySide.values) {
      expect(
        shells.where((shell) => shell.tailSide == side),
        hasLength(3),
        reason: side.name,
      );
    }
  });

  testWidgets('each Example scenario draws its own scene in Thai', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: text) in _exampleScenes.entries) {
      await openScenario<StratumBasePopover>(
        tester,
        '$_page/Example',
        name,
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );

      expect(find.text(text), findsOneWidget, reason: name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('every Base popover story opens without an error', (
    tester,
  ) async {
    expect(StratumBasePopoverComponent.stories, hasLength(4));

    for (final story in StratumBasePopoverComponent.stories) {
      await openStory<StratumBasePopover>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  test('the Base popover Accessibility story holds the nine scenarios', () {
    final story = StratumBasePopoverComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets(
    'each Base popover Accessibility scenario draws the StratumBasePopover',
    (tester) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await openAccessibilityScenario<StratumBasePopover>(
          tester,
          StratumBasePopoverComponent,
          name,
        );
        expect(tester.takeException(), isNull, reason: name);
      }
    },
  );
}
