import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show ValueListenable, precisionErrorTolerance;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_view_layout/implicit_scrolling.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/assertion_matchers.dart';
import '../fakes/fake_stratum_theme.dart';

FocusNode _node(String label) {
  final node = FocusNode(debugLabel: label);
  addTearDown(node.dispose);
  return node;
}

/// [child], 200 by 300, after a focusable box, under the app's default
/// Tab, arrow, and activation keys.
Widget _keyboardHost(Widget child, {required FocusNode before}) {
  return themedHost(
    Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Focus(
              focusNode: before,
              child: const SizedBox(width: 10, height: 10),
            ),
            SizedBox(width: 200, height: 300, child: child),
          ],
        ),
      ),
    ),
  );
}

/// A page of two focusable rows, `p<page>.0` and `p<page>.1`, 40 by 40 at
/// the page's start. Tab's own reveal of a row in the next page scrolls
/// only 40 px, after which page snapping alone would slide back to the
/// page before.
Widget _page(int page) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final row in [0, 1])
        Focus(
          debugLabel: 'p$page.$row',
          child: const SizedBox(width: 40, height: 40),
        ),
    ],
  );
}

String? _focused() => FocusManager.instance.primaryFocus?.debugLabel;

/// The page the view shows, from its offset; the page view's scrollable is
/// the first, above any inside the pages.
double _shown(WidgetTester tester) {
  final position = tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position;
  return position.pixels / position.viewportDimension;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  group('PageViewLayout', () {
    test('an empty semanticsLabel asserts in debug builds', () {
      expect(
        () => PageViewLayout(semanticsLabel: '', children: const []),
        throwsAssertionNaming('PageViewLayout.semanticsLabel'),
      );
      expect(
        () => PageViewLayout.builder(
          semanticsLabel: '',
          itemBuilder: (context, index) => null,
        ),
        throwsAssertionNaming('PageViewLayout.builder.semanticsLabel'),
      );
    });

    testWidgets('builds pages from children', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 200,
            height: 300,
            child: PageViewLayout(children: [Text('zero'), Text('one')]),
          ),
        ),
      );

      expect(find.text('zero'), findsOneWidget);
      expect(find.text('one'), findsNothing);
    });

    testWidgets('builds pages from itemBuilder', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 200,
            height: 300,
            child: PageViewLayout.builder(
              itemCount: 3,
              itemBuilder: (context, index) => Text('page $index'),
            ),
          ),
        ),
      );

      expect(find.text('page 0'), findsOneWidget);
    });

    testWidgets('style.padding insets the viewport and does not '
        'scroll', (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 200,
            height: 300,
            child: PageViewLayout(
              controller: controller,
              style: const WidgetStyle(padding: EdgeInsets.all(10)),
              children: const [Text('zero'), Text('one')],
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(PageViewLayout));

      expect(tester.getRect(find.byType(Scrollable)), box.deflate(10));
      controller.jumpToPage(1);
      await tester.pump();
      expect(tester.getRect(find.byType(Scrollable)), box.deflate(10));
      expect(tester.getTopLeft(find.text('one')), box.deflate(10).topLeft);
    });

    testWidgets("the caller's PageController drives the keys", (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      final before = _node('before');
      await tester.pumpWidget(
        _keyboardHost(
          PageViewLayout(
            controller: controller,
            children: [_page(0), _page(1)],
          ),
          before: before,
        ),
      );
      before.requestFocus();
      await tester.pump();

      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(), 'ScrollFocus');
      await _key(tester, LogicalKeyboardKey.arrowRight);

      expect(controller.page, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('Page Down from an item moves focus to '
        "the new page's first node", (tester) async {
      final before = _node('before');
      await tester.pumpWidget(
        _keyboardHost(
          PageViewLayout(children: [_page(0), _page(1), _page(2)]),
          before: before,
        ),
      );
      before.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(), 'p0.1');

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(_shown(tester), 1);
      expect(_focused(), 'p1.0');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'Page Down from an item moves focus to the Tab stop of a focusable '
      'list that starts the new page',
      (tester) async {
        final before = _node('before');
        await tester.pumpWidget(
          _keyboardHost(
            PageViewLayout(
              children: [
                _page(0),
                ListViewLayout.builder(
                  itemCount: 20,
                  itemBuilder: (context, i) => Focus(
                    debugLabel: 'row $i',
                    child: const SizedBox(height: 40),
                  ),
                ),
              ],
            ),
            before: before,
          ),
        );
        before.requestFocus();
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.tab);
        await _key(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'p0.0');

        await _key(tester, LogicalKeyboardKey.pageDown);

        expect(_shown(tester), 1);
        final primary = FocusManager.instance.primaryFocus!;
        expect(primary.debugLabel, 'ScrollFocus');
        expect(
          primary.context!.findAncestorWidgetOfExactType<ListViewLayout>(),
          isNotNull,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('a page view takes focus for a page with no control and keeps '
        'it when one page is left', (tester) async {
      final button = _node('button');
      Widget build(int pages) => themedHost(
        SizedBox(
          width: 200,
          height: 300,
          child: PageViewLayout(
            children: [
              if (pages > 1)
                Center(
                  child: Focus(
                    focusNode: button,
                    child: const SizedBox(width: 40, height: 40),
                  ),
                ),
              const SizedBox(),
            ],
          ),
        ),
      );
      await tester.pumpWidget(build(2));
      button.requestFocus();
      await tester.pump();

      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(_focused(), 'ScrollFocus');

      await tester.pumpWidget(build(1));
      await tester.pumpAndSettle();
      expect(_focused(), 'ScrollFocus');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('End from an item jumps and moves focus to the last page', (
      tester,
    ) async {
      final before = _node('before');
      await tester.pumpWidget(
        _keyboardHost(
          PageViewLayout(children: [_page(0), _page(1), _page(2)]),
          before: before,
        ),
      );
      before.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(), 'p0.0');

      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(_shown(tester), 2);
      await tester.pump();

      expect(_focused(), 'p2.0');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('focus moves to the page view when the new page has no node', (
      tester,
    ) async {
      final before = _node('before');
      await tester.pumpWidget(
        _keyboardHost(
          PageViewLayout(children: [_page(0), const Text('empty')]),
          before: before,
        ),
      );
      before.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused(), 'p0.0');

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(_shown(tester), 1);
      expect(_focused(), 'ScrollFocus');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('with implicitScrolling, Tab visits every node of '
        'page 0 before page 1, and Tab into page 1 shows it whole', (
      tester,
    ) async {
      final before = _node('before');
      await tester.pumpWidget(
        _keyboardHost(
          PageViewLayout(
            implicitScrolling: ImplicitScrolling(),
            children: [_page(0), _page(1), _page(2)],
          ),
          before: before,
        ),
      );
      before.requestFocus();
      await tester.pump();

      final path = <String?>[];
      for (var i = 0; i < 4; i++) {
        await _key(tester, LogicalKeyboardKey.tab);
        path.add(_focused());
      }
      expect(path, ['ScrollFocus', 'p0.0', 'p0.1', 'p1.0']);
      expect(_shown(tester), 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('onPageChanged reports the new page', (tester) async {
      final pages = <int>[];
      final before = _node('before');
      await tester.pumpWidget(
        _keyboardHost(
          PageViewLayout(
            onPageChanged: pages.add,
            children: [_page(0), _page(1)],
          ),
          before: before,
        ),
      );
      before.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.tab);

      await _key(tester, LogicalKeyboardKey.arrowRight);

      expect(pages, [1]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("findChildIndexCallback receives the page's own key", (
      tester,
    ) async {
      final keys = <Key>[];
      Widget build() => themedHost(
        SizedBox(
          width: 200,
          height: 300,
          child: PageViewLayout.builder(
            itemCount: 2,
            findChildIndexCallback: (key) {
              keys.add(key);
              return null;
            },
            itemBuilder: (context, index) =>
                Text('page $index', key: ValueKey('page $index')),
          ),
        ),
      );
      await tester.pumpWidget(build());

      await tester.pumpWidget(build());

      expect(keys, contains(const ValueKey('page 0')));
    });

    testWidgets(
      'showScrollbar: null shows no scrollbar, as a PageView, and true '
      'draws the Stratum scrollbar',
      (tester) async {
        Widget build(bool? showScrollbar) => themedHost(
          Theme(
            data: ThemeData(platform: TargetPlatform.macOS),
            child: SizedBox(
              width: 200,
              height: 300,
              child: PageViewLayout(
                scrollDirection: Axis.vertical,
                showScrollbar: showScrollbar,
                children: const [Text('zero'), Text('one')],
              ),
            ),
          ),
        );

        await tester.pumpWidget(build(null));
        expect(find.byType(StratumScrollbar), findsNothing);
        await tester.pumpWidget(build(true));
        expect(find.byType(StratumScrollbar), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    group('implicitScrolling', () {
      PageView pageViewOf(WidgetTester tester) =>
          tester.widget<PageView>(find.byType(PageView));

      testWidgets('null leaves implicit scrolling off and the extent '
          'at zero, on both constructors', (tester) async {
        await tester.pumpWidget(
          themedHost(PageViewLayout(children: [_page(0), _page(1)])),
        );
        expect(pageViewOf(tester).allowImplicitScrolling, isFalse);
        expect(
          pageViewOf(tester).scrollCacheExtent,
          const ScrollCacheExtent.viewport(0),
        );

        await tester.pumpWidget(
          themedHost(
            PageViewLayout.builder(
              itemCount: 2,
              itemBuilder: (context, index) => _page(index),
            ),
          ),
        );
        expect(pageViewOf(tester).allowImplicitScrolling, isFalse);
        expect(
          pageViewOf(tester).scrollCacheExtent,
          const ScrollCacheExtent.viewport(0),
        );
      });

      testWidgets('a value turns implicit scrolling on with one '
          'viewport of cache extent by default, on both constructors', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            PageViewLayout(
              implicitScrolling: ImplicitScrolling(),
              children: [_page(0), _page(1)],
            ),
          ),
        );
        expect(pageViewOf(tester).allowImplicitScrolling, isTrue);
        expect(
          pageViewOf(tester).scrollCacheExtent,
          const ScrollCacheExtent.viewport(1),
        );

        await tester.pumpWidget(
          themedHost(
            PageViewLayout.builder(
              implicitScrolling: ImplicitScrolling(),
              itemCount: 2,
              itemBuilder: (context, index) => _page(index),
            ),
          ),
        );
        expect(pageViewOf(tester).allowImplicitScrolling, isTrue);
        expect(
          pageViewOf(tester).scrollCacheExtent,
          const ScrollCacheExtent.viewport(1),
        );
      });

      testWidgets('the value passes its scroll cache extent to the '
          'page view', (tester) async {
        await tester.pumpWidget(
          themedHost(
            PageViewLayout(
              implicitScrolling: ImplicitScrolling(
                scrollCacheExtent: const ScrollCacheExtent.pixels(120),
              ),
              children: [_page(0), _page(1)],
            ),
          ),
        );

        expect(pageViewOf(tester).allowImplicitScrolling, isTrue);
        expect(
          pageViewOf(tester).scrollCacheExtent,
          const ScrollCacheExtent.pixels(120),
        );
      });

      test('a cache extent of zero or below fails the '
          'assertion with a message that names the extent', () {
        for (final extent in const [
          ScrollCacheExtent.viewport(0),
          ScrollCacheExtent.pixels(0),
          ScrollCacheExtent.viewport(-1),
        ]) {
          expect(
            () => ImplicitScrolling(scrollCacheExtent: extent),
            throwsA(
              isA<AssertionError>().having(
                (error) => error.message,
                'message',
                contains('scrollCacheExtent'),
              ),
            ),
          );
        }
      });
    });
  });

  group('PageViewLayout keys it cannot use', () {
    final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);
    const probe = ValueKey('probe');

    tearDown(() => expect(debugIsPageKeyHeld, isFalse));

    Widget around(
      PageController pages,
      ScrollController outer, {
      required int at,
      Widget? view,
    }) {
      return MaterialApp(
        home: ListViewLayout.builder(
          controller: outer,
          // Keeps the page view built once the list scrolls past it.
          scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
          itemCount: 30,
          itemBuilder: (_, index) => index != at
              ? const SizedBox(height: 100)
              : SizedBox(
                  height: 100,
                  child:
                      view ??
                      PageViewLayout(
                        controller: pages,
                        children: const [
                          SizedBox(key: probe),
                          SizedBox(key: probe),
                          SizedBox(key: probe),
                        ],
                      ),
                ),
        ),
      );
    }

    Future<void> focusPages(WidgetTester tester) async {
      scrollFocusNodeOf(tester.element(find.byKey(probe)))!.requestFocus();
      await tester.pump();
    }

    PageController controller({int initial = 0}) {
      final pages = PageController(initialPage: initial);
      addTearDown(pages.dispose);
      return pages;
    }

    ScrollController scroll() {
      final outer = ScrollController();
      addTearDown(outer.dispose);
      return outer;
    }

    testWidgets('Home on a one-page view is not handled', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 200,
            height: 300,
            child: PageViewLayout(
              focusable: true,
              children: [SizedBox(key: probe)],
            ),
          ),
        ),
      );
      await focusPages(tester);

      expect(await tester.sendKeyEvent(LogicalKeyboardKey.home), isFalse);
    }, variant: macOS);

    testWidgets('Page Down on the last page scrolls the list around the page '
        'view', (tester) async {
      final pages = controller(initial: 2);
      final outer = scroll();
      await tester.pumpWidget(around(pages, outer, at: 0));
      await focusPages(tester);

      await _key(tester, LogicalKeyboardKey.pageDown);

      expect(outer.offset, greaterThan(0));
      expect(pages.page, 2);
    }, variant: macOS);

    for (final (key, last) in [
      (LogicalKeyboardKey.pageDown, 2),
      (LogicalKeyboardKey.pageUp, 0),
    ]) {
      testWidgets(
        '${key.keyLabel} keeps to a page view that still slides to page $last',
        (tester) async {
          final pages = controller(initial: 1);
          final outer = scroll();
          await tester.pumpWidget(around(pages, outer, at: 2));
          outer.jumpTo(100);
          await tester.pumpAndSettle();
          await focusPages(tester);

          await tester.sendKeyEvent(key);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 10));
          expect(await tester.sendKeyEvent(key), isTrue);
          await tester.pumpAndSettle();
          expect(outer.offset, 100);
          expect(pages.page, last);

          await _key(tester, key);
          expect(outer.offset, isNot(100));
          expect(pages.page, last);
        },
        variant: macOS,
      );
    }

    testWidgets('End in a page view of unknown count leaves the list around '
        'it in place', (tester) async {
      final pages = controller();
      final outer = scroll();
      await tester.pumpWidget(
        around(
          pages,
          outer,
          at: 0,
          view: PageViewLayout.builder(
            controller: pages,
            itemBuilder: (_, _) => const SizedBox(key: probe),
          ),
        ),
      );
      await focusPages(tester);

      expect(await tester.sendKeyEvent(LogicalKeyboardKey.end), isTrue);
      await tester.pumpAndSettle();

      expect(outer.offset, 0);
      expect(pages.page, 0);
    }, variant: macOS);

    testWidgets('a held Page Down stops on the last page', (tester) async {
      final pages = controller();
      final outer = scroll();
      await tester.pumpWidget(around(pages, outer, at: 0));
      await focusPages(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      final handled = <bool>[];
      for (var i = 0; i < 5; i++) {
        handled.add(
          await tester.sendKeyRepeatEvent(LogicalKeyboardKey.pageDown),
        );
        await tester.pumpAndSettle();
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.pageDown);

      expect(handled, everyElement(isTrue));
      expect(pages.page, 2);
      expect(outer.offset, 0);
    }, variant: macOS);

    /// A page view of unknown count whose builder knows [length] pages.
    Widget unknownCount(PageController pages, ValueListenable<int> length) {
      return ValueListenableBuilder<int>(
        valueListenable: length,
        builder: (_, count, _) => PageViewLayout.builder(
          controller: pages,
          itemBuilder: (_, index) =>
              index < count ? const SizedBox(key: probe) : null,
        ),
      );
    }

    testWidgets('with an unknown page count, Page Down visits every page, '
        'then leaves the last one for the list around, and pages again once '
        'the pages grow', (tester) async {
      final pages = controller();
      final outer = scroll();
      final length = ValueNotifier(3);
      addTearDown(length.dispose);
      await tester.pumpWidget(
        around(pages, outer, at: 0, view: unknownCount(pages, length)),
      );
      await focusPages(tester);
      for (final page in [1, 2]) {
        await _key(tester, LogicalKeyboardKey.pageDown);
        expect(pages.page, page);
        expect(outer.offset, 0);
      }

      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(pages.page, 2);
      expect(outer.offset, greaterThan(0));

      length.value = 4;
      await tester.pump();
      final passedOn = outer.offset;
      await _key(tester, LogicalKeyboardKey.pageDown);
      expect(pages.page, 3);
      expect(outer.offset, passedOn);
    }, variant: macOS);

    testWidgets('with an unknown page count, Page Up on the first page scrolls '
        'the list around the page view', (tester) async {
      final pages = controller();
      final outer = scroll();
      final length = ValueNotifier(3);
      addTearDown(length.dispose);
      await tester.pumpWidget(
        around(pages, outer, at: 2, view: unknownCount(pages, length)),
      );
      outer.jumpTo(100);
      await tester.pumpAndSettle();
      await focusPages(tester);

      await _key(tester, LogicalKeyboardKey.pageUp);

      expect(outer.offset, lessThan(100));
      expect(pages.page, 0);
    }, variant: macOS);

    testWidgets('with an unknown page count, Page Down keeps to a page view '
        'that still slides to its last page', (tester) async {
      final pages = controller(initial: 1);
      final outer = scroll();
      final length = ValueNotifier(3);
      addTearDown(length.dispose);
      await tester.pumpWidget(
        around(pages, outer, at: 0, view: unknownCount(pages, length)),
      );
      await focusPages(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.pageDown), isTrue);
      await tester.pumpAndSettle();

      expect(pages.page, 2);
      expect(outer.offset, 0);
    }, variant: macOS);

    /// A page view of six pages, each a fraction of its width, that starts at
    /// its first page's edge, so it rests at its end before its last page
    /// number: between two pages at 0.4, on page 4 at 0.5.
    Widget narrowPages(PageController pages, {required int? count}) {
      return PageViewLayout.builder(
        controller: pages,
        padEnds: false,
        itemCount: count,
        itemBuilder: (_, index) =>
            index < 6 ? const SizedBox(key: probe) : null,
      );
    }

    PageController narrow(double fraction) {
      final pages = PageController(viewportFraction: fraction);
      addTearDown(pages.dispose);
      return pages;
    }

    Future<void> focusFirst(WidgetTester tester) async {
      scrollFocusNodeOf(tester.element(find.byKey(probe).first))!
          .requestFocus();
      await tester.pump();
    }

    for (final (name, count, fraction) in [
      ('a known', 6, 0.4),
      ('an unknown', null, 0.5),
    ]) {
      testWidgets('with $name page count, Page Down leaves a view that '
          'rests at its end short of its last page number', (tester) async {
        final pages = narrow(fraction);
        final outer = scroll();
        await tester.pumpWidget(
          around(pages, outer, at: 0, view: narrowPages(pages, count: count)),
        );
        await focusFirst(tester);

        for (var press = 0; press < 8 && outer.offset == 0; press++) {
          await _key(tester, LogicalKeyboardKey.pageDown);
        }

        expect(outer.offset, greaterThan(0));
        expect(pages.page!.round(), 4);
      }, variant: macOS);

      testWidgets('with $name page count, Page Down keeps to a view that '
          'still slides to that end', (tester) async {
        final pages = narrow(fraction);
        final outer = scroll();
        await tester.pumpWidget(
          around(pages, outer, at: 0, view: narrowPages(pages, count: count)),
        );
        await focusFirst(tester);
        for (var press = 0; press < 3; press++) {
          await _key(tester, LogicalKeyboardKey.pageDown);
        }

        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 10));
        expect(await tester.sendKeyEvent(LogicalKeyboardKey.pageDown), isTrue);
        await tester.pumpAndSettle();

        expect(outer.offset, 0);
        // Both views end where the fourth page number rounds to.
        expect(pages.page!.round(), 4);
      }, variant: macOS);
    }

    testWidgets('with an unknown page count, a builder that reads its page '
        "view's scrollable is asked as during layout", (tester) async {
      final pages = controller();
      final outer = scroll();
      await tester.pumpWidget(
        around(
          pages,
          outer,
          at: 0,
          view: PageViewLayout.builder(
            controller: pages,
            itemBuilder: (context, index) {
              // The page view's own direction, not the list's around it.
              final own = Scrollable.of(context).axisDirection;
              return own == AxisDirection.right && index >= 3
                  ? null
                  : const SizedBox(key: probe);
            },
          ),
        ),
      );
      await focusPages(tester);

      for (var press = 0; press < 3; press++) {
        await _key(tester, LogicalKeyboardKey.pageDown);
      }

      expect(pages.page, 2);
      expect(outer.offset, greaterThan(0));
    }, variant: macOS);

    for (final (padEnds, count, fraction) in <(bool, int?, double)>[
      for (final padEnds in [true, false])
        for (final fraction in [0.2, 0.25, 1 / 3, 0.5, 0.8, 1.0])
          if (padEnds || fraction != 0.8) (padEnds, null, fraction),
      // With an unknown count a plain PageView never comes to rest here.
      (false, 6, 0.8),
    ]) {
      testWidgets('with ${count == null ? 'an unknown' : 'a known'} page '
          'count, padEnds $padEnds and pages ${fraction.toStringAsFixed(2)} '
          'of the view, Page Down and Page Up show every page before the list '
          'around moves', (tester) async {
        final pages = narrow(fraction);
        final outer = scroll();
        await tester.pumpWidget(
          around(
            pages,
            outer,
            at: 0,
            view: PageViewLayout.builder(
              controller: pages,
              padEnds: padEnds,
              itemCount: count,
              itemBuilder: (_, index) =>
                  index < 6 ? const SizedBox(key: probe) : null,
            ),
          ),
        );
        await focusFirst(tester);
        Future<void> press(LogicalKeyboardKey key) async {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 10),
          );
        }

        // The page number the view rests on at its end.
        final last = padEnds ? 5.0 : 6 - 1 / fraction;
        final steps = (last - precisionErrorTolerance).ceil();
        for (var step = 1; step <= steps; step++) {
          await press(LogicalKeyboardKey.pageDown);
          expect(
            pages.page,
            closeTo(math.min(step, last), precisionErrorTolerance),
          );
          expect(outer.offset, 0);
        }
        await press(LogicalKeyboardKey.pageDown);
        final passedOn = outer.offset;
        expect(passedOn, greaterThan(0));

        for (var step = steps - 1; step >= 0; step--) {
          await press(LogicalKeyboardKey.pageUp);
          expect(pages.page, closeTo(step, precisionErrorTolerance));
          expect(outer.offset, passedOn);
        }
        await press(LogicalKeyboardKey.pageUp);
        expect(outer.offset, lessThan(passedOn));
      }, variant: macOS);
    }
  });
}
