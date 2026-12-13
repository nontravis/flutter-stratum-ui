import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/popover.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _page = '${CatalogSection.overlay.label}/Popover';

final _catalog = <Component>[StratumPopoverComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?'
  'node-id=40000541-125322',
);

/// Each Example scenario with the Thai text its popover draws, or null for the
/// one that draws a slot alone.
const _exampleScenes = <String, String?>{
  'Shopping - a filter panel with two actions': 'ใช้ตัวกรอง',
  'Team settings - a short explanation with a link': 'เกี่ยวกับบทบาท',
  'Blog editor - a quick task with an image': 'เพิ่มภาพปก',
  'Dashboard - a panel with slot content only': null,
  'Documents - a confirm with three choices': 'บันทึกการเปลี่ยนแปลง?',
};

void main() {
  test('the Popover Playground has one knob per constructor param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      [
        'title',
        'description',
        'image',
        'link',
        'content',
        'primaryLabel',
        'secondaryLabel',
        'tertiaryLabel',
        'primaryClosesPopover',
        'secondaryClosesPopover',
        'tertiaryClosesPopover',
        'tailSide',
        'tailOffset',
        'type',
        'customWidth',
        'themeMode',
      ],
    );
  });

  test('the image and link params take preset knobs', () {
    expect($Playground.args.imageArg, isA<PresetArg<StratumImage>>());
    expect(
      [for (final p in ($Playground.args.linkArg as PresetArg).values) p.name],
      ['None', 'Link text'],
    );
  });

  test('the Popover docs open in the standard block order', () {
    final blocks = StratumPopoverComponent.docsBuilder!([]);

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

  test('the Popover sits under Overlay', () {
    expect(StratumPopoverComponent.path, CatalogSection.overlay.label);
  });

  testWidgets('the type knob draws the compact look', (tester) async {
    await openStory<StratumPopover>(
      tester,
      '$_page/Playground',
      knobs: {'type': 'compact'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumPopover>(find.byType(StratumPopover)).type,
      StratumPopoverType.compact,
    );
  });

  testWidgets('the tailSide knob draws the tail on that side', (tester) async {
    await openStory<StratumPopover>(
      tester,
      '$_page/Playground',
      knobs: {'tailSide': 'bottom'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumPopover>(find.byType(StratumPopover)).tailSide,
      StratumOverlaySide.bottom,
    );
  });

  testWidgets('the Variants story shows each type, the parts, then each side '
      'at three tail positions', (tester) async {
    await openStory<StratumPopover>(
      tester,
      '$_page/Variants',
      catalog: _catalog,
    );

    final popovers = tester
        .widgetList<StratumPopover>(find.byType(StratumPopover))
        .toList();
    expect(
      popovers,
      hasLength(
        StratumPopoverType.values.length +
            7 +
            StratumOverlaySide.values.length * 3,
      ),
    );
    for (final type in StratumPopoverType.values) {
      expect(
        popovers.where((popover) => popover.type == type),
        isNotEmpty,
        reason: type.name,
      );
    }
    for (final side in StratumOverlaySide.values) {
      expect(
        popovers.where((popover) => popover.tailSide == side),
        hasLength(3),
        reason: side.name,
      );
    }
    expect(popovers.where((popover) => popover.image != null), hasLength(1));
    expect(
      popovers.where((popover) => popover.tertiaryLabel != null),
      hasLength(1),
    );
  });

  testWidgets('each Example scenario draws its own popover in Thai', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: text) in _exampleScenes.entries) {
      await openScenario<StratumPopover>(
        tester,
        '$_page/Example',
        name,
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );

      expect(
        text == null
            ? find.descendant(
                of: find.byType(StratumPopover),
                matching: find.byType(StratumSlot),
              )
            : find.text(text),
        findsAtLeastNWidgets(1),
        reason: name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('every Popover story opens without an error', (tester) async {
    expect(StratumPopoverComponent.stories, hasLength(4));

    for (final story in StratumPopoverComponent.stories) {
      await openStory<StratumPopover>(
        tester,
        '$_page/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  test('the Popover Accessibility story holds the nine scenarios', () {
    final story = StratumPopoverComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Popover Accessibility scenario draws the StratumPopover', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumPopover>(
        tester,
        StratumPopoverComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
