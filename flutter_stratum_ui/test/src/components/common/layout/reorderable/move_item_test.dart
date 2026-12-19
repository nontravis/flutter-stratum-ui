import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'reorderable_test_helpers.dart';

/// The scroll offset, in px, that puts the near-start fixture 20 slots down.
const _nearOffset = 800.0;

/// Pumps [harness] scrolled to [_nearOffset], close enough to the list start
/// that a jump to a far slot is a short walk.
Future<ScrollPosition> _pumpNear(
  WidgetTester tester,
  Harness harness, {
  TextDirection textDirection = TextDirection.ltr,
}) => pumpScrolled(
  tester,
  harness,
  offset: _nearOffset,
  textDirection: textDirection,
);

/// [topOf] for item [id] laid out in the cache past the viewport's edge.
double _cachedTopOf(WidgetTester tester, int id) =>
    tester.getTopLeft(find.byKey(ValueKey(id), skipOffstage: false)).dy -
    tester.getTopLeft(find.byType(Scrollable)).dy;

/// The first [Harness] in the tree, for a tree that holds more than one.
HarnessState _harnessA(WidgetTester tester) =>
    tester.state<HarnessState>(find.byType(Harness).first);

/// Runs [turn]'s controller calls before one pump, with item [still] fourth
/// on screen, and expects that item to keep its place through the motion.
Future<void> _expectStillThrough(
  WidgetTester tester,
  int still,
  void Function(HarnessState harness) turn,
) async {
  await pumpScrolled(
    tester,
    Harness(count: 200, itemsController: ReorderableItemsController()),
    offset: (still - 3) * 40.0,
  );
  final top = topOf(tester, still);

  turn(harnessOf(tester));
  await tester.pump();
  expect(topOf(tester, still), top);
  await tester.pump(const Duration(milliseconds: 100));
  expect(topOf(tester, still), top);
  await tester.pumpAndSettle();
  expect(topOf(tester, still), top);
}

void main() {
  void moveItemTests() {
    testWidgets(
      'the app moves the third item to the first slot: the third '
      'slot closes, the item grows and fades in, and its button keeps focus',
      (tester) async {
        final controller = ReorderableItemsController();
        final theme = normalTheme(const Duration(milliseconds: 250));
        await tester.pumpWidget(
          app(
            Harness(count: 5, itemsController: controller, innerAt: 2),
            theme: theme,
          ),
        );
        final state = itemState(tester, 2);
        final button = state.inner..requestFocus();
        await tester.pump();
        final mid = Curves.easeInOutSine.transform(0.5);

        harnessOf(tester).move(2, 0);
        await tester.pump();
        // Item 2 enters slot 0 at no size; its old slot is still 40 px.
        expect(topOf(tester, 0), 0);
        expect(topOf(tester, 3), 120);
        expect(enteringOpacity(tester, 2), 0);

        await tester.pump(halfForward(theme));
        expect(topOf(tester, 0), moreOrLessEquals(40 * mid));
        expect(topOf(tester, 3), moreOrLessEquals(120));
        expect(enteringOpacity(tester, 2), moreOrLessEquals(mid));

        await tester.pumpAndSettle();
        expect(topOf(tester, 2), 0);
        expect(topOf(tester, 0), 40);
        expect(topOf(tester, 3), 120);
        expect(harnessOf(tester).ids, [2, 0, 1, 3, 4]);
        expect(harnessOf(tester).moves, isEmpty);
        expect(itemState(tester, 2), same(state));
        expect(FocusManager.instance.primaryFocus, same(button));
      },
    );

    testWidgets('a move down closes the old slot as the item grows into '
        'its new one, and the items past both slots hold still', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller), theme: theme),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).move(0, 3);
      await tester.pump();
      expect(topOf(tester, 1), 40);
      expect(topOf(tester, 4), 160);

      await tester.pump(halfForward(theme));
      expect(topOf(tester, 1), moreOrLessEquals(40 * (1 - mid)));
      expect(topOf(tester, 4), moreOrLessEquals(160));

      await tester.pumpAndSettle();
      expect(topOf(tester, 0), 120);
      expect(topOf(tester, 4), 160);
      expect(harnessOf(tester).ids, [1, 2, 3, 0, 4]);
    });

    testWidgets('in a reversed list a move to an earlier index closes the '
        "old slot at the data's last slot as the item grows into its new one, "
        'and the items past both slots hold still', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(
          Harness(count: 5, itemsController: controller, reverse: true),
          theme: theme,
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).move(4, 1);
      await tester.pump();
      expect(topOf(tester, 3), 140);
      expect(topOf(tester, 0), 260);

      await tester.pump(halfForward(theme));
      expect(topOf(tester, 3), moreOrLessEquals(100 + 40 * (1 - mid)));
      expect(topOf(tester, 0), moreOrLessEquals(260));

      await tester.pumpAndSettle();
      expect(topOf(tester, 3), 100);
      expect(topOf(tester, 0), 260);
      expect(harnessOf(tester).ids, [0, 4, 1, 2, 3]);
    });

    testWidgets('a move to the same index does nothing', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final state = itemState(tester, 2);

      harnessOf(tester).move(2, 2);
      await tester.pump();

      // At rest every item sits inside a completed transition.
      expect(runningTransitions(tester), isEmpty);
      expect(itemState(tester, 2), same(state));
      expect(harnessOf(tester).ids, [0, 1, 2, 3, 4]);
    });

    // The platform flag that turns reduced motion on.
    final reducedMotionFlags = ValueVariant<String>({
      'reduceMotion',
      'disableAnimations',
    });
    testWidgets('reduced motion: under a platform reduce-motion or '
        'disableAnimations flag the old slot closes at once and the moved '
        'item fades in over the full forward duration', (tester) async {
      final byReduceMotion = reducedMotionFlags.currentValue == 'reduceMotion';
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(
            reduceMotion: byReduceMotion,
            disableAnimations: !byReduceMotion,
          );
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller), theme: theme),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      harnessOf(tester).move(2, 0);
      await tester.pump();
      expect(topOf(tester, 0), 40);
      expect(topOf(tester, 3), 120);
      expect(opacity(tester, 2), 0);

      await tester.pump(halfForward(theme));
      expect(opacity(tester, 2), moreOrLessEquals(mid));
      await tester.pumpAndSettle();
      expect(topOf(tester, 3), 120);
    }, variant: reducedMotionFlags);

    testWidgets('reduced motion switched on mid-move ends the running '
        'motion at once and settles the list right', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller), theme: theme),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      // Motion on at the call, so the move books its closing gap (the
      // state is fixed at the call): the items past both slots hold
      // still while the item grows in and the gap closes.
      harnessOf(tester).move(2, 0);
      await tester.pump();
      expect(topOf(tester, 0), 0);
      expect(topOf(tester, 3), 120);
      expect(topOf(tester, 4), 160);

      await tester.pump(halfForward(theme));
      expect(topOf(tester, 0), moreOrLessEquals(40 * mid));

      // Halfway through, the platform flag turns on. The list rebuilds
      // for it at once, so the running motion ends on the next frame: the
      // gap is closed and the item is in place, with no exception.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(topOf(tester, 0), 40);
      expect(topOf(tester, 3), 120);
      expect(enteringOpacity(tester, 2), moreOrLessEquals(mid));

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(enteringOpacity(tester, 2), 1);
      expect(harnessOf(tester).ids, [2, 0, 1, 3, 4]);
      expect(topOf(tester, 2), 0);
      expect(topOf(tester, 3), 120);

      // A move called under the flag the frame reads: reduced motion
      // applies, so the old slot is already closed, with no closing gap's
      // size transition, and the moved item takes its full extent at once,
      // only fading in.
      harnessOf(tester).move(0, 3);
      await tester.pump();
      expect(
        find.descendant(
          of: reorderSliver(),
          matching: find.byType(SizeTransition),
        ),
        findsNothing,
      );
      expect(sizeBox(tester, 2).size.height, 40);
      expect(opacity(tester, 2), 0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids, [0, 1, 3, 2, 4]);
      expect(topOf(tester, 2), 120);
      expect(topOf(tester, 4), 160);
    });

    testWidgets('with a fixed item extent the old slot closes at once '
        'and the moved item fades in', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller, itemExtent: 40)),
      );

      harnessOf(tester).move(2, 0);
      await tester.pump();

      expect(topOf(tester, 0), 40);
      expect(topOf(tester, 3), 120);
      expect(opacity(tester, 2), 0);
      // No closing gap's size transition, and the moved item takes the
      // slot's full extent at once.
      expect(
        find.descendant(
          of: reorderSliver(),
          matching: find.byType(SizeTransition),
        ),
        findsNothing,
      );
      expect(sizeBox(tester, 2).size.height, 40);
    });

    testWidgets('a caller itemTransitionBuilder wraps the entering '
        'item and never the slot it left', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            itemsController: controller,
            itemTransitionBuilder: (context, animation, child) => KeyedSubtree(
              key: const ValueKey('caller'),
              child: FadeTransition(opacity: animation, child: child),
            ),
          ),
        ),
      );

      harnessOf(tester).move(2, 0);
      await tester.pump();

      // The caller wraps every item; only the entering one runs.
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is KeyedSubtree &&
              widget.key == const ValueKey('caller') &&
              (widget.child as FadeTransition).opacity !=
                  kAlwaysCompleteAnimation,
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.byKey(const ValueKey(2)),
          matching: find.byKey(const ValueKey('caller')),
        ),
        findsOneWidget,
      );
      // Item 1's top to item 3's top: item 1, then the 40 px old slot.
      expect(offsetBetween(tester, 1, 3), 80);
    });

    testWidgets('a move during a drag ends the drag first', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('0')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();

      harnessOf(tester).move(3, 1);
      expect(harnessOf(tester).ends, [0]);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, isEmpty);
      expect(harnessOf(tester).ends, [0]);
      expect(harnessOf(tester).ids, [0, 3, 1, 2, 4]);
    });

    testWidgets('an out-of-range index or a controller attached to no '
        'list fails a debug assert', (tester) async {
      final controller = ReorderableItemsController();
      expect(() => controller.moveItem(0, 1), throwsAssertionError);

      await tester.pumpWidget(
        app(Harness(count: 3, itemsController: controller)),
      );

      expect(() => controller.moveItem(3, 0), throwsAssertionError);
      expect(() => controller.moveItem(0, 3), throwsAssertionError);
      expect(() => controller.moveItem(-1, 0), throwsAssertionError);
      expect(() => controller.moveItem(0, -1), throwsAssertionError);
      await tester.pump();
      expect(harnessOf(tester).ids, [0, 1, 2]);
    });

    testWidgets('a moveItem the app defers from inside a build to '
        'after the frame animates as a call made outside', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      var armed = false;
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            itemsController: controller,
            onItemBuild: (context) {
              if (armed) return;
              armed = true;
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => harnessOf(tester).move(2, 0),
              );
            },
          ),
          theme: theme,
        ),
      );
      final mid = Curves.easeInOutSine.transform(0.5);

      // The deferred move ran after the frame that armed it, with its
      // data change, and then closed the old slot as the item grew in.
      await tester.pump();
      expect(topOf(tester, 0), 0);
      expect(topOf(tester, 3), 120);
      expect(enteringOpacity(tester, 2), 0);

      await tester.pump(halfForward(theme));
      expect(topOf(tester, 0), moreOrLessEquals(40 * mid));
      expect(topOf(tester, 3), moreOrLessEquals(120));
      expect(enteringOpacity(tester, 2), moreOrLessEquals(mid));

      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [2, 0, 1, 3, 4]);
      expect(topOf(tester, 2), 0);
      expect(topOf(tester, 0), 40);
      expect(topOf(tester, 3), 120);
    });

    testWidgets('a move ends at once the leaving item drawn beside the '
        'moved item', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester).remove(3);
      await tester.pump();
      expect(find.byKey(const ValueKey(3)), findsOneWidget);

      harnessOf(tester).move(3, 0);
      await tester.pump();

      expect(find.byKey(const ValueKey(3)), findsNothing);
      expect(harnessOf(tester).ids, [4, 0, 1, 2]);
    });

    testWidgets('a moved item still growing in starts its entry again '
        'at its new slot', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 3, itemsController: controller), theme: theme),
      );

      harnessOf(tester).insert(1, 9);
      await tester.pump();
      await tester.pump(halfForward(theme));
      expect(opacity(tester, 9), greaterThan(0));

      harnessOf(tester).move(1, 3);
      await tester.pump();

      expect(opacity(tester, 9), 0);
      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [0, 1, 2, 9]);
      expect(topOf(tester, 9), 120);
    });

    testWidgets('an item playing its remove animation counts in no '
        'index of moveItem', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester).remove(1);
      await tester.pump();
      harnessOf(tester).move(2, 0);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).ids, [3, 0, 2, 4]);
      expect(topOf(tester, 3), 0);
      expect(find.byKey(const ValueKey(1)), findsNothing);
    });

    testWidgets('a remove and a move in one turn read the move against the '
        'data after the remove', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester)
        ..remove(0)
        ..move(2, 0);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).ids, [3, 1, 2, 4]);
      expect(topOf(tester, 3), 0);
      expect(topOf(tester, 4), 120);
      expect(find.byKey(const ValueKey(0)), findsNothing);
    });

    testWidgets('an item moved from beyond the built slots grows in at its '
        'new slot with no closing slot and no scroll', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 200, itemsController: controller)),
      );
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;

      harnessOf(tester).move(150, 2);
      await tester.pump();

      expect(opacity(tester, 150), 0);
      expect(topOf(tester, 2), 80);
      await tester.pumpAndSettle();
      expect(topOf(tester, 150), 80);
      expect(topOf(tester, 2), 120);
      expect(position.pixels, 0);
    });

    // The scroll offset, the focused item, and the unbuilt slot it moves to:
    // the last slot from the top, the first slot from 800.
    final unbuiltEdges = ValueVariant<({double offset, int id, int to})>({
      (offset: 0, id: 0, to: 199),
      (offset: 800, id: 20, to: 0),
    });
    testWidgets('a focused item moved to the unbuilt first or last slot keeps '
        'its State and focus, and shows on screen', (tester) async {
      final (:offset, :id, :to) = unbuiltEdges.currentValue!;
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 200, itemsController: controller)),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(offset);
      await tester.pump();
      final state = itemState(tester, id);
      final focused = await focusItem(tester, id);

      harnessOf(tester).move(id, to);
      await tester.pumpAndSettle();

      expect(itemState(tester, id), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(itemInView(tester, id), isTrue);
    }, variant: unbuiltEdges);

    // The axis of a list whose focused item moves to an unbuilt middle slot.
    final moveAxes = ValueVariant<Axis>({Axis.vertical, Axis.horizontal});
    testWidgets('a focused item moved to an unbuilt middle slot keeps '
        'its State and focus, and the list calls itemBuilder only inside a '
        'build', (tester) async {
      var outside = 0;
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            axis: moveAxes.currentValue!,
            onItemBuild: (context) {
              if (!context.owner!.debugBuilding) outside += 1;
            },
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(800);
      await tester.pump();
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      harnessOf(tester).move(20, 5);
      await tester.pumpAndSettle();

      expect(outside, 0);
      expect(itemState(tester, 20), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(itemInView(tester, 20), isTrue);
    }, variant: moveAxes);

    testWidgets('after a missed estimate the list reaches the moved '
        "item's slot and focuses its first node", (tester) async {
      // Slots before index 100 are 80 px and the rest 40 px, so the jump
      // in the call turn lands short of slot 40 and the State is lost.
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            itemExtentBuilder: (index, dimensions) => index < 100 ? 80 : 40,
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(8000);
      await tester.pump();
      await focusItem(tester, 100);

      harnessOf(tester).move(100, 40);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 100');
      expect(itemInView(tester, 100), isTrue);
    });

    testWidgets('when the reach after a move fails, the list returns to '
        'its offset from before the move and hands focus on from the slot the '
        'item left', (tester) async {
      // As above, the jump at the next frame's start lands short of slot
      // 40. Each jump of the reach then springs back to that landing, so
      // the reach fails; the list's return to 8000 is the first move let
      // through.
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            itemExtentBuilder: (index, dimensions) => index < 100 ? 80 : 40,
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(8000);
      await tester.pump();
      await focusItem(tester, 100);

      harnessOf(tester).move(100, 40);
      expect(position.pixels, 8000);
      double? landing;
      var springs = 0;
      position.addListener(() {
        final at = landing;
        // The first move is the move's own jump at the frame's start.
        if (at == null) {
          landing = position.pixels;
          return;
        }
        if (springs == 4 || position.pixels == at) return;
        springs += 1;
        position.jumpTo(at);
      });
      await tester.pumpAndSettle();

      // Item 100 left index 100, so index 101 holds item 101, the item
      // after the slot it left, at 8040.
      expect(landing, lessThan(8000));
      expect(springs, 4);
      expect(position.pixels, 8000);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 101');
    });

    testWidgets('a focused item moved to a slot built past the viewport '
        'shows on screen once it has grown in', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      final state = itemState(tester, 2);
      final focused = await focusItem(tester, 2);

      // Slot 10 runs from 400 to 440: past the 300 px viewport, inside its
      // cache extent.
      harnessOf(tester).move(2, 10);
      await tester.pumpAndSettle();

      expect(itemState(tester, 2), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(itemInView(tester, 2), isTrue);
    });

    testWidgets('an insert in the same turn as a focused move whose '
        'estimate misses hands focus off from the shifted gap', (tester) async {
      // Slots before index 100 are 80 px and the rest 40 px, so the jump in
      // the call turn lands short of slot 40 and the State is lost.
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            itemExtentBuilder: (index, dimensions) => index < 100 ? 80 : 40,
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(8000);
      await tester.pump();
      await focusItem(tester, 100);

      harnessOf(tester)
        ..move(100, 40)
        ..insert(0, 500);
      // Each jump of the reach springs back to where the move's jump at
      // the next frame's start landed, so the reach gives up and the
      // handoff runs.
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.pixels, 8000);
      double? landing;
      var springs = 0;
      position.addListener(() {
        final at = landing;
        if (at == null) {
          landing = position.pixels;
          return;
        }
        if (springs == 4 || position.pixels == at) return;
        springs += 1;
        position.jumpTo(at);
      });
      await tester.pumpAndSettle();

      // The reach never reaches the moved item, so the list returns to the
      // offset from before the move and hands focus on from the gap the
      // insert shifted, the item after it: the data now holds item
      // 101 right after the gap.
      expect(springs, 4);
      expect(position.pixels, 8000);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 101');
    });

    testWidgets('a focused item moved and then removed in one turn '
        'hands focus off, never to the scope', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      await focusItem(tester, 3);

      // The remove takes the moved item back out in the same turn; the
      // follow finds no settled slot for it, so the list returns and hands
      // focus on from the gap.
      harnessOf(tester)
        ..move(3, 1)
        ..remove(1);
      await tester.pumpAndSettle();
      final primary = FocusManager.instance.primaryFocus;

      expect(tester.takeException(), isNull);
      expect(primary, isA<FocusNode>());
      expect(primary, isNot(isA<FocusScopeNode>()));
      expect(primary?.debugLabel, 'item 4');
    });

    testWidgets('a focused move with a missed estimate and an '
        'unexplained count change in one turn hands focus off, never to the '
        'scope', (tester) async {
      // Slots before index 100 are 80 px and the rest 40 px, so the jump
      // in the call turn lands short of slot 40 and the State is lost.
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            itemExtentBuilder: (index, dimensions) => index < 100 ? 80 : 40,
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(8000);
      await tester.pump();
      await focusItem(tester, 100);

      // The count change no call explains resets the motion, so the
      // settling build records no slot for the moved item; the list still
      // returns and hands focus on from the gap.
      harnessOf(tester)
        ..move(100, 40)
        ..insertData(0, 500);
      await tester.pumpAndSettle();
      final primary = FocusManager.instance.primaryFocus;

      expect(tester.takeException(), isNull);
      expect(primary, isA<FocusNode>());
      expect(primary, isNot(isA<FocusScopeNode>()));
      expect(primary?.debugLabel, startsWith('item'));
    });

    testWidgets('the list never scrolls for a moved item that does not '
        'hold focus', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 200, itemsController: controller)),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(800);
      await tester.pump();
      final other = await focusItem(tester, 25);

      harnessOf(tester).move(20, 0);
      await tester.pumpAndSettle();

      expect(position.pixels, 800);
      expect(other.hasPrimaryFocus, isTrue);
      expect(find.byKey(const ValueKey(20)), findsNothing);
    });

    testWidgets('handing the controller to a second list in the turn '
        'of a focused move to an unbuilt slot keeps focus on a live item of '
        'the first list, never on the second list', (tester) async {
      final controller = ReorderableItemsController();
      // List A of 200 above list B of three items; the rebuild that builds
      // A's move also takes the controller off A and gives it to B.
      late StateSetter setHandOff;
      var onB = false;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              setHandOff = setState;
              return Column(
                children: [
                  Expanded(
                    child: Harness(
                      count: 200,
                      itemsController: onB ? null : controller,
                      // Slots before index 100 are 80 px and the rest
                      // 40 px, so the jump in the call turn lands short
                      // of slot 40 and the reach runs.
                      itemExtentBuilder: (index, dimensions) =>
                          index < 100 ? 80 : 40,
                    ),
                  ),
                  Expanded(
                    child: Harness(
                      count: 3,
                      itemsController: onB ? controller : null,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(8000);
      await tester.pump();
      await focusItem(tester, 100);

      // The move and the hand-off in one turn: the frame that builds the
      // move also re-attaches the controller to B, and A's post-frame
      // follow and its reach then run while B holds the controller.
      setHandOff(() => onB = true);
      _harnessA(tester).move(100, 40);
      await tester.pumpAndSettle();
      final primary = FocusManager.instance.primaryFocus;

      expect(tester.takeException(), isNull);
      expect(primary, isA<FocusNode>());
      expect(primary, isNot(isA<FocusScopeNode>()));
      expect(primary?.debugLabel, 'item 100');
      // The node lives in list A, the list that owns the moved item, and
      // never in B, which now holds the controller.
      expect(
        primary?.context?.findAncestorStateOfType<HarnessState>(),
        same(_harnessA(tester)),
      );
    });
  }

  group('ReorderableListViewLayout moveItem', moveItemTests);

  group('ReorderableListViewLayout data and frame indices', () {
    // 200 items of 40 px in a 300 px viewport scrolled to 800, with the
    // default 250 px cache extent: the frame builds slots 13 to 33, also
    // under a fixed [itemExtent] of 40.
    Future<ScrollPosition> pumpNearStart(
      WidgetTester tester, {
      double? itemExtent,
    }) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: ReorderableItemsController(),
            itemExtent: itemExtent,
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(800);
      await tester.pump();
      expect(find.byKey(const ValueKey(33), skipOffstage: false), findsOne);
      expect(find.byKey(const ValueKey(34), skipOffstage: false), findsNothing);
      return position;
    }

    // Presses Alt+Up with no pump, so the key lands before the next frame.
    Future<void> altUpNow(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    }

    testWidgets('a focused move down past the built slots after an '
        'insertItem in the same turn scrolls nothing in the call turn and '
        'keeps its State', (tester) async {
      final position = await pumpNearStart(tester);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // After three inserts item 20 sits at index 23; slot 36, the slot
      // it enters, is 3 slots past the built 13 to 33: near.
      harnessOf(tester)
        ..insert(0, 1000)
        ..insert(0, 1001)
        ..insert(0, 1002)
        ..move(23, 35);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('a focused move up into a built slot after an '
        'insertItem in the same turn does not scroll in the call turn', (
      tester,
    ) async {
      final position = await pumpNearStart(tester);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // Slot 15, the slot item 20 enters, is built.
      harnessOf(tester)
        ..insert(0, 1000)
        ..insert(0, 1001)
        ..insert(0, 1002)
        ..move(23, 15);
      expect(position.pixels, 800);
      await tester.pumpAndSettle();

      expect(statesOf(tester, 20), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('a focused move down to the last built slot scrolls '
        'nothing in the call turn, since the item enters the slot after it, '
        'and keeps its State', (tester) async {
      final position = await pumpNearStart(tester);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // A move down to 33 enters slot 34, which the frame did not build.
      harnessOf(tester).move(20, 33);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    // The reorder key pressed between an insertItem call and its frame.
    final windowKeys = ValueVariant<LogicalKeyboardKey>({
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.end,
    });
    testWidgets('a reorder key between an insertItem call and its frame '
        "moves the focused item by indices of the app's data", (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      await focusItem(tester, 5);

      // The insert puts item 5 at index 6 of 21 before the frame.
      final harness = harnessOf(tester)..insert(0, 500);
      final key = windowKeys.currentValue!;
      expect(await alt(tester, key), isTrue);

      final up = key == LogicalKeyboardKey.arrowUp;
      expect(harness.moves, [if (up) (6, 5) else (6, 20)]);
      expect(harness.ids.indexOf(5), up ? 5 : 20);
    }, variant: windowKeys);

    // A screen-reader move made after an insertItem call and before its
    // frame: the action, the insert index, and the move it reports.
    const windowActions = {
      'Move up after an insert at 0': ('Move up', 0, (6, 5)),
      'Move to the start after an insert at 0': (
        'Move to the start',
        0,
        (6, 0),
      ),
      'Move to the end after an insert at 0': ('Move to the end', 0, (6, 20)),
      'Move to the end after an insert at the end': (
        'Move to the end',
        20,
        (5, 20),
      ),
    };
    final windowAction = ValueVariant<String>(windowActions.keys.toSet());
    testWidgets('a screen-reader move between an insertItem call and '
        "its frame moves the item it names by indices of the app's data", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );

      final (label, insertAt, move) = windowActions[windowAction.currentValue]!;
      final harness = harnessOf(tester)..insert(insertAt, 500);
      await moveAction(tester, 5, label);

      expect(harness.moves, [move]);
      handle.dispose();
    }, variant: windowAction);

    // The input that moves an item the app moved in that turn.
    final movedInput = ValueVariant<String>({'Alt+Up', 'Move up'});
    testWidgets('a key or screen-reader move on an item the app '
        'moved in the same turn moves it from its new index', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      await focusItem(tester, 5);

      // The app's move puts item 5 at index 10 of its data before the frame.
      final harness = harnessOf(tester)..move(5, 10);
      if (movedInput.currentValue == 'Alt+Up') {
        expect(await alt(tester, LogicalKeyboardKey.arrowUp), isTrue);
      } else {
        await moveAction(tester, 5, 'Move up');
      }

      expect(harness.moves, [(10, 9)]);
      expect(harness.ids.indexOf(5), 9);
      handle.dispose();
    }, variant: movedInput);

    // An app call, then an input on item 5 before the call's frame: whether
    // the call is a move of item 5 (else an insert of item 500 at 5), the
    // input, the item that grows in, and the item that does not.
    const growIns = {
      'Alt+Up across an insert': (false, 'Alt+Up', 500, 5),
      'Move up across an insert': (false, 'Move up', 500, 5),
      'Alt+Up on an item the app moved': (true, 'Alt+Up', 5, 10),
    };
    final growIn = ValueVariant<String>(growIns.keys.toSet());
    testWidgets('a key or screen-reader move between a call and its frame '
        'leaves each grow-in on its own item', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      await focusItem(tester, 5);

      final (moved, input, grows, still) = growIns[growIn.currentValue]!;
      final harness = harnessOf(tester);
      if (moved) {
        harness.move(5, 10);
      } else {
        harness.insert(5, 500);
      }
      if (input == 'Alt+Up') {
        await altUpNow(tester);
      } else {
        final node = tester.getSemantics(find.byKey(const ValueKey(5)));
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(
            const CustomSemanticsAction(label: 'Move up'),
          ),
        );
      }
      await tester.pump();

      expect(enteringOpacity(tester, grows), 0);
      expect(enteringOpacity(tester, still), 1);
      await tester.pumpAndSettle();
      expect(harness.ids.indexOf(5), moved ? 9 : 5);
      handle.dispose();
    }, variant: growIn);

    testWidgets('a drag that starts between a reorder key and its frame '
        'ends at once, and the key move stands', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      await focusItem(tester, 3);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('2')),
      );
      await tester.pump(kLongPressTimeout - const Duration(milliseconds: 50));
      // Alt+Up moves item 3 above item 2; the long press then lifts item
      // 2 before the key's frame, which moves it to index 3.
      await altUpNow(tester);
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).starts, [2]);
      expect(harnessOf(tester).ends, [2]);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, [(3, 2)]);
      expect(harnessOf(tester).ids, [0, 1, 3, 2, 4]);
    });

    testWidgets('a focused item a reorder key moved and the app then '
        'removed in the same turn leaves from there and hands focus on', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      await focusItem(tester, 5);

      // Alt+Up puts item 5 at index 4; the app removes it from there
      // before the key's frame.
      await altUpNow(tester);
      harnessOf(tester).remove(4);
      await tester.pump();

      expect(find.byKey(const ValueKey(5), skipOffstage: false), findsOne);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(5), skipOffstage: false), findsNothing);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 4');
    });

    testWidgets('a moveItem of an item a reorder key moved in the same turn '
        'closes the slot the key moved it to, and the items past both slots '
        'hold still', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller), theme: theme),
      );
      final state = itemState(tester, 5);
      await focusItem(tester, 5);

      // Alt+Up puts item 5 at index 4; the app moves it on to index 2
      // before the key's frame.
      await altUpNow(tester);
      harnessOf(tester).move(4, 2);
      await tester.pump();
      expect(topOf(tester, 6), 240);
      await tester.pump(halfForward(theme));
      expect(topOf(tester, 4), moreOrLessEquals(200));
      expect(topOf(tester, 6), moreOrLessEquals(240));

      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids.sublist(0, 7), [0, 1, 5, 2, 3, 4, 6]);
      expect(itemState(tester, 5), same(state));
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 5');
    });

    testWidgets('a reorder key the app does not apply leaves the next key '
        'on the indices the frame shows', (tester) async {
      final moves = <(int, int)>[];
      await tester.pumpWidget(
        app(
          ReorderableListViewLayout.builder(
            itemCount: 5,
            // The app turns every move down: its data never changes.
            onReorderItem: (from, to) => moves.add((from, to)),
            itemBuilder: (context, index) =>
                Item(key: ValueKey(index), id: index, index: index),
          ),
        ),
      );
      await focusItem(tester, 3);

      expect(await alt(tester, LogicalKeyboardKey.arrowUp), isTrue);
      expect(await alt(tester, LogicalKeyboardKey.arrowUp), isTrue);

      expect(moves, [(3, 2), (3, 2)]);
    });

    testWidgets('an app call earlier in the same post-frame batch '
        'leaves focus on the item after a removed one', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      await focusItem(tester, 5);

      // The app's own post-frame insert runs before the handoff.
      final harness = harnessOf(tester);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => harness.insert(0, 500),
      );
      harness.remove(5);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 6');
    });

    testWidgets('the handoff skips an item an insertItem call after '
        'the frame adds at the gap and goes to the next item the frame shows', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      await focusItem(tester, 5);

      // The app's own post-frame calls run before the handoff: the insert
      // at the start moves the gap to 6, and the insert at 6 puts an item
      // the frame has not built at the gap.
      final harness = harnessOf(tester);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        harness
          ..insert(0, 500)
          ..insert(6, 501);
      });
      harness.remove(5);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 6');
    });

    testWidgets('the handoff skips an item a moveItem call after the '
        'frame brings to the gap and goes to the next item the frame shows', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      await focusItem(tester, 5);

      // The app's own post-frame move runs before the handoff and puts
      // item 8, which the frame drew two slots past the gap, at the gap.
      final harness = harnessOf(tester);
      WidgetsBinding.instance.addPostFrameCallback((_) => harness.move(7, 5));
      harness.remove(5);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 6');
    });

    testWidgets('an item moved and then removed in one turn shows no '
        'leaving copy at its new index', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester)
        ..move(3, 1)
        ..remove(1);
      await tester.pump();

      expect(find.byKey(const ValueKey(3), skipOffstage: false), findsNothing);
      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [0, 1, 2, 4]);
      expect(topOf(tester, 4), 120);
    });

    testWidgets('a second moveItem of an item in the same turn closes only '
        'the slot the frame drew it in, and the items past both slots hold '
        'still', (tester) async {
      final controller = ReorderableItemsController();
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller), theme: theme),
      );
      final state = itemState(tester, 0);

      harnessOf(tester)
        ..move(0, 2)
        ..move(2, 3);
      await tester.pump();
      expect(topOf(tester, 4), 160);
      await tester.pump(halfForward(theme));
      expect(topOf(tester, 4), moreOrLessEquals(160));

      await tester.pumpAndSettle();
      expect(harnessOf(tester).ids, [1, 2, 3, 0, 4]);
      expect(topOf(tester, 0), 120);
      expect(itemState(tester, 0), same(state));
    });

    testWidgets('a reach that gives up where it started hands focus on '
        'from the gap an app call in its last frame moved', (tester) async {
      final controller = ReorderableItemsController();
      await returnFocused(
        tester,
        Harness(count: 200, itemsController: controller),
        offset: 0,
        id: 5,
        slot: 150,
      );
      final harness = harnessOf(tester);
      // Every jump of the reach springs back to 0, so after its fourth
      // jump the reach gives up with the list where it started and hands
      // focus on at once; the app's post-frame insert, registered on that
      // jump, runs first in the reach's last frame.
      var springs = 0;
      pinScroll(
        tester,
        0,
        onSpringBack: () {
          springs += 1;
          if (springs != 4) return;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => harness.insert(0, 900),
          );
        },
      );
      await tester.pumpAndSettle();

      expect(springs, 4);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 6');
    });

    testWidgets('an insert the app defers from onReorderItem leaves the '
        'reveal on the moved item', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      // The app defers its insert from inside onReorderItem,
      // so it runs before the move's reveal, in the same post-frame batch.
      final harness = harnessOf(tester)
        ..onMove = (from, to) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => harnessOf(tester).insert(0, 500),
        );
      // Item 6 fills 240 to 280 of the 300 px viewport; slot 7 ends 20 px
      // past it.
      final node = tester.getSemantics(find.byKey(const ValueKey(6)));
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Move down'),
        ),
      );
      await tester.pump();

      expect(harness.ids.indexOf(6), 8);
      // The list commits its scroll at the next frame's start.
      await tester.pump();
      expect(position.pixels, 20);
      await tester.pumpAndSettle();
      handle.dispose();
    });

    // An app call that lands after a reach gave up away from where it
    // started: while the list jumps back, or after the frame that jump asks
    // for, before the handoff that waits for it.
    final lateCall = ValueVariant<String>({
      'while the list jumps back',
      'after the jump back frame',
    });
    testWidgets('a reach that gives up away from where it started hands '
        'focus on from the gap an app call before the handoff moved', (
      tester,
    ) async {
      // Slots before index 100 are 80 px and the rest 40 px, so the jump in
      // the call turn lands short of slot 40 and the State is lost.
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            itemExtentBuilder: (index, dimensions) => index < 100 ? 80 : 40,
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(8000);
      await tester.pump();
      await focusItem(tester, 100);

      final harness = harnessOf(tester)
        ..move(100, 40)
        ..insert(0, 500);
      // Each jump of the reach springs back to where the move's jump at
      // the next frame's start landed, so after four the reach gives up
      // and the list jumps back to 8000, the offset before the move; the
      // app then inserts again.
      expect(position.pixels, 8000);
      double? landing;
      var springs = 0;
      var called = false;
      position.addListener(() {
        final at = landing;
        if (at == null) {
          landing = position.pixels;
          return;
        }
        if (springs < 4) {
          if (position.pixels == at) return;
          springs += 1;
          position.jumpTo(at);
          return;
        }
        if (called || position.pixels != 8000) return;
        called = true;
        if (lateCall.currentValue == 'while the list jumps back') {
          harness.insert(0, 900);
        } else {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => harness.insert(0, 900),
          );
        }
      });
      await tester.pumpAndSettle();

      // The data holds item 101 right after the gap item 100 left.
      expect(springs, 4);
      expect(called, isTrue);
      expect(harness.ids[harness.ids.indexOf(99) + 1], 101);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 101');
    }, variant: lateCall);

    // The item a call removes before item 20 moves down to 32: one the
    // frame built, whose leaving copy keeps its size, or one it did not.
    final removedAbove = ValueVariant<String>({
      'a built item',
      'an item the frame did not build',
    });
    testWidgets('a focused move down past the leaving copy of a built item '
        'removed in the same turn scrolls nothing in the call turn and keeps '
        'its State', (tester) async {
      final position = await pumpNearStart(tester);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // Either remove puts item 20 at index 19. The leaving copy of item
      // 15 and the closing slot both sit before index 32, so item 20
      // enters slot 34, past the built 13 to 33; with item 10 gone, only
      // the closing slot does, and the item enters the built slot 33.
      final built = removedAbove.currentValue == 'a built item';
      harnessOf(tester)
        ..remove(built ? 15 : 10)
        ..move(19, 32);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    }, variant: removedAbove);

    // A move down that draws no closing slot: under a fixed item extent or
    // reduced motion the slot the item left closes at once.
    final noClosingSlot = ValueVariant<String>({
      'a fixed item extent',
      'reduced motion',
    });
    testWidgets('a focused move down to the last built slot with no closing '
        'slot keeps the list still and the item its State', (tester) async {
      final fixed = noClosingSlot.currentValue == 'a fixed item extent';
      if (!fixed) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      final position = await pumpNearStart(
        tester,
        itemExtent: fixed ? 40 : null,
      );
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // With nothing drawn before it, item 20 enters slot 33 itself,
      // which the frame built.
      harnessOf(tester).move(20, 33);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    }, variant: noClosingSlot);

    testWidgets('a focused move up past the leaving copy of a built item '
        'removed in the same turn scrolls nothing in the call turn and keeps '
        'its State', (tester) async {
      final position = await pumpNearStart(tester);
      final state = itemState(tester, 26);
      final focused = await focusItem(tester, 26);

      // The remove and nine inserts at the start, which the frame did not
      // build, put item 26 at index 34. Its move up to 33 enters slot
      // 34, past the built 13 to 33, since the leaving copy of item 15
      // sits before it.
      final harness = harnessOf(tester)..remove(15);
      for (var id = 1000; id < 1009; id++) {
        harness.insert(0, id);
      }
      harness.move(34, 33);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 26), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('a focused move up to a slot before the first one the frame '
        'built scrolls nothing in the call turn and keeps its State, '
        'though a leaving copy sits before the target', (tester) async {
      final position = await pumpNearStart(tester);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // The removes of item 13, the first built, and item 10 put item 20
      // at index 18 and item 13's leaving copy at 12. The move up to 12
      // enters before slot 13, where the next frame anchors its layout,
      // so the box before it does not carry it into the built slots.
      harnessOf(tester)
        ..remove(13)
        ..remove(10)
        ..move(18, 12);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('a focused move down past an item inserted in view in the '
        'same turn keeps the list still when the slot it enters is built', (
      tester,
    ) async {
      final position = await pumpNearStart(tester);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // The insert at 15 puts item 20 at index 21 and grows in from
      // 0 px, so it counts nothing, while the closing slot counts one:
      // item 20 enters slot 33, which the frame built.
      harnessOf(tester)
        ..insert(15, 900)
        ..move(21, 33);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    // Alt+Up on item 1 of a list of two, before the frame of the app's
    // remove: on the item removed, or on the item left.
    final removedOfTwo = ValueVariant<String>({
      'the item removed',
      'the item left',
    });
    testWidgets('a reorder key on an item the app removed in the same '
        'turn is handled with no move even with one item left, and a key on '
        'that item left is not handled', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 2, itemsController: controller)),
      );
      await focusItem(tester, 1);

      final removed = removedOfTwo.currentValue == 'the item removed';
      final harness = harnessOf(tester)..remove(removed ? 1 : 0);
      final handled = await alt(tester, LogicalKeyboardKey.arrowUp);

      expect(handled, removed);
      expect(harness.moves, isEmpty);
      expect(harness.ids, [if (removed) 0 else 1]);
    }, variant: removedOfTwo);

    testWidgets('a screen-reader move on an item the app removed in the '
        'same turn moves nothing even with one item left', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 2, itemsController: controller)),
      );

      final harness = harnessOf(tester)..remove(1);
      await moveAction(tester, 1, 'Move up');

      expect(harness.moves, isEmpty);
      expect(harness.ids, [0]);
      handle.dispose();
    });

    // Where the input lands: while a long press holds item 3 of 5 lifted,
    // or while the drop that carried it past item 4 still settles.
    final dragPhase = ValueVariant<String>({
      'during a drag',
      'while a drop settles',
    });

    // Lifts item 3 of 5, with item 2 focused, and for a settling drop drops
    // it past item 4 with 50 ms of its settle left. Returns the gesture
    // still down, null once it is up, and the onReorderEnd calls so far.
    Future<(TestGesture?, List<int>)> holdThree(WidgetTester tester) async {
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );
      await focusItem(tester, 2);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('3')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      if (dragPhase.currentValue == 'during a drag') {
        await gesture.moveBy(const Offset(0, 5));
        await tester.pump();
        expect(harnessOf(tester).starts, [3]);
        return (gesture, <int>[]);
      }
      // Left alone, the drop reports the move (3, 4) once it settles.
      await gesture.moveBy(const Offset(0, 100));
      // The lift and the drop's settle each run over the theme's 200 ms
      // normal level.
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(harnessOf(tester).starts, [3]);
      expect(harnessOf(tester).ends, hasLength(1));
      return (null, [...harnessOf(tester).ends]);
    }

    // After the input moved item 2: a drag ended as a call ends it, or a
    // settling drop completed first.
    void expectDragEndedFirst(
      WidgetTester tester,
      List<int> ends,
      ItemState state,
    ) {
      final harness = harnessOf(tester);
      if (ends.isEmpty) {
        // During a drag: the input ends it as a call does, with no move of
        // its own, then moves item 2.
        expect(harness.moves, [(2, 3)]);
        expect(harness.ends, [3]);
        expect(harness.ids, [0, 1, 3, 2, 4]);
      } else {
        // While a drop settles: the input completes the drop at once,
        // then moves item 2.
        expect(harness.moves, [(3, 4), (2, 3)]);
        expect(harness.ends, ends);
        expect(harness.ids, [0, 1, 4, 2, 3]);
      }
      expect(itemState(tester, 2), same(state));
    }

    testWidgets('a reorder key during a pointer drag ends it first, '
        'or while a drop settles completes it first, and then moves the '
        'focused item', (tester) async {
      final (gesture, ends) = await holdThree(tester);
      final state = itemState(tester, 2);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      final handled = await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();

      expect(tester.takeException(), isNull);
      await gesture?.up();
      await tester.pumpAndSettle();
      expect(handled, isTrue);
      expectDragEndedFirst(tester, ends, state);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 2');
    }, variant: dragPhase);

    testWidgets('a screen-reader move during a pointer drag ends it '
        'first, or while a drop settles completes it first, and then moves the '
        'item', (tester) async {
      final handle = tester.ensureSemantics();
      final (gesture, ends) = await holdThree(tester);
      final state = itemState(tester, 2);

      final node = tester.getSemantics(find.byKey(const ValueKey(2)));
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Move down'),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      await gesture?.up();
      await tester.pumpAndSettle();
      expectDragEndedFirst(tester, ends, state);
      handle.dispose();
    }, variant: dragPhase);

    // The input that moves the focused item 4 up while the drop that
    // carried item 3 past it still settles.
    final crossedInput = ValueVariant<String>({'Alt+Up', 'Move up'});
    testWidgets('a key or screen-reader move of '
        'the focused item a settling drop carried an item past reads the data '
        "after the drop's move, so the item moves up from its new slot", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: ReorderableItemsController())),
      );
      await focusItem(tester, 4);
      final state = itemState(tester, 4);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('3')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      // Left alone, the drop reports the move (3, 4) once it settles.
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final harness = harnessOf(tester);
      expect(harness.moves, isEmpty);
      expect(harness.ends, hasLength(1));

      if (crossedInput.currentValue == 'Alt+Up') {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        expect(await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp), isTrue);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      } else {
        final node = tester.getSemantics(find.byKey(const ValueKey(4)));
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(
            const CustomSemanticsAction(label: 'Move up'),
          ),
        );
      }
      await tester.pumpAndSettle();

      // The drop completes first, item 4 then sits at 3, and the input
      // moves it from there.
      expect(tester.takeException(), isNull);
      expect(harness.moves, [(3, 4), (3, 2)]);
      expect(harness.ids, [0, 1, 4, 2, 3]);
      expect(harness.ends, hasLength(1));
      expect(itemState(tester, 4), same(state));
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 4');
      handle.dispose();
    }, variant: crossedInput);

    // The input that moves item 5 to the end right after the app inserts
    // an item at the end of its data.
    final endInput = ValueVariant<String>({'Alt+End', 'Move to the end'});
    testWidgets(
      'a key or screen-reader move to the end past an item a '
      'call of its turn grows in shows the moved item once that grow-in ends',
      (tester) async {
        final handle = tester.ensureSemantics();
        final controller = ReorderableItemsController();
        await tester.pumpWidget(
          app(Harness(count: 200, itemsController: controller)),
        );
        await focusItem(tester, 5);

        // The inserted item grows in just before item 5's new slot, the last.
        final harness = harnessOf(tester)..insert(200, 900);
        if (endInput.currentValue == 'Alt+End') {
          expect(await alt(tester, LogicalKeyboardKey.end), isTrue);
        } else {
          await moveAction(tester, 5, 'Move to the end');
        }

        expect(harness.moves, [(5, 200)]);
        expect(harness.ids.sublist(199), [900, 5]);
        expect(find.byKey(const ValueKey(5)), findsOne);
        expect(itemInView(tester, 5), isTrue);
        handle.dispose();
      },
      variant: endInput,
    );

    testWidgets('a moved item the app removes before a grow-in before it '
        'ends takes no second reveal', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 20, itemsController: controller)),
      );

      // A screen-reader move of item 5 in the turn of an insert at the
      // start, which grows in before the item's new place.
      final harness = harnessOf(tester)..insert(0, 500);
      final node = tester.getSemantics(find.byKey(const ValueKey(5)));
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Move down'),
        ),
      );
      await tester.pump();
      expect(harness.ids.indexOf(5), 7);
      // The app removes the moved item; its exit ends before the grow-in.
      harness.remove(7);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      await tester.pump();
      expect(find.byKey(const ValueKey(5), skipOffstage: false), findsNothing);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('an app insert from the scroll listener of a focused '
        "move's jump at the next frame's start leaves the give-up handoff on "
        'the item after the gap', (tester) async {
      // Slots before index 100 are 80 px and the rest 40 px, so the jump at
      // the next frame's start lands short of slot 40.
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(
          Harness(
            count: 200,
            itemsController: controller,
            itemExtentBuilder: (index, dimensions) => index < 100 ? 80 : 40,
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(8000);
      await tester.pump();
      await focusItem(tester, 100);

      // The app inserts at the start from inside the scroll notification
      // of the move's jump at the next frame's start; each jump of the
      // reach then springs back to where that jump landed, so the reach
      // gives up and hands focus on.
      final harness = harnessOf(tester);
      double? landing;
      var springs = 0;
      position.addListener(() {
        if (landing == null) {
          landing = position.pixels;
          harness.insert(0, 900);
          return;
        }
        if (springs == 4 || position.pixels == landing) return;
        springs += 1;
        position.jumpTo(landing!);
      });
      harness.move(100, 40);
      await tester.pumpAndSettle();

      // The data holds item 101 right after the gap item 100 left.
      expect(springs, 4);
      expect(harness.ids[harness.ids.indexOf(99) + 1], 101);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 101');
    });
  });

  group('ReorderableListViewLayout unbuilt slots of moveItem', () {
    // 200 items of 40 px in a 300 px viewport at 800 px, with the default
    // 250 px cache extent: the sliver lays out slots 13 to 33. A move down
    // enters the slot after its target, since its closing slot counts one.
    Harness list({
      Map<int, double>? heights,
      double? itemExtent,
      ScrollCacheExtent? scrollCacheExtent,
      Axis axis = Axis.vertical,
      bool reverse = false,
    }) => Harness(
      count: 200,
      itemsController: ReorderableItemsController(),
      heights: heights,
      itemExtent: itemExtent,
      scrollCacheExtent: scrollCacheExtent,
      axis: axis,
      reverse: reverse,
    );

    // Slots past the last laid-out one that item 20 enters.
    final pastLast = ValueVariant<int>({1, 2, 5});
    testWidgets('a focused move to a near slot past the last laid-out '
        'one scrolls nothing in the call turn and keeps State and focus', (
      tester,
    ) async {
      final position = await _pumpNear(tester, list());
      expect(laidOut(tester), (first: 13, last: 33, count: 21));
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);
      final k = pastLast.currentValue!;

      harnessOf(tester).move(20, 32 + k);
      expect(position.pixels, 800);
      await tester.pump();

      expect(laidOut(tester).last, greaterThanOrEqualTo(33 + k));
      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(statesOf(tester, 20), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 20), isTrue);
    }, variant: pastLast);

    // Slots before the first laid-out one that item 20 enters.
    final beforeFirst = ValueVariant<int>({1, 2});
    testWidgets('a focused move to a near slot before the first '
        'laid-out one scrolls nothing in the call turn and keeps State '
        'and focus', (tester) async {
      final position = await _pumpNear(tester, list());
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);
      final d = beforeFirst.currentValue!;

      harnessOf(tester).move(20, 13 - d);
      expect(position.pixels, 800);
      await tester.pump();

      expect(laidOut(tester).first, lessThanOrEqualTo(13 - d));
      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(statesOf(tester, 20), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 20), isTrue);
    }, variant: beforeFirst);

    // (k + 1) x 40 px past one 300 px viewport: k = 7 is the first far one.
    final farPast = ValueVariant<int>({7, 10, 30});
    testWidgets('a focused move to a slot whose distance plus one slot '
        'exceeds one viewport scrolls nothing in the call turn, jumps at the '
        "next frame's start, and keeps State and focus", (tester) async {
      final position = await _pumpNear(tester, list());
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      harnessOf(tester).move(20, 32 + farPast.currentValue!);
      expect(position.pixels, 800);
      await tester.pump();
      expect(position.pixels, isNot(800));

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 20), isTrue);
    }, variant: farPast);

    testWidgets('a near move whose unbuilt items run taller than the '
        'laid-out average falls back to the reach, and the item keeps its '
        'State and focus off screen and shows on screen', (tester) async {
      // Items 34 and 35 are 200 px, so slot 37, which item 20 enters,
      // lies past the frame that the 40 px average lays out.
      final position = await _pumpNear(
        tester,
        list(heights: const {34: 200, 35: 200}),
      );
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      harnessOf(tester).move(20, 36);
      expect(position.pixels, 800);
      await tester.pumpAndSettle();

      expect(statesOf(tester, 20), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 20), isTrue);
    });

    testWidgets('under a fixed item extent the estimate is exact, so '
        'the same tall items never make the move miss', (tester) async {
      final position = await _pumpNear(
        tester,
        list(heights: const {34: 200, 35: 200}, itemExtent: 40),
      );
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // No closing slot under a fixed extent: item 20 enters slot 36.
      harnessOf(tester).move(20, 36);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 20), isTrue);
    });

    testWidgets('a same-turn removeItem and insertItem of one key before a '
        "focused near move books one unneeded jump at the next frame's start, "
        'with State and focus kept', (tester) async {
      final position = await _pumpNear(tester, list());
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // The leaving copy of item 15 over-counts one box: the entered-slot
      // count reads 34 where the frame puts item 20 at 33.
      harnessOf(tester)
        ..remove(15)
        ..insert(15, 15)
        ..move(20, 33);
      expect(position.pixels, 800);
      await tester.pump();

      expect(position.pixels, isNot(800));
      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('when two average extents exceed one viewport, the same-turn '
        'remove and insert over-count can still book one jump for the '
        "next frame's start, with State and focus kept", (tester) async {
      // 200 px items: the sliver lays out 2 to 6 at 800 px, and one slot
      // plus the margin, 400 px, exceeds the 300 px viewport.
      final position = await _pumpNear(
        tester,
        list(heights: {for (var id = 0; id < 200; id++) id: 200}),
      );
      expect(laidOut(tester), (first: 2, last: 6, count: 5));
      final state = itemState(tester, 4);
      final focused = await focusItem(tester, 4);

      // Item 4 enters slot 6, which the frame laid out, but the leaving
      // copy of item 3 over-counts one box and reads slot 7.
      harnessOf(tester)
        ..remove(3)
        ..insert(3, 3)
        ..move(4, 6);
      expect(position.pixels, 800);
      await tester.pump();
      expect(position.pixels, isNot(800));

      expect(statesOf(tester, 4), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('a viewport-relative scrollCacheExtent reaches the '
        'viewport unchanged: a focused move just past the laid-out slots lays '
        'out no more slots and keeps State and focus', (tester) async {
      // Half a 300 px viewport, 150 px: the sliver lays out 16 to 31.
      final position = await _pumpNear(
        tester,
        list(scrollCacheExtent: const ScrollCacheExtent.viewport(0.5)),
      );
      expect(laidOut(tester), (first: 16, last: 31, count: 16));
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // Item 20 enters slot 33, 2 slots past 31.
      harnessOf(tester).move(20, 32);
      expect(position.pixels, 800);
      await tester.pump();

      expect(laidOut(tester).count, lessThanOrEqualTo(17));
      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    final axes = ValueVariant<String>({
      'horizontal',
      'reversed',
      'right-to-left',
    });
    testWidgets('a focused move past the last laid-out slot scrolls '
        'nothing in the call turn and keeps State and focus on a horizontal, '
        'reversed, or right-to-left list', (tester) async {
      final variant = axes.currentValue!;
      final position = await _pumpNear(
        tester,
        list(
          axis: variant == 'reversed' ? Axis.vertical : Axis.horizontal,
          reverse: variant == 'reversed',
        ),
        textDirection: variant == 'right-to-left'
            ? TextDirection.rtl
            : TextDirection.ltr,
      );
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // Item 20 enters the slot after the last laid-out one.
      harnessOf(tester).move(20, laidOut(tester).last);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 20), isTrue);
    }, variant: axes);

    final motion = ValueVariant<String>({'motion', 'reduced motion'});
    testWidgets('a focused move to a near unbuilt slot lays out the base '
        "cache extent in the move's frame and after it, never a wider one", (
      tester,
    ) async {
      if (motion.currentValue == 'reduced motion') {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      expect(laidOut(tester).count, 21);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      harnessOf(tester).move(20, 34);
      expect(position.pixels, 800);
      await tester.pump();
      expect(laidOut(tester).count, lessThanOrEqualTo(22));
      expect(statesOf(tester, 20), contains(state));

      await tester.pump();
      expect(laidOut(tester).count, lessThanOrEqualTo(22));
      await tester.pumpAndSettle();
      expect(laidOut(tester).count, 21);
      expect(statesOf(tester, 20), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
    }, variant: motion);

    testWidgets('a second focused move the app defers into the first '
        "move's post-frame batch keeps its own State, as the first move kept "
        'its own', (tester) async {
      await _pumpNear(tester, list());
      final stateA = itemState(tester, 20);
      await focusItem(tester, 20);

      // The first move books its jump for the frame this pump builds.
      harnessOf(tester).move(20, 34);
      // The app's own deferred call: item 40, a different
      // item that frame 1 lays out, takes focus and moves far, but only
      // once frame 1's post-frame batch runs, so its jump is booked for
      // frame 2.
      late ItemState stateB;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        stateB = itemState(tester, 40);
        stateB.node.requestFocus();
        FocusManager.instance.applyFocusChangesIfNeeded();
        harnessOf(tester).move(harnessOf(tester).ids.indexOf(40), 90);
      });
      await tester.pump();

      // Frame 1 ran the first jump alone: item 20 kept its State.
      expect(statesOf(tester, 20), contains(stateA));
      await tester.pump();

      // Frame 2 runs the second jump: item 40 keeps its State too.
      expect(statesOf(tester, 40), contains(stateB));
      await tester.pumpAndSettle();
      expect(statesOf(tester, 40), contains(stateB));
      expect(FocusManager.instance.primaryFocus, same(stateB.node));
      expect(builtInView(tester, 40), isTrue);
    });
  });

  group('ReorderableListViewLayout unbuilt slots by key and screen reader', () {
    // Alt+Up from the first laid-out item, 13, or Alt+Down from the last,
    // 33, at 800 px.
    final edges = ValueVariant<String>({'Alt+Up from 13', 'Alt+Down from 33'});
    testWidgets('Alt and an arrow to a near unbuilt slot scrolls '
        'nothing in the turn of the key and keeps State and focus', (
      tester,
    ) async {
      final up = edges.currentValue == 'Alt+Up from 13';
      final id = up ? 13 : 33;
      final position = await _pumpNear(tester, const Harness(count: 200));
      final state = itemState(tester, id);
      final focused = await focusItem(tester, id);

      await altNow(
        tester,
        up ? LogicalKeyboardKey.arrowUp : LogicalKeyboardKey.arrowDown,
      );
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, id), contains(state));
      await tester.pump();
      // The list lays out the base extent: it never widens it.
      expect(laidOut(tester).count, lessThanOrEqualTo(22));
      await tester.pumpAndSettle();
      expect(statesOf(tester, id), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, id), isTrue);
    }, variant: edges);

    // With no cache extent the sliver lays out 20 to 27 at 820 px.
    final actions = ValueVariant<String>({'Move up', 'Move down'});
    testWidgets('a screen-reader move of one slot to a near unbuilt '
        'slot scrolls nothing in the turn of the action and keeps State and '
        'focus', (tester) async {
      final handle = tester.ensureSemantics();
      final up = actions.currentValue == 'Move up';
      final id = up ? 20 : 27;
      final position = await pumpScrolled(
        tester,
        const Harness(
          count: 200,
          scrollCacheExtent: ScrollCacheExtent.pixels(0),
        ),
        offset: 820,
      );
      expect(laidOut(tester), (first: 20, last: 27, count: 8));
      final state = itemState(tester, id);
      final focused = await focusItem(tester, id);

      final node = tester.getSemantics(find.byKey(ValueKey(id)));
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          CustomSemanticsAction(label: actions.currentValue!),
        ),
      );
      expect(position.pixels, 820);
      await tester.pump();

      expect(statesOf(tester, id), contains(state));
      await tester.pumpAndSettle();
      expect(statesOf(tester, id), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, id), isTrue);
      handle.dispose();
    }, variant: actions);

    testWidgets('Alt and an arrow to a far unbuilt slot scrolls nothing '
        "in the turn of the key, jumps at the next frame's start, and keeps "
        'State and focus', (tester) async {
      // 200 px items: one slot plus the margin, 400 px, exceeds the 300 px
      // viewport. The sliver lays out 2 to 6 at 800 px.
      final position = await _pumpNear(
        tester,
        Harness(
          count: 200,
          heights: {for (var id = 0; id < 200; id++) id: 200},
        ),
      );
      expect(laidOut(tester), (first: 2, last: 6, count: 5));
      final state = itemState(tester, 6);
      final focused = await focusItem(tester, 6);

      await altNow(tester, LogicalKeyboardKey.arrowDown);
      expect(position.pixels, 800);
      await tester.pump();
      expect(position.pixels, isNot(800));

      expect(statesOf(tester, 6), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 6), isTrue);
    });

    testWidgets('Alt and an arrow past an unbuilt item taller than the '
        'laid-out average falls back to the reach, and the item keeps its '
        'State and focus off screen and shows on screen', (tester) async {
      // Item 34 is 400 px, so after Alt+Down item 33 sits past the frame
      // the 40 px average lays out.
      final position = await _pumpNear(
        tester,
        const Harness(count: 200, heights: {34: 400}),
      );
      final state = itemState(tester, 33);
      final focused = await focusItem(tester, 33);

      await altNow(tester, LogicalKeyboardKey.arrowDown);
      expect(position.pixels, 800);
      await tester.pumpAndSettle();

      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 33), isTrue);
    });

    testWidgets('Alt and an arrow to an unbuilt edge slot far off '
        "jumps exactly to that edge at the next frame's start and keeps State "
        'and focus', (tester) async {
      // Item 0 is 2000 px and the rest 200 px. At 2300 px the sliver lays
      // out from slot 1, whose 200 px average puts slot 0 at 1800 px, short
      // of the start, where the exact jump lands.
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          heights: {for (var id = 0; id < 200; id++) id: id == 0 ? 2000 : 200},
        ),
        offset: 2300,
      );
      expect(laidOut(tester).first, 1);
      final state = itemState(tester, 1);
      final focused = await focusItem(tester, 1);

      await altNow(tester, LogicalKeyboardKey.arrowUp);
      expect(position.pixels, 2300);
      await tester.pump();
      expect(position.pixels, 0);

      expect(statesOf(tester, 1), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 1), isTrue);
    });

    testWidgets('a screen-reader step action a same-turn removeItem '
        'shifts to data slot 0 does not edge-jump in the turn of the action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      // With no cache extent the built range is the viewport exactly, so
      // scrolling to item 2's own top excludes slots 0 and 1 from it.
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          scrollCacheExtent: const ScrollCacheExtent.pixels(0),
          itemsController: ReorderableItemsController(),
        ),
        offset: 90,
      );
      expect(laidOut(tester).first, 2);

      // Same turn: removing data slot 0 shifts item 2 to data slot 1, so
      // its "Move up" (a step, not a start action, reading the
      // frame indices) targets data slot 0.
      harnessOf(tester).remove(0);
      final node = tester.getSemantics(find.byKey(const ValueKey(2)));
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Move up'),
        ),
      );

      expect(position.pixels, 90);
      handle.dispose();
    });

    testWidgets('when the reach after a far key move gives up, the list '
        "returns to the offset before the jump at the next frame's start and "
        'hands focus on from the slot the item left', (tester) async {
      // 200 px items and item 7 at 1200 px: the sliver lays out 2 to 6
      // at 800 px. Alt+Down on item 6 enters slot 7, so the next
      // frame's start jumps by the 200 px average to 1400, where item 7,
      // now in slot 6, leaves slot 7 at 2400, past the frame.
      final position = await _pumpNear(
        tester,
        Harness(
          count: 200,
          heights: {for (var id = 0; id < 200; id++) id: id == 7 ? 1200 : 200},
        ),
      );
      expect(laidOut(tester), (first: 2, last: 6, count: 5));
      await focusItem(tester, 6);

      await altNow(tester, LogicalKeyboardKey.arrowDown);
      expect(position.pixels, 800);
      final moves = <double>[];
      position.addListener(() => moves.add(position.pixels));
      await tester.pumpAndSettle();

      // The 200 px average still puts slot 7 at 1400, so each jump of the
      // reach, a probe that always moves to the plain edge, lands where
      // the key's jump did and the reach gives up: the list's next move
      // is back to 800, and item 7, now in the slot item 6 left,
      // takes focus.
      expect(moves.take(2), [1400, 800]);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 7');
    });

    // A later call of the key's turn: none, or an insert at index 0, before
    // the slot the item leaves, which that slot follows.
    final laterCall = ValueVariant<String>({'none', 'an insert before'});
    testWidgets('when the reach after a key move gives up, focus goes on '
        'from the slot the item left, as a later call of the turn moved it', (
      tester,
    ) async {
      // Item 32 is 400 px, laid out at 800 px: after Alt+Down on item
      // 31 it fills slot 31, so the moved item's slot, laid out before
      // the move, lies past the frame. With the list held at 800, each
      // jump of the reach springs back and the reach gives up.
      final position = await _pumpNear(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          heights: const {32: 400},
        ),
      );
      await focusItem(tester, 31);

      await altNow(tester, LogicalKeyboardKey.arrowDown);
      if (laterCall.currentValue != 'none') harnessOf(tester).insert(0, 500);
      var springs = 0;
      pinScroll(tester, 800, onSpringBack: () => springs += 1);
      await tester.pumpAndSettle();

      // Four jumps of the reach and the handoff's reveal sprang back. The
      // item after the slot item 31 left is item 32, at index 31, or at
      // 32 after the insert.
      expect(position.pixels, 800);
      expect(springs, 5);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 32');
    }, variant: laterCall);

    testWidgets('Alt+Down from item 33 at 800 lands '
        'item 34 at the bottom edge', (tester) async {
      final position = await _pumpNear(tester, const Harness(count: 1000));
      await focusItem(tester, 33);

      await alt(tester, LogicalKeyboardKey.arrowDown);

      // Slot 34's 40 px average puts its leading edge at 1360; the
      // least scroll landing from below stops at the trailing edge.
      expect(position.pixels, 1100);
      expect(builtInView(tester, 33), isTrue);
    });

    testWidgets('a moveItem far down lands the item at '
        'the bottom edge', (tester) async {
      await _pumpNear(
        tester,
        Harness(count: 1000, itemsController: ReorderableItemsController()),
      );
      await focusItem(tester, 20);

      harnessOf(tester).move(20, 70);
      await tester.pumpAndSettle();

      // Slot 70's 40 px average puts its leading edge at 2800, the
      // probe's landing; the landing reveal clamps it to the least
      // scroll from 800, its trailing edge, and the item's own
      // grow-in reveal, once settled, corrects that estimate to its
      // real bottom edge.
      final bottom = tester.getBottomLeft(find.byKey(const ValueKey(20))).dy;
      final viewBottom = tester.getBottomLeft(find.byType(Scrollable)).dy;
      expect(bottom, viewBottom);
      expect(itemInView(tester, 20), isTrue);
    });

    // The same three landings, run over a list whose items from id 30 on
    // are 60 px: Alt+Down from item 33, a far moveItem of item 20, and
    // an insertItem that shifts item 27 past the laid-out slots.
    final tallerScenes = ValueVariant<String>({
      'Alt+Down',
      'moveItem',
      'insertItem',
    });
    testWidgets('with taller items past the built ones, '
        'the landing still ends at the bottom edge', (tester) async {
      final heights = {for (var id = 30; id < 1000; id++) id: 60.0};
      late int id;
      switch (tallerScenes.currentValue) {
        case 'Alt+Down':
          id = 33;
          // Item 33's own top, 1380, sits just inside the cache past
          // the taller items from 30 on; item 34's, 1440, sits just
          // past it, unbuilt.
          await pumpScrolled(
            tester,
            Harness(count: 1000, heights: heights),
            offset: 870,
          );
          await focusItem(tester, id);
          await alt(tester, LogicalKeyboardKey.arrowDown);
        case 'moveItem':
          id = 20;
          await _pumpNear(
            tester,
            Harness(
              count: 1000,
              heights: heights,
              itemsController: ReorderableItemsController(),
            ),
          );
          await focusItem(tester, id);
          harnessOf(tester).move(20, 70);
          await tester.pumpAndSettle();
        default:
          id = 27;
          await pumpScrolled(
            tester,
            Harness(
              count: 1000,
              heights: heights,
              scrollCacheExtent: const ScrollCacheExtent.pixels(0),
              itemsController: ReorderableItemsController(),
            ),
            offset: 820,
          );
          await focusItem(tester, id);
          harnessOf(tester).insert(0, 5000);
          await tester.pumpAndSettle();
      }

      final bottom = tester.getBottomLeft(find.byKey(ValueKey(id))).dy;
      final viewBottom = tester.getBottomLeft(find.byType(Scrollable)).dy;
      expect(bottom, viewBottom);
      expect(itemInView(tester, id), isTrue);
    }, variant: tallerScenes);
  });

  group('ReorderableListViewLayout key and screen-reader moves and an app '
      'scroll listener', () {
    // The app's listener on the list's scroll position inserts item 900 at
    // index 0, through the controller and its data, on the first
    // notification it gets: the one the move's jump at the next frame's
    // start sends.
    void insertOnFirstScroll(WidgetTester tester, ScrollPosition position) {
      final harness = harnessOf(tester);
      var inserted = false;
      position.addListener(() {
        if (inserted) return;
        inserted = true;
        harness.insert(0, 900);
      });
    }

    // 200 px items with no cache extent: the sliver lays out 3 to 5 at
    // 800 px, and one slot plus the margin, 400 px, exceeds the 300 px
    // viewport, so a one-slot move of item 5 down jumps in its turn.
    Future<ScrollPosition> pumpTall(WidgetTester tester) async {
      final position = await _pumpNear(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          scrollCacheExtent: const ScrollCacheExtent.pixels(0),
          heights: {for (var id = 0; id < 200; id++) id: 200},
        ),
      );
      expect(laidOut(tester), (first: 3, last: 5, count: 3));
      return position;
    }

    testWidgets('an app insert from the scroll listener of the jump of '
        'Alt+Home lands the moved item right after the inserted one, with its '
        'State and focus', (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);
      insertOnFirstScroll(tester, position);

      await altNow(tester, LogicalKeyboardKey.home);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).ids.take(3), [900, 20, 0]);
      expect(statesOf(tester, 20), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 20), isTrue);
    });

    testWidgets('an app insert from the scroll listener of the jump of '
        'a "Move to the start" action lands the moved item right after the '
        'inserted one, with its State and focus', (tester) async {
      final handle = tester.ensureSemantics();
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);
      insertOnFirstScroll(tester, position);

      await moveAction(tester, 20, 'Move to the start');

      expect(harnessOf(tester).ids.take(3), [900, 20, 0]);
      expect(statesOf(tester, 20), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 20), isTrue);
      handle.dispose();
    });

    testWidgets('an app insert from the scroll listener of the far '
        'jump of Alt+Down lands the moved item right after the item it '
        'passed, with its State and focus', (tester) async {
      final position = await pumpTall(tester);
      final state = itemState(tester, 5);
      final focused = await focusItem(tester, 5);
      insertOnFirstScroll(tester, position);

      await altNow(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      final ids = harnessOf(tester).ids;
      expect(ids.first, 900);
      expect(ids.sublist(6, 9), [6, 5, 7]);
      expect(statesOf(tester, 5), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 5), isTrue);
    });

    testWidgets('an app insert from the scroll listener of the far '
        'jump of a "Move down" action lands the moved item right after '
        'the item it passed, with its State and focus', (tester) async {
      final handle = tester.ensureSemantics();
      final position = await pumpTall(tester);
      final state = itemState(tester, 5);
      final focused = await focusItem(tester, 5);
      insertOnFirstScroll(tester, position);

      await moveAction(tester, 5, 'Move down');

      final ids = harnessOf(tester).ids;
      expect(ids.first, 900);
      expect(ids.sublist(6, 9), [6, 5, 7]);
      expect(statesOf(tester, 5), contains(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 5), isTrue);
      handle.dispose();
    });

    testWidgets('an app that takes the moved item out of the data and '
        'the controller from onReorderItem of Alt+End leaves no jump and '
        'throws nothing after the frame', (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      await focusItem(tester, 20);
      final harness = harnessOf(tester)
        ..onMove = (_, to) => harnessOf(tester).remove(to);

      await altNow(tester, LogicalKeyboardKey.end);

      expect(position.pixels, 800);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(harness.ids.contains(20), isFalse);
    });
  });

  void keptAliveSlotsTests() {
    // Item 5 keeps itself alive: shown once at 0 px, it stays mounted
    // after the list scrolls to 800 px, outside the sliver's child list.
    Future<ScrollPosition> pumpKeptAlive(WidgetTester tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          keepAliveIds: const {5},
        ),
        offset: 0,
      );
      position.jumpTo(800);
      await tester.pump();
      expect(statesOf(tester, 5), hasLength(1));
      expect(laidOut(tester), (first: 13, last: 33, count: 21));
      return position;
    }

    testWidgets('a kept-alive item never counts as built, so a far move '
        "into its slot jumps at the next frame's start and keeps its State", (
      tester,
    ) async {
      final position = await pumpKeptAlive(tester);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      harnessOf(tester).move(20, 5);
      expect(position.pixels, 800);
      await tester.pump();
      expect(position.pixels, isNot(800));

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('a kept-alive item never counts as built, so it never '
        "stops a near move's jump at the next frame's start", (tester) async {
      final position = await pumpKeptAlive(tester);
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // After the insert item 20 sits at index 21 and enters slot 34.
      harnessOf(tester)
        ..insert(8, 9000)
        ..move(21, 33);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 20), contains(state));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
    });
  }

  group(
    'ReorderableListViewLayout unbuilt slots and kept-alive items',
    keptAliveSlotsTests,
  );

  group('ReorderableListViewLayout unbuilt slot and a focus the app moves', () {
    testWidgets('a focus the app moves in the turn of a near move '
        "stays, the list skips the move's jump, and the moved item is not kept "
        'alive', (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      final state = itemState(tester, 20);
      await focusItem(tester, 20);
      final other = itemState(tester, 21).node;

      harnessOf(tester).move(20, 34);
      other.requestFocus();
      expect(position.pixels, 800);
      await tester.pump();

      // Counted as unfocused, item 20 keeps no State in slot 35.
      expect(laidOut(tester).last, lessThanOrEqualTo(33));
      expect(statesOf(tester, 20), isNot(contains(state)));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(builtInView(tester, 21), isTrue);
      expect(position.pixels, 800);
    });

    testWidgets('a focus the app moves in the turn of a far move stays, '
        "and the list skips the move's jump at the next frame's start", (
      tester,
    ) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      await focusItem(tester, 20);
      final other = itemState(tester, 21).node;
      final moves = <double>[];
      position.addListener(() => moves.add(position.pixels));

      harnessOf(tester).move(20, 70);
      other.requestFocus();
      expect(position.pixels, 800);
      await tester.pump();

      expect(moves, isEmpty);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(builtInView(tester, 21), isTrue);
      expect(position.pixels, 800);
    });

    testWidgets('a far move of a second item the app focuses in the '
        "same turn as a first item's far move keeps the second item's own "
        "jump, not the first's offset", (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      await focusItem(tester, 20);
      final otherState = itemState(tester, 21);
      final other = otherState.node;

      // Both far moves run before any frame: the first (item 20) queues
      // its own origin, 800; the app then focuses item 21 and moves it
      // far too, queuing an origin that is already item 20's jumped
      // offset, not 800.
      harnessOf(tester).move(20, 70);
      other.requestFocus();
      // The app's own focus change lands in the focus tree before the
      // next moveItem call reads hasFocus, as it would after a real
      // frame's focus-change pass.
      FocusManager.instance.applyFocusChangesIfNeeded();
      harnessOf(tester).move(harnessOf(tester).ids.indexOf(21), 80);
      await tester.pump();

      // Item 21's own jump stays, at its own estimate: the frame never
      // reverts to item 20's origin of 800, which would scroll item
      // 21 back off screen. The landing reveal that follows the jump
      // commits at the next frame's start and clamps the estimate to the
      // least scroll from item 21's own origin that shows the box the
      // item settles in, 40 px short of it.
      // The list commits its scroll at the next frame's start.
      await tester.pump();
      expect(position.pixels, 2940.0);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(statesOf(tester, 21), contains(otherState));
      expect(builtInView(tester, 21), isTrue);
    });

    testWidgets('a far move of a first item the app refocuses after a '
        "second item's far move in the same turn runs only the first item's "
        "jump at the next frame's start, toward its slot after both calls", (
      tester,
    ) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      final aState = itemState(tester, 20);
      final a = await focusItem(tester, 20);
      final b = itemState(tester, 21).node;

      // Both far moves run before any frame and each books a jump; the
      // app then puts focus back on item 20 before the frame runs.
      harnessOf(tester).move(20, 70);
      b.requestFocus();
      FocusManager.instance.applyFocusChangesIfNeeded();
      harnessOf(tester).move(harnessOf(tester).ids.indexOf(21), 80);
      a.requestFocus();
      FocusManager.instance.applyFocusChangesIfNeeded();
      expect(position.pixels, 800);
      await tester.pump();

      // Item 21's jump is skipped, since the app took its focus; item
      // 20's probe runs toward index 69, where item 21's move from
      // before it left it, by the 40 px average.
      expect(position.pixels, 69 * 40.0);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(a));
      expect(statesOf(tester, 20), contains(aState));
      expect(builtInView(tester, 20), isTrue);
    });

    testWidgets('three far moves in one turn, with the app refocusing '
        "the middle item, run only the middle item's jump at the next frame's "
        'start', (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      final bState = itemState(tester, 21);
      await focusItem(tester, 20);
      final b = bState.node;
      final c = itemState(tester, 22).node;

      // Three far moves run before any frame, each booking a jump. The
      // app then puts focus back on item 21, the middle move, before the
      // frame runs.
      harnessOf(tester).move(20, 70);
      b.requestFocus();
      FocusManager.instance.applyFocusChangesIfNeeded();
      harnessOf(tester).move(harnessOf(tester).ids.indexOf(21), 80);
      c.requestFocus();
      FocusManager.instance.applyFocusChangesIfNeeded();
      harnessOf(tester).move(harnessOf(tester).ids.indexOf(22), 90);
      b.requestFocus();
      FocusManager.instance.applyFocusChangesIfNeeded();
      expect(position.pixels, 800);
      await tester.pump();

      // Only item 21's probe jump runs, toward index 79, where item
      // 22's move from before it left it, by the 40 px average.
      expect(position.pixels, 79 * 40.0);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(b));
      expect(statesOf(tester, 21), contains(bState));
      expect(builtInView(tester, 21), isTrue);
    });

    testWidgets('a focus the app moves in the turn of Alt+Down to a '
        "near unbuilt slot stays, the list skips the move's jump, and the "
        'moved item is not kept alive', (tester) async {
      final position = await _pumpNear(tester, const Harness(count: 200));
      final state = itemState(tester, 33);
      await focusItem(tester, 33);
      final other = itemState(tester, 21).node;
      harnessOf(tester).onMove = (_, _) => other.requestFocus();

      await altNow(tester, LogicalKeyboardKey.arrowDown);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 33), isNot(contains(state)));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(builtInView(tester, 21), isTrue);
      expect(position.pixels, 800);
    });

    testWidgets('a focus the app moves in the turn of a far Alt+Down '
        "stays, and the list skips the move's jump at the next frame's start", (
      tester,
    ) async {
      // 200 px items: the sliver lays out 2 to 6 at 800 px, and one slot
      // plus the margin exceeds the viewport, so Alt+Down on 6 jumps.
      final position = await _pumpNear(
        tester,
        Harness(
          count: 200,
          heights: {for (var id = 0; id < 200; id++) id: 200},
        ),
      );
      await focusItem(tester, 6);
      final other = itemState(tester, 4).node;
      harnessOf(tester).onMove = (_, _) => other.requestFocus();

      await altNow(tester, LogicalKeyboardKey.arrowDown);
      expect(position.pixels, 800);
      await tester.pump();

      expect(position.pixels, 800);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(builtInView(tester, 4), isTrue);
      expect(position.pixels, 800);
    });

    testWidgets('a focus the app moves in the turn of a screen-reader '
        "move to a near unbuilt slot stays, the list skips the move's jump, "
        'and the moved item is not kept alive', (tester) async {
      final handle = tester.ensureSemantics();
      // With no cache extent the sliver lays out 20 to 27 at 820 px.
      final position = await pumpScrolled(
        tester,
        const Harness(
          count: 200,
          scrollCacheExtent: ScrollCacheExtent.pixels(0),
        ),
        offset: 820,
      );
      final state = itemState(tester, 27);
      await focusItem(tester, 27);
      final other = itemState(tester, 21).node;
      harnessOf(tester).onMove = (_, _) => other.requestFocus();

      final node = tester.getSemantics(find.byKey(const ValueKey(27)));
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Move down'),
        ),
      );
      expect(position.pixels, 820);
      await tester.pump();

      expect(statesOf(tester, 27), isNot(contains(state)));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(builtInView(tester, 21), isTrue);
      expect(position.pixels, 820);
      handle.dispose();
    });

    testWidgets('a focus the app moves in the turn of a far '
        "screen-reader move stays, and the list skips the move's jump at the "
        "next frame's start", (tester) async {
      final handle = tester.ensureSemantics();
      // 200 px items with no cache extent: the sliver lays out 4 and 5
      // at 850 px, the built range the viewport itself, so the first
      // built item has a semantics node, and one slot plus the margin
      // past it exceeds the viewport, the far path the Alt+Down case
      // above proves.
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          heights: {for (var id = 0; id < 200; id++) id: 200},
          scrollCacheExtent: const ScrollCacheExtent.pixels(0),
        ),
        offset: 850,
      );
      await focusItem(tester, 4);
      final other = itemState(tester, 5).node;
      harnessOf(tester).onMove = (_, _) => other.requestFocus();

      final node = tester.getSemantics(find.byKey(const ValueKey(4)));
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Move up'),
        ),
      );
      expect(position.pixels, 850);
      await tester.pump();

      expect(position.pixels, 850);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(position.pixels, 850);
      handle.dispose();
    });

    // The node the app focuses outside the list: a plain node or a bare scope.
    final outsideKinds = ValueVariant<String>({'node', 'scope'});
    testWidgets('a focus the app moves outside the list, to a node or a bare '
        'scope, in the turn of Alt+Down to a built slot stays, and the list '
        'never pulls it back', (tester) async {
      final isScope = outsideKinds.currentValue == 'scope';
      final outsideNode = FocusNode(debugLabel: 'outside');
      final outsideScope = FocusScopeNode(debugLabel: 'outside scope');
      addTearDown(outsideNode.dispose);
      addTearDown(outsideScope.dispose);
      final outside = isScope ? outsideScope : outsideNode;
      await tester.pumpWidget(
        app(
          Column(
            children: [
              if (isScope)
                FocusScope(node: outsideScope, child: const SizedBox())
              else
                Focus(focusNode: outsideNode, child: const SizedBox()),
              const Expanded(child: Harness(count: 5)),
            ],
          ),
        ),
      );
      await focusItem(tester, 2);
      _harnessA(tester).onMove = (_, _) => outside.requestFocus();

      await alt(tester, LogicalKeyboardKey.arrowDown);

      expect(FocusManager.instance.primaryFocus, same(outside));
    }, variant: outsideKinds);

    testWidgets('a focus the app moves outside the list in the turn of '
        'Alt+Down to a near unbuilt slot stays, and the list never pulls it '
        'back', (tester) async {
      final outside = FocusNode(debugLabel: 'outside');
      addTearDown(outside.dispose);
      await tester.pumpWidget(
        app(
          Column(
            children: [
              Focus(focusNode: outside, child: const SizedBox()),
              const Expanded(child: Harness(count: 200)),
            ],
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(800);
      await tester.pump();
      final state = itemState(tester, 33);
      await focusItem(tester, 33);
      _harnessA(tester).onMove = (_, _) => outside.requestFocus();

      await altNow(tester, LogicalKeyboardKey.arrowDown);
      expect(position.pixels, 800);
      await tester.pump();

      expect(statesOf(tester, 33), isNot(contains(state)));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(outside));
      expect(position.pixels, 800);
    });
  });

  group('ReorderableListViewLayout two or more moveItem calls on one focused '
      "key in one turn re-aim the move's jump", () {
    testWidgets('a second moveItem call on the key the first call '
        "moved re-aims the frame-start jump to the second call's slot, "
        "laid out in the move's own frame, with no reach a later frame "
        'corrects', (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      await focusItem(tester, 20);

      harnessOf(tester)
        ..move(20, 70)
        ..move(70, 80);
      expect(position.pixels, 800);
      await tester.pump();

      // The second call's own slot by the built items' average extent,
      // not the first call's 70, and not left at 800 for a later
      // frame's reach to correct: a later move re-aims the booked
      // target, so the one frame-start jump already lands the
      // item in view.
      // The list commits its scroll at the next frame's start, showing
      // the box the item settles in: once it settles it shows whole with
      // no later scroll.
      await tester.pump();
      expect(position.pixels, 2940.0);
      await tester.pumpAndSettle();
      expect(position.pixels, 2940.0);
      expect(builtInView(tester, 20), isTrue);
    });

    testWidgets('a third moveItem call on the same key re-aims the '
        "frame-start jump again, to the third call's slot, in the move's "
        'own frame', (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      await focusItem(tester, 20);

      harnessOf(tester)
        ..move(20, 70)
        ..move(70, 80)
        ..move(80, 90);
      expect(position.pixels, 800);
      await tester.pump();

      // The list commits its scroll at the next frame's start, showing
      // the box the item settles in: once it settles it shows whole with
      // no later scroll.
      await tester.pump();
      expect(position.pixels, 3340.0);
      await tester.pumpAndSettle();
      expect(position.pixels, 3340.0);
      expect(builtInView(tester, 20), isTrue);
    });
  });

  group('ReorderableListViewLayout items framed by key', () {
    testWidgets('two items moved in one turn to slots the frame does not '
        'build, a focused one and one the app keeps alive, both keep their '
        'State', (tester) async {
      final controller = ReorderableItemsController();
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 1000,
          itemsController: controller,
          keepAliveIds: const {21},
        ),
        offset: 600,
      );
      final focusedState = itemState(tester, 20)..expanded = true;
      final keptState = itemState(tester, 21)..expanded = true;
      await focusItem(tester, 20);

      harnessOf(tester)
        ..move(20, 60)
        ..move(20, 80);
      await tester.pumpAndSettle();
      expect(statesOf(tester, 20), [same(focusedState)]);
      position.jumpTo(80 * 40.0 - 100);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(itemState(tester, 21), same(keptState));
      expect(keptState.expanded, isTrue);
      expect(focusedState.expanded, isTrue);
    });

    testWidgets('under each extent, none, itemExtent, itemExtentBuilder, and '
        'prototypeItem, the list lays every slot out at that extent and a '
        'focused item a raw move takes far keeps its State', (tester) async {
      final harnesses = [
        const Harness(key: ValueKey('none'), count: 200, appIndex: true),
        const Harness(
          key: ValueKey('itemExtent'),
          count: 200,
          itemExtent: 40,
          appIndex: true,
        ),
        Harness(
          key: const ValueKey('itemExtentBuilder'),
          count: 200,
          itemExtentBuilder: (index, dimensions) => 40,
          appIndex: true,
        ),
        const Harness(
          key: ValueKey('prototypeItem'),
          count: 200,
          prototypeItem: SizedBox(width: 40, height: 40),
          appIndex: true,
        ),
      ];
      for (final harness in harnesses) {
        await tester.pumpWidget(app(harness));
        final state = itemState(tester, 1);
        await focusItem(tester, 1);
        expect(offsetBetween(tester, 2, 3), 40);

        harnessOf(tester).moveData(1, 80);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(statesOf(tester, 1), [same(state)]);
        expect(FocusManager.instance.primaryFocus, same(state.node));
      }
    });

    testWidgets('an unfocused item the app keeps alive keeps its State '
        'through a moveItem to a slot the frame does not build: its keep-alive '
        'follows it to its new slot', (tester) async {
      final controller = ReorderableItemsController();
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 1000,
          itemsController: controller,
          keepAliveIds: const {20},
        ),
        offset: 600,
      );
      final state = itemState(tester, 20)..expanded = true;

      harnessOf(tester).move(20, 60);
      await tester.pumpAndSettle();
      expect(state.mounted, isTrue);
      position.jumpTo(60 * 40.0 - 100);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(itemState(tester, 20), same(state));
      expect(state.expanded, isTrue);
      expect(state.widget.index, 60);
    });
  });

  void parkedItemTests() {
    testWidgets('a node that takes focus while a focused item waits off '
        'screen ends its park, so the item, never laid out, leaves with its '
        'State', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 200, itemsController: controller)),
      );
      final state = itemState(tester, 0);
      final other = itemState(tester, 2).node;
      await focusItem(tester, 0);
      // Held at 0, the list never lays the new slot out, so the item stays
      // parked off screen while the reach runs.
      pinScroll(tester, 0);
      harnessOf(tester)
        ..remove(0)
        ..insert(199, 0);
      await tester.pump();
      expect(statesOf(tester, 0), [same(state)]);

      other.requestFocus();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(state.mounted, isFalse);
    });

    // A list shape the parked item's element follows its key in, and the
    // plain list.
    final shapes = ValueVariant<String>({
      'plain',
      'itemExtent',
      'itemExtentBuilder',
      'prototypeItem',
      'reversed',
      'horizontal',
      'right-to-left',
    });
    testWidgets('a focused item the app takes out and puts back far down '
        'waits off screen with its State and focus, then shows, on each list '
        'shape and extent', (tester) async {
      final shape = shapes.currentValue!;
      final horizontal = shape == 'horizontal' || shape == 'right-to-left';
      await returnFocused(
        tester,
        Harness(
          count: 100,
          itemsController: ReorderableItemsController(),
          axis: horizontal ? Axis.horizontal : Axis.vertical,
          reverse: shape == 'reversed',
          itemExtent: shape == 'itemExtent' ? 40 : null,
          itemExtentBuilder: shape == 'itemExtentBuilder'
              ? (index, dimensions) => 40
              : null,
          prototypeItem: shape == 'prototypeItem'
              ? const SizedBox(width: 40, height: 40)
              : null,
        ),
        offset: 0,
        id: 0,
        slot: 99,
        textDirection: shape == 'right-to-left'
            ? TextDirection.rtl
            : TextDirection.ltr,
      );
      final state = statesOf(tester, 0).single..expanded = true;
      final focused = FocusManager.instance.primaryFocus;
      await tester.pump();
      expect(laidOut(tester).last, lessThan(99));
      expect(statesOf(tester, 0), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(focused));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 0), [same(state)]);
      expect(state.expanded, isTrue);
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 0), isTrue);
    }, variant: shapes);

    testWidgets('an insertItem before an item that waits off screen '
        'carries its kept-alive State to its new index, until the reach gives '
        'up and hands focus on', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 200, itemsController: controller)),
      );
      final state = itemState(tester, 0);
      await focusItem(tester, 0);
      // Held at 0, the list never lays the new slot out, so the item stays
      // parked off screen until the reach gives up.
      pinScroll(tester, 0);
      harnessOf(tester)
        ..remove(0)
        ..insert(199, 0);
      await tester.pump();
      expect(statesOf(tester, 0), [same(state)]);

      harnessOf(tester).insert(0, 900);
      await tester.pump();
      expect(statesOf(tester, 0), [same(state)]);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids[200], 0);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 900');
    });

    testWidgets('on a lazy list whose unbuilt items run taller than the '
        'built ones, Alt+End moves the focused item to the last slot with its '
        'State and focus, and shows it', (tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          heights: {for (var id = 70; id < 200; id += 1) id: 120},
        ),
        offset: 1000,
      );
      final state = itemState(tester, 25)..expanded = true;
      final focused = await focusItem(tester, 25);

      await alt(tester, LogicalKeyboardKey.end);

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids.last, 25);
      expect(statesOf(tester, 25), [same(state)]);
      expect(state.expanded, isTrue);
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(position.pixels, position.maxScrollExtent);
      expect(builtInView(tester, 25), isTrue);
    });

    testWidgets('an item-count change with no call while a focused '
        'item waits off screen for its slot ends its State and hands focus '
        'on, and with the app index follows the item by its key', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 200, itemsController: controller)),
      );
      final state = itemState(tester, 0);
      await focusItem(tester, 0);
      harnessOf(tester)
        ..remove(0)
        ..insert(199, 0);
      await tester.pump();
      expect(statesOf(tester, 0), [same(state)]);

      harnessOf(tester).removeData(5);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      if (harnessesUseAppIndex) {
        // Rerun with the app's index: the count change ends no follow, so
        // the item shows at its slot with its State and focus.
        expect(statesOf(tester, 0), [same(state)]);
        expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 0');
        expect(builtInView(tester, 0), isTrue);
        return;
      }
      expect(state.mounted, isFalse);
      final primary = FocusManager.instance.primaryFocus;
      expect(primary?.debugLabel, startsWith('item '));
      expect(primary?.debugLabel, isNot('item 0'));
    });

    testWidgets(
      'a moveItem of the item that waits off screen keeps it '
      'alive for its new slot, with its State and focus, and shows it there',
      (tester) async {
        final controller = ReorderableItemsController();
        await tester.pumpWidget(
          app(Harness(count: 200, itemsController: controller)),
        );
        final state = itemState(tester, 0)..expanded = true;
        final focused = await focusItem(tester, 0);
        harnessOf(tester)
          ..remove(0)
          ..insert(199, 0);
        await tester.pump();
        expect(statesOf(tester, 0), [same(state)]);

        harnessOf(tester).move(199, 150);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(harnessOf(tester).ids[150], 0);
        expect(statesOf(tester, 0), [same(state)]);
        expect(state.expanded, isTrue);
        expect(FocusManager.instance.primaryFocus, same(focused));
        expect(builtInView(tester, 0), isTrue);
      },
    );
  }

  group('ReorderableListViewLayout parked moved item', parkedItemTests);

  group("ReorderableListViewLayout jumps at the next frame's start", () {
    /// Pumps 200 items scrolled to 1000 px, items 25 to 32 in view, with
    /// item 25 focused; [moves] records each scroll offset from then on.
    Future<ScrollPosition> pumpFocused(
      WidgetTester tester,
      List<double> moves,
    ) async {
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 1000,
      );
      await focusItem(tester, 25);
      position.addListener(() => moves.add(position.pixels));
      return position;
    }

    // A move to the end: by Alt+End, or by the "Move to the end" action.
    final endMove = ValueVariant<String>({'Alt+End', 'Move to the end'});
    testWidgets('a focus the app moves to another item in '
        'onReorderItem of a move to the end stays where the app put it, in '
        'view, and the list never scrolls', (tester) async {
      final handle = tester.ensureSemantics();
      final moves = <double>[];
      await pumpFocused(tester, moves);
      final other = itemState(tester, 30).node;
      harnessOf(tester).onMove = (_, _) => other.requestFocus();

      if (endMove.currentValue == 'Alt+End') {
        await alt(tester, LogicalKeyboardKey.end);
      } else {
        await moveAction(tester, 25, 'Move to the end');
      }

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids.last, 25);
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(builtInView(tester, 30), isTrue);
      expect(moves, isEmpty);
      handle.dispose();
    }, variant: endMove);

    testWidgets('a focus the app moves to another item in '
        'onReorderItem of Alt+Home stays where the app put it, in view, and '
        'the list never scrolls', (tester) async {
      final moves = <double>[];
      await pumpFocused(tester, moves);
      final other = itemState(tester, 30).node;
      harnessOf(tester).onMove = (_, _) => other.requestFocus();

      await alt(tester, LogicalKeyboardKey.home);

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids.first, 25);
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(builtInView(tester, 30), isTrue);
      expect(moves, isEmpty);
    });

    testWidgets('the scroll offset read in onReorderItem of Alt+End has '
        "not moved; the list jumps to the end at the next frame's start and "
        'keeps the item State and focus', (tester) async {
      final moves = <double>[];
      final position = await pumpFocused(tester, moves);
      final state = itemState(tester, 25);
      final focused = FocusManager.instance.primaryFocus;
      double? read;
      harnessOf(tester).onMove = (_, _) => read = position.pixels;

      await altNow(tester, LogicalKeyboardKey.end);
      expect(read, 1000);
      expect(position.pixels, 1000);
      await tester.pump();
      expect(moves.first, position.maxScrollExtent);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 25), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 25), isTrue);
    });

    testWidgets('the scroll offset read right after a '
        "far moveItem has not moved; the probe moves it at the next frame's "
        'start, before that frame builds, and the landing reveal then '
        "corrects it to the least scroll at the following frame's start", (
      tester,
    ) async {
      double? atBuild;
      var armed = false;
      final position = await _pumpNear(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          // The first build of an item inside the list, past the body's
          // own reads of the data.
          onItemBuild: (context) {
            final pixels = Scrollable.maybeOf(context)?.position.pixels;
            if (armed && pixels != null) atBuild ??= pixels;
          },
        ),
      );
      await focusItem(tester, 20);
      armed = true;

      harnessOf(tester).move(20, 70);
      expect(position.pixels, 800);
      await tester.pump();

      // The probe's plain-edge jump moves the list before the frame
      // builds slot 70, landing at its leading edge, 2800: the
      // build sees it there, not at 800. The landing reveal then commits
      // at the following frame's start, clamping to the least scroll
      // from 800 that shows the box the item settles in, its trailing
      // edge, so the offset read after that frame has moved again, past
      // where the build saw it.
      expect(atBuild, 2800.0);
      // The list commits its scroll at the next frame's start.
      await tester.pump();
      expect(position.pixels, 2540.0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(builtInView(tester, 20), isTrue);
    });
  });

  group('ReorderableListViewLayout handoff away from the laid-out items', () {
    testWidgets('when the app takes a moved item out before the frame '
        'whose jump would reach its slot, the list reaches toward the gap and '
        'hands focus to an item laid out there, so focus is never lost', (
      tester,
    ) async {
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 1000,
      );
      await focusItem(tester, 25);

      await altNow(tester, LogicalKeyboardKey.end);
      harnessOf(tester).remove(199);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids.contains(25), isFalse);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 199');
      expect(builtInView(tester, 199), isTrue);
      expect(position.pixels, greaterThan(1000));
    });

    testWidgets('an item the app keeps alive off screen beside the gap '
        'of a removed focused item is never the handoff target: the list '
        'reaches the gap and focus goes to an item laid out there', (
      tester,
    ) async {
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          keepAliveIds: const {5, 6},
        ),
        offset: 100,
      );
      await focusItem(tester, 6);
      position.jumpTo(800);
      await tester.pump();
      expect(laidOut(tester).first, greaterThan(6));
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 6');

      harnessOf(tester).remove(6);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 7');
      final laid = laidOut(tester);
      expect(laid.first, lessThanOrEqualTo(6));
      expect(laid.last, greaterThanOrEqualTo(6));
    });

    testWidgets('when the reach toward the gap gives up, focus goes to '
        'the laid-out item nearest the gap, on a list with no Tab stop of its '
        'own', (tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          focusable: false,
        ),
        offset: 1000,
      );
      await focusItem(tester, 25);
      // Held at 1000, the list never lays out the gap at the end, so the
      // reach gives up after its frames.
      pinScroll(tester, 1000);

      await altNow(tester, LogicalKeyboardKey.end);
      harnessOf(tester).remove(199);
      await tester.pumpAndSettle();

      final harness = harnessOf(tester);
      final laid = laidOut(tester);
      expect(tester.takeException(), isNull);
      expect(position.pixels, 1000);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'item ${harness.ids[laid.last]}',
      );
    });
  });

  group('ReorderableListViewLayout given findChildIndexCallback', () {
    setUp(() => harnessesUseAppIndex = true);
    tearDown(() => harnessesUseAppIndex = false);
    group('moveItem', moveItemTests);
    group('unbuilt slots and kept-alive items', keptAliveSlotsTests);
    group('parked moved item', parkedItemTests);
  });

  group('ReorderableListViewLayout far moves, drops, and focus by input', () {
    testWidgets('a move of the first laid-out item ends the '
        'leaving item above the cache origin with no item on screen moving', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Harness(count: 200, itemsController: ReorderableItemsController()),
          theme: normalTheme(const Duration(seconds: 2)),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(800);
      await tester.pump();
      // Item 13 sits at the cache origin, 550; its exit shrinks there.
      harnessOf(tester).remove(13);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // The exit now lies wholly above the cache origin, 590, and item
      // 14 is the first laid-out item.
      position.jumpTo(840);
      await tester.pump();
      expect(laidOut(tester).first, 14);
      final top = topOf(tester, 22);

      harnessOf(tester).move(13, 63);
      await tester.pump();

      expect(topOf(tester, 22), top);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    // from, to, and an item on screen that neither slot's motion moves.
    final earlyMoves = ValueVariant<(int, int, int)>({
      (1, 7, 23),
      (2, 12, 23),
      (2, 13, 23),
      (2, 22, 23),
      (2, 14, 23),
      (7, 13, 23),
      (20, 12, 23),
      (20, 13, 23),
      (35, 29, 40),
      (35, 30, 40),
    });
    testWidgets('a moveItem whose closing gap or target '
        'lies before the laid-out range moves no item on screen', (
      tester,
    ) async {
      final (from, to, still) = earlyMoves.currentValue!;
      await _expectStillThrough(
        tester,
        still,
        (harness) => harness.move(from, to),
      );
    }, variant: earlyMoves);

    // Two moveItem calls of one turn, the first item the last frame laid
    // out being 13, and an item on screen that neither call moves.
    final earlyTurns = ValueVariant<((int, int), (int, int), int)>({
      ((2, 50), (60, 12), 23),
      ((2, 50), (3, 11), 23),
      ((100, 13), (2, 50), 23),
      ((2, 12), (3, 11), 23),
      ((2, 50), (4, 12), 23),
      ((2, 50), (5, 13), 23),
      ((20, 13), (2, 50), 23),
    });
    testWidgets('a turn whose moveItem calls end an unbuilt item just before '
        'the laid-out range moves no item on screen', (tester) async {
      final ((from, to), (nextFrom, nextTo), still) = earlyTurns.currentValue!;
      await _expectStillThrough(
        tester,
        still,
        (harness) => harness
          ..move(from, to)
          ..move(nextFrom, nextTo),
      );
    }, variant: earlyTurns);

    testWidgets('a turn whose second moveItem call moves an item the app keeps '
        'alive before the laid-out range moves no item on screen', (
      tester,
    ) async {
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          keepAliveIds: const {5},
        ),
        offset: 100,
      );
      position.jumpTo(800);
      await tester.pump();
      final top = topOf(tester, 23);

      // Item 5, kept alive, sits at index 4 once item 2 moves away.
      harnessOf(tester)
        ..move(2, 50)
        ..move(4, 11);
      await tester.pump();
      expect(topOf(tester, 23), top);
      await tester.pump(const Duration(milliseconds: 100));
      expect(topOf(tester, 23), top);
      await tester.pumpAndSettle();
      expect(topOf(tester, 23), top);
    });

    testWidgets('a turn of three moveItem calls that end before an item on '
        'screen moves no item on screen', (tester) async {
      await _expectStillThrough(
        tester,
        14,
        (harness) => harness
          ..move(4, 3)
          ..move(3, 4)
          ..move(1, 3),
      );
    });

    final reversed = ValueVariant<bool>({false, true});
    testWidgets('a reveal of a moved item mid grow-in shows the box it '
        'settles in, so the item comes to rest at the edge it entered from', (
      tester,
    ) async {
      final reverse = reversed.currentValue!;
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          reverse: reverse,
        ),
        offset: 800,
      );
      harnessOf(tester).move(2, 30);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      tester
          .renderObject(find.byKey(const ValueKey(2), skipOffstage: false))
          .showOnScreen();
      await tester.pumpAndSettle();

      final item = tester.getRect(find.byKey(const ValueKey(2)));
      final view = tester.getRect(find.byType(Scrollable));
      expect(
        reverse ? item.top : item.bottom,
        reverse ? view.top : view.bottom,
      );
    }, variant: reversed);

    testWidgets('on a reversed list a moveItem with an end off screen holds '
        'each item past both slots still', (tester) async {
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          reverse: true,
        ),
        offset: 800,
      );
      final top = topOf(tester, 23);

      harnessOf(tester).move(2, 13);
      await tester.pump();
      expect(topOf(tester, 23), top);
      await tester.pump(const Duration(milliseconds: 100));
      expect(topOf(tester, 23), top);
      await tester.pumpAndSettle();
      expect(topOf(tester, 23), top);
    });

    testWidgets('a scroll in the middle of a moveItem with an end off screen '
        'moves the item past both slots by the scroll alone', (tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      final top = topOf(tester, 23);

      harnessOf(tester).move(2, 13);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      position.jumpTo(position.pixels + 40);
      await tester.pump();
      expect(topOf(tester, 23), top - 40);
      await tester.pumpAndSettle();
      expect(topOf(tester, 23), top - 40);
    });

    testWidgets('a moveItem whose closing gap leaves the laid-out range near '
        "the list's start, under a caller grow-in that lags it, holds the "
        'items past both slots still from then on', (tester) async {
      await pumpScrolled(
        tester,
        Harness(
          count: 40,
          itemsController: ReorderableItemsController(),
          itemTransitionBuilder: (context, animation, child) => SizeTransition(
            sizeFactor: CurvedAnimation(
              parent: animation,
              curve: const Interval(0.8, 1),
            ),
            child: child,
          ),
        ),
        offset: 280,
      );

      harnessOf(tester).move(0, 9);
      await tester.pump();
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 30));
      }
      final top = topOf(tester, 12);
      await tester.pumpAndSettle();
      expect(topOf(tester, 12), top);
    });

    testWidgets('a moveItem under a caller transition that does not size the '
        'item never scrolls the list', (tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 40,
          itemsController: ReorderableItemsController(),
          itemTransitionBuilder: (context, animation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
        offset: 0,
      );

      harnessOf(tester).move(0, 3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(position.pixels, 0);
      await tester.pumpAndSettle();
      expect(position.pixels, 0);
    });

    // A call of a later turn that lands mid-motion before the laid-out
    // range, and what it moves the items on screen by: an insert or a
    // remove there moves them one slot, a move there none.
    final midMotionCalls = ValueVariant<(String, double)>({
      ('insertItem', 40),
      ('removeItem', -40),
      ('moveItem', 0),
    });
    testWidgets('a call of a later turn in the middle of a moveItem with an '
        'end off screen moves the items past both slots by that call alone', (
      tester,
    ) async {
      final (call, shift) = midMotionCalls.currentValue!;
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      final top = topOf(tester, 23);

      harnessOf(tester).move(2, 20);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(topOf(tester, 23), top);
      final harness = harnessOf(tester);
      switch (call) {
        case 'insertItem':
          harness.insert(0, 500);
        case 'removeItem':
          harness.remove(0);
        default:
          harness.move(0, 1);
      }
      await tester.pump();
      expect(topOf(tester, 23), top + shift);
      await tester.pump(const Duration(milliseconds: 50));
      expect(topOf(tester, 23), top + shift);
      await tester.pumpAndSettle();
      expect(topOf(tester, 23), top + shift);
    }, variant: midMotionCalls);

    testWidgets('a reveal of a moved item mid grow-in inside an outer '
        'scroll view shows the box it settles in at every level', (
      tester,
    ) async {
      final outer = ScrollController();
      addTearDown(outer.dispose);
      await tester.pumpWidget(
        app(
          ListView(
            controller: outer,
            children: [
              const SizedBox(height: 100),
              SizedBox(
                height: 300,
                child: Harness(
                  count: 50,
                  itemsController: ReorderableItemsController(),
                ),
              ),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      );
      outer.jumpTo(145);
      await tester.pump();
      final node = itemState(tester, 0).node;

      harnessOf(tester).move(0, 1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      revealInViewports(node);
      await tester.pumpAndSettle();

      final view = tester.getRect(find.byType(Scrollable).first);
      final item = tester.getRect(find.byKey(const ValueKey(0)));
      expect(view.intersect(item), item);
    });

    // The cache extent, and a move up whose closing gap straddles the end
    // of the laid-out range and of the view at offset 800. Under a cache
    // band the gap lies past the view and moves nothing on screen.
    final straddlingCacheEnd = ValueVariant<(double, int)>({(0, 27)});
    testWidgets('a moveItem up whose closing gap leaves the laid-out range '
        'past its end mid-motion still slides the items between its slots '
        'one extent', (tester) async {
      final (cache, from) = straddlingCacheEnd.currentValue!;
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          scrollCacheExtent: ScrollCacheExtent.pixels(cache),
        ),
        offset: 800,
      );
      final top = topOf(tester, 21);

      harnessOf(tester).move(from, 2);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(topOf(tester, 21), top + 40);
    }, variant: straddlingCacheEnd);

    testWidgets('a second moveItem of a key whose first closing gap still '
        'runs takes that gap along: the items past every slot hold still, '
        "and the item between the first call's slots finishes its slide", (
      tester,
    ) async {
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      final between = topOf(tester, 23);
      final past = topOf(tester, 26);
      harnessOf(tester).move(25, 22);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final sliding = topOf(tester, 23);

      harnessOf(tester).move(22, 2);
      await tester.pump();
      expect(topOf(tester, 23), closeTo(sliding, _floatNoise));
      await _expectStillEveryFrame(tester, 26, past, step: 16);
      expect(topOf(tester, 23), closeTo(between + 40, _floatNoise));
    });

    testWidgets('a moveItem whose item takes a new extent in the same frame '
        'grows it in to that extent', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 10, itemsController: controller)),
      );

      harnessOf(tester).move(5, 1);
      await tester.pumpWidget(
        app(
          Harness(
            count: 10,
            itemsController: controller,
            heights: const {5: 60},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(topOf(tester, 6), 40 + 60 + 4 * 40.0);
    });

    final keptAlive = ValueVariant<bool>({false, true});
    testWidgets('a moveItem with both ends off screen moves no item on '
        'screen, whether its item is kept alive or not', (tester) async {
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          keepAliveIds: keptAlive.currentValue! ? const {2} : const {},
        ),
        offset: 800,
      );
      final top = topOf(tester, 23);

      harnessOf(tester).move(2, 50);
      await tester.pump();
      expect(topOf(tester, 23), top);
      await tester.pump(const Duration(milliseconds: 100));
      expect(topOf(tester, 23), top);
      await tester.pumpAndSettle();
      expect(topOf(tester, 23), top);
    }, variant: keptAlive);

    testWidgets('reduced motion switched on in the middle of a moveItem with '
        'an end off screen holds the items past both slots still', (
      tester,
    ) async {
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      final top = _cachedTopOf(tester, 30);

      harnessOf(tester).move(24, 2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();
      expect(_cachedTopOf(tester, 30), top);
      await tester.pumpAndSettle();
      expect(_cachedTopOf(tester, 30), top);
    });

    testWidgets("a reveal of an item below an inner list's viewport inside an "
        'outer scroll view scrolls the outer level the least', (tester) async {
      final outer = ScrollController();
      addTearDown(outer.dispose);
      await tester.pumpWidget(
        app(
          ListView(
            controller: outer,
            children: [
              const SizedBox(height: 100),
              SizedBox(
                height: 300,
                child: Harness(
                  count: 50,
                  itemsController: ReorderableItemsController(),
                ),
              ),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      );

      revealInViewports(itemState(tester, 10).node);
      await tester.pumpAndSettle();

      expect(outer.offset, 100);
      final view = tester.getRect(find.byType(Scrollable).first);
      final item = tester.getRect(find.byKey(const ValueKey(10)));
      expect(view.intersect(item), item);
    });

    testWidgets('a moveItem with an end off screen during a drag cancels the '
        'drag and holds the items past both slots still', (tester) async {
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      final top = topOf(tester, 23);
      final gesture = await liftItem(tester, 26, by: 0);

      harnessOf(tester).move(2, 20);
      await tester.pump();
      expect(topOf(tester, 23), top);
      await tester.pump(const Duration(milliseconds: 100));
      expect(topOf(tester, 23), top);
      await tester.pumpAndSettle();
      expect(topOf(tester, 23), top);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(topOf(tester, 23), top);
    });

    // The setup that changes how the list reads a move whose two slots lie
    // outside its 300 px viewport, at 800 px scrolled: 20 to 27 show. Under
    // reduced motion a gap closes and an item grows in at once.
    final outsideViewSetups = ValueVariant<String>({
      'plain',
      'rebuilt mid-motion',
      'reduced motion',
      'reduced motion, caller transition',
      'reduced motion, app scroll running',
      'reduced motion, chained on the key',
      'reduced motion, from an item never laid out',
      'reverse',
      'horizontal',
      'media padding',
    });
    testWidgets('a moveItem with both ends outside the view holds every item '
        'on screen still', (tester) async {
      final setup = outsideViewSetups.currentValue!;
      await tester.pumpWidget(
        app(
          _withMedia(
            Harness(
              count: 200,
              itemsController: ReorderableItemsController(),
              reverse: setup == 'reverse',
              axis: setup == 'horizontal' ? Axis.horizontal : Axis.vertical,
              itemTransitionBuilder: setup.contains('caller transition')
                  ? (context, animation, child) =>
                        FadeTransition(opacity: animation, child: child)
                  : null,
            ),
            topPadding: setup == 'media padding' ? 24 : 0,
            disableAnimations: setup.startsWith('reduced motion'),
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(_nearOffset);
      await tester.pump();
      final scrolls = setup.contains('scroll running');
      if (scrolls) {
        unawaited(
          position.animateTo(
            _nearOffset + 20,
            duration: const Duration(milliseconds: 400),
            curve: Curves.linear,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
      }
      final places = _placesInView(tester);
      expect(places.keys, contains(20));

      final chained = setup.contains('chained');
      final (from, to) = setup.contains('never laid out')
          ? (150, 16)
          : (16, chained ? 14 : 100);
      void move() => harnessOf(tester).move(from, to);
      // While the app scrolls, the call lands in a frame the scroll moves.
      if (!scrolls) move();
      await _expectEachStillEveryFrame(
        tester,
        places,
        step: 16,
        scrolling: scrolls ? position : null,
        callAt: switch (setup) {
          'rebuilt mid-motion' => 5,
          _ when chained => 96,
          _ when scrolls => 0,
          _ => null,
        },
        call: switch (setup) {
          _ when chained => () => harnessOf(tester).move(14, 100),
          _ when scrolls => move,
          _ =>
            () => tester.element(find.byType(Harness).first).markNeedsBuild(),
        },
      );
    }, variant: outsideViewSetups);

    // from, to, and the scroll offset that puts both slots outside the
    // view: in the cache band, or for slot 0 touching the view's start.
    // Slot 33 at 800 leaves the laid-out range mid-motion as its gap
    // closes.
    final outsideViewMoves = ValueVariant<(int, int, double)>({
      (2, 20, 480),
      (20, 2, 480),
      (33, 2, 800),
      (0, 10, 40),
    });
    for (final (zeroCache, reduced) in [
      (false, false),
      (true, false),
      (false, true),
    ]) {
      testWidgets('a moveItem whose slots both lie outside the view, in the '
          'cache band or touching its edge, moves no item on screen'
          '${zeroCache ? ' with no cache band' : ''}'
          '${reduced ? ' under reduced motion' : ''}', (tester) async {
        final (from, to, offset) = outsideViewMoves.currentValue!;
        if (reduced) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await pumpScrolled(
          tester,
          Harness(
            count: 200,
            itemsController: ReorderableItemsController(),
            scrollCacheExtent: zeroCache
                ? const ScrollCacheExtent.pixels(0)
                : null,
          ),
          offset: offset,
        );
        final places = _placesInView(tester);

        harnessOf(tester).move(from, to);
        await _expectEachStillEveryFrame(tester, places, step: 16);
      }, variant: outsideViewMoves);
    }

    // from, to, an item between the two slots, and an item on screen past
    // both, at 480 px scrolled, where 12 to 19 show: from before the laid
    // items, to before them, from in the cache band before the view, and to
    // in the cache band past it.
    final oneInViewMoves = ValueVariant<(int, int, int, int)>({
      (2, 16, 14, 18),
      (16, 2, 14, 18),
      (8, 16, 14, 18),
      (16, 22, 18, 13),
    });
    for (final zeroCache in [false, true]) {
      testWidgets('a moveItem with one slot inside the view slides each item '
          'between its slots one extent and holds each item past both still'
          '${zeroCache ? ' with no cache band' : ''}', (tester) async {
        final (from, to, between, past) = oneInViewMoves.currentValue!;
        await pumpScrolled(
          tester,
          Harness(
            count: 200,
            itemsController: ReorderableItemsController(),
            scrollCacheExtent: zeroCache
                ? const ScrollCacheExtent.pixels(0)
                : null,
          ),
          offset: 480,
        );
        final betweenTop = topOf(tester, between);

        harnessOf(tester).move(from, to);
        await _expectStillEveryFrame(
          tester,
          past,
          topOf(tester, past),
          step: 16,
        );
        expect(topOf(tester, between), betweenTop + (from < to ? -40 : 40));
      }, variant: oneInViewMoves);
    }

    testWidgets('a slot that an EndUser scroll brings into view mid-motion '
        'holds the items past both slots, slides the items between to their '
        'place with no jump, and keeps the scroll where the EndUser left it', (
      tester,
    ) async {
      await _pumpChain(tester);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      // Both slots lie before the view, which shows 20 to 27.
      harnessOf(tester).move(10, 14);
      await _pumpFor(tester, 96, step: 16);
      // Items 15 to 20 lie past both slots; the items between sit at fixed
      // distances above item 15, so its place tells theirs.
      const past = [15, 16, 17, 18, 19, 20];
      final before = {for (final id in past) id: _cachedTopOf(tester, id)};
      final pixels = position.pixels;

      await tester.drag(find.byType(Scrollable), const Offset(0, 260));
      await tester.pump();

      expect(tester.binding.hasScheduledFrame, isTrue);
      final scrolled = pixels - position.pixels;
      for (final id in past) {
        expect(
          _cachedTopOf(tester, id),
          closeTo(before[id]! + scrolled, _floatNoise),
        );
      }
      // Slot 14 ends where item 15 starts, now inside the view; slot 10's
      // gap, at its full extent, still ends before the view.
      final top15 = _cachedTopOf(tester, 15);
      expect(top15, greaterThan(0));
      expect(_cachedTopOf(tester, 11), lessThanOrEqualTo(-40));
      final sliding = {13: top15 - 120, 14: top15 - 80};
      expect(_cachedTopOf(tester, 13) - sliding[13]!, greaterThan(1));
      await _expectSlidesWhileHeld(
        tester,
        held: {for (final id in past) id: _cachedTopOf(tester, id)},
        sliding: sliding,
        step: 16,
        scroll: position,
      );
    });

    testWidgets('a slot past the view that an EndUser scroll brings in, in a '
        'frame the motion also ticks, holds the items past both slots from '
        'that frame on and slides the items between to their place', (
      tester,
    ) async {
      await _pumpChain(tester);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      // Slot 10 lies before the view, which shows 20 to 27; slot 30, laid
      // out past it, grows in just above item 31.
      harnessOf(tester).move(10, 30);
      await _pumpFor(tester, 96, step: 16);
      const past = [31, 32, 33];
      final before = {for (final id in past) id: _cachedTopOf(tester, id)};
      expect(before[31]! - 40, greaterThanOrEqualTo(300));
      final pixels = position.pixels;

      await tester.drag(find.byType(Scrollable), const Offset(0, -260));
      await tester.pump(const Duration(milliseconds: 16));

      expect(tester.binding.hasScheduledFrame, isTrue);
      final scrolled = pixels - position.pixels;
      for (final id in past) {
        expect(
          _cachedTopOf(tester, id),
          closeTo(before[id]! + scrolled, _floatNoise),
        );
      }
      final top31 = _cachedTopOf(tester, 31);
      expect(top31, inExclusiveRange(0, 300));
      final sliding = {29: top31 - 120, 30: top31 - 80};
      expect(_cachedTopOf(tester, 29) - sliding[29]!, greaterThan(1));
      await _expectSlidesWhileHeld(
        tester,
        held: {for (final id in past) id: _cachedTopOf(tester, id)},
        sliding: sliding,
        step: 16,
        scroll: position,
      );
    });

    // from and to: one slot laid out in the cache band before the view, at
    // 800 px scrolled where 20 to 27 show, the other inside the view.
    final cacheBandMoves = ValueVariant<(int, int)>({(14, 23), (23, 14)});
    testWidgets('a moveItem with one slot in the cache band before the view '
        'and one inside it slides the items between one extent and holds the '
        'items past both still', (tester) async {
      await _pumpChain(tester);
      expect(_cachedTopOf(tester, 14), lessThanOrEqualTo(-40));
      final (from, to) = cacheBandMoves.currentValue!;
      final shift = from < to ? -40.0 : 40.0;

      harnessOf(tester).move(from, to);
      await _expectSlidesWhileHeld(
        tester,
        held: {
          for (final id in [24, 25, 26, 27]) id: topOf(tester, id),
        },
        sliding: {
          for (final id in [20, 21, 22]) id: topOf(tester, id) + shift,
        },
        step: 16,
      );
    }, variant: cacheBandMoves);

    final fixedExtents = ValueVariant<String>({
      'itemExtent',
      'prototypeItem',
      'itemExtentBuilder',
    });
    testWidgets('a moveItem with both slots outside the view in a list of '
        'fixed extents shifts the items on screen between the slots by one '
        'extent', (tester) async {
      final shape = fixedExtents.currentValue!;
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          itemExtent: shape == 'itemExtent' ? 40 : null,
          prototypeItem: shape == 'prototypeItem'
              ? const SizedBox(width: 40, height: 40)
              : null,
          itemExtentBuilder: shape == 'itemExtentBuilder'
              ? (index, dimensions) => 40
              : null,
        ),
        offset: 800,
      );
      const ids = [20, 21, 22, 23, 24, 25, 26, 27];
      final before = {for (final id in ids) id: _cachedTopOf(tester, id)};

      harnessOf(tester).move(16, 100);
      await _settle(tester, step: 16);

      for (final id in ids) {
        expect(
          _cachedTopOf(tester, id),
          closeTo(before[id]! - 40, _floatNoise),
        );
      }
    }, variant: fixedExtents);

    final reducedMotion = ValueVariant<bool>({false, true});
    testWidgets('a moveItem chained on a key whose move has both ends '
        'outside the view, with both its own ends outside, holds every item '
        'on screen still', (tester) async {
      if (reducedMotion.currentValue!) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      await _pumpChain(tester);
      final places = _placesInView(tester);
      expect(places.keys, containsAll(const [20, 27]));

      harnessOf(tester).move(16, 100);
      await _expectEachStillEveryFrame(
        tester,
        places,
        step: 16,
        callAt: 96,
        call: () => harnessOf(tester).move(100, 150),
      );
    }, variant: reducedMotion);

    testWidgets('a moveItem chained on a key whose move has one slot in '
        'view, to a slot in the cache band before the view, settles as one '
        'move: the items between slide one extent and the items past both '
        'slide back to their place', (tester) async {
      await _pumpChain(tester, offset: 480);
      // 12 to 19 show: slot 16 lies inside the view and slot 22 past it.
      const ids = [12, 13, 14, 15, 17, 18, 19];
      final tops = {for (final id in ids) id: _cachedTopOf(tester, id)};
      harnessOf(tester).move(16, 22);
      await _pumpFor(tester, 96, step: 16);

      // Slot 8 lies in the cache band before the view; the chain reads as
      // moveItem(16, 8).
      harnessOf(tester).move(22, 8);
      await _expectSlidesWhileHeld(
        tester,
        held: const {},
        sliding: {for (final id in ids) id: tops[id]! + (id < 16 ? 40 : 0)},
        step: 16,
      );
    });

    // from and to at 800 px scrolled, where 20 to 27 show: slot 16 lies in
    // the cache band before the view, the other slot is never laid out.
    final farFromCacheBand = ValueVariant<(int, int)>({(16, 100), (100, 16)});
    testWidgets('a slot before the view that an EndUser scroll brings in, in '
        'a frame the motion also ticks, with the other slot never laid out, '
        'holds the items before it and slides the items past it to their '
        'place', (tester) async {
      final (from, to) = farFromCacheBand.currentValue!;
      await _pumpChain(tester);
      final position = _positionOf(tester);
      harnessOf(tester).move(from, to);
      await _pumpFor(tester, 96, step: 16);
      // Items 14 and 15 lie in the cache band before slot 16; 12 and 13
      // come in with the scroll.
      const laid = [14, 15];
      final tops = {for (final id in laid) id: _cachedTopOf(tester, id)};
      final pixels = position.pixels;

      await tester.drag(find.byType(Scrollable), const Offset(0, 260));
      await tester.pump(const Duration(milliseconds: 16));

      final scrolled = pixels - position.pixels;
      for (final id in laid) {
        expect(
          _cachedTopOf(tester, id),
          closeTo(tops[id]! + scrolled, _floatNoise),
        );
      }
      final top15 = _cachedTopOf(tester, 15);
      expect(top15 + 40, inExclusiveRange(0, 300));
      // Each item past slot 16 settles one slot down or up from its index.
      final sliding = from < to
          ? {for (var id = 17; id <= 20; id++) id: top15 + 40 * (id - 16)}
          : {for (var id = 16; id <= 19; id++) id: top15 + 40 * (id - 14)};
      expect(
        (_cachedTopOf(tester, sliding.keys.first) - sliding.values.first).abs(),
        greaterThan(1),
      );
      await _expectSlidesWhileHeld(
        tester,
        held: {
          for (final id in [12, 13, 14, 15]) id: _cachedTopOf(tester, id),
        },
        sliding: sliding,
        step: 16,
        scroll: position,
      );
    }, variant: farFromCacheBand);

    // The scroll offset that puts the grow-in of slot 12 at the view's
    // start edge, or across it.
    final growInAtViewStart = ValueVariant<double>({480, 490});
    testWidgets('a moveItem under reduced motion whose item grows in at the '
        "view's start shifts each item between its slots one extent", (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: growInAtViewStart.currentValue!,
      );
      final top12 = _cachedTopOf(tester, 12);

      harnessOf(tester).move(22, 12);
      await _settle(tester, step: 16);

      expect(_cachedTopOf(tester, 22), closeTo(top12, _floatNoise));
      for (final id in [12, 13, 19]) {
        expect(
          _cachedTopOf(tester, id),
          closeTo(top12 + 40 * (id - 11), _floatNoise),
        );
      }
    }, variant: growInAtViewStart);

    // k: the slot k - 1 ends at the view's start once the list scrolls to
    // row k, where 40.1 px extents sum with float noise.
    final fractionalRows = ValueVariant<int>({14, 21, 28});
    testWidgets('a moveItem whose slot ends at the view start after a scroll '
        'to a row of fractional extent moves no item on screen', (
      tester,
    ) async {
      final row = fractionalRows.currentValue!;
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          heights: {for (var id = 0; id < 200; id++) id: 40.1},
        ),
        offset: row * 40.1,
      );
      // The moved item leaves; float noise may count it as overlapping.
      final places = _placesInView(tester)..remove(row - 1);

      harnessOf(tester).move(row - 1, 150);
      await _expectEachStillEveryFrame(tester, places, step: 16);
    }, variant: fractionalRows);

    testWidgets('a moveItem under a caller size transition whose item, never '
        'laid out, grows in across the view start slides each item between '
        'its slots one extent', (tester) async {
      await _pumpChain(
        tester,
        offset: 660,
        itemTransitionBuilder: (context, animation, child) =>
            SizeTransition(sizeFactor: animation, child: child),
      );
      const between = [17, 18, 19, 20];
      final tops = {for (final id in between) id: _cachedTopOf(tester, id)};

      // Slot 16 lies at 640 to 680: its grow-in overlaps the view by 20 px.
      harnessOf(tester).move(100, 16);
      await _settle(tester, step: 16);

      for (final id in between) {
        expect(_cachedTopOf(tester, id), closeTo(tops[id]! + 40, _floatNoise));
      }
    });

    testWidgets('a turn that moves the first laid-out item away and back, '
        'then an unbuilt item to the slot before it, moves no item on screen '
        'in its first frame', (tester) async {
      // The frame lays out item 4 first, at the cache origin.
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 440,
      );
      final top = topOf(tester, 14);

      harnessOf(tester)
        ..move(4, 3)
        ..move(3, 4)
        ..move(1, 3);
      await tester.pump();

      expect(topOf(tester, 14), top);
    });

    testWidgets('a removeItem and a moveItem of unbuilt items before the '
        'laid-out range in one turn throw nothing, and the screen moves only '
        'as the removeItem alone moves it', (tester) async {
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      // A removeItem before the laid-out range alone moves every item on
      // screen up one 40 px slot; the moveItem adds no move of its own.
      final top = topOf(tester, 23) - 40;

      harnessOf(tester)
        ..remove(1)
        ..move(80, 0);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(topOf(tester, 23), top);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(topOf(tester, 23), top);
    });

    testWidgets('a removeItem before the laid-out range and a moveItem of an '
        'unbuilt item to just past the first laid-out item, in one turn, '
        'move the screen only as the removeItem alone moves it', (
      tester,
    ) async {
      // The frame lays out item 23 first, at the cache origin.
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 1200,
      );
      // A removeItem before the laid-out range alone moves every item on
      // screen up one 40 px slot; the moveItem adds no move of its own.
      final top = topOf(tester, 33) - 40;

      harnessOf(tester)
        ..remove(1)
        ..move(5, 22);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(topOf(tester, 33), top);
    });

    testWidgets('a removeItem of the item a moveItem of the same turn put '
        'before the laid-out range moves the screen as a removeItem alone '
        'moves it', (tester) async {
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      // A removeItem before the laid-out range alone moves every item on
      // screen up one 40 px slot; the moveItem adds no move of its own.
      final top = topOf(tester, 23) - 40;

      harnessOf(tester)
        ..move(50, 1)
        ..remove(1);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(topOf(tester, 23), top);
      await tester.pumpAndSettle();
      expect(topOf(tester, 23), top);
    });

    testWidgets('a moveItem to just before the first laid-out item and screen '
        'reader moves of the same item in the same frame move no item on '
        'screen', (tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      final top = topOf(tester, 21);

      harnessOf(tester).move(20, 13);
      moveActionNow(tester, 20, 'Move down');
      moveActionNow(tester, 20, 'Move down');
      await tester.pump();

      expect(position.pixels, 800);
      expect(topOf(tester, 21), top);
    });

    testWidgets('insertItem calls before the laid-out range move the items '
        'on screen one 40 px slot each in the next frame and keep the scroll '
        'position', (tester) async {
      // The frame lays out item 1 first, at the cache origin.
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 300,
      );
      final top = topOf(tester, 8);

      harnessOf(tester)
        ..insert(0, 900)
        ..insert(0, 901);
      await tester.pump();

      expect(position.pixels, 300);
      expect(topOf(tester, 8), top + 80);
    });

    testWidgets('an insertItem at the first laid-out item and a moveItem of '
        'that item away keep the scroll position and move no item on screen '
        'in their first frame', (tester) async {
      // The frame lays out item 0 first, at the cache origin.
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 280,
      );
      final top = topOf(tester, 8);

      harnessOf(tester)
        ..insert(0, 900)
        ..move(1, 50);
      await tester.pump();

      expect(position.pixels, 280);
      expect(topOf(tester, 8), top);
    });

    testWidgets('insertItem calls before the laid-out range that push one '
        'inserted item into view show it at its full extent, fading in', (
      tester,
    ) async {
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );

      // Each lands just before item 12, before item 13, laid out first.
      final harness = harnessOf(tester);
      for (var id = 0; id < 9; id++) {
        harness.insert(12, 900 + id);
      }
      await tester.pump();

      expect(position.pixels, 800);
      expect(topOf(tester, 900), 0);
      expect(sizeBox(tester, 900).size.height, 40);
      expect(opacity(tester, 900), lessThan(1));
    });

    // insertItem calls before the laid-out range, then a call that takes out
    // the item between them and the first laid-out item 13; an item on
    // screen, and the top each call's own move puts each such item at.
    final insertsThenTakeOut =
        ValueVariant<(String, void Function(HarnessState), Map<int, double>)>({
          (
            '2 inserts, a remove',
            (harness) => harness
              ..insert(12, 900)
              ..insert(12, 901)
              ..remove(14),
            {20: 40},
          ),
          (
            '9 inserts, a remove',
            (harness) {
              for (var id = 0; id < 9; id++) {
                harness.insert(12, 900 + id);
              }
              harness.remove(21);
            },
            {13: 40, 900: 0},
          ),
          (
            '2 inserts, a moveItem',
            (harness) => harness
              ..insert(12, 900)
              ..insert(12, 901)
              ..move(14, 60),
            {20: 80},
          ),
        });
    testWidgets('insertItem calls before the laid-out range and a call that '
        'takes out the item past them move the screen as each call alone '
        'moves it', (tester) async {
      final (_, turn, expected) = insertsThenTakeOut.currentValue!;
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );

      turn(harnessOf(tester));
      await tester.pump();

      expect(position.pixels, 800);
      for (final MapEntry(key: id, value: top) in expected.entries) {
        expect(topOf(tester, id), top);
      }
    }, variant: insertsThenTakeOut);

    testWidgets('removing an insert that took its full extent at once, '
        'mid fade, shrinks it from that extent', (tester) async {
      await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );
      final harness = harnessOf(tester);
      for (var id = 0; id < 9; id++) {
        harness.insert(12, 900 + id);
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final top = topOf(tester, 13);

      harness.remove(20);
      await tester.pump();

      expect(sizeBox(tester, 900).size.height, 40);
      expect(topOf(tester, 13), top);
      await tester.pump(const Duration(milliseconds: 30));
      final shrinking = sizeBox(tester, 900).size.height;
      expect(shrinking, inExclusiveRange(0, 40));
      await tester.pump(const Duration(milliseconds: 30));
      expect(sizeBox(tester, 900).size.height, lessThan(shrinking));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey(900), skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets("reduced motion: under the app's reduced motion insertItem "
        'calls before the laid-out range take their full extent at once and '
        'fade in over the full forward duration, the items on screen move one '
        'slot each with the scroll unchanged, and a remove of one mid fade, '
        'laid out before them, moves none of them while it fades out', (
      tester,
    ) async {
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: Harness(
                count: 200,
                itemsController: ReorderableItemsController(),
              ),
            ),
          ),
          theme: theme,
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(800);
      await tester.pump();
      final top = topOf(tester, 20);
      final mid = Curves.easeInOutSine.transform(0.5);

      // Item 900 ends just before item 12, which the laid-out item 13
      // follows, so the cache lays it out.
      harnessOf(tester)
        ..insert(12, 900)
        ..insert(12, 901);
      await tester.pump();
      expect(position.pixels, 800);
      expect(topOf(tester, 20), top + 80);
      expect(sizeBox(tester, 900).size.height, 40);
      expect(enteringOpacity(tester, 900), 0);
      await tester.pump(halfForward(theme));
      expect(enteringOpacity(tester, 900), moreOrLessEquals(mid));

      harnessOf(tester).remove(13);
      await tester.pump();
      expect(position.pixels, 800);
      expect(topOf(tester, 20), top + 80);
      expect(enteringOpacity(tester, 900), moreOrLessEquals(mid));
      await tester.pumpAndSettle();
      expect(topOf(tester, 20), top + 80);
      expect(
        find.byKey(const ValueKey(900), skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('a caller transition gets a completed animation for each '
        'insertItem before the laid-out range, which moves the items on '
        'screen one slot each with the scroll unchanged, and a running one '
        'for an insertItem inside it', (tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          itemTransitionBuilder: (context, animation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
        offset: 800,
      );
      Animation<double> animationOf(int id) => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.byKey(ValueKey(id), skipOffstage: false),
                  matching: find.byType(FadeTransition, skipOffstage: false),
                )
                .first,
          )
          .opacity;
      final top = topOf(tester, 20);

      // Item 900 ends just before item 12, which the laid-out item 13
      // follows; item 21 sits at 23 once both land.
      harnessOf(tester)
        ..insert(12, 900)
        ..insert(12, 901)
        ..insert(23, 902);
      await tester.pump();

      expect(position.pixels, 800);
      expect(topOf(tester, 20), top + 80);
      expect(animationOf(900).value, 1);
      expect(animationOf(900).status, AnimationStatus.completed);
      expect(animationOf(902).value, 0);
      await tester.pump(const Duration(milliseconds: 60));
      expect(animationOf(902).value, inExclusiveRange(0, 1));
    });

    testWidgets('insertItem calls before the laid-out range that outnumber '
        'its slots, and a moveItem of an unbuilt item past it, move the '
        'items one 40 px slot per insert and none for the move', (
      tester,
    ) async {
      // More inserts than the 21 slots the frame lays out from item 13.
      const inserts = 22;
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 800,
      );

      final harness = harnessOf(tester);
      for (var id = 0; id < inserts; id++) {
        harness.insert(0, 900 + id);
      }
      // Item 0 leaves its unbuilt slot for one past the laid-out range.
      harness.move(inserts, inserts + 150);
      await tester.pump();

      // Item 2, at 80 px before the turn, moves down one slot per insert
      // into view.
      expect(position.pixels, 800);
      expect(topOf(tester, 2), 80 + inserts * 40.0 - 800);
    });

    testWidgets('an insertItem at the first laid-out item and a moveItem that '
        'drops an unbuilt slot before it, in one turn, move no item on screen, '
        'as the insertItem alone moves none', (tester) async {
      await _expectStillThrough(
        tester,
        23,
        (harness) => harness
          ..insert(13, 900)
          ..move(2, 50),
      );
    });

    testWidgets('a focused item moved past the '
        'laid-out range in a turn whose moveItem drops a slot before that '
        'range shows on screen in the next frame', (tester) async {
      await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // The frame laid out slots 13 to 33, and its cache ends at 1350.
      // Item 10's move drops a slot before them and item 20's closing gap
      // adds one among them, so index 32 starts at 1360: only the jump
      // at the next frame's start lays it out.
      harnessOf(tester)
        ..move(10, 70)
        ..move(19, 32);
      await tester.pump();
      expect(builtInView(tester, 20), isTrue);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(itemState(tester, 20), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(itemInView(tester, 20), isTrue);
    });

    testWidgets('a focused item moved to an unbuilt '
        'slot in a turn whose later moveItem calls add slots before the '
        'laid-out range shows on screen in the next frame', (tester) async {
      await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      final state = itemState(tester, 20);
      final focused = await focusItem(tester, 20);

      // The jump at the next frame's start lands by slot numbers, so that
      // frame keeps each slot at the offset its number held: the two slots
      // the later calls add before the laid-out range would put the item
      // two slots off where the jump put it, out of view.
      harnessOf(tester)
        ..move(20, 70)
        ..move(190, 10)
        ..move(191, 11);
      await tester.pump();
      expect(builtInView(tester, 20), isTrue);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(itemState(tester, 20), same(state));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(itemInView(tester, 20), isTrue);
    });

    testWidgets('a moveItem past the laid-out range, in a '
        'turn after one that moved an item before another range, moves no item '
        'on screen', (tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
        offset: 3680,
      );
      harnessOf(tester).move(10, 100);
      await tester.pumpAndSettle();
      position.jumpTo(2000);
      await tester.pump();
      final top = topOf(tester, 53);

      // The last turn counted from slot 85; this turn counts from the
      // first slot its own last frame laid out, so index 70 lies past the
      // range and drops no slot before it.
      harnessOf(tester).move(70, 150);
      await tester.pump();
      expect(topOf(tester, 53), top);
      await tester.pump(const Duration(milliseconds: 100));
      expect(topOf(tester, 53), top);
      await tester.pumpAndSettle();
      expect(topOf(tester, 53), top);
    });

    // Whether reduced motion is on: a leaving item then takes no room and
    // sits after the item that takes its place.
    final earlyRemoves = ValueVariant<bool>({false, true});
    testWidgets('many removeItem calls on kept-alive '
        'items before the laid-out range leave no ended exit behind, and move '
        'no laid-out item on screen', (tester) async {
      if (earlyRemoves.currentValue!) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      // Items 0 to 13, all the frame at offset 0 builds, keep themselves
      // alive once the list scrolls away, so each one a call takes out
      // leaves, and a kept-alive item still follows the last one taken.
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          keepAliveIds: {for (var id = 0; id < 14; id++) id},
          itemsController: ReorderableItemsController(),
        ),
        offset: 1200,
      );
      final harness = harnessOf(tester);
      final top = topOf(tester, 30);
      // The slots the sliver holds past the data's items: its exits.
      int exitSlots() {
        final sliver = tester.widget<SliverMultiBoxAdaptorWidget>(
          find.byWidgetPredicate(
            (widget) => widget is SliverMultiBoxAdaptorWidget,
            skipOffstage: false,
          ),
        );
        final delegate = sliver.delegate as SliverChildBuilderDelegate;
        return delegate.childCount! - harness.ids.length;
      }

      for (var i = 0; i < 10; i++) {
        harness.remove(0);
        await tester.pumpAndSettle();
        expect(exitSlots(), 0);
        expect(topOf(tester, 30), top);
      }
      expect(tester.takeException(), isNull);
    }, variant: earlyRemoves);

    testWidgets('after moveItem calls that drop slots '
        'before the laid-out range, moving the kept-alive item at slot 0 away '
        'moves no laid-out item on screen', (tester) async {
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          keepAliveIds: const {0},
          itemsController: ReorderableItemsController(),
        ),
        offset: 1200,
      );
      final harness = harnessOf(tester);
      final top = topOf(tester, 30);

      // Each move drops a slot before the laid-out range, so the frame
      // keeps the laid-out items where they stand.
      for (var i = 0; i < 5; i++) {
        harness.move(18, 80);
        await tester.pumpAndSettle();
        expect(topOf(tester, 30), top);
      }
      // Item 0 leaves slot 0, which the frame builds afresh.
      harness.move(0, 80);
      await tester.pump();
      expect(topOf(tester, 30), top);
      await tester.pumpAndSettle();
      expect(topOf(tester, 30), top);
      expect(tester.takeException(), isNull);
    });

    testWidgets('under reduced motion, removing the '
        'last kept-alive item before the laid-out range moves no laid-out item '
        'on screen', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      // Items 0 to 9 keep themselves alive once the list scrolls away.
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          keepAliveIds: {for (var id = 0; id < 10; id++) id},
          itemsController: ReorderableItemsController(),
        ),
        offset: 1200,
      );
      final harness = harnessOf(tester);
      final top = topOf(tester, 30);

      // The last removal leaves its slot to item 10, which the frame
      // builds afresh at slot 0.
      for (var i = 0; i < 10; i++) {
        harness.remove(0);
        await tester.pump();
        expect(topOf(tester, 30), top);
        await tester.pumpAndSettle();
        expect(topOf(tester, 30), top);
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('ReorderableListViewLayout moveItem holds on every frame', () {
    // Each turn of controller calls: its name, the item on screen that no
    // call moves, and the calls.
    final turns = <(String, int, void Function(HarnessState))>[
      for (final (from, to, still) in const [
        (1, 7, 23),
        (2, 12, 23),
        (2, 13, 23),
        (2, 22, 23),
        (2, 14, 23),
        (7, 13, 23),
        (20, 12, 23),
        (20, 13, 23),
        (35, 29, 40),
        (35, 30, 40),
      ])
        ('moveItem($from, $to)', still, (h) => h.move(from, to)),
      for (final ((from, to), (nextFrom, nextTo), still) in const [
        ((2, 50), (60, 12), 23),
        ((2, 50), (3, 11), 23),
        ((100, 13), (2, 50), 23),
        ((2, 12), (3, 11), 23),
        ((2, 50), (4, 12), 23),
        ((2, 50), (5, 13), 23),
        ((20, 13), (2, 50), 23),
      ])
        (
          'moveItem($from, $to) then moveItem($nextFrom, $nextTo)',
          still,
          (h) => h
            ..move(from, to)
            ..move(nextFrom, nextTo),
        ),
      (
        'moveItem(4, 3), moveItem(3, 4), then moveItem(1, 3)',
        14,
        (h) => h
          ..move(4, 3)
          ..move(3, 4)
          ..move(1, 3),
      ),
      (
        'insertItem(13) then moveItem(2, 50)',
        23,
        (h) => h
          ..insert(13, 900)
          ..move(2, 50),
      ),
    ];
    // The ms between frames, and the ms into the motion an app rebuild
    // lands at, if any.
    final paces = <(int, int?)>[
      (8, null),
      (16, null),
      (25, null),
      (50, null),
      (16, 100),
      (25, 100),
    ];
    for (final (turnName, still, turn) in turns) {
      for (final (step, rebuildAt) in paces) {
        final rebuild = rebuildAt == null ? '' : ', rebuilt at ${rebuildAt}ms';
        testWidgets('$turnName keeps item $still, which no call moves, still '
            'on every frame, ${step}ms apart$rebuild', (tester) async {
          await pumpScrolled(
            tester,
            Harness(count: 200, itemsController: ReorderableItemsController()),
            offset: (still - 3) * 40.0,
          );
          final top = topOf(tester, still);
          turn(harnessOf(tester));
          await _expectStillEveryFrame(
            tester,
            still,
            top,
            step: step,
            rebuildAt: rebuildAt,
          );
        });
      }
    }

    // Turns under a 250 ms motion.
    for (final step in const [16, 25]) {
      testWidgets('a moveItem made after a scroll that lays out its far slot '
          'keeps item 51, past both slots, still on every frame, '
          '${step}ms apart', (tester) async {
        await tester.pumpWidget(
          app(
            Harness(count: 200, itemsController: ReorderableItemsController()),
            theme: normalTheme(const Duration(milliseconds: 250)),
          ),
        );
        tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position
            .jumpTo(1820);
        await tester.pump();
        final top = topOf(tester, 51);
        harnessOf(tester).move(2, 50);
        await _expectStillEveryFrame(tester, 51, top, step: step);
      });

      testWidgets('a moveItem(0, 3) beside insertItem(1) at the list start '
          'moves items 5 and 6 as insertItem(1) alone does, ${step}ms apart', (
        tester,
      ) async {
        Future<List<String>> run({required bool withMove}) async {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            app(
              Harness(
                key: UniqueKey(),
                count: 200,
                itemsController: ReorderableItemsController(),
              ),
              theme: normalTheme(const Duration(milliseconds: 250)),
            ),
          );
          final position = tester
              .state<ScrollableState>(find.byType(Scrollable))
              .position;
          final harness = harnessOf(tester);
          if (withMove) harness.move(0, 3);
          harness.insert(1, 900);
          final reads = <String>[];
          await tester.pump();
          for (var frame = 0; frame < 400; frame++) {
            reads.add(
              '${position.pixels} ${topOf(tester, 5).toStringAsFixed(2)} '
              '${topOf(tester, 6).toStringAsFixed(2)}',
            );
            if (!tester.binding.hasScheduledFrame) break;
            await tester.pump(Duration(milliseconds: step));
          }
          // An extra settled frame is not a difference.
          return {...reads}.toList();
        }

        final alone = await run(withMove: false);
        final both = await run(withMove: true);
        expect(both, alone);
      });

      testWidgets('a moveItem whose far slot scrolls into view mid-motion '
          'holds item 51, past both slots, still from that frame on, '
          '${step}ms apart', (tester) async {
        await tester.pumpWidget(
          app(
            Harness(count: 200, itemsController: ReorderableItemsController()),
            theme: normalTheme(const Duration(milliseconds: 250)),
          ),
        );
        final position =
            tester.state<ScrollableState>(find.byType(Scrollable)).position
              ..jumpTo(800);
        await tester.pump();
        harnessOf(tester).move(2, 50);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        position.jumpTo(1820);
        await tester.pump();
        final top = topOf(tester, 51);
        await _expectStillEveryFrame(tester, 51, top, step: step);
      });

      testWidgets('a moveItem with no end laid out, of a key whose earlier '
          "move still runs, absorbs that move's gap and slides item 20 to 40 "
          'with no one-frame jump, ${step}ms apart', (tester) async {
        await tester.pumpWidget(
          app(
            Harness(count: 200, itemsController: ReorderableItemsController()),
            theme: normalTheme(const Duration(milliseconds: 250)),
          ),
        );
        tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position
            .jumpTo(800);
        await tester.pump();
        harnessOf(tester).move(25, 50);
        await tester.pump();
        for (var t = 0; t < 100; t += step) {
          await tester.pump(Duration(milliseconds: step));
        }
        final before = topOf(tester, 20);
        harnessOf(tester).move(50, 2);
        await tester.pump();
        expect((topOf(tester, 20) - before).abs(), lessThan(_floatNoise));
        var previous = topOf(tester, 20);
        for (var frame = 0; frame < 400; frame++) {
          if (!tester.binding.hasScheduledFrame) break;
          await tester.pump(Duration(milliseconds: step));
          final now = topOf(tester, 20);
          expect(now, greaterThanOrEqualTo(previous - _floatNoise));
          previous = now;
        }
        expect(topOf(tester, 20), closeTo(40, _floatNoise));
        expect(topOf(tester, 26), closeTo(240, _floatNoise));
      });

      testWidgets('an app rebuild 100 ms into moveItem(24, 2) keeps item 25, '
          'past both slots, still on every frame, ${step}ms apart', (
        tester,
      ) async {
        await tester.pumpWidget(
          app(
            Harness(count: 200, itemsController: ReorderableItemsController()),
            theme: normalTheme(const Duration(milliseconds: 250)),
          ),
        );
        tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position
            .jumpTo(800);
        await tester.pump();
        final top = topOf(tester, 25);
        harnessOf(tester).move(24, 2);
        await _expectStillEveryFrame(
          tester,
          25,
          top,
          step: step,
          rebuildAt: 100,
        );
      });

      for (final (first, second, still, wait) in const [
        ((25, 22), (22, 2), 26, 0),
        ((20, 23), (23, 2), 25, 100),
      ]) {
        testWidgets('moveItem$first then moveItem$second ${wait}ms later, the '
            'cut move taking its gaps along, holds item $still, past every '
            'slot, still on every frame, ${step}ms apart', (tester) async {
          await tester.pumpWidget(
            app(
              Harness(
                count: 200,
                itemsController: ReorderableItemsController(),
              ),
              theme: normalTheme(const Duration(milliseconds: 250)),
            ),
          );
          tester
              .state<ScrollableState>(find.byType(Scrollable))
              .position
              .jumpTo(800);
          await tester.pump();
          final top = topOf(tester, still);
          harnessOf(tester).move(first.$1, first.$2);
          await tester.pump();
          for (var t = 0; t < wait; t += step) {
            await tester.pump(Duration(milliseconds: step));
          }
          expect(topOf(tester, still), top);
          harnessOf(tester).move(second.$1, second.$2);
          await _expectStillEveryFrame(tester, still, top, step: step);
        });
      }

      for (final wait in const [100, 150, 200, 250]) {
        testWidgets('moveItem(25, 22) then moveItem(22, 2) ${wait}ms later '
            "lets item 23, between the first call's slots, finish its slide "
            'to 160, ${step}ms apart', (tester) async {
          await pumpScrolled(
            tester,
            Harness(count: 200, itemsController: ReorderableItemsController()),
            offset: 800,
          );
          harnessOf(tester).move(25, 22);
          await tester.pump();
          for (var t = 0; t < wait; t += step) {
            await tester.pump(Duration(milliseconds: step));
          }
          harnessOf(tester).move(22, 2);
          await tester.pump();
          for (var frame = 0; frame < 200; frame++) {
            if (!tester.binding.hasScheduledFrame) break;
            await tester.pump(Duration(milliseconds: step));
          }
          expect(topOf(tester, 23), closeTo(160, _floatNoise));
        });
      }
    }

    // The same calls at the same times, frames 25 ms apart before the
    // second call and [step] apart after it: only the frame rate differs.
    for (final (first, second, watch, wait, expected) in const [
      ((25, 22), (22, 2), 23, 100, 160.0),
      ((25, 22), (22, 2), 23, 200, 160.0),
      ((20, 23), (23, 2), 25, 100, 200.0),
      ((25, 22), (22, 2), 26, 0, 240.0),
    ]) {
      for (final step in const [8, 16, 25, 50]) {
        testWidgets('moveItem$first, then moveItem$second ${wait}ms later, '
            'settles item $watch at $expected at any frame rate, '
            '${step}ms apart', (tester) async {
          await pumpScrolled(
            tester,
            Harness(count: 200, itemsController: ReorderableItemsController()),
            offset: 800,
          );
          harnessOf(tester).move(first.$1, first.$2);
          await tester.pump();
          for (var t = 0; t < wait; t += 25) {
            await tester.pump(const Duration(milliseconds: 25));
          }
          harnessOf(tester).move(second.$1, second.$2);
          await tester.pump();
          for (var frame = 0; frame < 400; frame++) {
            if (!tester.binding.hasScheduledFrame) break;
            await tester.pump(Duration(milliseconds: step));
          }
          expect(topOf(tester, watch), closeTo(expected, _floatNoise));
        });
      }
    }
  });

  group('ReorderableListViewLayout calls chained on one key', () {
    for (final last in const [(2, 1), (2, 3)]) {
      testWidgets('moveItem(25, 22), then 100 ms later moveItem(22, 2) and '
          'moveItem$last in one turn, holds item 26 still on every frame and '
          'lets item 23 finish its slide to 160', (tester) async {
        await _pumpChain(tester);
        final top26 = topOf(tester, 26);
        harnessOf(tester).move(25, 22);
        await _pumpFor(tester, 100);
        harnessOf(tester)
          ..move(22, 2)
          ..move(last.$1, last.$2);
        await _expectStillEveryFrame(tester, 26, top26, step: 25);
        expect(topOf(tester, 23), closeTo(160, _floatNoise));
      });
    }

    testWidgets('moveItem(26, 21), then moveItem(21, 24) 100 ms later, holds '
        'item 27, past every slot, still on every frame', (tester) async {
      await _pumpChain(tester);
      final top27 = topOf(tester, 27);
      harnessOf(tester).move(26, 21);
      await _pumpFor(tester, 100);
      harnessOf(tester).move(21, 24);
      await _expectStillEveryFrame(tester, 27, top27, step: 25);
    });

    for (final last in const [(24, 2), (24, 22)]) {
      testWidgets('moveItem(26, 21), moveItem(21, 24) 75 ms later, then '
          'moveItem$last 75 ms after that, holds item 27 still on every '
          'frame', (tester) async {
        await _pumpChain(tester);
        final top27 = topOf(tester, 27);
        harnessOf(tester).move(26, 21);
        await _pumpFor(tester, 75);
        harnessOf(tester).move(21, 24);
        await _pumpFor(tester, 75);
        harnessOf(tester).move(last.$1, last.$2);
        await _expectStillEveryFrame(tester, 27, top27, step: 25);
        if (last == (24, 2)) {
          expect(topOf(tester, 20), closeTo(40, _floatNoise));
          expect(topOf(tester, 23), closeTo(160, _floatNoise));
        }
      });
    }

    testWidgets('moveItem(22, 25) of an item still growing in from insertItem '
        'slides item 26 from where it shows to 280 with no one-frame jump', (
      tester,
    ) async {
      await _pumpChain(tester);
      harnessOf(tester).insert(22, 900);
      await _pumpFor(tester, 100);
      final before = topOf(tester, 26);
      harnessOf(tester).move(22, 25);
      await tester.pump();
      expect((topOf(tester, 26) - before).abs(), lessThan(_floatNoise));
      var previous = topOf(tester, 26);
      for (var frame = 0; frame < 400; frame++) {
        if (!tester.binding.hasScheduledFrame) break;
        await tester.pump(const Duration(milliseconds: 25));
        final now = topOf(tester, 26);
        expect(now, greaterThanOrEqualTo(previous - _floatNoise));
        previous = now;
      }
      expect(topOf(tester, 26), closeTo(280, _floatNoise));
    });

    testWidgets('a second moveItem of a kept-alive key, made after a scroll '
        'that left every slot of both moves unlaid, lets items 22 and 25 '
        'finish their slide to 40 and 160', (tester) async {
      await _pumpChain(tester, offset: 0, keepAliveIds: {2});
      harnessOf(tester).move(2, 50);
      await _pumpFor(tester, 50);
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(800);
      await _pumpFor(tester, 50);
      harnessOf(tester).move(50, 60);
      await _settle(tester);
      expect(topOf(tester, 22), closeTo(40, _floatNoise));
      expect(topOf(tester, 25), closeTo(160, _floatNoise));
    });

    testWidgets('rebuilt chain: moveItem(26, 21), then moveItem(21, 24) 75 ms '
        'later, with an app rebuild 50 ms after it, holds item 27 still on '
        'every frame', (tester) async {
      await _pumpChain(tester);
      final top27 = topOf(tester, 27);
      harnessOf(tester).move(26, 21);
      await _pumpFor(tester, 75);
      harnessOf(tester).move(21, 24);
      await _expectStillEveryFrame(tester, 27, top27, step: 25, rebuildAt: 50);
    });

    testWidgets('reversed chain: in a reversed list, moveItem(25, 22), then '
        'moveItem(22, 2) 100 ms later, holds item 26 still on every frame', (
      tester,
    ) async {
      await _pumpChain(tester, reverse: true);
      final top26 = topOf(tester, 26);
      harnessOf(tester).move(25, 22);
      await _pumpFor(tester, 100);
      harnessOf(tester).move(22, 2);
      await _expectStillEveryFrame(tester, 26, top26, step: 25);
    });

    testWidgets('caller transition chain: under a caller transition that sizes '
        'the item by its animation, moveItem(25, 22), then moveItem(22, 2) '
        '100 ms later, holds item 26 still on every frame', (tester) async {
      await _pumpChain(
        tester,
        itemTransitionBuilder: (context, animation, child) =>
            SizeTransition(sizeFactor: animation, child: child),
      );
      final top26 = topOf(tester, 26);
      harnessOf(tester).move(25, 22);
      await _pumpFor(tester, 100);
      harnessOf(tester).move(22, 2);
      await _expectStillEveryFrame(tester, 26, top26, step: 25);
    });

    testWidgets('a moveItem of an item still growing in keeps its fade from '
        'the opacity it shows, with no flash to 0', (tester) async {
      await _pumpChain(tester);
      harnessOf(tester).move(25, 22);
      await _pumpFor(tester, 100);
      final before = enteringOpacity(tester, 25);
      harnessOf(tester).move(22, 20);
      await tester.pump();
      expect(
        enteringOpacity(tester, 25),
        greaterThanOrEqualTo(before - _floatNoise),
      );
    });

    testWidgets('a second moveItem of a key the list never laid out, made '
        'while its first still runs, keeps item 23 still and settles item 26 '
        'at 240', (tester) async {
      await _pumpChain(tester);
      final top23 = topOf(tester, 23);
      harnessOf(tester).move(100, 24);
      await _pumpFor(tester, 100);
      harnessOf(tester).move(24, 30);
      await _expectStillEveryFrame(tester, 23, top23, step: 25);
      expect(topOf(tester, 26), closeTo(240, _floatNoise));
    });

    testWidgets("a scroll up that lays out a held move's closing gap, "
        'above the viewport until then, keeps item 24 still on that frame', (
      tester,
    ) async {
      await _pumpChain(tester, offset: 500);
      harnessOf(tester).move(14, 50);
      await _pumpFor(tester, 100);
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(900);
      await tester.pump();
      final before = topOf(tester, 24);
      position.jumpTo(800);
      await tester.pump();
      expect(topOf(tester, 24), closeTo(before + 100, _floatNoise));
    });

    testWidgets('a moveItem of a key the list never laid out, into view, keeps '
        'item 23, before its new slot, still and slides item 25 to 240', (
      tester,
    ) async {
      await _pumpChain(tester);
      final top23 = topOf(tester, 23);
      harnessOf(tester).move(100, 24);
      await _expectStillEveryFrame(tester, 23, top23, step: 25);
      expect(topOf(tester, 25), closeTo(240, _floatNoise));
    });

    for (final (call, expected, act)
        in <(String, double, void Function(HarnessState))>[
          ('insertItem(0)', 240, (harness) => harness.insert(0, 900)),
          ('insertItem(10)', 240, (harness) => harness.insert(10, 901)),
          ('removeItem(1)', 160, (harness) => harness.remove(1)),
        ]) {
      testWidgets('$call 100 ms into a held moveItem(24, 2), with an app '
          'rebuild at 150 ms, settles item 25 at $expected', (tester) async {
        await _pumpChain(tester);
        harnessOf(tester).move(24, 2);
        await _pumpFor(tester, 100);
        act(harnessOf(tester));
        await _pumpFor(tester, 50);
        tester.element(find.byType(Harness).first).markNeedsBuild();
        await _settle(tester);
        expect(topOf(tester, 25), closeTo(expected, _floatNoise));
      });
    }

    testWidgets('remove cutting a move: removeItem(22) 100 ms into '
        'moveItem(25, 22) moves item 26 with no one-frame jump and its '
        'leaving copy with no flash, and settles item 26 at 200', (
      tester,
    ) async {
      await _pumpChain(tester);
      harnessOf(tester).move(25, 22);
      await _pumpFor(tester, 100);
      final before = topOf(tester, 26);
      final fade = opacity(tester, 25);
      harnessOf(tester).remove(22);
      await tester.pump();
      expect((topOf(tester, 26) - before).abs(), lessThan(_floatNoise));
      expect(opacity(tester, 25), closeTo(fade, _floatNoise));
      await _settle(tester);
      expect(topOf(tester, 26), closeTo(200, _floatNoise));
    });

    testWidgets('insert back after a cut remove: insertItem of key 25 while '
        'the builder copy of a removeItem that cut its move still leaves '
        'settles item 25 at 80, whole', (tester) async {
      await _pumpChain(tester);
      harnessOf(tester).move(25, 22);
      await _pumpFor(tester, 100);
      harnessOf(tester).remove(22, builder: (_) => const SizedBox(height: 40));
      await _pumpFor(tester, 50);
      harnessOf(tester).insert(22, 25);
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(topOf(tester, 25), closeTo(80, _floatNoise));
      expect(opacity(tester, 25), 1);
    });

    testWidgets('remove in the turn of its move: moveItem(25, 22) and '
        'removeItem(22) in one turn slide item 26 from 240 to 200 with no '
        'one-frame jump', (tester) async {
      await _pumpChain(tester);
      harnessOf(tester)
        ..move(25, 22)
        ..remove(22);
      await _expectSlide(tester, 26, from: 240, to: 200);
    });

    testWidgets('remove cutting a move at its start: removeItem(22) 10 ms '
        'into moveItem(25, 22) slides item 26 to 200 with no one-frame '
        'jump', (tester) async {
      await _pumpChain(tester);
      harnessOf(tester).move(25, 22);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      final before = topOf(tester, 26);
      harnessOf(tester).remove(22);
      await _expectSlide(tester, 26, from: before, to: 200);
    });

    testWidgets('remove of a whole-slot insert: removeItem(5) one frame after '
        'an insertItem(5) before the laid-out items, scrolled into view, '
        'slides item 5 from 240 to 200 with no one-frame jump', (tester) async {
      await _pumpChain(tester);
      harnessOf(tester).insert(5, 900);
      await _pumpFor(tester, 25);
      tester.state<ScrollableState>(find.byType(Scrollable)).position.jumpTo(0);
      await tester.pump();
      final before = topOf(tester, 5);
      harnessOf(tester).remove(5);
      await _expectSlide(tester, 5, from: before, to: 200);
    });

    testWidgets('remove of a key the list never laid out: removeItem(24) '
        '100 ms into moveItem(100, 24) keeps item 23 still and settles items '
        '24 and 25 at 160 and 200', (tester) async {
      await _pumpChain(tester);
      final top23 = topOf(tester, 23);
      harnessOf(tester).move(100, 24);
      await _pumpFor(tester, 100);
      harnessOf(tester).remove(24);
      await _expectStillEveryFrame(tester, 23, top23, step: 25);
      expect(topOf(tester, 24), closeTo(160, _floatNoise));
      expect(topOf(tester, 25), closeTo(200, _floatNoise));
    });

    testWidgets('remove of a key whose move left a closing gap in its slot: '
        'removeItem(2) 100 ms into moveItem(25, 2) keeps item 27, past both '
        'slots, still on every frame', (tester) async {
      await _pumpChain(tester);
      harnessOf(tester).move(25, 2);
      await _pumpFor(tester, 100);
      final top27 = topOf(tester, 27);
      harnessOf(tester).remove(2);
      await _expectStillEveryFrame(tester, 27, top27, step: 25);
    });

    testWidgets('a second call of a turn on a held key carries the extent the '
        'first call turned into a gap: moveItem(27, 29) and moveItem(29, 22) '
        '100 ms into a held moveItem(2, 27) keep item 31 still on every '
        'frame', (tester) async {
      await _pumpChain(tester, offset: 1000);
      harnessOf(tester).move(2, 27);
      await _pumpFor(tester, 100);
      final top31 = topOf(tester, 31);
      harnessOf(tester)
        ..move(27, 29)
        ..move(29, 22);
      await _expectStillEveryFrame(tester, 31, top31, step: 25);
    });

    testWidgets(
      'a second call of a turn that moves the key before the laid-out '
      'items: moveItem(22, 30) and moveItem(30, 5) 100 ms into a held '
      'moveItem(2, 22) keep item 26 still on every frame',
      (tester) async {
        await _pumpChain(tester);
        harnessOf(tester).move(2, 22);
        await _pumpFor(tester, 100);
        final top26 = topOf(tester, 26);
        harnessOf(tester)
          ..move(22, 30)
          ..move(30, 5);
        await _expectStillEveryFrame(tester, 26, top26, step: 25);
      },
    );

    testWidgets('a second call of a turn that removes: moveItem(22, 30) and '
        'removeItem(30) 100 ms into a held moveItem(2, 22) keep item 26 still '
        'on every frame', (tester) async {
      await _pumpChain(tester);
      harnessOf(tester).move(2, 22);
      await _pumpFor(tester, 100);
      final top26 = topOf(tester, 26);
      harnessOf(tester)
        ..move(22, 30)
        ..remove(30);
      await _expectStillEveryFrame(tester, 26, top26, step: 25);
    });

    testWidgets('caller transition that never sizes: removeItem(22) 100 ms '
        'into moveItem(25, 22) keeps item 26 and the leaving copy fade where '
        'they are on the call frame', (tester) async {
      await _pumpChain(
        tester,
        itemTransitionBuilder: (context, animation, child) =>
            FadeTransition(opacity: animation, child: child),
      );
      harnessOf(tester).move(25, 22);
      await _pumpFor(tester, 100);
      final before = topOf(tester, 26);
      final fade = opacity(tester, 25);
      harnessOf(tester).remove(22);
      await tester.pump();
      expect(topOf(tester, 26), closeTo(before, _floatNoise));
      expect(opacity(tester, 25), closeTo(fade, _floatNoise));
    });

    testWidgets('caller transition that never sizes: a second moveItem 100 ms '
        'in closes the old slot from the 40 px the item shows, so item 26 '
        'moves down by the new slot alone on the call frame', (tester) async {
      await _pumpChain(
        tester,
        itemTransitionBuilder: (context, animation, child) =>
            FadeTransition(opacity: animation, child: child),
      );
      // The step puts item 26 past the viewport, into the cache band.
      double top26() =>
          tester
              .getTopLeft(find.byKey(const ValueKey(26), skipOffstage: false))
              .dy -
          tester.getTopLeft(find.byType(Scrollable)).dy;
      harnessOf(tester).move(25, 22);
      await _pumpFor(tester, 100);
      final before = top26();
      harnessOf(tester).move(22, 20);
      await tester.pump();
      expect(top26() - before, closeTo(40, _floatNoise));
    });

    testWidgets('a focused moveItem to a slot laid out above the view books '
        'no jump and reveals the item', (tester) async {
      await _pumpChain(tester);
      final position = _positionOf(tester);
      await focusItem(tester, 20);

      harnessOf(tester).move(20, 13);
      await tester.pump();

      expect(position.pixels, 800);
      await _settle(tester);
      expect(builtInView(tester, 20), isTrue);
      expect(focusedLabel(), 'item 20');
    });

    testWidgets('a focused moveItem then Alt+Up into a laid-out slot books no '
        'jump', (tester) async {
      await _pumpChain(tester);
      final position = _positionOf(tester);
      await focusItem(tester, 20);

      harnessOf(tester).move(20, 14);
      await altNow(tester, LogicalKeyboardKey.arrowUp);
      await tester.pump();

      expect(position.pixels, 800);
      await _settle(tester);
      expect(builtInView(tester, 20), isTrue);
      expect(focusedLabel(), 'item 20');
    });

    testWidgets('an unfocused screen-reader move in the frame of a moveItem '
        "keeps each item's state", (tester) async {
      await _pumpChain(tester);
      final moved = itemState(tester, 20);
      final passed = itemState(tester, 13);

      // The screen reader moves item 20 on from the slot the call gave it,
      // to just before item 13, the first item the last frame laid out.
      harnessOf(tester).move(20, 14);
      _readerMoveNow(tester, 20, 'Move up');
      await _settle(tester);

      expect(statesOf(tester, 20), [same(moved)]);
      expect(statesOf(tester, 13), [same(passed)]);
    });

    // The two moves of one focused item in one turn: the slot the first
    // call aims at, then the slot the item ends at.
    final twoMoves = ValueVariant<((int, int), (int, int))>({
      ((20, 13), (13, 120)),
      ((20, 120), (120, 13)),
    });
    testWidgets('two moveItem calls on one focused item in one frame aim the '
        'jump at its last slot', (tester) async {
      await _pumpChain(tester);
      final position = _positionOf(tester);
      await focusItem(tester, 20);
      final (first, last) = twoMoves.currentValue!;

      harnessOf(tester)
        ..move(first.$1, first.$2)
        ..move(last.$1, last.$2);
      await tester.pump();

      // The jump's estimate puts slot 120 at the view's leading edge.
      expect(position.pixels, last.$2 == 120 ? 120 * 40.0 : 800);
      await _settle(tester);
      expect(builtInView(tester, 20), isTrue);
      expect(focusedLabel(), 'item 20');
    }, variant: twoMoves);

    testWidgets('a focused moveItem to a laid-out slot after a screen-reader '
        'move of another item to the end in the same turn wins: the list '
        'shows the focused item, never reveals the other, and keeps the other '
        'alive off screen with its State', (tester) async {
      await _pumpChain(tester);
      final position = _positionOf(tester);
      await focusItem(tester, 20);
      final moved = itemState(tester, 20);
      final other = itemState(tester, 25);

      _readerMoveNow(tester, 25, 'Move to the end');
      harnessOf(tester).move(20, 13);
      await tester.pump();

      // The later call's target wins: item 25's jump to the end never runs,
      // and the first frame lays out item 20 where the move call alone does.
      expect(harnessOf(tester).ids.last, 25);
      expect(position.pixels, 800);
      expect(statesOf(tester, 20), [same(moved)]);
      await _settle(tester);
      expect(statesOf(tester, 20), [same(moved)]);
      expect(builtInView(tester, 20), isTrue);
      expect(focusedLabel(), 'item 20');
      expect(position.pixels, lessThan(200 * 40.0 - 300));
      expect(builtInView(tester, 25), isFalse);
      // The superseded move skips only its jump and reveal: item 25 stays
      // alive off screen, never disposed and never built again.
      expect(other.mounted, isTrue);
      expect(statesOf(tester, 25), [same(other)]);

      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(builtInView(tester, 25), isTrue);
      expect(statesOf(tester, 25), [same(other)]);
      expect(focusedLabel(), 'item 20');
    });

    testWidgets('a focused moveItem to an unbuilt slot after a screen-reader '
        'move of another item to the end in the same turn keeps the other '
        'alive off screen with its State', (tester) async {
      await _pumpChain(tester);
      await focusItem(tester, 20);
      final moved = itemState(tester, 20);
      final other = itemState(tester, 25);

      _readerMoveNow(tester, 25, 'Move to the end');
      harnessOf(tester).move(20, 2);
      await tester.pump();
      await _settle(tester);

      expect(statesOf(tester, 20), [same(moved)]);
      expect(builtInView(tester, 20), isTrue);
      expect(focusedLabel(), 'item 20');
      expect(other.mounted, isTrue);
      expect(statesOf(tester, 25), [same(other)]);
    });

    testWidgets('a focused moveItem within the view after a screen-reader '
        'move of another item to the end in the same turn keeps the other '
        'alive off screen with its State, never revealed', (tester) async {
      await _pumpChain(tester);
      final position = _positionOf(tester);
      await focusItem(tester, 20);
      final moved = itemState(tester, 20);
      final other = itemState(tester, 25);

      _readerMoveNow(tester, 25, 'Move to the end');
      harnessOf(tester).move(20, 22);
      await tester.pump();
      await _settle(tester);

      expect(statesOf(tester, 20), [same(moved)]);
      expect(builtInView(tester, 20), isTrue);
      expect(focusedLabel(), 'item 20');
      expect(position.pixels, 800);
      expect(builtInView(tester, 25), isFalse);
      expect(other.mounted, isTrue);
      expect(statesOf(tester, 25), [same(other)]);

      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(builtInView(tester, 25), isTrue);
      expect(statesOf(tester, 25), [same(other)]);
      expect(focusedLabel(), 'item 20');
    });

    testWidgets('a screen-reader move a later one of its turn superseded, then '
        "the app's re-sort of its data with no call, keeps the item alive with "
        'its State, and the list neither scrolls to it nor focuses it', (
      tester,
    ) async {
      final position = await _pumpNear(
        tester,
        Harness(
          count: 200,
          itemsController: ReorderableItemsController(),
          appIndex: true,
        ),
      );
      final other = itemState(tester, 25);

      // One turn: item 20's screen-reader move wins over item 25's, which
      // stays parked off screen at the end.
      _readerMoveNow(tester, 25, 'Move to the end');
      _readerMoveNow(tester, 20, 'Move up');
      await tester.pumpAndSettle();
      final harness = harnessOf(tester);
      expect(harness.ids.last, 25);
      expect(builtInView(tester, 25), isFalse);
      expect(statesOf(tester, 25), [same(other)]);
      final settled = position.pixels;
      final primary = FocusManager.instance.primaryFocus;

      harness.moveData(harness.ids.indexOf(25), 150);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(position.pixels, settled);
      expect(FocusManager.instance.primaryFocus, same(primary));
      expect(builtInView(tester, 25), isFalse);
      expect(statesOf(tester, 25), [same(other)]);

      // The kept item follows the re-sort to its new slot.
      position.jumpTo(150 * 40.0);
      await tester.pump();
      expect(builtInView(tester, 25), isTrue);
      expect(statesOf(tester, 25), [same(other)]);
      expect(FocusManager.instance.primaryFocus, same(primary));
    });

    testWidgets('a moveItem of a parked item a screen reader moved, before a '
        'screen-reader move of another item in the same turn, keeps the '
        'parked item alive off screen with its State, never revealed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final outside = FocusNode(debugLabel: 'outside');
      addTearDown(outside.dispose);
      final state = await _pumpParkedReaderMove(tester, outside);
      positionOf(tester).jumpTo(4000);
      await tester.pump();
      expect(builtInView(tester, 101), isTrue);

      // One turn: the app's moveItem of the parked item, then a screen-reader
      // move of a shown item, which wins.
      final harness = harnessOf(tester);
      harness.move(harness.ids.indexOf(107), 150);
      moveActionNow(tester, 101, 'Move up');
      await tester.pumpAndSettle();

      expect(harness.ids[150], 107);
      expect(harness.ids[100], 101);
      expectKept(tester, 107, state);
      expect(builtInView(tester, 107), isFalse);
      expect(builtInView(tester, 101), isTrue);
      expect(outside.hasPrimaryFocus, isTrue);
      handle.dispose();
    });

    testWidgets('two items parked off screen at once each keep their State: a '
        'call that takes one out leaves the other parked, and once the other '
        'is laid out it is a plain item again', (tester) async {
      final handle = tester.ensureSemantics();
      final outside = FocusNode(debugLabel: 'outside');
      addTearDown(outside.dispose);
      final first = await _pumpParkedReaderMove(tester, outside);
      final position = positionOf(tester)..jumpTo(4000);
      await tester.pump();
      final second = itemState(tester, 102);

      // One turn: a screen-reader move of item 102 to the end, then one of
      // item 101 in place, which wins: item 102 parks off screen as well.
      moveActionNow(tester, 102, 'Move to the end');
      moveActionNow(tester, 101, 'Move up');
      await tester.pumpAndSettle();
      final harness = harnessOf(tester);
      expect(harness.ids.last, 102);
      expect(builtInView(tester, 102), isFalse);
      expect(statesOf(tester, 102), [same(second)]);
      expectKept(tester, 107, first);

      harness.remove(harness.ids.indexOf(102));
      await tester.pumpAndSettle();
      expect(statesOf(tester, 102), isEmpty);
      expectKept(tester, 107, first);

      position.jumpTo(4600);
      await tester.pump();
      expect(builtInView(tester, 107), isTrue);
      expectKept(tester, 107, first);
      position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(statesOf(tester, 107), isEmpty);
      expect(outside.hasPrimaryFocus, isTrue);
      handle.dispose();
    });

    testWidgets("a parked item whose element the app's data change with no "
        'call disposes leaves no park behind: an item of the same key the app '
        'inserts later keeps its own State through a later call', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final outside = FocusNode(debugLabel: 'outside');
      addTearDown(outside.dispose);
      final parked = await _pumpParkedReaderMove(tester, outside);
      final harness = harnessOf(tester);

      // The app puts another item in the parked item's place, keeping the
      // count, so the parked element leaves through no list path.
      harness.replaceData(harness.ids.indexOf(107), 999);
      await tester.pumpAndSettle();
      expect(parked.mounted, isFalse);

      harness.insert(0, 107);
      await tester.pumpAndSettle();
      final position = positionOf(tester)..jumpTo(0);
      await tester.pumpAndSettle();
      final fresh = itemState(tester, 107);

      harness.insert(199, 500);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(position.pixels, 0);
      expect(statesOf(tester, 107), [same(fresh)]);
      expect(builtInView(tester, 107), isTrue);
      expect(outside.hasPrimaryFocus, isTrue);
      handle.dispose();
    });

    testWidgets('an item a focused move parked off screen, whose node loses '
        "focus in the turn of the app's re-sort of its data with no call, "
        'leaves with its State, and the list scrolls nowhere', (tester) async {
      final handle = tester.ensureSemantics();
      final outside = FocusNode(debugLabel: 'outside');
      addTearDown(outside.dispose);
      final parked = await _pumpParkedReaderMove(
        tester,
        outside,
        focusedId: 107,
        appIndex: true,
      );
      final position = positionOf(tester);
      final settled = position.pixels;
      final harness = harnessOf(tester);

      outside.requestFocus();
      harness.moveData(harness.ids.indexOf(107), 150);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(position.pixels, settled);
      expect(parked.mounted, isFalse);
      expect(outside.hasPrimaryFocus, isTrue);
      handle.dispose();
    });

    testWidgets('a moveItem of an item a screen reader parked, then a moveItem '
        "of the focused item in the same turn, which wins, then the app's "
        're-sort of its data with no call, keeps the parked item alive with '
        'its State, and the list neither scrolls to it nor moves focus', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final outside = FocusNode(debugLabel: 'outside');
      addTearDown(outside.dispose);
      final parked = await _pumpParkedReaderMove(
        tester,
        outside,
        focusedId: 103,
        appIndex: true,
      );
      final focused = FocusManager.instance.primaryFocus;
      final harness = harnessOf(tester);

      // One turn: the app moves the parked item, then the focused one, which
      // wins.
      harness
        ..move(harness.ids.indexOf(107), 150)
        ..move(harness.ids.indexOf(103), harness.ids.indexOf(103) - 1);
      await tester.pumpAndSettle();
      final position = positionOf(tester);
      final settled = position.pixels;
      expect(builtInView(tester, 103), isTrue);
      expect(builtInView(tester, 107), isFalse);
      expectKept(tester, 107, parked, node: focused);

      harness.moveData(harness.ids.indexOf(107), 160);
      await tester.pumpAndSettle();

      expect(position.pixels, settled);
      expect(builtInView(tester, 107), isFalse);
      expectKept(tester, 107, parked, node: focused);
      handle.dispose();
    });
  });
}

/// Pumps a 200-item list whose item 108 is 400 px, with no cache extent,
/// above a node [outside] that holds primary focus, or with item
/// [focusedId] focused instead; a screen reader then moves item 107 down
/// past item 108, whose jump misses, and the EndUser drags the list while
/// the reach runs, so item 107 stays parked off screen. With [appIndex] the
/// list gets `findChildIndexCallback`. Returns item 107's State, marked
/// expanded.
Future<ItemState> _pumpParkedReaderMove(
  WidgetTester tester,
  FocusNode outside, {
  int? focusedId,
  bool appIndex = false,
}) async {
  await tester.pumpWidget(
    app(
      Column(
        children: [
          Expanded(
            child: Harness(
              count: 200,
              heights: const {108: 400},
              scrollCacheExtent: const ScrollCacheExtent.pixels(0),
              itemsController: ReorderableItemsController(),
              appIndex: appIndex,
            ),
          ),
          SizedBox(
            height: 40,
            child: Focus(focusNode: outside, child: const SizedBox.expand()),
          ),
        ],
      ),
    ),
  );
  positionOf(tester).jumpTo(4060);
  await tester.pump();
  final state = itemState(tester, 107)..expanded = true;
  if (focusedId == null) {
    outside.requestFocus();
    await tester.pump();
  } else {
    await focusItem(tester, focusedId);
  }

  moveActionNow(tester, 107, 'Move down');
  await tester.pump();
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(Scrollable).first),
  );
  await gesture.moveBy(const Offset(0, 30));
  await tester.pump();
  await gesture.moveBy(const Offset(0, 30));
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
  expectKept(tester, 107, state);
  expect(builtInView(tester, 107), isFalse);
  return state;
}

/// The scroll position of the one list in the tree.
ScrollPosition _positionOf(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position;

/// Performs the move action labeled [label] on item [id], as a screen reader
/// does, and pumps no frame, so the move lands in the current turn.
void _readerMoveNow(WidgetTester tester, int id, String label) {
  final node = tester.getSemantics(
    find.byKey(ValueKey(id), skipOffstage: false),
  );
  node.owner!.performAction(
    node.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
  );
}

/// Pumps the call's frame, then frames 25 ms apart until the list settles,
/// and expects item [id] to move from [from] to [to] without a step of more
/// than 25 px between two frames: a jump takes the whole 40 px slot at once.
Future<void> _expectSlide(
  WidgetTester tester,
  int id, {
  required double from,
  required double to,
}) async {
  await tester.pump();
  var previous = topOf(tester, id);
  expect((previous - from).abs(), lessThan(_floatNoise));
  final steps = <String>[];
  for (var frame = 0; frame < 400; frame++) {
    if (!tester.binding.hasScheduledFrame) break;
    await tester.pump(const Duration(milliseconds: 25));
    final now = topOf(tester, id);
    if ((now - previous).abs() > 25) steps.add(now.toStringAsFixed(2));
    previous = now;
  }
  expect(steps, isEmpty, reason: 'item $id jumped to ${steps.join(', ')}');
  expect(topOf(tester, id), closeTo(to, _floatNoise));
}

/// The px a held item's place may drift by.
const _floatNoise = 0.01;

/// Pumps frames [step] ms apart from the next one until the list settles,
/// marking the harness for rebuild [rebuildAt] ms in when given, and
/// expects item [id] within [_floatNoise] of [top] on every frame: the hold
/// adds up each layout's growth, whose float rounding stays far below it.
Future<void> _expectStillEveryFrame(
  WidgetTester tester,
  int id,
  double top, {
  required int step,
  int? rebuildAt,
}) async {
  final misses = <String>[];
  var elapsed = 0;
  void check() {
    final found = find.byKey(ValueKey(id));
    if (found.evaluate().isEmpty) {
      misses.add('${elapsed}ms gone');
      return;
    }
    final now = topOf(tester, id);
    if ((now - top).abs() > _floatNoise) {
      misses.add('${elapsed}ms ${now.toStringAsFixed(2)}');
    }
  }

  await tester.pump();
  check();
  var rebuilt = rebuildAt == null;
  for (var frame = 0; frame < 400; frame++) {
    if (!tester.binding.hasScheduledFrame && rebuilt) break;
    if (!rebuilt && elapsed >= rebuildAt!) {
      tester.element(find.byType(Harness).first).markNeedsBuild();
      rebuilt = true;
    }
    await tester.pump(Duration(milliseconds: step));
    elapsed += step;
    check();
  }
  expect(
    misses,
    isEmpty,
    reason:
        'item $id expected at $top; misses (${misses.length}): '
        '${misses.take(3).join(', ')} ... '
        'last ${misses.isEmpty ? '' : misses.last}',
  );
}

/// [child] under the app's media, with [topPadding] px of media padding at
/// the top and the [disableAnimations] flag.
Widget _withMedia(
  Widget child, {
  required double topPadding,
  required bool disableAnimations,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      padding: EdgeInsets.only(top: topPadding),
      disableAnimations: disableAnimations,
    ),
    child: child,
  ),
);

/// The place of each item that overlaps the list's viewport, from the
/// viewport's top-left corner.
Map<int, Offset> _placesInView(WidgetTester tester) {
  final view = tester.getRect(find.byType(Scrollable));
  return {
    for (final item in tester.widgetList<Item>(find.byType(Item)))
      if (_overlaps(tester.getRect(find.byKey(ValueKey(item.id))), view))
        item.id:
            tester.getTopLeft(find.byKey(ValueKey(item.id))) - view.topLeft,
  };
}

/// Whether [a] and [b] share an area of more than 0 px.
bool _overlaps(Rect a, Rect b) {
  final shared = a.intersect(b);
  return shared.width > 0 && shared.height > 0;
}

/// [_expectStillEveryFrame] for each item of [places], at its place from
/// the viewport's top-left corner along both axes, less what [scrolling]
/// scrolled since; [call] runs [callAt] ms in.
Future<void> _expectEachStillEveryFrame(
  WidgetTester tester,
  Map<int, Offset> places, {
  required int step,
  ScrollPosition? scrolling,
  int? callAt,
  VoidCallback? call,
}) async {
  final misses = <String>[];
  var elapsed = 0;
  final startPixels = scrolling?.pixels ?? 0;
  void check() {
    final view = tester.getTopLeft(find.byType(Scrollable));
    final scrolled = Offset(0, (scrolling?.pixels ?? 0) - startPixels);
    for (final MapEntry(key: id, value: place) in places.entries) {
      final found = find.byKey(ValueKey(id));
      if (found.evaluate().isEmpty) {
        misses.add('${elapsed}ms $id gone');
        continue;
      }
      final now = tester.getTopLeft(found) - view + scrolled;
      if ((now - place).distance > _floatNoise) {
        misses.add('${elapsed}ms $id at $now');
      }
    }
  }

  await tester.pump();
  check();
  var called = callAt == null;
  for (var frame = 0; frame < 400; frame++) {
    if (!tester.binding.hasScheduledFrame && called) break;
    if (!called && elapsed >= callAt!) {
      call?.call();
      called = true;
    }
    await tester.pump(Duration(milliseconds: step));
    elapsed += step;
    check();
  }
  expect(
    misses,
    isEmpty,
    reason:
        'items ${places.keys} expected still; misses (${misses.length}): '
        '${misses.take(3).join(', ')} ... '
        'last ${misses.isEmpty ? '' : misses.last}',
  );
}

/// The most px an item sliding under a 250 ms motion moves between two
/// frames 16 ms apart; a jump takes a whole 40 px slot at once.
const _maxSlideStep = 20.0;

/// Pumps the next frame, then frames [step] ms apart until the list
/// settles, and expects on every frame each item of [held] at its top there,
/// each item of [sliding] as [_slideMisses] checks it, and [scroll], when
/// given, at the pixels it shows now; then each item of [sliding] at its top.
Future<void> _expectSlidesWhileHeld(
  WidgetTester tester, {
  required Map<int, double> held,
  required Map<int, double> sliding,
  required int step,
  ScrollPosition? scroll,
}) async {
  final misses = <String>[];
  final pixels = scroll?.pixels;
  final previous = {
    for (final id in sliding.keys) id: _cachedTopOf(tester, id),
  };
  var elapsed = 0;
  void check() => misses.addAll([
    for (final miss in _heldMisses(tester, held)) '${elapsed}ms $miss',
    for (final miss in _slideMisses(tester, sliding, previous))
      '${elapsed}ms $miss',
    if (pixels != null && (scroll!.pixels - pixels).abs() > _floatNoise)
      '${elapsed}ms scrolled to ${scroll.pixels}',
  ]);

  await tester.pump();
  check();
  for (
    var frame = 0;
    frame < 400 && tester.binding.hasScheduledFrame;
    frame++
  ) {
    await tester.pump(Duration(milliseconds: step));
    elapsed += step;
    check();
  }
  expect(misses, isEmpty, reason: 'misses: ${misses.take(3).join(', ')}');
  for (final MapEntry(key: id, value: top) in sliding.entries) {
    expect(_cachedTopOf(tester, id), closeTo(top, _floatNoise), reason: '$id');
  }
}

/// Each item of [held] farther than [_floatNoise] from its top there.
List<String> _heldMisses(WidgetTester tester, Map<int, double> held) => [
  for (final MapEntry(key: id, value: top) in held.entries)
    if ((_cachedTopOf(tester, id) - top).abs() > _floatNoise)
      '$id at ${_cachedTopOf(tester, id)}',
];

/// Each item of [sliding] that moved away from its top there since its top
/// in [previous], or by more than [_maxSlideStep] px; notes each item's top
/// now in [previous].
List<String> _slideMisses(
  WidgetTester tester,
  Map<int, double> sliding,
  Map<int, double> previous,
) {
  final misses = <String>[];
  for (final MapEntry(key: id, value: top) in sliding.entries) {
    final now = _cachedTopOf(tester, id);
    final was = previous[id]!;
    if ((now - top).abs() > (was - top).abs() + _floatNoise ||
        (now - was).abs() > _maxSlideStep) {
      misses.add('$id from $was to $now');
    }
    previous[id] = now;
  }
  return misses;
}

/// Pumps a 200-item list under a 250 ms motion, scrolled to [offset], with
/// an items controller.
Future<void> _pumpChain(
  WidgetTester tester, {
  double offset = 800,
  bool reverse = false,
  Set<int>? keepAliveIds,
  Widget Function(BuildContext, Animation<double>, Widget)?
  itemTransitionBuilder,
}) async {
  await tester.pumpWidget(
    app(
      Harness(
        count: 200,
        itemsController: ReorderableItemsController(),
        reverse: reverse,
        keepAliveIds: keepAliveIds,
        itemTransitionBuilder: itemTransitionBuilder,
      ),
      theme: normalTheme(const Duration(milliseconds: 250)),
    ),
  );
  tester
      .state<ScrollableState>(find.byType(Scrollable))
      .position
      .jumpTo(offset);
  await tester.pump();
}

/// Pumps the frame that starts the motion a call began, then [ms] of frames
/// [step] ms apart.
Future<void> _pumpFor(WidgetTester tester, int ms, {int step = 25}) async {
  await tester.pump();
  for (var elapsed = 0; elapsed < ms; elapsed += step) {
    await tester.pump(Duration(milliseconds: step));
  }
}

/// Pumps frames [step] ms apart until none is scheduled, at most 400.
Future<void> _settle(WidgetTester tester, {int step = 25}) async {
  for (var frame = 0; frame < 400; frame++) {
    if (!tester.binding.hasScheduledFrame) break;
    await tester.pump(Duration(milliseconds: step));
  }
}
