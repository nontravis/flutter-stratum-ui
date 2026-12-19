import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../fakes/fake_stratum_theme.dart';
import 'reorderable_test_helpers.dart';

const _blue = Color(0xFF0000FF);

/// A pointer id for a raw [TestPointer] that no other gesture of the run
/// takes: every gesture takes its id from one counter that runs across the
/// tests, so a fixed id meets a test's own gesture once a run brings the
/// counter to it. Creating a gesture that never goes down takes this id.
Future<int> _nextPointerId(WidgetTester tester) async {
  final pointer = tester.nextPointer;
  await tester.createGesture();
  return pointer;
}

/// Dispatches [event] as the test's own pointer source, with no frame.
void _sendPointer(WidgetTester tester, PointerEvent event) {
  tester.binding.handlePointerEventForSource(
    event,
    source: TestBindingEventSource.test,
  );
}

void main() {
  void pointerTests() {
    testWidgets('every item finds one and the same list through '
        'SliverReorderableList.maybeOf, as an app drag handle does', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 3)));

      final lists = {
        for (final id in const [0, 1, 2])
          SliverReorderableList.maybeOf(
            tester.element(find.byKey(ValueKey(id))),
          ),
      };
      expect(lists, hasLength(1));
      expect(lists.single, isNotNull);
    });

    testWidgets('a drag on a handle reorders', (tester) async {
      await tester.pumpWidget(
        app(const Harness(count: 5, handles: true, longPressDrag: false)),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('handle 0'))),
      );
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, [(0, 3)]);
      expect(harnessOf(tester).ids, [1, 2, 3, 0, 4]);
    });

    testWidgets('a long press on the empty part of an item lifts it, though '
        'its content takes hits only on a small label', (tester) async {
      final starts = <int>[];
      await tester.pumpWidget(
        app(
          ReorderableListViewLayout.builder(
            itemCount: 3,
            itemExtent: 48,
            onReorderItem: (from, to) {},
            onReorderStart: starts.add,
            itemBuilder: (context, index) => Padding(
              key: ValueKey(index),
              padding: const EdgeInsets.symmetric(horizontal: 60),
              child: Text('label $index'),
            ),
          ),
        ),
      );

      final slot = tester.getTopLeft(find.byKey(const ValueKey(1)));
      final gesture = await tester.startGesture(slot + const Offset(10, 24));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(starts, [1]);
    });

    testWidgets('longPressDrag: false builds no delayed listener', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(const Harness(count: 3, longPressDrag: false)),
      );

      expect(find.byType(ReorderableDelayedDragStartListener), findsNothing);
    });

    testWidgets(
      "dragStyle reaches the lifted item and animates over the theme's "
      'fast level',
      (tester) async {
        const dragStyle = WidgetStyle(backgroundColor: red);
        await tester.pumpWidget(
          app(const Harness(count: 5, dragStyle: dragStyle)),
        );

        final gesture = await tester.startGesture(
          tester.getCenter(find.text('0')),
        );
        await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
        await gesture.moveBy(const Offset(0, 30));
        await tester.pump();
        await tester.pump();

        final lifted = tester.widget<AnimatedStyledBox>(
          find.byType(AnimatedStyledBox),
        );
        expect(lifted.style!.backgroundColor, red);
        expect(
          lifted.style!.animationStyle?.duration,
          const Duration(milliseconds: 100),
        );
        await tester.pump(const Duration(milliseconds: 50));
        final fill = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(AnimatedStyledBox),
            matching: find.byType(DecoratedBox),
          ),
        );
        final color = (fill.decoration as StyleDecoration).color!;
        expect(color.a, greaterThan(0));
        expect(color.a, lessThan(1));

        await gesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets('a dragStyle with a desktop override lifts with no '
        'assert and shows the override on desktop', (tester) async {
      tester.view
        ..physicalSize = const Size(1300, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final dragStyle = const WidgetStyle(backgroundColor: red)
          .at(desktop: const WidgetStyle(backgroundColor: _blue));
      await tester.pumpWidget(app(Harness(count: 5, dragStyle: dragStyle)));

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await tester.pump();

      final lifted = tester.widget<AnimatedStyledBox>(
        find.byType(AnimatedStyledBox),
      );
      expect(lifted.style!.backgroundColor, _blue);
      expect(lifted.style!.hasWindowOverrides, isFalse);

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets("the lift takes the theme's fast level", (tester) async {
      const dragStyle = WidgetStyle(backgroundColor: red);
      await tester.pumpWidget(
        app(
          const Harness(count: 5, dragStyle: dragStyle),
          theme: motionTheme(),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await tester.pump();

      expect(
        tester
            .widget<AnimatedStyledBox>(find.byType(AnimatedStyledBox))
            .style!
            .animationStyle
            ?.duration,
        const Duration(milliseconds: 77),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('reduced motion: under reduced motion the lift still fades '
        "over the theme's duration", (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      const dragStyle = WidgetStyle(backgroundColor: red);
      await tester.pumpWidget(
        app(
          const Harness(count: 5, dragStyle: dragStyle),
          theme: motionTheme(),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 38));

      final fill = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(AnimatedStyledBox),
          matching: find.byType(DecoratedBox),
        ),
      );
      final color = (fill.decoration as StyleDecoration).color!;
      expect(color.a, greaterThan(0));
      expect(color.a, lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets("dragStyle's own animationStyle times the lift", (
      tester,
    ) async {
      const dragStyle = WidgetStyle(
        backgroundColor: red,
        animationStyle: AnimationStyle(duration: Duration(milliseconds: 300)),
      );
      await tester.pumpWidget(
        app(const Harness(count: 5, dragStyle: dragStyle)),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      await tester.pump();

      final lifted = tester.widget<AnimatedStyledBox>(
        find.byType(AnimatedStyledBox),
      );
      expect(
        lifted.style!.animationStyle?.duration,
        const Duration(milliseconds: 300),
      );
      // Past the fast level's 100 ms default, the 300 ms lift is still
      // under way.
      await tester.pump(const Duration(milliseconds: 150));
      final fill = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(AnimatedStyledBox),
          matching: find.byType(DecoratedBox),
        ),
      );
      final color = (fill.decoration as StyleDecoration).color!;
      expect(color.a, greaterThan(0));
      expect(color.a, lessThan(1));

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('without dragStyle the lifted item is built as is', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 5)));

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();

      expect(find.byType(AnimatedStyledBox), findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a dragged item keeps its State through the drop', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 5)));
      final state = itemState(tester, 0)..expanded = true;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, [(0, 3)]);
      expect(harnessOf(tester).ids, [1, 2, 3, 0, 4]);
      expect(identical(itemState(tester, 0), state), isTrue);
      expect(state.expanded, isTrue);
    });

    testWidgets('a count change with no call during a drag ends the drag, '
        'the dragged item back in its slot with its State', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5)));
      final state = itemState(tester, 0)..expanded = true;
      final top = tester.getTopLeft(find.byKey(const ValueKey(0))).dy;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      // The dragged item stays in the data, so the frame that ends the
      // drag builds its key again while the lifted copy still holds it.
      harnessOf(tester).insertData(1, 9);
      await tester.pump();
      // The lifted copy still shows; the slot keeps the gap, not a copy.
      expect(find.text('0'), findsOneWidget);
      expect(harnessOf(tester).ends, [0]);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).starts, [0]);
      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ids, [0, 9, 1, 2, 3, 4]);
      expect(tester.getTopLeft(find.byKey(const ValueKey(0))).dy, top);
      expect(identical(itemState(tester, 0), state), isTrue);
      expect(state.expanded, isTrue);
    });

    testWidgets('under a caller transition that pads '
        'each item, the drag gap takes the slot the lifted item fills, and the '
        'drop settles its image where the item lands', (tester) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            handles: true,
            itemTransitionBuilder: (context, animation, child) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: child,
            ),
          ),
        ),
      );
      // Each slot is 60 px: the item's 40 px and the caller's padding.
      expect(offsetBetween(tester, 0, 1), 60);
      final rest = topOf(tester, 1);
      final gesture = await grabHandle(tester, 0);
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 500));

      expect(topOf(tester, 1), rest - 60);

      await gesture.up();
      await tester.pump();
      // The settle's last frame, over the theme's 200 ms normal level.
      await tester.pump(const Duration(milliseconds: 199));
      final image = tester.getTopLeft(find.byType(RawImage)).dy;
      await tester.pumpAndSettle();
      expect(
        image,
        moreOrLessEquals(tester.getTopLeft(find.text('0')).dy, epsilon: 1),
      );
      expect(tester.takeException(), isNull);
    });
  }

  void pointerOnceTests() {
    // Item 3 of the view, lifted by its center and held 10 px inside the
    // bottom edge at 0 px, or the top edge after a scroll to 800 px.
    final viewportEdges = ValueVariant<String>({'bottom edge', 'top edge'});
    testWidgets('a drag held near a viewport edge scrolls the list '
        'toward that edge, farther under a larger autoScrollerVelocityScalar', (
      tester,
    ) async {
      final bottom = viewportEdges.currentValue == 'bottom edge';
      final start = bottom ? 0.0 : 800.0;

      // Pumps a fresh list at [start], holds the drag for 500 ms, and
      // returns how far the list scrolled toward the edge.
      Future<double> scrolledToward(double? scalar) async {
        final ids = [for (var i = 0; i < 50; i++) i];
        await tester.pumpWidget(
          app(
            StatefulBuilder(
              builder: (context, setState) => ReorderableListViewLayout.builder(
                key: ValueKey(scalar),
                itemCount: ids.length,
                autoScrollerVelocityScalar: scalar,
                onReorderItem: (from, to) =>
                    setState(() => ids.insert(to, ids.removeAt(from))),
                itemBuilder: (context, index) => Item(
                  key: ValueKey(ids[index]),
                  id: ids[index],
                  index: index,
                ),
              ),
            ),
          ),
        );
        final position =
            tester.state<ScrollableState>(find.byType(Scrollable)).position
              ..jumpTo(start);
        await tester.pump();
        final view = tester.getRect(find.byType(Scrollable));
        final from = tester.getCenter(find.byKey(ValueKey(start ~/ 40 + 3)));
        final gesture = await tester.startGesture(from);
        await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
        // The lifted item, 40 px tall, passes the edge by 10 px.
        await gesture.moveTo(
          Offset(from.dx, bottom ? view.bottom - 10 : view.top + 10),
        );
        for (var i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }
        final scrolled = bottom
            ? position.pixels - start
            : start - position.pixels;
        await gesture.up();
        await tester.pumpAndSettle();
        return scrolled;
      }

      // Flutter's default scalar, 50, then twice it.
      final base = await scrolledToward(null);
      final doubled = await scrolledToward(100);
      expect(base, greaterThan(0));
      expect(doubled, greaterThan(base));
    }, variant: viewportEdges);
  }

  group('ReorderableListViewLayout pointer', () {
    pointerTests();
    pointerOnceTests();
  });

  void dragEndsTests() {
    testWidgets('a second pointer that takes a long-press drag over '
        'ends it with one onReorderEnd, in the microtask after its down', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      final gesture = await liftItem(tester, 2);
      final harness = harnessOf(tester);
      final second = TestPointer(await _nextPointerId(tester));

      _sendPointer(tester, second.down(tester.getCenter(find.text('5'))));
      expect(harness.ends, isEmpty);
      await tester.idle();
      expect(harness.ends, [2]);
      _sendPointer(tester, second.up());
      await tester.pump();
      harness.insert(0, 100);
      expect(harness.ends, [2]);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [2]);
      expect(harness.moves, isEmpty);
      expect(harness.starts, [2]);
    });

    testWidgets('a second long press that starts a second drag ends '
        'the first drag before the second one starts', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final gesture = await liftItem(tester, 2);
      final harness = harnessOf(tester);

      final second = await liftItem(tester, 5, by: 50);
      await tester.pump();
      await second.up();
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.starts, [2, 5]);
      expect(harness.events.first, 'start 2');
      expect(harness.events[1], 'end 2');
      expect(harness.events[2], 'start 5');
      expect(harness.events.where((event) => event.startsWith('end')), [
        'end 2',
        isA<String>(),
      ]);
    });

    testWidgets('a pointer cancel ends the drag with one onReorderEnd, '
        'and a later insertItem reports none', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      final gesture = await liftItem(tester, 2);
      final harness = harnessOf(tester);

      await gesture.cancel();
      await tester.pump();
      expect(harness.ends, [2]);
      harness.insert(0, 100);
      expect(harness.ends, [2]);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [2]);
      expect(harness.starts, [2]);
    });

    testWidgets('a pointer cancel reports onReorderEnd in a microtask '
        'after the cancel, not inside its dispatch', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final harness = harnessOf(tester);
      final first = TestPointer(8);
      _sendPointer(tester, first.down(tester.getCenter(find.text('2'))));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      _sendPointer(tester, first.move(first.location! + const Offset(0, 10)));
      await tester.pump();
      expect(harness.starts, [2]);

      _sendPointer(tester, first.cancel());
      expect(harness.ends, isEmpty);
      await tester.idle();
      expect(harness.ends, [2]);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [2]);
    });

    testWidgets('a drop reports onReorderEnd once, at the pointer up, '
        "with the index Flutter's list gives the drop", (tester) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final gesture = await liftItem(tester, 2, by: 100);
      final harness = harnessOf(tester);

      await gesture.up();
      expect(harness.ends, [4]);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [4]);
      expect(harness.moves, [(2, 3)]);
    });

    testWidgets('disposing the list during a drag reports no '
        'onReorderEnd', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final gesture = await liftItem(tester, 2);
      final harness = harnessOf(tester);

      await tester.pumpWidget(app(const SizedBox()));
      await tester.idle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.starts, [2]);
      expect(harness.ends, isEmpty);
    });

    testWidgets('a second pointer on a handle takes the handle drag '
        'over and ends it with one onReorderEnd, in the microtask after its '
        'down', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 20,
            handles: true,
            longPressDrag: false,
            itemsController: controller,
          ),
        ),
      );
      final gesture = await grabHandle(tester, 2);
      final harness = harnessOf(tester);
      expect(harness.starts, [2]);
      final second = TestPointer(await _nextPointerId(tester));

      _sendPointer(
        tester,
        second.down(tester.getCenter(find.byKey(const ValueKey('handle 5')))),
      );
      expect(harness.ends, isEmpty);
      await tester.idle();
      expect(harness.ends, [2]);
      _sendPointer(tester, second.up());
      await tester.pump();
      harness.insert(0, 100);
      expect(harness.ends, [2]);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [2]);
    });

    final firstReleases = ValueVariant<String>({'up', 'cancel'});
    testWidgets('with long-press dragging too, a second pointer on a '
        'handle takes the first one over, and releasing the first pointer '
        'afterward raises no exception, with one onReorderEnd', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 20, handles: true)));
      final gesture = await grabHandle(tester, 2);
      final harness = harnessOf(tester);
      expect(harness.starts, [2]);
      final second = TestPointer(await _nextPointerId(tester));

      _sendPointer(
        tester,
        second.down(tester.getCenter(find.byKey(const ValueKey('handle 5')))),
      );
      expect(harness.ends, isEmpty);
      await tester.idle();
      expect(harness.ends, [2]);

      if (firstReleases.currentValue == 'up') {
        await gesture.up();
      } else {
        await gesture.cancel();
      }
      _sendPointer(tester, second.up());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [2]);
    }, variant: firstReleases);

    testWidgets('a second handle drag ends the first one before it '
        'starts', (tester) async {
      await tester.pumpWidget(
        app(const Harness(count: 20, handles: true, longPressDrag: false)),
      );
      final gesture = await grabHandle(tester, 2);
      final harness = harnessOf(tester);

      final second = await grabHandle(tester, 5);
      await second.up();
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.starts, [2, 5]);
      expect(harness.events.take(3), ['start 2', 'end 2', 'start 5']);
      expect(harness.ends, hasLength(2));
    });

    testWidgets('a pointer cancel on a handle drag ends it with one '
        'onReorderEnd', (tester) async {
      await tester.pumpWidget(
        app(const Harness(count: 20, handles: true, longPressDrag: false)),
      );
      final gesture = await grabHandle(tester, 2);

      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ends, [2]);
    });

    testWidgets('an app that calls removeItem from the onReorderEnd of '
        "a second pointer's takeover fails no assert", (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      final gesture = await liftItem(tester, 2);
      final harness = harnessOf(tester);
      harness.onEnd = (_) => harness.remove(0);
      final second = TestPointer(await _nextPointerId(tester));

      _sendPointer(tester, second.down(tester.getCenter(find.text('5'))));
      await tester.idle();
      _sendPointer(tester, second.up());
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [2]);
      expect(harness.ids.take(3), [1, 2, 3]);
    });

    testWidgets('an app that calls removeItem from the onReorderEnd of '
        'a pointer cancel fails no assert', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      final gesture = await liftItem(tester, 2);
      final harness = harnessOf(tester);
      harness.onEnd = (_) => harness.remove(0);

      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [2]);
      expect(harness.ids.take(3), [1, 2, 3]);
    });

    // How a drop's settle ends inside its own pointer-up: a theme whose
    // normal level takes no time, or a release before the lift's proxy
    // ticked past 0, which leaves no settle to run.
    final quickDrops = ValueVariant<String>({
      'zero settle duration',
      'release before the second tick',
    });
    testWidgets('a drop whose settle ends inside its pointer-up '
        'reports onReorderEnd before onReorderItem, and the next drag still '
        'ends with its own onReorderEnd', (tester) async {
      final zero = quickDrops.currentValue == 'zero settle duration';
      await tester.pumpWidget(
        app(
          const Harness(count: 5, handles: true, longPressDrag: false),
          theme: zero ? normalTheme(Duration.zero) : null,
        ),
      );
      final harness = harnessOf(tester);
      harness.onMove = (from, to) => harness.events.add('move $from $to');
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('handle 0'))),
      );
      if (zero) await tester.pump();
      await gesture.moveBy(const Offset(0, 230));
      if (zero) await tester.pump();
      await gesture.up();

      expect(harness.events, ['start 0', 'end 5', 'move 0 4']);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(harness.ids, [1, 2, 3, 4, 0]);

      // A key during the next drag ends it as a call ends it: the drop
      // left nothing that reads as a settle.
      await focusItem(tester, 2);
      final next = await grabHandle(tester, 3);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
      await next.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.events.skip(3), ['start 2', 'end 2', 'move 1 2']);
    }, variant: quickDrops);

    testWidgets('under a zero settle duration a drag reflows its '
        'neighbors at once and reports no error', (tester) async {
      await tester.pumpWidget(
        app(const Harness(count: 5), theme: normalTheme(Duration.zero)),
      );
      final gesture = await liftItem(tester, 0);
      await dragPastNeighbor(tester, gesture);

      expect(tester.takeException(), isNull);
      expect(topOf(tester, 1), 0);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).moves, [(0, 1)]);
    });

    testWidgets('a mouse drag whose down and slop land before '
        'the next frame, while a drop settles, completes the drop and lifts '
        'the new item', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5, handles: true)));
      final harness = harnessOf(tester);
      final first = await grabHandle(tester, 0);
      await dragPastNeighbor(tester, first);
      await tester.pumpAndSettle();
      await first.up();
      await tester.pump();
      expect(harness.moves, isEmpty);
      expect(harness.ends, hasLength(1));

      // No frame runs between the down, which completes the drop, and
      // the move past the mouse's 1 px slop.
      final second = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('handle 3'))),
        kind: PointerDeviceKind.mouse,
      );
      await second.moveBy(const Offset(0, 20));

      expect(harness.moves, [(0, 1)]);
      expect(harness.starts, [0, 3]);
      expect(harness.ends, hasLength(1));
      await tester.pump();
      expect(harness.ends, hasLength(1));
      await second.up();
      await tester.pumpAndSettle();
      expect(harness.ends, hasLength(2));
      expect(tester.takeException(), isNull);
    });
  }

  group('ReorderableListViewLayout drag ends', dragEndsTests);

  void sameCountDragTests() {
    testWidgets('a same-count change that moves the dragged item to a '
        'built slot cancels the drag after the frame, with one onReorderEnd '
        'at its start index, no onReorderItem, and its State kept', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final gesture = await liftItem(tester, 3);
      final harness = harnessOf(tester);
      final state = itemState(tester, 3);

      harness.moveData(3, 7);
      expect(harness.ends, isEmpty);
      await tester.pump();
      expect(harness.ends, [3]);
      await tester.pump();
      expect(itemState(tester, 3), same(state));
      expect(state.widget.index, 7);
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [3]);
      expect(harness.moves, isEmpty);
      expect(harness.ids.take(8), [0, 1, 2, 4, 5, 6, 7, 3]);
    });

    testWidgets('a same-count change that moves the unfocused dragged '
        'item to a slot the frame does not build cancels the drag with no '
        'error, and the item loses its State, never kept alive', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 400)));
      final gesture = await liftItem(tester, 3);
      final harness = harnessOf(tester);
      final state = itemState(tester, 3);

      harness.moveData(3, 300);
      await tester.pump();
      expect(harness.ends, [3]);
      await tester.pump();
      expect(state.mounted, isFalse);
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [3]);
      expect(harness.moves, isEmpty);
      expect(harness.ids[300], 3);
    });

    testWidgets('a same-count change that moves a dropped item while it '
        'settles ends the drop with no onReorderItem and no second '
        'onReorderEnd, and the item keeps its State', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('3')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 100));
      // The lift and the drop's settle each run over the theme's 200 ms
      // normal level.
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pump();
      final harness = harnessOf(tester);
      final ends = [...harness.ends];
      expect(ends, hasLength(1));
      final moves = [...harness.moves];
      await tester.pump(const Duration(milliseconds: 100));
      final state = itemState(tester, 3);
      final at = harness.ids.indexOf(3);

      harness.moveData(at, 7);
      await tester.pump();
      await tester.pump();
      expect(itemState(tester, 3), same(state));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, ends);
      expect(harness.moves, moves);
      expect(harness.ids[7], 3);
    });

    testWidgets("a same-count change that replaces the dragged item's "
        'key cancels the drag after the frame, and the item leaves', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final gesture = await liftItem(tester, 3);
      final harness = harnessOf(tester);
      final state = itemState(tester, 3);

      harness.replaceData(3, 99);
      await tester.pump();
      expect(harness.ends, [3]);
      await tester.pump();
      expect(state.mounted, isFalse);
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [3]);
      expect(harness.moves, isEmpty);
      expect(harness.ids.take(5), [0, 1, 2, 99, 4]);
    });

    testWidgets('a same-count change that moves only other items keeps '
        'the drag', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final gesture = await liftItem(tester, 3);
      final harness = harnessOf(tester)..moveData(5, 6);
      await tester.pump();
      await tester.pump();
      expect(harness.ends, isEmpty);
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, hasLength(1));
      expect(harness.moves, hasLength(1));
      expect(harness.ids[harness.moves.single.$2], 3);
    });

    testWidgets('the dragged-key check costs one itemBuilder call per '
        'build while an item is lifted, and none on an idle frame', (
      tester,
    ) async {
      var builds = 0;
      await tester.pumpWidget(
        app(Harness(count: 20, onItemBuild: (_) => builds += 1)),
      );
      final gesture = await liftItem(tester, 3);

      builds = 0;
      await tester.pump(const Duration(milliseconds: 16));
      expect(builds, 0);
      await gesture.moveBy(const Offset(0, 5));
      await tester.pump();
      final update = builds;
      builds = 0;
      harnessOf(tester).moveData(15, 16);
      await tester.pump();
      expect(builds - update, 1);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }

  group(
    'ReorderableListViewLayout same-count change during a drag',
    sameCountDragTests,
  );

  group('ReorderableListViewLayout given findChildIndexCallback', () {
    setUp(() => harnessesUseAppIndex = true);
    tearDown(() => harnessesUseAppIndex = false);
    group('pointer', pointerTests);
    group('drag ends', dragEndsTests);
    group('same-count change during a drag', sameCountDragTests);
  });

  group('ReorderableListViewLayout far moves, drops, and focus by input', () {
    testWidgets('an insert the app defers from a '
        "drop's onReorderItem grows in as a call from outside does", (
      tester,
    ) async {
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );
      final harness = harnessOf(tester)
        ..onMove = (_, _) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => harnessOf(tester).insert(0, 9),
        );
      final gesture = await liftItem(tester, 0);
      await dragPastNeighbor(tester, gesture);
      await gesture.up();
      var frames = 0;
      while (harness.moves.isEmpty && frames < 100) {
        await tester.pump(const Duration(milliseconds: 16));
        frames += 1;
      }
      expect(harness.moves, [(0, 1)]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(enteringOpacity(tester, 9), allOf(greaterThan(0), lessThan(1)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(harness.ids, [9, 1, 0, 2, 3, 4]);
    });

    testWidgets('a drop past an item a call grows in '
        'shows the dropped item again once that grow-in ends', (tester) async {
      await tester.pumpWidget(
        app(
          Harness(count: 20, itemsController: ReorderableItemsController()),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );
      final harness = harnessOf(tester)..insert(0, 900);
      await tester.pump();

      final gesture = await liftItem(tester, 5);
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.moves, hasLength(1));
      expect(harness.ids.indexOf(5), greaterThan(6));
      expect(itemInView(tester, 5), isTrue);
    });

    testWidgets('disposing the list while a drop settles reports no '
        'second onReorderEnd and leaves no ticker running', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5)));
      final harness = harnessOf(tester);
      final gesture = await liftItem(tester, 0);
      await dragPastNeighbor(tester, gesture);
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 50));
      expect(harness.ends, hasLength(1));

      await tester.pumpWidget(app(const SizedBox()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, hasLength(1));
    });

    testWidgets('a drop whose onReorderItem the app '
        "does not apply leaves the list showing the app's data", (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 5)));
      final harness = harnessOf(tester)
        ..onMove = (from, to) {
          final ids = harnessOf(tester).ids;
          ids.insert(from, ids.removeAt(to));
        };
      final gesture = await liftItem(tester, 0);
      await dragPastNeighbor(tester, gesture);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.moves, [(0, 1)]);
      expect(harness.ids, [0, 1, 2, 3, 4]);
      expect(offsetBetween(tester, 0, 1), 40);
    });

    final stops = ValueVariant<String>({'back inside', 'drag ends'});
    testWidgets('the edge scroll steps at most 20 px '
        'a step and stops when <the item is back inside, the drag ends>', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 1000, handles: true)));
      final position = positionOf(tester);
      final view = tester.getRect(find.byType(Scrollable));
      final gesture = await grabHandle(tester, 3);

      await gesture.moveTo(Offset(view.center.dx, view.bottom - 5));
      final start = position.pixels;
      var last = start;
      var step = 0.0;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        step = math.max(step, position.pixels - last);
        last = position.pixels;
      }
      expect(position.pixels, greaterThan(start));
      expect(step, lessThanOrEqualTo(20));

      if (stops.currentValue == 'back inside') {
        await gesture.moveTo(view.center);
      } else {
        await gesture.up();
      }
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final stopped = position.pixels;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.pixels, stopped);
      if (stops.currentValue == 'back inside') await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, variant: stops);

    testWidgets('under reduced motion the edge scroll keeps its '
        'steps', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(app(const Harness(count: 1000, handles: true)));
      final position = positionOf(tester);
      final view = tester.getRect(find.byType(Scrollable));
      final gesture = await grabHandle(tester, 3);

      await gesture.moveTo(Offset(view.center.dx, view.bottom - 5));
      final start = position.pixels;
      var last = start;
      var step = 0.0;
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        step = math.max(step, position.pixels - last);
        last = position.pixels;
      }
      final half = position.pixels;
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        step = math.max(step, position.pixels - last);
        last = position.pixels;
      }

      expect(half, greaterThan(start));
      expect(position.pixels, greaterThan(half));
      expect(step, lessThanOrEqualTo(20));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the edge scroll does not scroll '
        "against the app's hold", (tester) async {
      await tester.pumpWidget(app(const Harness(count: 1000, handles: true)));
      var springs = 0;
      pinScroll(tester, 0, onSpringBack: () => springs += 1);
      final view = tester.getRect(find.byType(Scrollable));
      final gesture = await grabHandle(tester, 3);

      await gesture.moveTo(Offset(view.center.dx, view.bottom - 5));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(springs, lessThanOrEqualTo(1));
      expect(positionOf(tester).pixels, 0);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the edge scroll keeps stepping through a continuous '
        'drag near the edge, with no app hold on the scroll', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 1000, handles: true)));
      final view = tester.getRect(find.byType(Scrollable));
      final gesture = await grabHandle(tester, 3);
      await gesture.moveTo(Offset(view.center.dx, view.bottom - 5));
      // A short time slice, then a pointer move, repeated: each slice
      // lets the running step's own animateTo tick forward some, so the
      // move that follows re-stamps mid-step, as a continuously moving
      // finger does, were the stamp not guarded to a new step alone
      for (var i = 0; i < 150; i++) {
        await tester.pump(const Duration(milliseconds: 2));
        await gesture.moveTo(Offset(view.center.dx, view.bottom - 5 + i * 0.1));
      }

      expect(positionOf(tester).pixels, greaterThan(100));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a drop of a lifted item the edge scroll carried past the '
        'built range reports its move and one end, with no exception', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 200, handles: true)));
      final harness = harnessOf(tester);
      final view = tester.getRect(find.byType(Scrollable));
      final gesture = await grabHandle(tester, 2);
      await gesture.moveTo(Offset(view.center.dx, view.bottom - 2));
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      // Item 2 ends at 120 and the cache adds 250: past 370 it is unbuilt.
      expect(positionOf(tester).pixels, greaterThan(370));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The lifted item is no longer built where it drops, yet the drop
      // still reports its one move and its one end.
      expect(harness.moves, hasLength(1));
      expect(harness.ends, hasLength(1));
    });

    testWidgets('an item taller than the viewport scrolls nothing '
        'while it covers the list, and scrolls the list once its top edge '
        'shows inside it', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5, heights: {1: 1000})));
      final position = positionOf(tester)..jumpTo(100);
      await tester.pump();

      // Item 1 runs from 90 to 1090 on screen, past both ends of the list
      // at 150 to 450; the press lands inside both.
      final gesture = await tester.startGesture(
        tester.getTopLeft(find.text('1')) + const Offset(20, 70),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 10));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.pixels, 100);

      await gesture.moveBy(const Offset(0, 60));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.pixels, greaterThan(100));
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets("an app scroll that starts while the lift's "
        "own edge auto-scroll still steps counts as the lift's own", (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 1000, handles: true)));
      final position = positionOf(tester);
      final view = tester.getRect(find.byType(Scrollable));
      await focusItem(tester, 3);
      final gesture = await grabHandle(tester, 3);
      await gesture.moveTo(Offset(view.center.dx, view.bottom - 5));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      // The lift's own window: the pointer is up, and the lift's own edge
      // auto-scroll still steps through the drop's settle.
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 16));
      final stepping = position.pixels;
      await tester.pump(const Duration(milliseconds: 16));
      expect(position.pixels, greaterThan(stepping));

      // The app starts its own scroll there: nothing
      // tells it from the edge step, so it counts as the lift's, and the
      // drop still reveals the dropped item over it. Had the list told
      // the two apart, the app's scroll would win over the drop's reveal
      // and the item would stay off screen.
      position.jumpTo(position.pixels + 5000);
      final afterJump = position.pixels;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(position.pixels, lessThan(afterJump));
      expect(builtInView(tester, 3), isTrue);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 3');
    });

    testWidgets('a lifted item keeps its screen-reader '
        'node in the list, at its slot, for the whole drag', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Harness(count: 5)));
      final scroll = find.semantics
          .byFlag(SemanticsFlag.hasImplicitScrolling)
          .evaluate()
          .single;
      final slot = tester.getRect(find.byKey(const ValueKey(1)));

      final gesture = await liftItem(tester, 1, by: 30);
      await tester.pump();

      final node = tester.getSemantics(find.byKey(const ValueKey(1)));
      var inList = false;
      for (var up = node.parent; up != null; up = up.parent) {
        if (identical(up, scroll)) inList = true;
      }
      expect(inList, isTrue);
      expect(tester.getRect(find.byKey(const ValueKey(1))), slot);
      await gesture.up();
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('an item holding a text field drags with no '
        'Material of its own, as a still image under the pointer', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            handles: true,
            boundaryAt: 1,
            boundary: (child) => Row(
              children: [
                child,
                const SizedBox(width: 100, height: 40, child: TextField()),
              ],
            ),
          ),
        ),
      );

      final gesture = await grabHandle(tester, 1);
      final image = tester.widget<RawImage>(find.byType(RawImage)).image;
      for (var i = 0; i < 3; i++) {
        await gesture.moveBy(const Offset(0, 5));
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(tester.takeException(), isNull);
      expect(tester.widget<RawImage>(find.byType(RawImage)).image, same(image));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    final liftEnds = ValueVariant<String>({'drop', 'cancel'});
    testWidgets('after a <drop, cancel> the lifted item paints in its '
        'slot again and lifts again', (tester) async {
      final painted = <int>[];
      await tester.pumpWidget(app(Harness(count: 5, paintLog: painted)));

      var gesture = await liftItem(tester, 1);
      if (liftEnds.currentValue == 'drop') {
        await gesture.up();
      } else {
        await gesture.cancel();
      }
      await tester.pumpAndSettle();
      painted.clear();
      tester.renderObject(find.byKey(const ValueKey(1))).markNeedsPaint();
      await tester.pump();

      expect(find.byType(RawImage), findsNothing);
      expect(painted, contains(1));
      gesture = await liftItem(tester, 1);
      expect(find.byType(RawImage), findsOne);
      expect(harnessOf(tester).starts, hasLength(2));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, variant: liftEnds);

    final placements = ValueVariant<String>({'offset page', 'horizontal RTL'});
    testWidgets('the image under the pointer sits where the item sat, '
        'plus the drag, in a list <offset in the page, horizontal under RTL>', (
      tester,
    ) async {
      final horizontal = placements.currentValue == 'horizontal RTL';
      await tester.pumpWidget(
        app(
          horizontal
              ? const Harness(count: 5, axis: Axis.horizontal)
              : const Padding(
                  padding: EdgeInsets.only(top: 50, left: 30),
                  child: Harness(count: 5),
                ),
          textDirection: horizontal ? TextDirection.rtl : TextDirection.ltr,
        ),
      );
      final topLeft = tester.getTopLeft(find.byKey(const ValueKey(1)));
      final delta = horizontal ? const Offset(-30, 0) : const Offset(0, 30);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('1')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(delta);
      await tester.pump();
      await tester.pump();

      expect(tester.getTopLeft(find.byType(RawImage)), topLeft + delta);
      await gesture.up();
      await tester.pumpAndSettle();
    }, variant: placements);

    testWidgets('a drop in a reversed list scrolled far from its '
        'start settles the image on the slot it drops into', (tester) async {
      await pumpScrolled(
        tester,
        const Harness(count: 100, reverse: true),
        offset: 1870,
      );
      final slot = tester.getTopLeft(find.byKey(const ValueKey(48)));

      final gesture = await liftItem(tester, 50);
      for (var i = 0; i < 7; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      // The lift's own animation ends first, so the settle runs whole.
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));

      final image = tester.getTopLeft(find.byType(RawImage));
      expect(image.dx, slot.dx);
      expect(image.dy, moreOrLessEquals(slot.dy, epsilon: 1));
      await tester.pumpAndSettle();
      expect(harnessOf(tester).moves, [(50, 48)]);
    });

    testWidgets('a neighbor a drag passes slides over the '
        "theme's normal level", (tester) async {
      await tester.pumpWidget(
        app(
          const Harness(count: 5),
          theme: normalTheme(const Duration(milliseconds: 400)),
        ),
      );
      final gesture = await liftItem(tester, 0);
      await dragPastNeighbor(tester, gesture);

      // 300 ms after the crossing: the SDK's 250 ms reflow has ended, the
      // theme's 400 ms one has not.
      await tester.pump(const Duration(milliseconds: 284));
      expect(topOf(tester, 1), greaterThan(0));
      await tester.pump(const Duration(milliseconds: 120));
      expect(topOf(tester, 1), 0);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets("a dropped item settles over the theme's "
        'normal level', (tester) async {
      await tester.pumpWidget(
        app(
          const Harness(count: 5),
          theme: normalTheme(const Duration(milliseconds: 400)),
        ),
      );
      final gesture = await liftItem(tester, 0);
      await dragPastNeighbor(tester, gesture);
      await tester.pumpAndSettle();

      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      // The drop reports its move once its settle ends (pin 12116).
      expect(harnessOf(tester).moves, isEmpty);
      await tester.pump(const Duration(milliseconds: 150));
      expect(harnessOf(tester).moves, [(0, 1)]);
    });

    testWidgets('an item taller than the viewport lifts at a device '
        'pixel ratio of 3 as one still image', (tester) async {
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const Harness(count: 5, heights: {1: 1000})));

      // The text's center sits 690 px down, past the list's 450 px end,
      // so the press lands near its top-left, inside the list.
      final gesture = await tester.startGesture(
        tester.getTopLeft(find.text('1')) + const Offset(20, 20),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(RawImage), findsOne);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    final boundaryAxes = ValueVariant<String>({'vertical', 'horizontal'});
    testWidgets('an item longer than an app DragBoundary '
        'on its <vertical, horizontal> axis lifts and drags past the '
        'boundary edge with no exception, its pointer kept inside the '
        'boundary, then drops with one onReorderEnd', (tester) async {
      final vertical = boundaryAxes.currentValue == 'vertical';
      final move = vertical ? const Offset(0, 500) : const Offset(500, 0);
      await tester.pumpWidget(
        app(
          DragBoundary(
            child: vertical
                ? const Harness(count: 5, heights: {1: 1000})
                : const Harness(
                    count: 5,
                    axis: Axis.horizontal,
                    widths: {1: 1000},
                  ),
          ),
        ),
      );

      // Item 1 runs from 40 to 1040 on screen; the press lands near its
      // top-left, inside both the item and the list.
      final gesture = await tester.startGesture(
        tester.getTopLeft(find.text('1')) + const Offset(20, 20),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(find.byType(RawImage), findsOne);

      await gesture.moveBy(move);
      await tester.pump();
      expect(tester.takeException(), isNull);
      final pinned = tester.getTopLeft(find.byType(RawImage));

      // A second move further past the same edge lands the pointer at
      // the same clamped point, so the proxy sits exactly where it did.
      await gesture.moveBy(move);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.byType(RawImage)), pinned);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ends.length, 1);
    }, variant: boundaryAxes);

    testWidgets('a screen-reader move action on the '
        'lifted item during its own drag reports the move and ends the '
        'drag at once, synchronously, never reading as the drop', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Harness(count: 5, handles: true)));
      final harness = harnessOf(tester);
      await grabHandle(tester, 2);
      expect(harness.starts, hasLength(1));
      expect(find.byType(RawImage), findsOne);

      // A buggy read of the drop by the last build's look, never the
      // sliver's own report, only tears the drag down later, in a
      // frame the SDK's own count-change cancel runs, by which time a
      // second report on the same stale index would recurse (the drop
      // this read starves); the fix ends the drag inside
      // this very call, with no frame between the action and the end.
      // Read with no pump between: a
      // pump would run that same count-change cancel regardless of
      // which read this proves, and mask the difference. The pointer
      // this grab started stays down: the drag already ended through
      // this action, never through that pointer's own up or cancel.
      moveActionNow(tester, 2, 'Move down');

      expect(harness.ends, hasLength(1));
      expect(harness.moves, [(2, 3)]);
      handle.dispose();
    });

    final releases = ValueVariant<String>({'up', 'cancel'});
    testWidgets('after a screen-reader move action ends a handle drag, the '
        "release of the drag's own pointer raises no exception", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Harness(count: 5, handles: true)));
      final harness = harnessOf(tester);
      final gesture = await grabHandle(tester, 2);
      moveActionNow(tester, 2, 'Move down');
      await tester.pump();
      expect(harness.ends, hasLength(1));
      expect(harness.moves, [(2, 3)]);

      if (releases.currentValue == 'up') {
        await gesture.up();
      } else {
        await gesture.cancel();
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, hasLength(1));
      expect(harness.moves, [(2, 3)]);
      expect(find.byType(RawImage), findsNothing);
      handle.dispose();
    }, variant: releases);

    testWidgets('after an item-count change ends a handle drag, the '
        "release of the drag's own pointer raises no exception", (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 5, handles: true)));
      final harness = harnessOf(tester);
      final gesture = await grabHandle(tester, 2);
      harness.insertData(0, 9);
      await tester.pump();
      expect(harness.ends, hasLength(1));

      if (releases.currentValue == 'up') {
        await gesture.up();
      } else {
        await gesture.cancel();
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, hasLength(1));
      expect(harness.moves, isEmpty);
      expect(find.byType(RawImage), findsNothing);
    }, variant: releases);

    // A far move of the focused item while the EndUser drags another one:
    // by a call, by a reorder key, and by a screen reader's action.
    final movesInDrag = ValueVariant<String>({
      'moveItem',
      'Alt+End',
      'Move to the end',
    });
    testWidgets(
      'a far move of the focused item during a live drag of another '
      'item ends the drag first, and the list shows the item where it lands',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpScrolled(
          tester,
          offset: 2400,
          Harness(
            count: 100,
            handles: true,
            itemsController: ReorderableItemsController(),
          ),
        );
        final state = itemState(tester, 60)..expanded = true;
        final node = await focusItem(tester, 60);
        final harness = harnessOf(tester);
        final gesture = await grabHandle(tester, 63);
        expect(harness.starts, hasLength(1));

        switch (movesInDrag.currentValue!) {
          case 'moveItem':
            harness.move(60, 99);
          case 'Alt+End':
            await altNow(tester, LogicalKeyboardKey.end);
          default:
            moveActionNow(tester, 60, 'Move to the end');
        }
        await tester.pumpAndSettle();
        await gesture.up();
        await tester.pumpAndSettle();

        expect(harness.ends, hasLength(1));
        expect(harness.ids.last, 60);
        expectKept(tester, 60, state, node: node);
        expect(builtInView(tester, 60), isTrue);
        handle.dispose();
      },
      variant: movesInDrag,
    );

    testWidgets('an item-count change with no call that moves the focused item '
        'kept alive off screen during a live drag of another item ends the '
        'drag first, and the list shows the item at its slot', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 40, appIndex: true, itemsController: controller)),
      );
      final state = itemState(tester, 0)..expanded = true;
      final focused = await focusItem(tester, 0);
      final harness = harnessOf(tester)
        ..remove(0)
        ..insert(39, 0);
      await tester.pump();
      expect(statesOf(tester, 0), [same(state)]);

      final gesture = await liftItem(tester, 2);
      expect(harness.starts, hasLength(1));

      harness.removeData(5);
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harness.ends, hasLength(1));
      expectKept(tester, 0, state, node: focused);
      expect(builtInView(tester, 0), isTrue);
    });

    testWidgets(
      'a far moveItem of the focused item from onReorderStart ends the '
      'drag it reports, and the list shows the item where it lands',
      (tester) async {
        await pumpScrolled(
          tester,
          offset: 2400,
          Harness(
            count: 100,
            handles: true,
            itemsController: ReorderableItemsController(),
          ),
        );
        final state = itemState(tester, 60)..expanded = true;
        final node = await focusItem(tester, 60);
        final harness = harnessOf(tester)
          ..onStart = (_) => harnessOf(tester).move(60, 99);

        final gesture = await grabHandle(tester, 63);
        await tester.pumpAndSettle();
        await gesture.up();
        await tester.pumpAndSettle();

        expect(harness.starts, hasLength(1));
        expect(harness.ends, hasLength(1));
        expect(harness.ids.last, 60);
        expectKept(tester, 60, state, node: node);
        expect(builtInView(tester, 60), isTrue);
      },
    );
  });

  group('ReorderableListViewLayout reduced motion', () {
    testWidgets('a drag that starts while a '
        'drop settles completes the drop at once, then lifts the new item', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Harness(count: 5, handles: true)));
      final harness = harnessOf(tester);
      final first = await grabHandle(tester, 0);
      await dragPastNeighbor(tester, first);
      await tester.pumpAndSettle();
      await first.up();
      await tester.pump();
      expect(harness.moves, isEmpty);
      expect(harness.ends, hasLength(1));

      final second = await grabHandle(tester, 3, pointer: 2);

      expect(harness.moves, [(0, 1)]);
      expect(harness.ends, hasLength(1));
      expect(harness.starts, [0, 3]);
      await second.up();
      await tester.pumpAndSettle();
      expect(harness.ends, hasLength(2));
      expect(tester.takeException(), isNull);
    });
  });

  group('ReorderableListViewLayout accessibility gate', () {
    final starters = ValueVariant<String>({'long press', 'handle'});
    testWidgets(
      'a <long press, handle drag> on an '
      'item whose text field holds focus <leaves the item in place, lifts it>',
      (tester) async {
        final field = FocusNode();
        addTearDown(field.dispose);
        await tester.pumpWidget(
          app(
            Harness(
              count: 5,
              handles: true,
              boundaryAt: 1,
              boundary: (child) => Row(
                children: [
                  child,
                  SizedBox(
                    width: 100,
                    height: 40,
                    child: TextField(focusNode: field),
                  ),
                ],
              ),
            ),
          ),
        );
        field.requestFocus();
        await tester.pump();
        final harness = harnessOf(tester);

        if (starters.currentValue == 'long press') {
          final gesture = await tester.startGesture(
            tester.getCenter(find.byType(TextField)),
          );
          await tester.pump(
            kLongPressTimeout + const Duration(milliseconds: 50),
          );
          await gesture.moveBy(const Offset(0, 40));
          await tester.pump();
          expect(harness.starts, isEmpty);
          await gesture.up();
        } else {
          final gesture = await grabHandle(tester, 1);
          expect(harness.starts, [1]);
          await gesture.up();
        }
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(field.hasPrimaryFocus, isTrue);
      },
      variant: starters,
    );

    testWidgets('a long press on a focused '
        'EditableText with no long-press recognizer of its own still leaves '
        'the item in place, never starting a drag', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final field = FocusNode();
      addTearDown(field.dispose);
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            handles: true,
            boundaryAt: 1,
            boundary: (child) => Row(
              children: [
                child,
                SizedBox(
                  width: 100,
                  height: 40,
                  // A bare EditableText, unlike TextField, arms no
                  // recognizer of its own (no TextSelectionGestureDetector),
                  // so only this guard keeps the item's own long press
                  // from winning the arena here.
                  child: EditableText(
                    controller: controller,
                    focusNode: field,
                    style: const TextStyle(),
                    cursorColor: red,
                    backgroundCursorColor: red,
                    // RenderEditable itself otherwise arms its own
                    // _tap/_longPress on every pointer down (SDK
                    // rendering/editable.dart's handleEvent), which wins
                    // this arena first regardless of the guard; this is
                    // the one switch that leaves a focused field with
                    // truly no long-press recognizer of its own.
                    rendererIgnoresPointer: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      field.requestFocus();
      await tester.pump();
      final harness = harnessOf(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(EditableText)),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(harness.starts, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(field.hasPrimaryFocus, isTrue);
    });
  });
}
