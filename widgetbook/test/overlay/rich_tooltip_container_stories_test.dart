import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/rich_tooltip_container.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.overlay.label}/Rich tooltip container';

final _catalog = <Component>[StratumRichTooltipContainerComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000335-17908',
);

/// Each Example scenario with the side its bubble opens on and the Thai title
/// its bubble shows; a null title is the kept-off bubble, which shows none.
const _exampleScenes = {
  'Editor - a feature hint under a toolbar button': (
    StratumOverlaySide.bottom,
    'แชร์มุมมอง',
  ),
  'Workspace - a hint beside a sidebar item': (
    StratumOverlaySide.end,
    'ตัวกรองที่บันทึกไว้',
  ),
  'Board - a hint above a card action': (
    StratumOverlaySide.top,
    'ปักหมุดการ์ด',
  ),
  'Notes - a hint kept off for a moment': (StratumOverlaySide.top, null),
};

Iterable<StratumRichTooltipContainer> _containers(WidgetTester tester) =>
    tester.widgetList<StratumRichTooltipContainer>(
      find.byType(StratumRichTooltipContainer),
    );

void main() {
  test('the Rich tooltip container Playground has one knob per constructor '
      'param that takes one', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['child', 'triggerLabel', 'tooltip', 'side', 'touchTrigger', 'themeMode'],
    );
  });

  test('the child, triggerLabel, and tooltip params take required preset '
      'knobs', () {
    expect($Playground.args.childArg, isA<RequiredPresetArg<Widget>>());
    expect($Playground.args.triggerLabelArg, isA<RequiredPresetArg<String>>());
    expect(
      $Playground.args.tooltipArg,
      isA<RequiredPresetArg<StratumRichTooltip>>(),
    );
  });

  test('the Rich tooltip container docs open in the standard block order', () {
    final blocks = StratumRichTooltipContainerComponent.docsBuilder!([]);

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

  test('the Rich tooltip container sits under Overlay', () {
    expect(
      StratumRichTooltipContainerComponent.path,
      CatalogSection.overlay.label,
    );
  });

  testWidgets('the side knob picks the side the bubble opens on', (
    tester,
  ) async {
    await openStory<StratumRichTooltipContainer>(
      tester,
      '$_page/Playground',
      knobs: {'side': 'bottom'},
      catalog: _catalog,
    );

    expect(_containers(tester).single.side, StratumOverlaySide.bottom);
  });

  testWidgets('the Variants story shows each side, then five bubbles', (
    tester,
  ) async {
    await openStory<StratumRichTooltipContainer>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final containers = _containers(tester).toList();
    expect(containers, hasLength(StratumOverlaySide.values.length + 5));
    for (final side in StratumOverlaySide.values) {
      expect(
        containers.where((container) => container.side == side),
        isNotEmpty,
        reason: side.name,
      );
    }
    expect(
      containers.where(
        (container) => container.tooltip.primaryActionLabel != null,
      ),
      isNotEmpty,
    );
  });

  testWidgets('each Example scenario draws its own bubble in Thai', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: (side, title))
        in _exampleScenes.entries) {
      await openScenario<StratumRichTooltipContainer>(
        tester,
        '$_page/Example',
        name,
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );

      final container = _containers(tester).single;
      expect(container.side, side, reason: name);
      expect(container.tooltip.title, title, reason: name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('every Rich tooltip container story opens without an error', (
    tester,
  ) async {
    expect(StratumRichTooltipContainerComponent.stories, hasLength(4));

    for (final story in StratumRichTooltipContainerComponent.stories) {
      await openStory<StratumRichTooltipContainer>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  test('the Rich tooltip container Accessibility story holds the nine '
      'scenarios', () {
    final story = StratumRichTooltipContainerComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Rich tooltip container Accessibility scenario draws the '
      'StratumRichTooltipContainer', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumRichTooltipContainer>(
        tester,
        StratumRichTooltipContainerComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
