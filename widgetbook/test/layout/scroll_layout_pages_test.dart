import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/nested_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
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
import 'package:stratum_ui_widgetbook/layout/custom_scroll_view_layout.stories.dart'
    as custom;
import 'package:stratum_ui_widgetbook/layout/grid_view_layout.stories.dart'
    as grid;
import 'package:stratum_ui_widgetbook/layout/list_view_layout.stories.dart'
    as list;
import 'package:stratum_ui_widgetbook/layout/nested_scroll_view_layout.stories.dart'
    as nested;
import 'package:stratum_ui_widgetbook/layout/page_view_layout.stories.dart'
    as page;
import 'package:stratum_ui_widgetbook/layout/recipes.dart';
import 'package:stratum_ui_widgetbook/layout/reorderable_list_view_layout.stories.dart'
    as reorder;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/motion_readout.dart';
import '../support/open_story.dart';

/// The params `ListViewLayout.builder` takes, in constructor order.
const _listKnobs = [
  'style',
  'gap',
  'scrollDirection',
  'reverse',
  'controller',
  'primary',
  'physics',
  'showScrollbar',
  'shrinkWrap',
  'itemExtent',
  'prototypeItem',
  'itemCount',
  'itemBuilder',
  'findChildIndexCallback',
  'addAutomaticKeepAlives',
  'addRepaintBoundaries',
  'addSemanticIndexes',
  'scrollCacheExtent',
  'semanticChildCount',
  'dragStartBehavior',
  'keyboardDismissBehavior',
  'restorationId',
  'clipBehavior',
  'focusable',
  'semanticsLabel',
  'scrollFocusStyle',
];

/// The params `GridViewLayout.builder` takes, in constructor order.
const _gridKnobs = [
  'style',
  'gridDelegate',
  'scrollDirection',
  'reverse',
  'controller',
  'primary',
  'physics',
  'showScrollbar',
  'shrinkWrap',
  'itemCount',
  'itemBuilder',
  'findChildIndexCallback',
  'addAutomaticKeepAlives',
  'addRepaintBoundaries',
  'addSemanticIndexes',
  'scrollCacheExtent',
  'semanticChildCount',
  'dragStartBehavior',
  'keyboardDismissBehavior',
  'restorationId',
  'clipBehavior',
  'focusable',
  'semanticsLabel',
  'scrollFocusStyle',
];

/// The params `CustomScrollViewLayout` takes, in constructor order.
const _customKnobs = [
  'style',
  'slivers',
  'children',
  'controller',
  'scrollDirection',
  'reverse',
  'shrinkWrap',
  'physics',
  'showScrollbar',
  'focusable',
  'semanticsLabel',
  'scrollFocusStyle',
];

/// The params `NestedScrollViewLayout` takes, in constructor order.
const _nestedKnobs = [
  'style',
  'controller',
  'scrollDirection',
  'reverse',
  'physics',
  'showScrollbar',
  'headerSliverBuilder',
  'body',
  'dragStartBehavior',
  'floatHeaderSlivers',
  'clipBehavior',
  'hitTestBehavior',
  'restorationId',
];

/// The params `PageViewLayout.builder` takes, in constructor order.
const _pageKnobs = [
  'style',
  'scrollDirection',
  'reverse',
  'controller',
  'physics',
  'pageSnapping',
  'itemBuilder',
  'findChildIndexCallback',
  'itemCount',
  'dragStartBehavior',
  'implicitScrolling',
  'restorationId',
  'clipBehavior',
  'hitTestBehavior',
  'padEnds',
  'showScrollbar',
  'focusable',
  'semanticsLabel',
  'scrollFocusStyle',
];

/// The params `ReorderableListViewLayout.builder` takes, in constructor
/// order.
const _reorderKnobs = [
  'style',
  'scrollDirection',
  'reverse',
  'controller',
  'primary',
  'physics',
  'showScrollbar',
  'shrinkWrap',
  'itemExtent',
  'itemExtentBuilder',
  'prototypeItem',
  'itemCount',
  'itemBuilder',
  'dragStyle',
  'longPressDrag',
  'itemsController',
  'itemTransitionBuilder',
  'scrollCacheExtent',
  'dragStartBehavior',
  'keyboardDismissBehavior',
  'restorationId',
  'clipBehavior',
  'autoScrollerVelocityScalar',
  'focusable',
  'semanticsLabel',
  'scrollFocusStyle',
  'findChildIndexCallback',
  'moveAnnouncement',
  'atStartAnnouncement',
  'atEndAnnouncement',
];

/// The count every count-knob test sets over the default 3.
const pageCount = 5;

/// One scroll page and what its stories paint.
class _Page<T extends Widget> {
  const _Page({
    required this.name,
    required this.component,
    required this.knobs,
    required this.expectedKnobs,
    required this.slots,
    required this.exampleScenes,
    required this.knobChange,
    required this.expectChanged,
    this.countKnob = 'itemCount',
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

  /// The Example scenario names, each with a Thai text only that scene shows.
  final Map<String, String> exampleScenes;

  /// One layout knob and a value that keeps the slot count.
  final MapEntry<String, String> knobChange;

  /// Expects the built layout to carry the [knobChange] value.
  final void Function(WidgetTester tester) expectChanged;

  /// The knob that sets how many slots the Playground builds, over the
  /// count [pageCount] it then carries.
  final String countKnob;

  String get playground => 'Layout/$name/Playground';

  /// Opens the Example scenario [scenario] on desktop in Thai, and asserts a
  /// [T] shows inside the scene.
  Future<void> openExample(WidgetTester tester, String scenario) =>
      openLayoutScenario<T>(tester, component, scenario);

  /// Opens the Example scenario [scenario] under [toolbar], and asserts a [T]
  /// shows inside the scene.
  Future<void> openExampleUnder(
    WidgetTester tester,
    String scenario,
    Map<String, Map<String, String>> toolbar,
  ) => openScenario<T>(
    tester,
    'Layout/$name/${StoryNames.example}',
    scenario,
    catalog: [component],
    toolbar: toolbar,
  );

  /// Opens the Accessibility scenario [scenario] on desktop in Thai, and
  /// asserts a [T] shows inside the scene.
  Future<void> openAccessibility(WidgetTester tester, String scenario) =>
      openLayoutAccessibilityScenario<T>(tester, component, scenario);

  /// Opens the story at [path] on the desktop window size unless [toolbar]
  /// says otherwise: the test font is wider than the catalog's, so the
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
  _Page<ListViewLayout>(
    name: 'ListViewLayout',
    component: list.ListViewLayoutComponent,
    knobs: [for (final arg in list.$Playground.args.list) arg?.name],
    expectedKnobs: _listKnobs,
    slots: ['item 1', 'item 2', 'item 3'],
    exampleScenes: {
      'Chat - conversation history': 'แชทกับร้านป้าแดง',
      'News - endless article feed': 'ข่าวล่าสุด',
      'Banking - transactions grouped by day': 'รายการเดินบัญชี',
    },
    knobChange: const MapEntry('scrollDirection', 'horizontal'),
    expectChanged: (tester) => expect(
      tester
          .widget<ListViewLayout>(find.byType(ListViewLayout))
          .scrollDirection,
      Axis.horizontal,
    ),
  ),
  _Page<GridViewLayout>(
    name: 'GridViewLayout',
    component: grid.GridViewLayoutComponent,
    knobs: [for (final arg in grid.$Playground.args.list) arg?.name],
    expectedKnobs: _gridKnobs,
    slots: ['item 1', 'item 2', 'item 3'],
    exampleScenes: {
      'Photo gallery - recent photos': 'ภาพล่าสุด',
      'E-commerce - products in a category': 'เสื้อผ้าผู้ชาย',
      'Food delivery - choose a cuisine': 'วันนี้กินอะไรดี',
    },
    knobChange: const MapEntry('gridDelegate', '4 columns'),
    expectChanged: (tester) {
      final delegate = tester
          .widget<GridViewLayout>(find.byType(GridViewLayout))
          .gridDelegate;
      expect(delegate, isA<SliverGridDelegateWithFixedCrossAxisCount>());
      expect(
        (delegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount,
        4,
      );
    },
  ),
  _Page<CustomScrollViewLayout>(
    name: 'CustomScrollViewLayout',
    component: custom.CustomScrollViewLayoutComponent,
    knobs: [for (final arg in custom.$Playground.args.list) arg?.name],
    expectedKnobs: _customKnobs,
    slots: ['child 1', 'child 2', 'child 3'],
    exampleScenes: {
      'Food delivery - menu with pinned categories': 'ร้านข้าวมันไก่ป้าแดง',
      'Calendar - agenda with pinned day headers': 'นัดหมายสัปดาห์นี้',
      'Music streaming - album page with a large cover':
          'ราตรีกรุงเทพ · วงลมหนาว',
    },
    knobChange: const MapEntry('scrollDirection', 'horizontal'),
    expectChanged: (tester) => expect(
      tester
          .widget<CustomScrollViewLayout>(find.byType(CustomScrollViewLayout))
          .scrollDirection,
      Axis.horizontal,
    ),
    countKnob: 'children',
  ),
  _Page<NestedScrollViewLayout>(
    name: 'NestedScrollViewLayout',
    component: nested.NestedScrollViewLayoutComponent,
    knobs: [for (final arg in nested.$Playground.args.list) arg?.name],
    expectedKnobs: _nestedKnobs,
    slots: ['header', 'body'],
    exampleScenes: {
      'Social media - profile header that collapses over posts':
          'คุณสมศรี ใจดี',
      'Hotel booking - photos that collapse over the details':
          'โรงแรมริมแม่น้ำ',
      'Podcast - show header that collapses over episodes':
          'พอดแคสต์ชวนคุยเรื่องกิน',
    },
    knobChange: const MapEntry('floatHeaderSlivers', 'true'),
    expectChanged: (tester) => expect(
      tester
          .widget<NestedScrollViewLayout>(find.byType(NestedScrollViewLayout))
          .floatHeaderSlivers,
      isTrue,
    ),
    countKnob: '',
  ),
  _Page<PageViewLayout>(
    name: 'PageViewLayout',
    component: page.PageViewLayoutComponent,
    knobs: [for (final arg in page.$Playground.args.list) arg?.name],
    expectedKnobs: _pageKnobs,
    slots: ['item 1'],
    exampleScenes: {
      'Travel - swipe through hotel photos': 'ล็อบบี้ · 1 / 4',
      'News - swipe between top stories':
          'รถไฟฟ้าสายใหม่เปิดทดลองวิ่งสัปดาห์หน้า',
      'Fitness - onboarding goal pages': 'ลดน้ำหนัก',
    },
    knobChange: const MapEntry('scrollDirection', 'vertical'),
    expectChanged: (tester) => expect(
      tester
          .widget<PageViewLayout>(find.byType(PageViewLayout))
          .scrollDirection,
      Axis.vertical,
    ),
  ),
  _Page<ReorderableListViewLayout>(
    name: 'ReorderableListViewLayout',
    component: reorder.ReorderableListViewLayoutComponent,
    knobs: [for (final arg in reorder.$Playground.args.list) arg?.name],
    expectedKnobs: _reorderKnobs,
    slots: ['item 1', 'item 2', 'item 3'],
    exampleScenes: {
      'Music streaming - reorder the play queue': 'คิวเพลงถัดไป',
      'Travel - reorder the stops on a trip': 'ทริปภาคกลาง 3 วัน',
      'News - reorder followed topics': 'หัวข้อข่าวที่ติดตาม',
    },
    knobChange: const MapEntry('longPressDrag', 'false'),
    expectChanged: (tester) => expect(
      tester
          .widget<ReorderableListViewLayout>(
            find.byType(ReorderableListViewLayout),
          )
          .longPressDrag,
      isFalse,
    ),
  ),
];

/// The slot names painted on screen, pages scrolled out of view included.
Finder _slot(String name) => find.text('❖ $name', skipOffstage: false);

/// The item count the Playground's layout carries, which the count knob
/// sets: the `itemCount` of a builder page, the children the one sliver of
/// a custom view holds, or the pages a page view counts.
int _countOf(WidgetTester tester, _Page page) => switch (page.type) {
  ListViewLayout =>
    tester.widget<ListViewLayout>(find.byType(ListViewLayout)).itemCount!,
  GridViewLayout =>
    tester.widget<GridViewLayout>(find.byType(GridViewLayout)).itemCount!,
  CustomScrollViewLayout =>
    tester
        .widget<CustomScrollViewLayout>(find.byType(CustomScrollViewLayout))
        .children!
        .length,
  PageViewLayout =>
    tester.widget<PageViewLayout>(find.byType(PageViewLayout)).itemCount!,
  ReorderableListViewLayout =>
    tester
        .widget<ReorderableListViewLayout>(
          find.byType(ReorderableListViewLayout),
        )
        .itemCount,
  _ => throw StateError('no count for ${page.type}'),
};

/// Long-presses the slot [name] and drags it down past its neighbors in
/// 10 px steps; the returned gesture is still down.
Future<TestGesture> _liftAndDrag(WidgetTester tester, String name) async {
  final gesture = await tester.startGesture(tester.getCenter(_slot(name)));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  for (var i = 0; i < 15; i++) {
    await gesture.moveBy(const Offset(0, 10));
    await tester.pump(const Duration(milliseconds: 16));
  }
  return gesture;
}

/// The knob pair that makes Flutter's `ScrollView` assert: an explicit
/// controller beside `primary` = true.
const _controllerPlusPrimary = {
  'controller': 'Start at item 2',
  'primary': 'true',
};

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

      testWidgets('each ${page.name} Example scenario draws its own scene '
          'in Thai', (tester) async {
        for (final MapEntry(key: scenario, value: thai)
            in page.exampleScenes.entries) {
          await page.openExample(tester, scenario);

          expect(find.text(thai), findsOneWidget, reason: scenario);
          expect(tester.takeException(), isNull, reason: scenario);
        }
      });

      if (page.name == 'ReorderableListViewLayout') {
        testWidgets('a dropped item in the Example stays where '
            'it lands', (tester) async {
          await page.openExample(tester, page.exampleScenes.keys.first);
          double top(String title) => tester.getTopLeft(find.text(title)).dy;
          expect(top('Midnight Train'), lessThan(top('Golden Hour')));

          final gesture = await tester.startGesture(
            tester.getCenter(find.text('Midnight Train')),
          );
          await tester.pump(
            kLongPressTimeout + const Duration(milliseconds: 50),
          );
          for (var i = 0; i < 12; i++) {
            await gesture.moveBy(const Offset(0, 12));
            await tester.pump(const Duration(milliseconds: 16));
          }
          await gesture.up();
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(top('Midnight Train'), greaterThan(top('Golden Hour')));
        });
      }

      if (page.name == 'ReorderableListViewLayout') {
        testWidgets('dragging the handle moves an item with no long '
            'press', (tester) async {
          await page.openExample(tester, page.exampleScenes.keys.first);
          double top(String title) => tester.getTopLeft(find.text(title)).dy;

          final gesture = await tester.startGesture(
            tester.getCenter(
              find.byIcon(PhosphorIconsRegular.dotsSixVertical).first,
            ),
          );
          for (var i = 0; i < 12; i++) {
            await gesture.moveBy(const Offset(0, 12));
            await tester.pump(const Duration(milliseconds: 16));
          }
          await gesture.up();
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(top('Midnight Train'), greaterThan(top('Golden Hour')));
        });
      }

      testWidgets('the Playground children '
          'are named slots', (tester) async {
        await page.open(tester, page.playground);

        expect(find.byType(page.type), findsWidgets);
        for (final name in page.slots) {
          expect(_slot(name), findsOneWidget, reason: name);
        }
      });

      testWidgets('a knob change reaches the layout and '
          'keeps the slot names', (tester) async {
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
      });

      if (page.countKnob.isNotEmpty) {
        testWidgets('the count knob arranges the slots '
            'again', (tester) async {
          await page.open(
            tester,
            page.playground,
            knobs: {page.countKnob: '$pageCount'},
          );

          // The count reaches the layout: itemCount (or the children the
          // one sliver holds) equals the knob. A lazy view then builds only
          // the items near the viewport and a page view only the page it
          // shows, so the painted names come by as the view scrolls.
          expect(_countOf(tester, page), pageCount);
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
          if (story.name == StoryNames.example) {
            await page.openExample(tester, page.exampleScenes.keys.first);
          } else {
            await page.open(tester, 'Layout/${page.name}/${story.name}');
          }
          expect(tester.takeException(), isNull, reason: story.name);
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

  testWidgets('a page change reports onPageChanged '
      'called', (tester) async {
    final page = _pages.firstWhere((page) => page.name == 'PageViewLayout');
    await page.open(tester, page.playground);

    await tester.drag(find.byType(PageViewLayout), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('onPageChanged called'), findsOneWidget);
  });

  testWidgets('the Page view Reduced motion trigger goes to the next page and '
      'wraps after the last', (tester) async {
    final page = _pages.firstWhere((page) => page.name == 'PageViewLayout');
    await page.openAccessibility(tester, StoryNames.reducedMotion);
    final controller = tester
        .widget<PageView>(find.byType(PageView))
        .controller!;
    expect(controller.page, 0);

    for (final expected in [1, 2, 0]) {
      await tester.tap(find.text('ไปหน้าถัดไป'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(controller.page, expected.toDouble());
    }
  });

  testWidgets('the Page view Reduced motion readout prints the move of the '
      'pages inside the view\'s fixed box', (tester) async {
    final page = _pages.firstWhere((page) => page.name == 'PageViewLayout');
    await page.openAccessibility(tester, StoryNames.reducedMotion);

    await tester.tap(find.text('ไปหน้าถัดไป'));
    await tester.pumpAndSettle();

    expect(firstFrameMove(tester), greaterThan(0));
  });

  group('knob guards and presets', () {
    final list = _pages.firstWhere((page) => page.name == 'ListViewLayout');
    final custom = _pages.firstWhere(
      (page) => page.name == 'CustomScrollViewLayout',
    );
    final reorder = _pages.firstWhere(
      (page) => page.name == 'ReorderableListViewLayout',
    );

    for (final conflict in const [
      MapEntry('itemExtent', '60.0'),
      MapEntry('prototypeItem', 'slot'),
      MapEntry('semanticChildCount', '3'),
    ]) {
      testWidgets('gap drops beside ${conflict.key}, so '
          'the layout assert does not fire', (tester) async {
        await list.open(
          tester,
          list.playground,
          knobs: {'gap': '8.0', conflict.key: conflict.value},
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.widget<ListViewLayout>(find.byType(ListViewLayout)).gap,
          isNull,
        );
      });
    }

    testWidgets('the Header and slots slivers paint named '
        'slots', (tester) async {
      await custom.open(
        tester,
        custom.playground,
        knobs: {'slivers': 'Header and slots'},
      );

      expect(tester.takeException(), isNull);
      for (final name in ['header', 'body', 'footer']) {
        expect(_slot(name), findsOneWidget, reason: name);
      }
    });

    testWidgets('a padded style drops beside slivers, so '
        'the layout assert does not fire', (tester) async {
      await custom.open(
        tester,
        custom.playground,
        knobs: {'slivers': 'Header and slots', 'style': 'Padded'},
      );

      expect(tester.takeException(), isNull);
      expect(_slot('header'), findsOneWidget);
      expect(
        tester
            .widget<CustomScrollViewLayout>(find.byType(CustomScrollViewLayout))
            .style,
        isNull,
      );
    });

    final grid = _pages.firstWhere((page) => page.name == 'GridViewLayout');

    for (final page in [list, grid]) {
      testWidgets('${page.name} drops primary beside an '
          'explicit controller, so the ScrollView assert does not fire', (
        tester,
      ) async {
        await page.open(tester, page.playground, knobs: _controllerPlusPrimary);

        expect(tester.takeException(), isNull);
        expect(_slot('item 1'), findsOneWidget, reason: page.name);
      });
    }

    testWidgets('the list drops prototypeItem beside '
        'itemExtent, so the builder assert does not fire', (tester) async {
      await list.open(
        tester,
        list.playground,
        knobs: {'itemExtent': '60.0', 'prototypeItem': 'slot'},
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.widget<ListViewLayout>(find.byType(ListViewLayout)).itemExtent,
        60.0,
      );
    });

    testWidgets('the list clamps semanticChildCount to '
        'itemCount, so the builder assert does not fire', (tester) async {
      await list.open(
        tester,
        list.playground,
        knobs: {'itemCount': '3', 'semanticChildCount': '5'},
      );

      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<ListViewLayout>(find.byType(ListViewLayout))
            .semanticChildCount,
        3,
      );
    });

    testWidgets('the grid clamps semanticChildCount to '
        'itemCount, so the builder assert does not fire', (tester) async {
      await grid.open(
        tester,
        grid.playground,
        knobs: {'itemCount': '3', 'semanticChildCount': '5'},
      );

      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<GridViewLayout>(find.byType(GridViewLayout))
            .semanticChildCount,
        3,
      );
    });

    for (final case_ in [
      (
        knobs: {'itemExtent': '60.0', 'itemExtentBuilder': 'Fixed 64 px'},
        keepsExtent: true,
        keepsBuilder: false,
      ),
      (
        knobs: {'itemExtent': '60.0', 'prototypeItem': 'slot'},
        keepsExtent: true,
        keepsBuilder: false,
      ),
      (
        knobs: {'itemExtentBuilder': 'Fixed 64 px', 'prototypeItem': 'slot'},
        keepsExtent: false,
        keepsBuilder: true,
      ),
    ]) {
      testWidgets('the reorderable list keeps one of '
          'itemExtent, itemExtentBuilder, and prototypeItem '
          '(${case_.knobs.keys.join(' + ')})', (tester) async {
        await reorder.open(tester, reorder.playground, knobs: case_.knobs);

        final layout = tester.widget<ReorderableListViewLayout>(
          find.byType(ReorderableListViewLayout),
        );
        expect(tester.takeException(), isNull);
        expect(_slot('item 1'), findsOneWidget);
        expect(layout.itemExtent, case_.keepsExtent ? 60.0 : null);
        expect(
          layout.itemExtentBuilder,
          case_.keepsBuilder ? isNotNull : isNull,
        );
      });
    }

    for (final name in ['ListViewLayout', 'GridViewLayout', 'PageViewLayout']) {
      testWidgets('$name offers a slot builder that counts '
          'from zero', (tester) async {
        final page = _pages.firstWhere((page) => page.name == name);
        await page.open(
          tester,
          page.playground,
          knobs: {'itemBuilder': 'Slot builder from 0'},
        );

        expect(tester.takeException(), isNull);
        expect(_slot('item 0'), findsOneWidget);
      });
    }

    testWidgets('the second header preset paints its own '
        'slot', (tester) async {
      final nested = _pages.firstWhere(
        (page) => page.name == 'NestedScrollViewLayout',
      );
      await nested.open(
        tester,
        nested.playground,
        knobs: {'headerSliverBuilder': 'Second slot'},
      );

      expect(tester.takeException(), isNull);
      expect(_slot('second header'), findsOneWidget);
      expect(_slot('header'), findsNothing);
    });

    testWidgets('a reorder drop reports onReorderItem '
        'called', (tester) async {
      await reorder.open(tester, reorder.playground);

      final gesture = await _liftAndDrag(tester, 'item 1');
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('onReorderItem called'), findsOneWidget);
    });

    testWidgets('a reorder drop reports onReorderEnd called on release, '
        'before the drop settles', (tester) async {
      await reorder.open(tester, reorder.playground);

      final gesture = await _liftAndDrag(tester, 'item 1');
      await gesture.up();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('onReorderEnd called'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('a reorder lift reports onReorderStart '
        'called', (tester) async {
      await reorder.open(tester, reorder.playground);

      final gesture = await _liftAndDrag(tester, 'item 1');

      expect(tester.takeException(), isNull);
      expect(find.text('onReorderStart called'), findsOneWidget);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a reorder lift released in place reports onReorderEnd '
        'called', (tester) async {
      await reorder.open(tester, reorder.playground);

      final gesture = await tester.startGesture(
        tester.getCenter(_slot('item 1')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('onReorderEnd called'), findsOneWidget);
    });
  });

  group('Example scenes that pin or collapse a header', () {
    final custom = _pages.firstWhere(
      (page) => page.name == 'CustomScrollViewLayout',
    );
    final nested = _pages.firstWhere(
      (page) => page.name == 'NestedScrollViewLayout',
    );

    for (final MapEntry(key: scenario, value: header) in {
      custom.exampleScenes.keys.first: 'อาหารจานเดียว',
      custom.exampleScenes.keys.elementAt(1): 'จันทร์ที่ 1 ธ.ค.',
    }.entries) {
      testWidgets('$scenario keeps its header at the top while the list '
          'scrolls under it', (tester) async {
        await custom.openExample(tester, scenario);
        final view = find.byType(CustomScrollViewLayout);

        final top = tester.getTopLeft(view).dy;
        double headerAt() => tester.getTopLeft(find.text(header)).dy;
        // Scroll until the header reaches the top of the view.
        for (var i = 0; i < 10 && headerAt() > top + 20; i++) {
          await tester.drag(view, const Offset(0, -50));
          await tester.pumpAndSettle();
        }
        final pinnedAt = headerAt();
        await tester.drag(view, const Offset(0, -30));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(header), findsOneWidget);
        expect(headerAt(), pinnedAt);
      });
    }

    final collapsingHeader = find
        .descendant(
          of: find.byType(SliverPersistentHeader),
          matching: find.byType(OverflowBox),
        )
        .first;

    for (final scenario in nested.exampleScenes.keys) {
      testWidgets('$scenario shrinks its header as the body scrolls', (
        tester,
      ) async {
        await nested.openExample(tester, scenario);
        final before = tester.getSize(collapsingHeader).height;

        await tester.drag(
          find.byType(NestedScrollViewLayout),
          const Offset(0, -120),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(tester.getSize(collapsingHeader).height, lessThan(before));
      });
    }

    testWidgets('the profile header shows its counts line at 200% text '
        'scale', (tester) async {
      await nested.openExampleUnder(tester, nested.exampleScenes.keys.first, {
        'viewport': {'name': WindowSize.mobile.name},
        'locale': {'name': 'th'},
        'text-scale': {'factor': '2.00'},
      });
      final counts = find.text('โพสต์ 128 · ผู้ติดตาม 2,450 · กำลังติดตาม 310');

      expect(tester.takeException(), isNull);
      expect(counts, findsOneWidget);
      expect(
        tester.getBottomLeft(counts).dy,
        lessThanOrEqualTo(tester.getBottomLeft(collapsingHeader).dy),
      );
    });
  });

  group('Example scenes at 200% text scale', () {
    final custom = _pages.firstWhere(
      (page) => page.name == 'CustomScrollViewLayout',
    );
    final grid = _pages.firstWhere((page) => page.name == 'GridViewLayout');

    Future<void> openAtTwiceTheText(
      WidgetTester tester,
      _Page page,
      String scenario,
    ) => page.openExampleUnder(tester, scenario, {
      'viewport': {'name': WindowSize.desktop.name},
      'locale': {'name': 'th'},
      'text-scale': {'factor': '2.00'},
    });

    testWidgets('the menu pinned header grows with the text scale', (
      tester,
    ) async {
      final header = find.text('อาหารจานเดียว');
      Finder box() =>
          find.ancestor(of: header, matching: find.byType(ContainerLayout));
      Future<double> headerHeightAt(String factor) async {
        await custom.openExampleUnder(tester, custom.exampleScenes.keys.first, {
          'viewport': {'name': WindowSize.desktop.name},
          'locale': {'name': 'th'},
          'text-scale': {'factor': factor},
        });
        return tester.getSize(box().first).height;
      }

      final normal = await headerHeightAt('1.00');
      final doubled = await headerHeightAt('2.00');

      expect(tester.takeException(), isNull);
      expect(doubled, normal * 2);
    });

    for (final scenario in grid.exampleScenes.keys) {
      testWidgets('$scenario fits its tiles', (tester) async {
        await openAtTwiceTheText(tester, grid, scenario);

        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Example rows read in order', () {
    final reorder = _pages.firstWhere(
      (page) => page.name == 'ReorderableListViewLayout',
    );
    final list = _pages.firstWhere((page) => page.name == 'ListViewLayout');

    /// The texts [finder] finds, top to bottom.
    List<String> topToBottom(WidgetTester tester, Finder finder) {
      final texts = tester.widgetList<Text>(finder).toList()
        ..sort(
          (a, b) => tester
              .getTopLeft(find.byWidget(a))
              .dy
              .compareTo(tester.getTopLeft(find.byWidget(b)).dy),
        );
      return [for (final text in texts) text.data!];
    }

    Finder textMatching(RegExp pattern) => find.byWidgetPredicate(
      (widget) => widget is Text && pattern.hasMatch(widget.data ?? ''),
    );

    testWidgets('the trip numbers its days from the stop order after a '
        'drag', (tester) async {
      const places = ['กรุงเทพฯ', 'อยุธยา', 'ลพบุรี'];
      await reorder.openExample(tester, 'Travel - reorder the stops on a trip');

      final gesture = await tester.startGesture(
        tester.getCenter(
          find.byIcon(PhosphorIconsRegular.dotsSixVertical).first,
        ),
      );
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(0, 12));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        topToBottom(tester, textMatching(RegExp('^(${places.join('|')})\$'))),
        isNot(places),
        reason: 'the drag moved no stop',
      );
      expect(topToBottom(tester, textMatching(RegExp(r'^วันที่ \d$'))), [
        'วันที่ 1',
        'วันที่ 2',
        'วันที่ 3',
      ]);
    });

    testWidgets('each banking day lists its transactions newest '
        'first', (tester) async {
      await list.openExample(tester, 'Banking - transactions grouped by day');
      const days = ['วันนี้', 'เมื่อวาน', 'จันทร์ที่ 24 พ.ย.'];
      final dayTops = [
        for (final day in days)
          if (find.text(day).evaluate().isNotEmpty)
            tester.getTopLeft(find.text(day)).dy,
      ];
      final times = textMatching(RegExp(r'^\d\d:\d\d$'));
      final groups = List.generate(dayTops.length, (_) => <String>[]);
      for (final time in topToBottom(tester, times)) {
        final dy = tester.getTopLeft(find.text(time)).dy;
        groups[dayTops.lastIndexWhere((top) => top < dy)].add(time);
      }

      expect(groups.first, isNotEmpty);
      for (final (index, group) in groups.indexed) {
        expect(
          group,
          [...group]..sort((a, b) => b.compareTo(a)),
          reason: days[index],
        );
      }
    });
  });

  group('Example pages count from the page index', () {
    final page = _pages.firstWhere((page) => page.name == 'PageViewLayout');

    for (final MapEntry(key: scenario, value: second) in {
      page.exampleScenes.keys.elementAt(0): 'ห้องพักวิวแม่น้ำ · 2 / 4',
      page.exampleScenes.keys.elementAt(1): '12:45 · 2 / 3',
      page.exampleScenes.keys.elementAt(2): '2 / 3',
    }.entries) {
      testWidgets('$scenario shows the second page position after a swipe', (
        tester,
      ) async {
        await page.openExample(tester, scenario);

        await tester.drag(find.byType(PageViewLayout), const Offset(-600, 0));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(second), findsOneWidget);
      });
    }
  });
}
