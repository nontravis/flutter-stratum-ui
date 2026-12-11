import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/flex_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/indexed_stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/layout/column_layout.stories.dart'
    as column;
import 'package:stratum_ui_widgetbook/layout/container_layout.stories.dart'
    as container;
import 'package:stratum_ui_widgetbook/layout/flex_layout.stories.dart' as flex;
import 'package:stratum_ui_widgetbook/layout/indexed_stack_layout.stories.dart'
    as indexed;
import 'package:stratum_ui_widgetbook/layout/recipes.dart';
import 'package:stratum_ui_widgetbook/layout/row_layout.stories.dart' as row;
import 'package:stratum_ui_widgetbook/layout/split_layout.stories.dart'
    as split;
import 'package:stratum_ui_widgetbook/layout/stack_layout.stories.dart'
    as stack;
import 'package:stratum_ui_widgetbook/layout/wrap_layout.stories.dart' as wrap;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

/// The params every `BoxLayout` takes, in constructor order.
const _boxKnobs = [
  'style',
  'ratio',
  'rotate',
  'transform',
  'transformAlignment',
  'keepAlive',
  'repaintBoundary',
  'semantics',
  'interaction',
  'scroll',
];

/// The params `FlexLayout` takes after `direction`, in constructor order.
const _flexKnobs = [
  'mainAxisAlignment',
  'mainAxisSize',
  'crossAxisAlignment',
  'textDirection',
  'verticalDirection',
  'textBaseline',
  'crossAxisIntrinsic',
  'gap',
  'focusGroup',
  'children',
];

/// One layout page and what its stories paint.
class _Page<T extends Widget> {
  const _Page({
    required this.name,
    required this.component,
    required this.knobs,
    required this.expectedKnobs,
    required this.slots,
    required this.knobChange,
    required this.expectChanged,
    required this.exampleScenes,
    this.countKnob = 'children',
    this.count = 5,
    this.hidesSlots = false,
  });

  /// The page name, equal to the layout class [T].
  final String name;

  /// The layout class the page shows.
  Type get type => T;

  final Component component;

  /// The Playground's knob names.
  final List<String?> knobs;
  final List<String> expectedKnobs;

  /// The slot names the Playground paints.
  final List<String> slots;

  /// One layout knob and a value that keeps the slot count.
  final MapEntry<String, String> knobChange;

  /// Expects the built layout to carry the [knobChange] value, so a deleted
  /// knob line in the Playground fails here.
  final void Function(WidgetTester tester) expectChanged;

  /// The Example scenarios in story order, each with a Thai text only that
  /// scene shows.
  final Map<String, String> exampleScenes;

  /// The knob that sets how many slots the Playground arranges, and a count
  /// it accepts that differs from the default.
  final String countKnob;
  final int count;

  /// Whether the layout paints one child only (an indexed stack).
  final bool hidesSlots;

  String get playground => 'Layout/$name/Playground';

  /// Opens the Example scenario [scenario] on desktop in Thai, and asserts a
  /// [T] shows inside the scene. Not named `openScenario`, which would shadow
  /// the top-level helper here.
  Future<void> openExample(WidgetTester tester, String scenario) =>
      openLayoutScenario<T>(tester, component, scenario);

  /// Opens the Accessibility scenario [scenario] on desktop in Thai, and
  /// asserts a [T] shows inside the scene.
  Future<void> openAccessibility(WidgetTester tester, String scenario) =>
      openLayoutAccessibilityScenario<T>(tester, component, scenario);

  /// Opens the story at [path] on the desktop window size unless [toolbar]
  /// says otherwise: the test font is wider than the catalog's, so the row
  /// layouts overflow the mobile width here and not in the catalog.
  Future<void> open(
    WidgetTester tester,
    String path, {
    Map<String, String> knobs = const {},
    Map<String, Map<String, String>> toolbar = const {},
  }) => openStory<StratumSlot>(
    tester,
    path,
    catalog: [component],
    knobs: knobs,
    toolbar: {
      'viewport': {'name': WindowSize.desktop.name},
      ...toolbar,
    },
  );
}

final _pages = <_Page<Widget>>[
  _Page<ContainerLayout>(
    name: 'ContainerLayout',
    component: container.ContainerLayoutComponent,
    knobs: [for (final arg in container.$Playground.args.list) arg?.name],
    expectedKnobs: [..._boxKnobs, 'fit', 'child', 'builder'],
    slots: ['content'],
    knobChange: const MapEntry('rotate', '10.0'),
    expectChanged: (tester) => expect(
      _layoutsAbove<ContainerLayout>(tester).map((layout) => layout.rotate),
      contains(10),
    ),
    exampleScenes: {
      'Music streaming - playlist cover with a track count': '24 เพลง',
      'Banking - promo banner on the home screen':
          'ฝากประจำดอกเบี้ย 2.5% ต่อปี',
      'Chat - photo message in a conversation': 'ดูรูปนี้สิ ถึงแล้ว',
    },
    countKnob: '',
  ),
  _Page<ColumnLayout>(
    name: 'ColumnLayout',
    component: column.ColumnLayoutComponent,
    knobs: [for (final arg in column.$Playground.args.list) arg?.name],
    expectedKnobs: [..._boxKnobs, ..._flexKnobs],
    slots: ['child 1', 'child 2', 'child 3'],
    knobChange: const MapEntry('gap', '24.0'),
    expectChanged: (tester) => expect(
      _layoutsAbove<ColumnLayout>(tester).map((layout) => layout.gap),
      contains(24),
    ),
    exampleScenes: {
      'Food delivery - order status steps': 'ไรเดอร์กำลังไปส่ง 14:52',
      'Banking - transfer receipt': 'โอนเงินสำเร็จ',
      'Travel - boarding pass': 'เที่ยวบิน 102 กรุงเทพ - เชียงใหม่',
    },
  ),
  _Page<RowLayout>(
    name: 'RowLayout',
    component: row.RowLayoutComponent,
    knobs: [for (final arg in row.$Playground.args.list) arg?.name],
    expectedKnobs: [..._boxKnobs, ..._flexKnobs],
    slots: ['child 1', 'child 2'],
    knobChange: const MapEntry('gap', '24.0'),
    expectChanged: (tester) => expect(
      _layoutsAbove<RowLayout>(tester).map((layout) => layout.gap),
      contains(24),
    ),
    exampleScenes: {
      'Ride hailing - trip progress from pickup to drop-off':
          'ถึงปลายทาง 14:55',
      'E-commerce - price beside the old price': 'ลด 31%',
      'Fitness - steps, calories, and distance': '312 แคลอรี่',
    },
  ),
  _Page<FlexLayout>(
    name: 'FlexLayout',
    component: flex.FlexLayoutComponent,
    knobs: [for (final arg in flex.$Playground.args.list) arg?.name],
    expectedKnobs: [..._boxKnobs, 'direction', ..._flexKnobs],
    slots: ['child 1', 'child 2', 'child 3'],
    knobChange: const MapEntry('direction', 'horizontal'),
    expectChanged: (tester) => expect(
      _layoutsAbove<FlexLayout>(tester).map((layout) => layout.direction),
      contains(Axis.horizontal),
    ),
    exampleScenes: {
      'E-commerce - cart items beside the order total': 'ยอดรวม ฿1,240',
      'News - article with related stories': 'ข่าวที่เกี่ยวข้อง',
      'Hotel booking - price breakdown beside the cancellation policy':
          'นโยบายการยกเลิก',
    },
  ),
  _Page<StackLayout>(
    name: 'StackLayout',
    component: stack.StackLayoutComponent,
    knobs: [for (final arg in stack.$Playground.args.list) arg?.name],
    expectedKnobs: [
      ..._boxKnobs,
      'alignment',
      'fit',
      'textDirection',
      'clipBehavior',
      'children',
    ],
    slots: ['child 1', 'child 2', 'child 3'],
    knobChange: const MapEntry('alignment', 'center'),
    expectChanged: (tester) => expect(
      _layoutsAbove<StackLayout>(tester).map((layout) => layout.alignment),
      contains(Alignment.center),
    ),
    exampleScenes: {
      'Social media - unread count on a profile photo': 'สมศรี ใจดี',
      'Video streaming - duration over a thumbnail':
          'สอนทำข้าวมันไก่ใน 15 นาที',
      'Real estate - price tag over a listing photo':
          'คอนโดใกล้รถไฟฟ้า 2 ห้องนอน',
    },
  ),
  _Page<WrapLayout>(
    name: 'WrapLayout',
    component: wrap.WrapLayoutComponent,
    knobs: [for (final arg in wrap.$Playground.args.list) arg?.name],
    expectedKnobs: [
      ..._boxKnobs,
      'direction',
      'alignment',
      'gap',
      'runGap',
      'runAlignment',
      'crossAxisAlignment',
      'textDirection',
      'verticalDirection',
      'clipBehavior',
      'focusGroup',
      'maxRuns',
      'maxChildren',
      'extraHiddenCount',
      'overflowBuilder',
      'children',
    ],
    slots: ['child 1', 'child 2', 'child 3'],
    knobChange: const MapEntry('direction', 'vertical'),
    expectChanged: (tester) => expect(
      _layoutsAbove<WrapLayout>(tester).map((layout) => layout.direction),
      contains(Axis.vertical),
    ),
    exampleScenes: {
      'Travel - hotel amenities': 'อาหารเช้า',
      'Job board - required skills cut to two runs': 'ทักษะที่ต้องการ',
      'Food delivery - pick dietary filters': 'ไม่ใส่ถั่ว',
    },
  ),
  _Page<SplitLayout>(
    name: 'SplitLayout',
    component: split.SplitLayoutComponent,
    knobs: [for (final arg in split.$Playground.args.list) arg?.name],
    expectedKnobs: [
      'panes',
      'axis',
      'resizable',
      'controller',
      'dividerLabel',
      'dividerBuilder',
      'dividerThickness',
      'dividerPaintedThickness',
      'customStyle',
      'setting',
    ],
    slots: ['child 1', 'child 2'],
    knobChange: const MapEntry('resizable', 'false'),
    expectChanged: (tester) => expect(
      _layoutsAbove<SplitLayout>(tester).map((layout) => layout.resizable),
      contains(false),
    ),
    exampleScenes: {
      'Email - inbox beside the open message': 'ใบเสนอราคางานออกแบบ',
      'Video streaming - player beside the live chat':
          'สมชาย: ไลฟ์วันนี้สนุกมาก',
      'Real estate - map beside the listings': 'ทาวน์โฮมลาดพร้าว ฿3.2M',
    },
    countKnob: 'panes',
    count: 4,
  ),
  _Page<IndexedStackLayout>(
    name: 'IndexedStackLayout',
    component: indexed.IndexedStackLayoutComponent,
    knobs: [for (final arg in indexed.$Playground.args.list) arg?.name],
    expectedKnobs: [
      ..._boxKnobs,
      'index',
      'alignment',
      'sizing',
      'textDirection',
      'clipBehavior',
      'children',
    ],
    slots: ['child 1', 'child 2', 'child 3'],
    knobChange: const MapEntry('alignment', 'center'),
    expectChanged: (tester) => expect(
      _layoutsAbove<IndexedStackLayout>(tester)
          .map((layout) => layout.alignment),
      contains(Alignment.center),
    ),
    exampleScenes: {
      "Banking - bottom tabs keep each tab's place": 'ยอดเงินคงเหลือ ฿12,480',
      'E-commerce - checkout steps keep what was typed':
          'ที่อยู่จัดส่ง ซอยอารีย์ 1',
      'Music streaming - switch between lyrics and queue':
          'ฝนตกทุกคืนวันอาทิตย์',
    },
    hidesSlots: true,
  ),
];

/// The slot names painted on screen, hidden children of an indexed stack
/// included.
Finder _slot(String name) => find.text('❖ $name', skipOffstage: false);

/// Every [T] above the first slot: the layouts the Playground and its
/// frame draw around it, among them the one the knobs build. A slot and the
/// theme addon are layouts too, so a test looks for the changed value among
/// them.
Iterable<T> _layoutsAbove<T extends Widget>(WidgetTester tester) => tester
    .widgetList<T>(find.ancestor(of: _anySlot.first, matching: find.byType(T)));

/// Every slot placeholder painted on screen.
Finder get _anySlot => find.textContaining('❖', skipOffstage: false);

void main() {
  for (final page in _pages) {
    group(page.name, () {
      test('one knob per constructor param', () {
        expect(page.knobs, unorderedEquals(page.expectedKnobs));
      });

      test('the docs open in the standard block order with no Figma node', () {
        final blocks = page.component.docsBuilder!([]);

        expect(blocks.map((b) => b.runtimeType), [
          ComponentNameDocBlock,
          FigmaLinkDocBlock,
          DescriptionDocBlock,
          UsageDocBlock,
          DoDontDocBlock,
          AccessibilityNotesDocBlock,
          PropsDocBlock,
        ]);
        expect((blocks[1] as FigmaLinkDocBlock).figma, isNull);
      });

      test('the page sits under Layout with the layout '
          'story set', () {
        expect(page.component.path, 'Layout');
        expect(
          [for (final story in page.component.stories) story.name],
          [
            StoryNames.playground,
            ...StoryNames.recipes,
            StoryNames.accessibility,
            StoryNames.example,
          ],
        );
        expect(storySetProblems(page.component), isEmpty);
      });

      testWidgets('the Playground children '
          'are named slots', (tester) async {
        await page.open(tester, page.playground);

        expect(find.byType(page.type), findsWidgets);
        for (final name in page.slots) {
          expect(_slot(name), findsOneWidget, reason: name);
        }
        expect(_anySlot, findsNWidgets(page.slots.length));
      });

      testWidgets('a knob change keeps the slot names', (tester) async {
        await page.open(
          tester,
          page.playground,
          knobs: {page.knobChange.key: page.knobChange.value},
        );

        expect(tester.takeException(), isNull);
        page.expectChanged(tester);
        for (final name in page.slots) {
          expect(_slot(name), findsOneWidget, reason: name);
        }
        expect(_anySlot, findsNWidgets(page.slots.length));
      });

      if (page.countKnob.isNotEmpty) {
        testWidgets('the count knob arranges the slots '
            'again', (tester) async {
          await page.open(
            tester,
            page.playground,
            knobs: {page.countKnob: '${page.count}'},
          );

          for (var i = 1; i <= page.count; i++) {
            expect(_slot('child $i'), findsOneWidget, reason: 'child $i');
          }
          expect(_anySlot, findsNWidgets(page.count));
        });
      }

      testWidgets('a recipe renders again at a new '
          'window size', (tester) async {
        for (final size in [WindowSize.mobile, WindowSize.desktop]) {
          await page.open(
            tester,
            'Layout/${page.name}/Recipe: card',
            toolbar: {
              'viewport': {'name': size.name},
            },
          );

          expect(tester.takeException(), isNull, reason: size.name);
          expect(
            WindowSizeScope.of(tester.element(find.byType(CardRecipe))),
            size,
            reason: 'the window size reaches the recipe',
          );
          for (final name in ['media', 'title', 'body', 'action']) {
            expect(_slot(name), findsOneWidget, reason: '$name at $size');
          }
        }
      });

      testWidgets('every ${page.name} story opens without an '
          'error', (tester) async {
        for (final story in page.component.stories) {
          await page.open(tester, 'Layout/${page.name}/${story.name}');
          expect(tester.takeException(), isNull, reason: story.name);
        }
      });

      testWidgets('each ${page.name} Example scenario draws its own scene '
          'in Thai', (tester) async {
        expect(page.exampleScenes, hasLength(3));
        for (final MapEntry(key: scenario, value: thai)
            in page.exampleScenes.entries) {
          await page.openExample(tester, scenario);

          expect(find.text(thai), findsOneWidget, reason: scenario);
          expect(tester.takeException(), isNull, reason: scenario);
        }
      });

      test('Accessibility holds the nine scenarios', () {
        final story = page.component.stories.singleWhere(
          (story) => story.name == StoryNames.accessibility,
        );

        expect([
          for (final scenario in story.scenarios) scenario.name,
        ], StoryNames.accessibilityScenarios);
      });

      testWidgets('each Accessibility scenario opens without an '
          'error', (tester) async {
        for (final name in StoryNames.accessibilityScenarios) {
          await page.openAccessibility(tester, name);
          expect(tester.takeException(), isNull, reason: name);
        }
      });
    });
  }

  testWidgets('an indexed stack paints the shown child only', (tester) async {
    final page = _pages.firstWhere((page) => page.hidesSlots);
    await page.open(tester, page.playground);

    expect(find.text('❖ child 1'), findsOneWidget);
    expect(find.text('❖ child 2'), findsNothing);

    await page.open(tester, page.playground, knobs: {'index': '1'});

    expect(find.text('❖ child 1'), findsNothing);
    expect(find.text('❖ child 2'), findsOneWidget);
  });

  testWidgets('the news scene puts related stories below the article on a '
      'mobile window and beside it on desktop', (tester) async {
    const scenario = 'News - article with related stories';
    const headline = 'ทีมชาติไทยชนะ 2-1 ในนัดสุดท้าย';
    const related = 'ข่าวที่เกี่ยวข้อง';

    for (final size in [WindowSize.mobile, WindowSize.desktop]) {
      await openScenario<StratumSlot>(
        tester,
        'Layout/FlexLayout/Example',
        scenario,
        catalog: [flex.FlexLayoutComponent],
        toolbar: {
          'viewport': {'name': size.name},
          'locale': {'name': 'th'},
        },
      );

      expect(tester.takeException(), isNull, reason: size.name);
      final article = tester.getTopLeft(find.text(headline));
      final stories = tester.getTopLeft(find.text(related));
      if (size == WindowSize.mobile) {
        expect(stories.dy, greaterThan(article.dy), reason: size.name);
      } else {
        expect(stories.dx, greaterThan(article.dx), reason: size.name);
      }
    }
  });

  testWidgets('a tab tap shows its view and marks the tab selected', (
    tester,
  ) async {
    final page = _pages.firstWhere((page) => page.name == 'IndexedStackLayout');
    await page.openExample(
      tester,
      "Banking - bottom tabs keep each tab's place",
    );

    expect(find.text('ยอดเงินคงเหลือ ฿12,480'), findsOneWidget);
    expect(find.text('บัตรเดบิตลงท้าย 4821'), findsNothing);
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('หน้าหลัก')),
      isSemantics(isSelected: true, hasSelectedState: true, label: 'หน้าหลัก'),
    );

    await tester.tap(find.text('บัตร'));
    await tester.pump();

    expect(find.text('บัตรเดบิตลงท้าย 4821'), findsOneWidget);
    expect(find.text('ยอดเงินคงเหลือ ฿12,480'), findsNothing);
    expect(
      tester.getSemantics(find.text('บัตร')),
      isSemantics(isSelected: true, hasSelectedState: true, label: 'บัตร'),
    );
    semantics.dispose();
  });

  testWidgets('the checkout quantity survives a switch to another tab', (
    tester,
  ) async {
    final page = _pages.firstWhere((page) => page.name == 'IndexedStackLayout');
    await page.openExample(
      tester,
      'E-commerce - checkout steps keep what was typed',
    );

    expect(find.text('จำนวน 1'), findsOneWidget);
    await tester.tap(find.byIcon(PhosphorIconsRegular.plus));
    await tester.pump();
    expect(find.text('จำนวน 2'), findsOneWidget);

    await tester.tap(find.text('ชำระเงิน'));
    await tester.pump();
    expect(find.text('จำนวน 2'), findsNothing);

    await tester.tap(find.text('ที่อยู่'));
    await tester.pump();
    expect(find.text('จำนวน 2'), findsOneWidget);
  });

  testWidgets('the WrapLayout Playground passes its extraHiddenCount knob', (
    tester,
  ) async {
    final page = _pages.firstWhere((page) => page.name == 'WrapLayout');
    await page.open(tester, page.playground, knobs: {'extraHiddenCount': '2'});

    expect(
      _layoutsAbove<WrapLayout>(tester)
          .map((layout) => layout.extraHiddenCount),
      contains(2),
    );
  });

  testWidgets('the job scene cuts the skills to two runs and shows the '
      'hidden count', (tester) async {
    final page = _pages.firstWhere((page) => page.name == 'WrapLayout');
    await page.openExample(
      tester,
      'Job board - required skills cut to two runs',
    );

    final count = find.byWidgetPredicate(
      (widget) =>
          widget is Text && RegExp(r'^\+\d+$').hasMatch(widget.data ?? ''),
    );
    expect(count, findsOneWidget);
    expect(find.text('Kotlin'), findsNothing);
  });

  testWidgets('a dietary filter tap picks it with a check and a selected '
      'state, and a second tap drops it', (tester) async {
    final page = _pages.firstWhere((page) => page.name == 'WrapLayout');
    await page.openExample(tester, 'Food delivery - pick dietary filters');
    final semantics = tester.ensureSemantics();
    final check = find.descendant(
      of: find.ancestor(
        of: find.text('ไม่ใส่ถั่ว'),
        matching: find.byType(StratumInkWell),
      ),
      matching: find.byIcon(PhosphorIconsRegular.check),
    );
    expect(check, findsNothing);

    await tester.tap(find.text('ไม่ใส่ถั่ว'));
    await tester.pump();

    expect(check, findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.check), findsOneWidget);
    expect(
      tester.getSemantics(find.text('ไม่ใส่ถั่ว')),
      isSemantics(isSelected: true, hasSelectedState: true),
    );

    await tester.tap(find.text('ไม่ใส่ถั่ว'));
    await tester.pump();

    expect(check, findsNothing);
    expect(
      tester.getSemantics(find.text('ไม่ใส่ถั่ว')),
      isSemantics(isSelected: false, hasSelectedState: true),
    );
    semantics.dispose();
  });

  testWidgets('the page with drawer recipe shows its drawer '
      'slot from the tablet window size up', (tester) async {
    await openStory<StratumSlot>(
      tester,
      'Layout/ColumnLayout/Recipe: page with drawer',
      catalog: [column.ColumnLayoutComponent],
      toolbar: {
        'viewport': {'name': WindowSize.desktop.name},
      },
    );

    expect(tester.takeException(), isNull);
    for (final name in ['header', 'drawer', 'body']) {
      expect(_slot(name), findsOneWidget, reason: name);
    }
  });
}
