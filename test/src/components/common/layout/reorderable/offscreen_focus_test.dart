@Tags(['slow'])
library;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart'
    show RenderSliverMultiBoxAdaptor, SliverMultiBoxAdaptorParentData;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'reorderable_test_helpers.dart';

/// The scroll offset the list's sliver laid item [id] out at.
double layoutOffsetOf(WidgetTester tester, int id) {
  var slot = tester.renderObject(find.byKey(ValueKey(id)));
  while (slot.parent is! RenderSliverMultiBoxAdaptor) {
    slot = slot.parent!;
  }
  return (slot.parentData! as SliverMultiBoxAdaptorParentData).layoutOffset!;
}

void main() {
  group('ReorderableListViewLayout focused item gone or scrolled away', () {
    /// Pumps [count] items on a list of [shape], `vertical`, `reversed`,
    /// `horizontal`, or `right-to-left`, scrolled to px 4000, focuses item
    /// 103, and returns its State and the list's position.
    Future<(ItemState, ScrollPosition)> pumpShaped(
      WidgetTester tester,
      String shape, {
      int count = 1000,
    }) async {
      if (shape == 'vertical') {
        return pumpFocusedItem(tester, Harness(count: count));
      }
      final horizontal = shape != 'reversed';
      final position = await pumpScrolled(
        tester,
        Harness(
          count: count,
          axis: horizontal ? Axis.horizontal : Axis.vertical,
          reverse: shape == 'reversed',
          itemsController: ReorderableItemsController(),
        ),
        textDirection: shape == 'right-to-left'
            ? TextDirection.rtl
            : TextDirection.ltr,
      );
      final state = itemState(tester, 103);
      await focusItem(tester, 103);
      return (state, position);
    }

    // A list shape, the plain vertical one first.
    final listShapes = ValueVariant<String>({
      'vertical',
      'reversed',
      'horizontal',
      'right-to-left',
    });
    testWidgets('a focused item scrolled out of view stays '
        'alive off screen with its State and focus, and the list scrolls '
        'nothing, on each list shape', (tester) async {
      final shape = listShapes.currentValue!;
      final (state, position) = await pumpShaped(tester, shape);

      position.jumpTo(5000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 103), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 103), isFalse);
      expect(position.pixels, 5000);
    }, variant: listShapes);

    // A call of the app's controller that shifts the item kept alive off
    // screen, with no app index, and the item's index after it.
    final shiftingCalls = ValueVariant<(String, int)>({
      ('insertItem', 104),
      ('removeItem', 102),
      ('moveItem of another item', 104),
    });
    testWidgets('with no app index, a call that shifts the '
        'focused item kept alive off screen keeps its State and focus, and the '
        'list scrolls nothing for it', (tester) async {
      final (call, shiftedTo) = shiftingCalls.currentValue!;
      final (state, position) = await pumpFocusedItem(
        tester,
        Harness(count: 1000, itemsController: ReorderableItemsController()),
      );
      position.jumpTo(5000);
      await tester.pump();
      final log = focusLog();

      final harness = harnessOf(tester);
      switch (call) {
        case 'insertItem':
          harness.insert(0, 5000);
        case 'removeItem':
          harness.remove(0);
        default:
          harness.move(900, 0);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids.indexOf(103), shiftedTo);
      expect(statesOf(tester, 103), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(log, isEmpty);
      expect(builtInView(tester, 103), isFalse);
      expect(position.pixels, 5000);
    }, variant: shiftingCalls);

    // Calls that shift the focused item, shown whole at an edge of a list
    // with no cache extent, past the slots the frame laid out, with or
    // without the app index: the item focused, the offset, and the calls.
    // The sliver keeps the slot that ends at the list's top edge, so a
    // shift up leaves the laid-out slots only past it.
    final shiftedOut = ValueVariant<(int, double, String, bool)>({
      for (final withIndex in [false, true]) ...{
        (107, 4020, 'insertItem', withIndex),
        (100, 4000, 'removeItem twice', withIndex),
      },
    });
    testWidgets('a call that shifts the focused item from '
        'a laid-out slot to one the frame does not lay out keeps its State and '
        'focus, and the list reveals it at its new slot', (tester) async {
      final (id, offset, call, withIndex) = shiftedOut.currentValue!;
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 1000,
          appIndex: withIndex,
          scrollCacheExtent: const ScrollCacheExtent.pixels(0),
          itemsController: ReorderableItemsController(),
        ),
        offset: offset,
      );
      final state = itemState(tester, id);
      await focusItem(tester, id);
      expect(builtInView(tester, id), isTrue);
      expect(position.pixels, offset);

      final harness = harnessOf(tester);
      if (call == 'insertItem') {
        harness.insert(0, 5000);
      } else {
        harness
          ..remove(0)
          ..remove(0);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids.indexOf(id), call == 'insertItem' ? 108 : 98);
      expect(statesOf(tester, id), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, id), isTrue);
      // Slot 108's 40 px average puts its leading edge at 4320; the least
      // scroll landing from below stops at the trailing edge instead.
      if (call == 'insertItem') expect(position.pixels, 4060);
    }, variant: shiftedOut);

    testWidgets('a focused item the frame builds anew, '
        'with no focus move, stays alive when scrolled out of view', (
      tester,
    ) async {
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      harnessOf(tester).moveData(103, 105);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, same(state.node));

      position.jumpTo(5000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 103), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(position.pixels, 5000);
    });

    testWidgets('Alt with an arrow moves the focused item kept alive off '
        'screen and reveals it', (tester) async {
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      position.jumpTo(5000);
      await tester.pump();

      await alt(tester, LogicalKeyboardKey.arrowDown);

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids.indexOf(103), 104);
      expect(statesOf(tester, 103), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 103), isTrue);
      expect(position.pixels, 4160);
    });

    testWidgets('a focus the app moves to another item '
        'lets the item kept alive off screen go, with no handoff', (
      tester,
    ) async {
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      position.jumpTo(5000);
      await tester.pump();
      final log = focusLog();

      itemState(tester, 125).node.requestFocus();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(log, ['item 125']);
    });

    final letGo = ValueVariant<String>({'canceled', 'dropped'});
    // The list shape and the way focus moves from item 103.
    final traversals = ValueVariant<(String, String)>({
      ('vertical', 'Tab'),
      ('vertical', 'Shift+Tab'),
      ('vertical', 'Tab at the list end'),
      ('reversed', 'Tab'),
      ('horizontal', 'Tab'),
      ('right-to-left', 'Tab'),
    });
    testWidgets('Tab or Shift+Tab from the focused item '
        'kept alive off screen brings it back, then moves focus from its place '
        'on each list shape', (tester) async {
      final (shape, traversal) = traversals.currentValue!;
      // The list's last scroll offset is 40 px per item less the 300 px
      // viewport: a 200-item list ends at 7700.
      final atEnd = traversal == 'Tab at the list end';
      final (state, position) = await pumpShaped(
        tester,
        shape,
        count: atEnd ? 200 : 1000,
      );
      position.jumpTo(atEnd ? 7700 : 5000);
      await tester.pump();

      if (traversal == 'Shift+Tab') {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pumpAndSettle();

      // Reading order follows the screen: on a reversed list item 102
      // sits below item 103, so Tab from 103 in view reaches it too.
      final target = shape == 'reversed' || traversal == 'Shift+Tab'
          ? 102
          : 104;
      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item $target');
      expect(builtInView(tester, target), isTrue);
      expect(statesOf(tester, 103), [same(state)]);
    }, variant: traversals);

    // The arrow that points from item 103 to the item it moves focus to,
    // on each shape.
    final arrows = ValueVariant<(String, LogicalKeyboardKey, int)>({
      ('vertical', LogicalKeyboardKey.arrowUp, 102),
      ('vertical', LogicalKeyboardKey.arrowDown, 104),
      ('reversed', LogicalKeyboardKey.arrowUp, 104),
      ('horizontal', LogicalKeyboardKey.arrowRight, 104),
      ('right-to-left', LogicalKeyboardKey.arrowLeft, 104),
    });
    testWidgets('an arrow from the focused item kept alive '
        'off screen brings it back, then moves focus to the item it points '
        'at', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final (shape, key, target) = arrows.currentValue!;
      final (state, position) = await pumpShaped(tester, shape);
      position.jumpTo(5000);
      await tester.pump();

      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item $target');
      expect(builtInView(tester, target), isTrue);
      expect(statesOf(tester, 103), [same(state)]);
    }, variant: arrows);

    // Where the focused item was when the app dropped it, on each shape.
    final shapedDrops = ValueVariant<(String, String)>({
      for (final shape in ['reversed', 'horizontal', 'right-to-left'])
        for (final place in ['in view', 'kept alive off screen'])
          (shape, place),
    });
    testWidgets('a focused item on a reversed, horizontal, '
        'or right-to-left list that the app drops with no call hands focus to '
        'the next item, which the list reaches back to and shows', (
      tester,
    ) async {
      final (shape, place) = shapedDrops.currentValue!;
      final (state, position) = await pumpShaped(tester, shape);
      if (place == 'kept alive off screen') {
        position.jumpTo(5000);
        await tester.pump();
      }

      harnessOf(tester).removeData(103);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(focusedLabel(), 'item 104');
      expect(builtInView(tester, 104), isTrue);
    }, variant: shapedDrops);

    final removals = ValueVariant<String>({
      'item 103',
      'item 103 under reduced motion',
      'the last item',
    });
    testWidgets('removeItem of the focused item kept alive '
        'off screen hands focus to its neighbor, which the list reaches and '
        'shows whole once the remove motion ends', (tester) async {
      final removal = removals.currentValue!;
      final reduced = removal.endsWith('reduced motion');
      if (reduced) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      final last = removal == 'the last item';
      final id = last ? 199 : 103;
      final (state, position) = await pumpFocusedItem(
        tester,
        Harness(
          count: last ? 200 : 1000,
          itemsController: ReorderableItemsController(),
        ),
        id: id,
        offset: last ? 7700 : 4000,
      );
      position.jumpTo(5000);
      await tester.pump();
      expect(statesOf(tester, id), [same(state)]);

      harnessOf(tester).remove(id);
      await tester.pumpAndSettle();

      final target = last ? 198 : 104;
      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item $target');
      expect(builtInView(tester, target), isTrue);
      if (reduced) {
        // The reach stops with the neighbor's leading edge at the list's.
        expect(position.pixels, layoutOffsetOf(tester, target));
        return;
      }
      expect(position.pixels, closeTo(last ? 7660 : 4156, 0.5));
    }, variant: removals);

    final scrollTurn = ValueVariant<String>({
      'a turn after the scroll',
      'in the turn of the scroll',
    });
    testWidgets('a raw remove of the focused item kept '
        'alive off screen hands focus to the next item, which the list reaches '
        'back to', (tester) async {
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      position.jumpTo(5000);
      if (scrollTurn.currentValue == 'a turn after the scroll') {
        await tester.pump();
      }

      harnessOf(tester).removeData(103);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(focusedLabel(), 'item 104');
      expect(position.pixels, 4120);
    }, variant: scrollTurn);

    testWidgets('a raw move of the focused item kept '
        'alive off screen follows it in place with the app index, scrolling '
        'nothing, and with none hands focus to the next item, which the list '
        'reaches back to', (tester) async {
      final withIndex = appIndexVariant.currentValue!;
      final (state, position) = await pumpFocusedItem(
        tester,
        Harness(count: 1000, appIndex: withIndex),
      );
      position.jumpTo(5000);
      await tester.pump();

      harnessOf(tester).moveData(103, 800);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      if (withIndex) {
        expect(statesOf(tester, 103), [same(state)]);
        expect(FocusManager.instance.primaryFocus, same(state.node));
        expect(builtInView(tester, 103), isFalse);
        expect(position.pixels, 5000);

        // The next focus move brings it back from its new slot.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(focusedLabel(), 'item 801');
        expect(builtInView(tester, 801), isTrue);
        return;
      }
      expect(state.mounted, isFalse);
      expect(focusedLabel(), 'item 104');
      expect(position.pixels, 4120);
    }, variant: appIndexVariant);

    // A data change with no call that shifts the item kept alive off
    // screen, and the item's index after it.
    final rawShifts = ValueVariant<(String, int)>({
      ('an insert before it', 104),
      ('a remove before it', 102),
      ('a move of another item past it', 104),
    });
    testWidgets('with the app index, a raw shift of '
        'the focused item kept alive off screen follows it in place, keeping '
        'its State and focus, and the list scrolls nothing for it', (
      tester,
    ) async {
      final (change, shiftedTo) = rawShifts.currentValue!;
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      position.jumpTo(5000);
      await tester.pump();
      final log = focusLog();

      final harness = harnessOf(tester);
      switch (change) {
        case 'an insert before it':
          harness.insertData(0, 5000);
        case 'a remove before it':
          harness.removeData(0);
        default:
          harness.moveData(900, 0);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids.indexOf(103), shiftedTo);
      expect(statesOf(tester, 103), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(log, isEmpty);
      expect(builtInView(tester, 103), isFalse);
      expect(position.pixels, 5000);
    }, variant: rawShifts);

    final ownMoves = ValueVariant<String>({'moveItem', 'Alt+Down'});
    testWidgets(
      'with the app index, a moveItem or a '
      'reorder key of the focused item kept alive off screen still reveals it',
      (tester) async {
        final (state, position) = await pumpFocusedItem(
          tester,
          Harness(
            count: 1000,
            appIndex: true,
            itemsController: ReorderableItemsController(),
          ),
        );
        position.jumpTo(5000);
        await tester.pump();

        if (ownMoves.currentValue == 'moveItem') {
          harnessOf(tester).move(103, 800);
          await tester.pumpAndSettle();
        } else {
          await alt(tester, LogicalKeyboardKey.arrowDown);
        }

        final to = ownMoves.currentValue == 'moveItem' ? 800 : 104;
        expect(tester.takeException(), isNull);
        expect(harnessOf(tester).ids.indexOf(103), to);
        expect(statesOf(tester, 103), [same(state)]);
        expect(FocusManager.instance.primaryFocus, same(state.node));
        expect(builtInView(tester, 103), isTrue);
        expect(position.pixels, isNot(5000));
      },
      variant: ownMoves,
    );

    testWidgets('a focused item lifted, scrolled out of '
        'view, and let go stays alive off screen with its State and focus', (
      tester,
    ) async {
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      final gesture = await liftItem(tester, 103);
      position.jumpTo(5000);
      await tester.pump();

      if (letGo.currentValue == 'canceled') {
        await gesture.cancel();
      } else {
        await gesture.up();
      }
      await tester.pumpAndSettle();

      final harness = harnessOf(tester);
      expect(tester.takeException(), isNull);
      expect(harness.ends, [103]);
      expect(harness.moves, isEmpty);
      expect(statesOf(tester, 103), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 103), isFalse);
      expect(position.pixels, 5000);
    }, variant: letGo);

    testWidgets('when a list the app holds in place never '
        'lays out the focused item kept alive off screen, Tab lands on the '
        'first item that shows', (tester) async {
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      position.jumpTo(5000);
      await tester.pump();
      pinScroll(tester, 5000);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item 125');
      expect(builtInView(tester, 125), isTrue);
      expect(position.pixels, 5000);
      expect(state.mounted, isFalse);
    });

    // The call the app makes on the focused item kept alive off screen.
    final neighbors = ValueVariant<String>({'nextFocus', 'previousFocus'});
    testWidgets('a nextFocus or previousFocus the app calls on the focused '
        'item kept alive off screen brings it back and lands on its '
        'neighbor', (tester) async {
      final next = neighbors.currentValue == 'nextFocus';
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      position.jumpTo(5000);
      await tester.pump();

      final moved = next ? state.node.nextFocus() : state.node.previousFocus();
      await tester.pumpAndSettle();

      final target = next ? 104 : 102;
      expect(tester.takeException(), isNull);
      expect(moved, isTrue);
      expect(focusedLabel(), 'item $target');
      expect(builtInView(tester, target), isTrue);
      expect(position.pixels, next ? 4120 : 4080);
    }, variant: neighbors);

    testWidgets('a focus the app moves while the list '
        'brings the item back stays where the app put it', (tester) async {
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      position.jumpTo(5000);
      await tester.pump();

      state.node.nextFocus();
      itemState(tester, 125).node.requestFocus();
      final log = focusLog();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item 125');
      expect(log, ['item 125']);
    });

    testWidgets('when a list the app holds in place never '
        'lays out the focused item kept alive off screen, Shift+Tab lands on '
        'the last item that shows', (tester) async {
      final (state, position) = await pumpFocusedItem(
        tester,
        const Harness(count: 1000),
      );
      position.jumpTo(5000);
      await tester.pump();
      pinScroll(tester, 5000);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      // The viewport shows items 125 to 132; item 132 shows in part.
      final view = tester.getRect(find.byType(Scrollable));
      final item = tester.getRect(find.byKey(const ValueKey(132)));
      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item 132');
      expect(view.overlaps(item), isTrue);
      expect(position.pixels, 5000);
      expect(state.mounted, isFalse);
    });

    // Whether the list is a Tab stop, and the key that moves focus.
    final leaves = ValueVariant<({bool focusable, String key})>({
      for (final focusable in [false, true])
        for (final key in ['Tab', 'Shift+Tab'])
          (focusable: focusable, key: key),
    });
    testWidgets('when a list the app holds in place never '
        'lays out the focused text field kept alive off screen and no other '
        'node in it shows, Tab or Shift+Tab leaves the list in its direction', (
      tester,
    ) async {
      final (:focusable, :key) = leaves.currentValue!;
      final before = FocusNode(debugLabel: 'before');
      final after = FocusNode(debugLabel: 'after');
      addTearDown(before.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        app(
          Column(
            children: [
              Focus(
                focusNode: before,
                child: const SizedBox(width: 40, height: 20),
              ),
              Expanded(
                child: Harness(
                  count: 1000,
                  fieldAt: 103,
                  plainIds: {for (var id = 0; id < 1000; id += 1) id},
                  focusable: focusable,
                ),
              ),
              Focus(
                focusNode: after,
                child: const SizedBox(width: 40, height: 20),
              ),
            ],
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(4000);
      await tester.pump();
      final state = itemState(tester, 103);
      await focusItem(tester, 103);
      position.jumpTo(5000);
      await tester.pump();
      pinScroll(tester, 5000);

      final back = key == 'Shift+Tab';
      if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      // Backward, the list's own Tab stop comes before its content.
      final target = !back
          ? 'after'
          : focusable
          ? 'ScrollFocus'
          : 'before';
      expect(tester.takeException(), isNull);
      expect(focusedLabel(), target);
      expect(position.pixels, 5000);
      expect(state.mounted, isFalse);
    }, variant: leaves);

    testWidgets('an action the app binds to Tab inside the '
        'focused item kept alive off screen runs in place of the move, and the '
        'list scrolls nothing', (tester) async {
      var runs = 0;
      await tester.pumpWidget(
        app(
          ReorderableListViewLayout.builder(
            itemCount: 1000,
            onReorderItem: (from, to) {},
            itemBuilder: (context, index) => Actions(
              key: ValueKey('actions $index'),
              actions: {
                NextFocusIntent: CallbackAction<NextFocusIntent>(
                  onInvoke: (intent) => runs += 1,
                ),
              },
              child: Item(key: ValueKey(index), id: index, index: index),
            ),
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(4000);
      await tester.pump();
      final state = itemState(tester, 103);
      await focusItem(tester, 103);
      position.jumpTo(5000);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(runs, 1);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 103), isFalse);
      expect(position.pixels, 5000);
    });

    final groupMoves = ValueVariant<String>({'Tab', 'Shift+Tab'});
    testWidgets('Tab or Shift+Tab from a focus group '
        'inside the focused item kept alive off screen brings the item back, '
        'then leaves the group for the item next in order and shows it', (
      tester,
    ) async {
      final nodes = <String, FocusNode>{};
      addTearDown(() {
        for (final node in nodes.values) {
          node.dispose();
        }
      });
      FocusNode node(String label) =>
          nodes.putIfAbsent(label, () => FocusNode(debugLabel: label));
      await tester.pumpWidget(
        app(
          ReorderableListViewLayout.builder(
            itemCount: 1000,
            onReorderItem: (from, to) {},
            itemBuilder: (context, index) => SizedBox(
              key: ValueKey(index),
              height: 40,
              child: RowLayout(
                focusGroup: const FocusGroup(),
                children: [
                  for (final side in ['a', 'b'])
                    Focus(
                      focusNode: node('$side $index'),
                      child: const SizedBox(width: 40, height: 40),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(4000);
      await tester.pump();
      node('a 103').requestFocus();
      await tester.pump();
      position.jumpTo(5000);
      await tester.pump();

      final back = groupMoves.currentValue == 'Shift+Tab';
      if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      final target = back ? 102 : 104;
      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'a $target');
      expect(builtInView(tester, target), isTrue);
    }, variant: groupMoves);

    // Where the item that holds the row stands when Tab is pressed.
    final rowPlaces = ValueVariant<String>({
      'in view',
      'kept alive off screen',
    });
    testWidgets('Tab from a text field that a row inside '
        'an item scrolled out of view brings the item and then the field back, '
        'then moves to the next field and shows it', (tester) async {
      final fields = [
        for (var index = 0; index < 100; index++)
          FocusNode(debugLabel: 'field $index'),
      ];
      addTearDown(() {
        for (final field in fields) {
          field.dispose();
        }
      });
      const rowKey = Key('row');
      await tester.pumpWidget(
        app(
          ReorderableListViewLayout.builder(
            itemCount: 1000,
            onReorderItem: (from, to) {},
            itemBuilder: (context, index) => SizedBox(
              key: ValueKey(index),
              height: 40,
              child: index == 103
                  ? ListViewLayout.builder(
                      key: rowKey,
                      scrollDirection: Axis.horizontal,
                      itemCount: fields.length,
                      itemBuilder: (context, field) => SizedBox(
                        width: 40,
                        child: TextField(focusNode: fields[field]),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      );
      // The row's own Scrollable, above the one each text field holds.
      final rowView = find
          .descendant(of: find.byKey(rowKey), matching: find.byType(Scrollable))
          .first;
      final listView = find.byType(Scrollable).first;
      final list = tester.state<ScrollableState>(listView).position
        ..jumpTo(4000);
      await tester.pump();
      final row = tester.state<ScrollableState>(rowView).position..jumpTo(1100);
      await tester.pump();
      fields[30].requestFocus();
      await tester.pump();
      row.jumpTo(3000);
      await tester.pump();
      if (rowPlaces.currentValue == 'kept alive off screen') {
        list.jumpTo(5000);
        await tester.pump();
      }
      expect(fields[30].rect.isFinite, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'field 31');
      final field = tester.getRect(
        find.byWidgetPredicate(
          (widget) => widget is TextField && widget.focusNode == fields[31],
        ),
      );
      expect(tester.getRect(rowView).intersect(field), field);
      expect(tester.getRect(listView).intersect(field), field);
    }, variant: rowPlaces);

    testWidgets('Tab from a text field that a row scrolled out of view, at '
        'the bottom of a laid-out item taller than the list, brings only the '
        'field back and scrolls the list nothing', (tester) async {
      final fields = [
        for (var index = 0; index < 100; index++)
          FocusNode(debugLabel: 'field $index'),
      ];
      addTearDown(() {
        for (final field in fields) {
          field.dispose();
        }
      });
      const rowKey = Key('row');
      await tester.pumpWidget(
        app(
          ReorderableListViewLayout.builder(
            itemCount: 1000,
            onReorderItem: (from, to) {},
            itemBuilder: (context, index) => SizedBox(
              key: ValueKey(index),
              // Item 103 runs 600 px in a 300 px list, its row at the
              // bottom.
              height: index == 103 ? 600 : 40,
              child: index == 103
                  ? Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        height: 40,
                        child: ListViewLayout.builder(
                          key: rowKey,
                          scrollDirection: Axis.horizontal,
                          itemCount: fields.length,
                          itemBuilder: (context, field) => SizedBox(
                            width: 40,
                            child: TextField(focusNode: fields[field]),
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      );
      // The row's own Scrollable, above the one each text field holds.
      final rowView = find
          .descendant(of: find.byKey(rowKey), matching: find.byType(Scrollable))
          .first;
      final listView = find.byType(Scrollable).first;
      // Item 103 runs from 4120 to 4720: the list shows its bottom 220 px,
      // so a focused field's own caret reveal stays inside the list.
      final list = tester.state<ScrollableState>(listView).position
        ..jumpTo(4500);
      await tester.pump();
      final row = tester.state<ScrollableState>(rowView).position..jumpTo(1100);
      await tester.pump();
      fields[30].requestFocus();
      await tester.pump();
      row.jumpTo(3000);
      await tester.pump();
      expect(fields[30].rect.isFinite, isFalse);
      final jumps = <double>[];
      list.addListener(() => jumps.add(list.pixels));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'field 31');
      final field = tester.getRect(
        find.byWidgetPredicate(
          (widget) => widget is TextField && widget.focusNode == fields[31],
        ),
      );
      expect(tester.getRect(rowView).intersect(field), field);
      expect(tester.getRect(listView).intersect(field), field);
      expect(jumps, isEmpty);
      expect(list.pixels, 4500);
    });
  });
}
