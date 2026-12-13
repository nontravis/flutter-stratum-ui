import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/rich_tooltip.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.overlay.label}/Rich tooltip';

final _catalog = <Component>[StratumRichTooltipComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=55581-31099',
);

/// Each Example scenario with the Thai text its bubble draws once.
const _exampleScenes = {
  'Sharing - a new feature with one action': 'แชร์มุมมอง',
  'Data table - a feature with an image and two actions': 'ตัวกรอง',
  'Editor - a title and a body only': 'เปิดบันทึกอัตโนมัติ',
  'Command bar - a body with a shortcut': 'เปิดแถบคำสั่ง',
  'Board - a tooltip with no pointer': 'เคล็ดลับ',
};

void main() {
  test('the Rich tooltip Playground has one knob per constructor param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      [
        'title',
        'description',
        'image',
        'shortcutKeys',
        'primaryActionLabel',
        'secondaryActionLabel',
        'tailSide',
        'tailOffset',
        'customWidth',
        'themeMode',
      ],
    );
  });

  test('the image and shortcutKeys params take preset knobs', () {
    expect($Playground.args.imageArg, isA<PresetArg<StratumImage>>());
    expect(
      [
        for (final p
            in ($Playground.args.shortcutKeysArg as PresetArg<List<StratumKey>>)
                .values)
          p.name,
      ],
      ['None', 'Command K', 'Command Shift P'],
    );
  });

  test('the Rich tooltip docs open in the standard block order', () {
    final blocks = StratumRichTooltipComponent.docsBuilder!([]);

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

  test('the Rich tooltip sits under Overlay', () {
    expect(StratumRichTooltipComponent.path, CatalogSection.overlay.label);
  });

  testWidgets('the tailSide knob draws the tail on that side', (tester) async {
    await openStory<StratumRichTooltip>(
      tester,
      '$_page/Playground',
      knobs: {'tailSide': 'bottom'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumRichTooltip>(find.byType(StratumRichTooltip))
          .tailSide,
      StratumOverlaySide.bottom,
    );
  });

  testWidgets('the Variants story shows the parts, then each side at three '
      'tail positions', (tester) async {
    await openStory<StratumRichTooltip>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final bubbles = tester
        .widgetList<StratumRichTooltip>(find.byType(StratumRichTooltip))
        .toList();
    expect(bubbles, hasLength(6 + StratumOverlaySide.values.length * 3));
    for (final side in StratumOverlaySide.values) {
      expect(
        bubbles.where((bubble) => bubble.tailSide == side),
        hasLength(3),
        reason: side.name,
      );
    }
    expect(bubbles.where((bubble) => bubble.image != null), hasLength(1));
    expect(
      bubbles.where((bubble) => bubble.secondaryActionLabel != null),
      hasLength(1),
    );
  });

  testWidgets('each Example scenario draws its own bubble in Thai', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: text) in _exampleScenes.entries) {
      await openScenario<StratumRichTooltip>(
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

  testWidgets('every Rich tooltip story opens without an error', (
    tester,
  ) async {
    expect(StratumRichTooltipComponent.stories, hasLength(4));

    for (final story in StratumRichTooltipComponent.stories) {
      await openStory<StratumRichTooltip>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  test('the Rich tooltip Accessibility story holds the nine scenarios', () {
    final story = StratumRichTooltipComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets(
    'each Rich tooltip Accessibility scenario draws the StratumRichTooltip',
    (tester) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await openAccessibilityScenario<StratumRichTooltip>(
          tester,
          StratumRichTooltipComponent,
          name,
        );
        expect(tester.takeException(), isNull, reason: name);
      }
    },
  );
}
