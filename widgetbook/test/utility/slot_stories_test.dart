import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/utility/slot.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumSlotComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
  'Design-System-4-by-Nonthawit?node-id=40000310-9233',
);

/// Each Example scenario with the Thai text its scene draws once.
const _exampleScenes = {
  'Chat - contact list with avatars still to build': 'คุณสมศรี ใจดี',
  'Real estate - listing with the photo still to build': '฿3,250,000',
  'Music streaming - player with album art still to build': 'รอยยิ้มในสายฝน',
};

void main() {
  test('the Slot Playground has one knob per constructor '
      'param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['height', 'width', 'padding', 'name'],
    );
  });

  test('a widget without size or disabled shows neither '
      'knob', () {
    final names = [for (final arg in $Playground.args.list) arg?.name];

    expect(names, isNot(contains('size')));
    expect(names, isNot(contains('disabled')));
  });

  test('the padding param takes a preset knob', () {
    expect($Playground.args.paddingArg, isA<PresetArg<EdgeInsets>>());
    expect($Playground.args.nameArg, isA<StringArg>());
  });

  test('the Slot docs open in the standard block order', () {
    final blocks = StratumSlotComponent.docsBuilder!([]);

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

  test('the Slot page sits under Utility', () {
    expect(StratumSlotComponent.path, 'Utility');
  });

  testWidgets('the Slot Playground shows the placeholder '
      'named by the name knob', (tester) async {
    await openStory<StratumSlot>(
      tester,
      'Utility/Slot/Playground',
      knobs: {'name': 'Avatar'},
      catalog: _catalog,
    );

    expect(find.text('❖ Avatar'), findsOneWidget);
  });

  testWidgets('every Slot story opens without an error', (tester) async {
    expect(StratumSlotComponent.stories, hasLength(4));

    for (final story in StratumSlotComponent.stories) {
      await openStory<StratumSlot>(
        tester,
        'Utility/Slot/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  for (final MapEntry(key: name, value: text) in _exampleScenes.entries) {
    testWidgets('each Example scenario draws its own scene in '
        'Thai: $name', (tester) async {
      await openScenario<StratumSlot>(
        tester,
        'Utility/Slot/Example',
        name,
        toolbar: const {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );

      expect(find.text(text), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('the Slot Accessibility story holds the nine scenarios', () {
    final story = StratumSlotComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Slot Accessibility scenario draws the slot', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumSlot>(
        tester,
        StratumSlotComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
