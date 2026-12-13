import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip_container.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.overlay.label}/Simple tooltip container';

final _catalog = <Component>[StratumSimpleTooltipContainerComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000335-27924',
);

/// Each Example scenario with the side its bubble opens on and the Thai text
/// it shows; a null text shows no tooltip.
const _exampleScenes = {
  'Editor - a button names its action below it': (
    StratumOverlaySide.bottom,
    'ลบ',
  ),
  'Documents - a toolbar button at the right edge': (
    StratumOverlaySide.start,
    'ถูกใจเพื่อเปิดจากหน้าแรก',
  ),
  'Settings - a hint above a field label': (
    StratumOverlaySide.top,
    'ชื่อนี้แสดงในโปรไฟล์สาธารณะ',
  ),
  'Notes - a hint kept off for a moment': (StratumOverlaySide.top, null),
};

Iterable<StratumSimpleTooltipContainer> _containers(WidgetTester tester) =>
    tester.widgetList<StratumSimpleTooltipContainer>(
      find.byType(StratumSimpleTooltipContainer),
    );

void main() {
  test('the Simple tooltip container Playground has one knob per constructor '
      'param that takes one', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      [
        'child',
        'triggerLabel',
        'text',
        'shortcutKeys',
        'side',
        'touchTrigger',
        'themeMode',
      ],
    );
  });

  test('the child and triggerLabel params take required preset knobs', () {
    expect($Playground.args.childArg, isA<RequiredPresetArg<Widget>>());
    expect($Playground.args.triggerLabelArg, isA<RequiredPresetArg<String>>());
    expect(
      [
        for (final p
            in ($Playground.args.shortcutKeysArg as PresetArg<List<StratumKey>>)
                .values)
          p.name,
      ],
      ['None', 'Command B', 'Command Shift P'],
    );
  });

  test(
    'the Simple tooltip container docs open in the standard block order',
    () {
      final blocks = StratumSimpleTooltipContainerComponent.docsBuilder!([]);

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
    },
  );

  test('the Simple tooltip container sits under Overlay', () {
    expect(
      StratumSimpleTooltipContainerComponent.path,
      CatalogSection.overlay.label,
    );
  });

  testWidgets('the side knob picks the side the bubble opens on', (
    tester,
  ) async {
    await openStory<StratumSimpleTooltipContainer>(
      tester,
      '$_page/Playground',
      knobs: {'side': 'bottom'},
      catalog: _catalog,
    );

    expect(_containers(tester).single.side, StratumOverlaySide.bottom);
  });

  testWidgets('the Variants story shows each side, then a hint with a '
      'shortcut and one with no text', (tester) async {
    await openStory<StratumSimpleTooltipContainer>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final containers = _containers(tester).toList();
    expect(containers, hasLength(StratumOverlaySide.values.length + 2));
    for (final side in StratumOverlaySide.values) {
      expect(
        containers.where((container) => container.side == side),
        isNotEmpty,
        reason: side.name,
      );
    }
    expect(
      containers.where((container) => container.shortcutKeys != null),
      hasLength(1),
    );
    expect(
      containers.where((container) => container.text == null),
      hasLength(1),
    );
  });

  testWidgets('each Example scenario draws its own trigger in Thai', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: (side, text))
        in _exampleScenes.entries) {
      await openScenario<StratumSimpleTooltipContainer>(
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
      expect(container.text, text, reason: name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('every Simple tooltip container story opens without an error', (
    tester,
  ) async {
    expect(StratumSimpleTooltipContainerComponent.stories, hasLength(4));

    for (final story in StratumSimpleTooltipContainerComponent.stories) {
      await openStory<StratumSimpleTooltipContainer>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  test('the Simple tooltip container Accessibility story holds the nine '
      'scenarios', () {
    final story = StratumSimpleTooltipContainerComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Simple tooltip container Accessibility scenario draws the '
      'StratumSimpleTooltipContainer', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumSimpleTooltipContainer>(
        tester,
        StratumSimpleTooltipContainerComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
