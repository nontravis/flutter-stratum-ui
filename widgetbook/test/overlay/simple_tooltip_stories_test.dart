import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.overlay.label}/Simple tooltip';

final _catalog = <Component>[StratumSimpleTooltipComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=55581-31201',
);

/// Each Example scenario with the Thai text its bubble draws once.
const _exampleScenes = {
  'Editor - an icon button names its action': 'ลบ',
  'Documents - a toolbar button shows its keys': 'ตัวหนา',
  'Dashboard - a hint on a trigger at its right': 'เปิดเมนู',
  'Notes - a bubble with no pointer': 'บันทึกแล้ว',
};

void main() {
  test('the Simple tooltip Playground has one knob per constructor param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['text', 'shortcutKeys', 'tailSide', 'tailOffset', 'themeMode'],
    );
  });

  test('the text and shortcutKeys params take preset knobs', () {
    expect($Playground.args.textArg, isA<PresetArg<String>>());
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

  test('the Simple tooltip docs open in the standard block order', () {
    final blocks = StratumSimpleTooltipComponent.docsBuilder!([]);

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

  test('the Simple tooltip sits under Overlay', () {
    expect(StratumSimpleTooltipComponent.path, CatalogSection.overlay.label);
  });

  testWidgets('the tailSide knob draws the tail on that side', (tester) async {
    await openStory<StratumSimpleTooltip>(
      tester,
      '$_page/Playground',
      knobs: {'tailSide': 'bottom'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumSimpleTooltip>(find.byType(StratumSimpleTooltip))
          .tailSide,
      StratumOverlaySide.bottom,
    );
  });

  testWidgets('the Variants story shows the bubble with no tail, with a '
      'shortcut, then each side at three tail positions', (tester) async {
    await openStory<StratumSimpleTooltip>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final bubbles = tester
        .widgetList<StratumSimpleTooltip>(find.byType(StratumSimpleTooltip))
        .toList();
    expect(bubbles, hasLength(2 + StratumOverlaySide.values.length * 3));
    expect(bubbles.where((bubble) => bubble.tailSide == null), hasLength(2));
    expect(
      bubbles.where((bubble) => bubble.shortcutKeys != null),
      hasLength(1),
    );
    for (final side in StratumOverlaySide.values) {
      expect(
        bubbles.where((bubble) => bubble.tailSide == side),
        hasLength(3),
        reason: side.name,
      );
    }
  });

  testWidgets('each Example scenario draws its own bubble in Thai', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: text) in _exampleScenes.entries) {
      await openScenario<StratumSimpleTooltip>(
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

  testWidgets('every Simple tooltip story opens without an error', (
    tester,
  ) async {
    expect(StratumSimpleTooltipComponent.stories, hasLength(4));

    for (final story in StratumSimpleTooltipComponent.stories) {
      await openStory<StratumSimpleTooltip>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  test('the Simple tooltip Accessibility story holds the nine scenarios', () {
    final story = StratumSimpleTooltipComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets(
    'each Simple tooltip Accessibility scenario draws the StratumSimpleTooltip',
    (tester) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await openAccessibilityScenario<StratumSimpleTooltip>(
          tester,
          StratumSimpleTooltipComponent,
          name,
        );
        expect(tester.takeException(), isNull, reason: name);
      }
    },
  );
}
