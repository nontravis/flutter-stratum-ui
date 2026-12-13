import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/popover_container.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.overlay.label}/Popover container';

final _catalog = <Component>[StratumPopoverContainerComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000335-13253',
);

/// Each Example scenario with the side its popover opens on, the Thai title
/// its popover shows, and whether the container is disabled.
const _exampleScenes = {
  'Shopping - a filter button opens a panel below it': (
    StratumOverlaySide.bottom,
    'ตัวกรอง',
    false,
  ),
  'Dashboard - a menu button near the right edge': (
    StratumOverlaySide.start,
    'รายงานรายเดือน',
    false,
  ),
  'Settings - a help icon opens a panel above it': (
    StratumOverlaySide.top,
    'เกี่ยวกับการแจ้งเตือน',
    false,
  ),
  'Profile - a popover kept closed': (
    StratumOverlaySide.bottom,
    'ตัวกรอง',
    true,
  ),
};

Iterable<StratumPopoverContainer> _containers(WidgetTester tester) => tester
    .widgetList<StratumPopoverContainer>(find.byType(StratumPopoverContainer));

void main() {
  test('the Popover container Playground has one knob per constructor param '
      'that takes one', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      [
        'child',
        'triggerLabel',
        'popover',
        'side',
        'touchTrigger',
        'disabled',
        'themeMode',
      ],
    );
  });

  test('the child, triggerLabel, and popover params take required preset '
      'knobs', () {
    expect($Playground.args.childArg, isA<RequiredPresetArg<Widget>>());
    expect($Playground.args.triggerLabelArg, isA<RequiredPresetArg<String>>());
    expect(
      $Playground.args.popoverArg,
      isA<RequiredPresetArg<StratumPopover>>(),
    );
  });

  test('the Popover container docs open in the standard block order', () {
    final blocks = StratumPopoverContainerComponent.docsBuilder!([]);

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

  test('the Popover container sits under Overlay', () {
    expect(StratumPopoverContainerComponent.path, CatalogSection.overlay.label);
  });

  testWidgets('the side and disabled knobs reach the container', (
    tester,
  ) async {
    await openStory<StratumPopoverContainer>(
      tester,
      '$_page/Playground',
      knobs: {'side': 'end', 'disabled': 'true'},
      catalog: _catalog,
    );

    final container = _containers(tester).single;
    expect(container.side, StratumOverlaySide.end);
    expect(container.disabled, isTrue);
  });

  testWidgets('the Variants story shows each side, three panels, and a '
      'disabled container', (tester) async {
    await openStory<StratumPopoverContainer>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final containers = _containers(tester).toList();
    expect(containers, hasLength(StratumOverlaySide.values.length + 3 + 1));
    for (final side in StratumOverlaySide.values) {
      expect(
        containers.where((container) => container.side == side),
        isNotEmpty,
        reason: side.name,
      );
    }
    expect(containers.where((container) => container.disabled), hasLength(1));
    expect(
      containers.where((container) => container.popover.title == null),
      hasLength(1),
    );
  });

  testWidgets('each Example scenario draws its own popover container in Thai', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: (side, title, disabled))
        in _exampleScenes.entries) {
      await openScenario<StratumPopoverContainer>(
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
      expect(container.disabled, disabled, reason: name);
      expect(container.popover.title, title, reason: name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('every Popover container story opens without an error', (
    tester,
  ) async {
    expect(StratumPopoverContainerComponent.stories, hasLength(4));

    for (final story in StratumPopoverContainerComponent.stories) {
      await openStory<StratumPopoverContainer>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  test(
    'the Popover container Accessibility story holds the nine scenarios',
    () {
      final story = StratumPopoverContainerComponent.stories.singleWhere(
        (story) => story.name == StoryNames.accessibility,
      );

      expect([
        for (final scenario in story.scenarios) scenario.name,
      ], StoryNames.accessibilityScenarios);
    },
  );

  testWidgets('each Popover container Accessibility scenario draws the '
      'StratumPopoverContainer', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumPopoverContainer>(
        tester,
        StratumPopoverContainerComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
