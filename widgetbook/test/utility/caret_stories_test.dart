import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/utility/caret.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/motion_readout.dart';
import '../support/open_story.dart';

final _catalog = <Component>[StratumCaretComponent];

final _figma = Uri.parse(
  'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
  'Design-System-4-by-Nonthawit?node-id=56236-100390',
);

/// The caret's own box: the widget itself fills a tight parent.
final _glyphBox = find.descendant(
  of: find.byType(StratumCaret),
  matching: find.byType(ContainerLayout),
);

/// Each Example scenario with the Thai text its scene draws once.
const _exampleScenes = {
  'Banking - choose the account to pay from': 'บัญชีออมทรัพย์ •• 4821',
  'E-commerce - expand delivery details at checkout': 'รายละเอียดการจัดส่ง',
  'News - show more replies under a comment': 'ดูการตอบกลับ 4 รายการ',
};

void main() {
  test('the Caret Playground has one knob per constructor '
      'param', () {
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      [
        'direction',
        'customColor',
        'style',
        'color',
        'size',
        'customSize',
        'disabled',
        'themeMode',
        'customStyle',
        'metrics',
      ],
    );
  });

  test('slot, callback, and style params take their kit '
      'knobs', () {
    final arg = $Playground.args.customStyleArg;

    expect(arg, isA<PresetArg<StratumCaretStyle>>());
    expect(
      [for (final p in (arg as PresetArg<StratumCaretStyle>).values) p.name],
      ['None', 'Filled box', 'Outlined box'],
    );
  });

  test('the metrics param takes a preset knob', () {
    final arg = $Playground.args.metricsArg;

    expect(arg, isA<PresetArg<StratumCaretMetrics>>());
    expect(
      [for (final p in (arg as PresetArg<StratumCaretMetrics>).values) p.name],
      ['None', 'Narrow side'],
    );
  });

  testWidgets('the disabled knob disables the caret', (tester) async {
    await openStory<StratumCaret>(
      tester,
      'Utility/Caret/Playground',
      knobs: {'disabled': 'true'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumCaret>(find.byType(StratumCaret)).disabled,
      true,
    );
  });

  testWidgets('the size knob resizes the caret', (tester) async {
    await openStory<StratumCaret>(
      tester,
      'Utility/Caret/Playground',
      knobs: {'size': 'small'},
      catalog: _catalog,
    );
    final small = tester.getSize(_glyphBox);

    await openStory<StratumCaret>(
      tester,
      'Utility/Caret/Playground',
      knobs: {'size': 'large'},
      catalog: _catalog,
    );
    final large = tester.getSize(_glyphBox);

    expect(small.width, lessThan(large.width));
    expect(small.height, lessThan(large.height));
  });

  testWidgets('the caret Variants show every glyph, direction, '
      'size, and state', (tester) async {
    await openStory<StratumCaret>(
      tester,
      'Utility/Caret/Variants',
      catalog: _catalog,
    );

    expect(
      find.byType(StratumCaret),
      findsNWidgets(
        StratumCaretGlyph.values.length *
            StratumCaretDirection.values.length *
            WidgetSize.values.length *
            2,
      ),
    );
    final disabled = tester
        .widgetList<StratumCaret>(find.byType(StratumCaret))
        .where((caret) => caret.disabled);
    expect(disabled, hasLength(3 * 4 * 7));
  });

  testWidgets('the caret Variants follow the Figma page order', (tester) async {
    await openStory<StratumCaret>(
      tester,
      'Utility/Caret/Variants',
      catalog: _catalog,
    );

    // Figma node 56236:100390 lays its glyph columns out Regular, Light,
    // Fill and its direction rows Down, Right, Up, Left.
    final carets = tester.widgetList<StratumCaret>(find.byType(StratumCaret));
    final seen = <(StratumCaretGlyph, StratumCaretDirection)>[];
    for (final caret in carets) {
      final pair = (caret.style, caret.direction);
      if (!seen.contains(pair)) seen.add(pair);
    }
    expect(seen, [
      for (final glyph in [
        StratumCaretGlyph.regular,
        StratumCaretGlyph.light,
        StratumCaretGlyph.fill,
      ])
        for (final direction in [
          StratumCaretDirection.down,
          StratumCaretDirection.end,
          StratumCaretDirection.up,
          StratumCaretDirection.start,
        ])
          (glyph, direction),
    ]);
  });

  test('the Caret docs open in the standard block order', () {
    final blocks = StratumCaretComponent.docsBuilder!([]);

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

  test('the Caret page sits under Utility', () {
    expect(StratumCaretComponent.path, 'Utility');
  });

  testWidgets('every Caret story opens without an error', (tester) async {
    expect(StratumCaretComponent.stories, hasLength(4));

    for (final story in StratumCaretComponent.stories) {
      await openStory<StratumCaret>(
        tester,
        'Utility/Caret/${story.name}',
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: story.name);
    }
  });

  for (final MapEntry(key: name, value: text) in _exampleScenes.entries) {
    testWidgets('each Example scenario draws its own scene in '
        'Thai: $name', (tester) async {
      await openScenario<StratumCaret>(
        tester,
        'Utility/Caret/Example',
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

  testWidgets('the checkout header opens the delivery lines and turns its '
      'caret up', (tester) async {
    await openScenario<StratumCaret>(
      tester,
      'Utility/Caret/Example',
      'E-commerce - expand delivery details at checkout',
      toolbar: const {
        'viewport': {'name': 'mobile'},
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );
    StratumCaretDirection direction() =>
        tester.widget<StratumCaret>(find.byType(StratumCaret)).direction;
    expect(find.text('ภายใน 2 วันทำการ'), findsNothing);
    expect(direction(), StratumCaretDirection.down);

    await tester.tap(find.text('รายละเอียดการจัดส่ง'));
    await tester.pump();

    expect(find.text('ภายใน 2 วันทำการ'), findsOneWidget);
    expect(direction(), StratumCaretDirection.up);
  });

  testWidgets('the replies row opens four replies and turns its '
      'caret up', (tester) async {
    await openScenario<StratumCaret>(
      tester,
      'Utility/Caret/Example',
      'News - show more replies under a comment',
      toolbar: const {
        'viewport': {'name': 'mobile'},
        'locale': {'name': 'th'},
      },
      catalog: _catalog,
    );
    const replies = [
      'ขอบคุณที่แบ่งปันครับ',
      'เห็นด้วยเลย',
      'หวังว่าจะเร็ว ๆ นี้',
      'ติดตามอยู่เหมือนกัน',
    ];
    for (final reply in replies) {
      expect(find.text(reply), findsNothing);
    }

    await tester.tap(find.text('ดูการตอบกลับ 4 รายการ'));
    await tester.pump();

    for (final reply in replies) {
      expect(find.text(reply), findsOneWidget, reason: reply);
    }
    expect(
      tester.widget<StratumCaret>(find.byType(StratumCaret)).direction,
      StratumCaretDirection.up,
    );
  });

  test('the Caret Accessibility story holds the nine scenarios', () {
    final story = StratumCaretComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Caret Accessibility scenario draws the caret', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumCaret>(
        tester,
        StratumCaretComponent,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('the Caret High contrast scenario shows the enabled and disabled '
      'carets with their cues', (tester) async {
    await openAccessibilityScenario<StratumCaret>(
      tester,
      StratumCaretComponent,
      StoryNames.highContrast,
    );

    expect(find.text('Enabled · glyph at full strength'), findsOneWidget);
    expect(find.text('Disabled · faded glyph'), findsOneWidget);
    final carets = tester.widgetList<StratumCaret>(find.byType(StratumCaret));
    expect(carets.where((caret) => caret.disabled), hasLength(1));
    expect(carets.where((caret) => !caret.disabled), hasLength(1));
  });

  testWidgets('the Caret Reduced motion trigger turns the caret up and back '
      'down', (tester) async {
    await openAccessibilityScenario<StratumCaret>(
      tester,
      StratumCaretComponent,
      StoryNames.reducedMotion,
      toolbar: const {
        'locale': {'name': 'th'},
      },
    );
    StratumCaretDirection direction() =>
        tester.widget<StratumCaret>(find.byType(StratumCaret)).direction;
    expect(direction(), StratumCaretDirection.down);

    await tester.tap(find.text('หมุนลูกศร'));
    await tester.pump();
    expect(direction(), StratumCaretDirection.up);

    await tester.tap(find.text('หมุนลูกศร'));
    await tester.pump();
    expect(direction(), StratumCaretDirection.down);
  });

  testWidgets('the Caret Reduced motion readout prints no move for a turn in '
      'place, and the frames it repainted', (tester) async {
    await openAccessibilityScenario<StratumCaret>(
      tester,
      StratumCaretComponent,
      StoryNames.reducedMotion,
      toolbar: const {
        'locale': {'name': 'th'},
      },
    );

    await tester.tap(find.text('หมุนลูกศร'));
    await tester.pumpAndSettle();

    expect(firstFrameMove(tester), 0);
    expect(framesRepainted(tester), greaterThanOrEqualTo(1));
  });
}
