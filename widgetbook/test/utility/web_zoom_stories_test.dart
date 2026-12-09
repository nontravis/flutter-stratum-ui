import 'package:flutter_stratum_ui/src/components/common/utility/web_zoom.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/slot_preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/utility/web_zoom.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumWebZoomComponent];

/// Each Example scenario with the Thai text its scene draws once.
const _exampleScenes = {
  'Real estate - zoom into the floor plan': 'ผังห้อง 2 ห้องนอน',
  'Travel - zoom the airport terminal map': 'แผนผังอาคารผู้โดยสาร',
  'Education - zoom a diagram in a lesson': 'วงจรของน้ำ',
};

void main() {
  test('the Web zoom Playground has one knob per constructor '
      'param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['minScale', 'maxScale', 'child'],
    );
  });

  test('slot, callback, and style params take their kit '
      'knobs', () {
    expect($Playground.args.childArg, isA<EnumArg<SlotPreset>>());
    expect($Playground.args.childArg.value, SlotPreset.slot);
  });

  test('the Web zoom docs open in the standard block order', () {
    final blocks = StratumWebZoomComponent.docsBuilder!([]);

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DescriptionDocBlock,
      UsageDocBlock,
      DoDontDocBlock,
      AccessibilityNotesDocBlock,
      PropsDocBlock,
    ]);
  });

  test('Web zoom has no Figma node', () {
    final blocks = StratumWebZoomComponent.docsBuilder!([]);

    expect((blocks[1] as FigmaLinkDocBlock).figma, isNull);
  });

  test('the Web zoom page sits under Utility', () {
    expect(StratumWebZoomComponent.path, 'Utility');
  });

  testWidgets('the Web zoom Playground shows the content '
      'slot', (tester) async {
    await openStory<StratumWebZoom>(
      tester,
      'Utility/Web zoom/Playground',
      catalog: _catalog,
    );

    expect(find.text('❖ content'), findsOneWidget);
  });

  testWidgets('every Web zoom story opens without an error', (tester) async {
    expect(StratumWebZoomComponent.stories, hasLength(4));

    for (final story in StratumWebZoomComponent.stories) {
      await openStory<StratumWebZoom>(
        tester,
        'Utility/Web zoom/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  for (final MapEntry(key: name, value: text) in _exampleScenes.entries) {
    testWidgets('each Example scenario draws its own scene in '
        'Thai: $name', (tester) async {
      await openScenario<StratumWebZoom>(
        tester,
        'Utility/Web zoom/Example',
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

  test('the Web zoom Accessibility story holds the nine scenarios', () {
    final story = StratumWebZoomComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Web zoom Accessibility scenario draws the web zoom', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumWebZoom>(
        tester,
        StratumWebZoomComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('the Web zoom Keyboard and focus scenario lists the double tap '
      'and the browser keys', (tester) async {
    await openAccessibilityScenario<StratumWebZoom>(
      tester,
      StratumWebZoomComponent,
      StoryNames.keyboardAndFocus,
    );

    expect(find.textContaining('Pinch: '), findsOneWidget);
    expect(find.textContaining('double tap'), findsOneWidget);
    expect(find.textContaining('Browser zoom: '), findsOneWidget);
    expect(find.textContaining('Ctrl/Cmd'), findsOneWidget);
  });
}
