@Tags(['slow'])
library;

import 'package:flutter/rendering.dart' show SliverLayoutDimensions;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'reorderable_test_helpers.dart';

/// The scroll offset, in px, that puts the near-start fixture 30 slots down.
const _nearOffset = 1200.0;

/// The item that shows near the top of the list at [_nearOffset].
const _nearId = 33;

/// Pumps [harness] scrolled to [_nearOffset], close enough to the list start
/// that a jump to a far slot is a short walk.
Future<ScrollPosition> _pumpNear(WidgetTester tester, Harness harness) =>
    pumpScrolled(tester, harness, offset: _nearOffset);

/// Pumps [harness] scrolled to [_nearOffset] and focuses item [id].
Future<(ItemState, ScrollPosition)> _pumpFocusedNear(
  WidgetTester tester,
  Harness harness, {
  int id = _nearId,
}) => pumpFocusedItem(tester, harness, id: id, offset: _nearOffset);

void main() {
  group('ReorderableListViewLayout reorders the app makes alone', () {
    testWidgets('an item the app keeps alive follows a reorder of its '
        'data with no call to a slot the frame does not build', (tester) async {
      final position = await _pumpNear(
        tester,
        const Harness(count: 1000, appIndex: true, keepAliveIds: {33}),
      );
      final state = itemState(tester, 33);

      harnessOf(tester).moveData(33, 200);
      await tester.pumpAndSettle();
      expect(statesOf(tester, 33), [same(state)]);
      position.jumpTo(200 * 40.0 - 100);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 33), [same(state)]);
      expect(builtInView(tester, 33), isTrue);
    });

    testWidgets('an app index past the data counts as no '
        'answer, with no error', (tester) async {
      final position = await _pumpNear(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      final harness = harnessOf(tester)..answer = (key) => 1000;
      final state = itemState(tester, 34);

      harness.moveData(33, 200);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 34), [same(state)]);
      expect(statesOf(tester, 33), isEmpty);
      expect(position.pixels, 1200);
    });

    testWidgets('an item the app keeps alive off screen, shifted by an '
        'insertItem, moves in place by the app index and keeps its State', (
      tester,
    ) async {
      final position = await _pumpNear(
        tester,
        Harness(
          count: 1000,
          appIndex: true,
          itemsController: ReorderableItemsController(),
          keepAliveIds: const {5},
        ),
      );
      final state = itemState(tester, 5);

      harnessOf(tester).insert(0, 5000);
      await tester.pumpAndSettle();
      position.jumpTo(0);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids[6], 5);
      expect(statesOf(tester, 5), [same(state)]);
    });

    /// Pumps [harness] scrolled to [offset], focuses item [id] unless
    /// [focus] is false, and returns its State and the list's position.
    Future<(ItemState, ScrollPosition)> pumpItem(
      WidgetTester tester,
      Harness harness, {
      int id = _nearId,
      double offset = _nearOffset,
      bool focus = true,
    }) async {
      final position = await pumpScrolled(tester, harness, offset: offset);
      final state = itemState(tester, id);
      if (focus) await focusItem(tester, id);
      return (state, position);
    }

    // Unbuilt items from id 150 on run taller, so a jump into them misses
    // and the list reaches the slot over several frames.
    final taller = {for (var id = 150; id < 1000; id += 1) id: 120.0};

    testWidgets('with no callback, a focused item the '
        'app moves in its data with no call to a slot the frame does not build '
        'loses its State, and focus moves to the next item', (tester) async {
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000),
      );

      harnessOf(tester).moveData(33, 200);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 34');
      expect(position.pixels, 1200);
    });

    final farTargets = ValueVariant<int>({200, 5, 299});
    testWidgets('a focused item the app moves in its '
        'data with no call to a slot the frame does not build keeps its State '
        'and focus, shows one frame after the build that learns of it, and '
        'stays alive once scrolled out of view', (tester) async {
      final to = farTargets.currentValue!;
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 300, appIndex: true),
      );

      harnessOf(tester).moveData(33, to);
      await tester.pump();
      expect(statesOf(tester, 33), [same(state)]);
      expect(builtInView(tester, 33), isFalse);
      await tester.pump();
      expect(builtInView(tester, 33), isTrue);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).moves, isEmpty);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
      position.jumpTo(to > 50 ? 0 : 5000);
      await tester.pump();
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isFalse);
    }, variant: farTargets);

    testWidgets('a focused item the app moves to a laid-out slot out of '
        'view keeps its State and focus, and the list reveals it', (
      tester,
    ) async {
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );

      harnessOf(tester).moveData(33, 41);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).moves, isEmpty);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
      expect(position.pixels, 1380);
    });

    testWidgets('a focused item the app moves within the viewport keeps '
        'its State and focus, and the list does not scroll', (tester) async {
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );

      harnessOf(tester).moveData(33, 35);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(position.pixels, 1200);
    });

    testWidgets('an item that does not hold focus, moved by the app to '
        'a slot the frame does not build, is never kept alive or followed', (
      tester,
    ) async {
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
        focus: false,
      );

      harnessOf(tester).moveData(33, 200);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(position.pixels, 1200);
    });

    // The dragged item: focused or not, to a slot the frame does not build
    // or to a laid-out one out of view; unfocused, and kept alive by the app.
    final dragged = ValueVariant<(bool, int, bool)>({
      (true, 200, false),
      (true, 41, false),
      (false, 200, false),
      (false, 200, true),
    });
    testWidgets('the app moves the dragged item in its '
        'data with no call: the drag ends with one onReorderEnd, and a focused '
        'item keeps its State and focus and shows once the proxy lets it go', (
      tester,
    ) async {
      final (focused, to, keptAlive) = dragged.currentValue!;
      final (state, position) = await pumpItem(
        tester,
        Harness(
          count: 1000,
          appIndex: true,
          keepAliveIds: keptAlive ? const {33} : null,
        ),
        focus: focused,
      );
      final gesture = await liftItem(tester, 33);
      final harness = harnessOf(tester)..moveData(33, to);
      await tester.pump();
      expect(harness.ends, [33]);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [33]);
      expect(harness.moves, isEmpty);
      if (!focused) {
        // Never parked or followed. The lifted item stays in its slot, so
        // the app's own keep-alive keeps it.
        expect(state.mounted, keptAlive);
        expect(position.pixels, 1200);
        return;
      }
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: dragged);

    testWidgets('a focus the app moves to another item in the turn of '
        'its reorder stays, and the moved item is neither kept nor followed', (
      tester,
    ) async {
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      final other = itemState(tester, 35).node;

      harnessOf(tester).moveData(33, 200);
      other.requestFocus();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(position.pixels, 1200);
    });

    testWidgets('a focus the app moves to another item after the build '
        "that books the jump, before the next frame's start, skips the jump", (
      tester,
    ) async {
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      final other = itemState(tester, 35).node;

      harnessOf(tester).moveData(33, 200);
      await tester.pump();
      expect(statesOf(tester, 33), [same(state)]);
      other.requestFocus();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(FocusManager.instance.primaryFocus, same(other));
      expect(position.pixels, 1200);
    });

    final answers = ValueVariant<int?>({null, 1000, -1});
    testWidgets('a null app answer for the focused item, or one outside '
        'the data, counts as no move, as with no callback', (tester) async {
      final answer = answers.currentValue;
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      final harness = harnessOf(tester);
      harness.answer = (key) => key == const ValueKey(33)
          ? answer
          : harness.ids.indexOf((key as ValueKey<int>).value);

      harness.moveData(33, 200);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(position.pixels, 1200);
    }, variant: answers);

    // A reorder with an insertItem in the same turn: before the target,
    // between it and the item, and near.
    final withInsert = ValueVariant<(int, int)>({
      (200, 0),
      (200, 100),
      (35, 31),
    });
    testWidgets('a reorder with an insertItem in the same turn reads where '
        'the calls put the focused item, which keeps its State and shows', (
      tester,
    ) async {
      final (to, insertAt) = withInsert.currentValue!;
      final (state, _) = await pumpItem(
        tester,
        Harness(
          count: 1000,
          appIndex: true,
          itemsController: ReorderableItemsController(),
        ),
      );

      harnessOf(tester)
        ..moveData(33, to)
        ..insert(insertAt, 5000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: withInsert);

    testWidgets('on a lazy extent whose unbuilt items run taller, a '
        'focused item moved to a middle slot keeps its State and shows', (
      tester,
    ) async {
      final (state, _) = await pumpItem(
        tester,
        Harness(count: 1000, appIndex: true, heights: taller),
      );

      harnessOf(tester).moveData(33, 200);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    });

    testWidgets('on a lazy extent whose unbuilt items run taller, a '
        'focused item moved to the last slot is reached by an exact jump to '
        'the end and settles within 20 frames', (tester) async {
      final (state, position) = await pumpItem(
        tester,
        Harness(
          count: 300,
          appIndex: true,
          heights: {for (var id = 150; id < 300; id += 1) id: 400},
        ),
      );

      harnessOf(tester).moveData(33, 299);
      for (var frame = 0; frame < 20; frame += 1) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final settled = position.pixels;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(position.pixels, settled);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    });

    // The first reorder's slot lies where the jump lands; the later one is
    // far, past the taller items, or near.
    final again = ValueVariant<int>({200, 35});
    testWidgets('a later reorder of the item kept alive off screen aims '
        'the follow at its newest slot, with its State and focus', (
      tester,
    ) async {
      final to = again.currentValue!;
      final (state, _) = await pumpItem(
        tester,
        Harness(count: 1000, appIndex: true, heights: taller),
      );

      harnessOf(tester).moveData(33, 100);
      await tester.pump();
      expect(statesOf(tester, 33), [same(state)]);
      harnessOf(tester).moveData(100, to);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids[to], 33);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: again);

    testWidgets('a reorder of the item the list reaches for re-aims the '
        'reach, and the item keeps its State and focus', (tester) async {
      final (state, _) = await pumpItem(
        tester,
        Harness(count: 1000, appIndex: true, heights: taller),
      );

      // The jump at the next frame's start misses the taller items, so
      // after that frame the list reaches the slot.
      harnessOf(tester).moveData(33, 200);
      await tester.pump();
      await tester.pump();
      expect(builtInView(tester, 33), isFalse);
      harnessOf(tester).moveData(200, 160);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids[160], 33);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    });

    testWidgets('an insertItem that shifts the shown '
        'focused item into the cache band reveals it whole', (tester) async {
      final (state, position) = await pumpItem(
        tester,
        Harness(
          count: 1000,
          appIndex: true,
          itemsController: ReorderableItemsController(),
        ),
        id: 37,
      );
      expect(itemInView(tester, 37), isFalse);

      harnessOf(tester).insert(31, 5000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 37), [same(state)]);
      expect(position.pixels, 1260);
      expect(itemInView(tester, 37), isTrue);
    });

    testWidgets('with no app index, two inserts that shift a fully shown '
        'focused item into the cache band reveal it', (tester) async {
      final (state, position) = await pumpItem(
        tester,
        Harness(count: 1000, itemsController: ReorderableItemsController()),
        id: 36,
      );
      final focused = FocusManager.instance.primaryFocus;
      expect(itemInView(tester, 36), isTrue);

      harnessOf(tester)
        ..insert(31, 5000)
        ..insert(31, 5001);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 36), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(position.pixels, 1260);
    });

    // Whether the list gets the app index, and the call that shifts.
    final outerShifts = ValueVariant<({bool appIndex, String call})>({
      for (final appIndex in [false, true])
        for (final call in ['insertItem', 'removeItem'])
          (appIndex: appIndex, call: call),
    });
    testWidgets('a call that shifts a shown focused item '
        'that stays whole scrolls neither the list nor the page the app '
        'scrolled the list out of', (tester) async {
      final (:appIndex, :call) = outerShifts.currentValue!;
      await tester.pumpWidget(
        app(
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 200,
                  child: Harness(
                    count: 20,
                    appIndex: appIndex,
                    itemsController: ReorderableItemsController(),
                  ),
                ),
                const SizedBox(height: 1000),
              ],
            ),
          ),
        ),
      );
      final state = itemState(tester, 3);
      await focusItem(tester, 3);
      final scrollables = find.byType(Scrollable);
      final page = tester.state<ScrollableState>(scrollables.first).position
        ..jumpTo(800);
      await tester.pump();
      final list = tester
          .state<ScrollableState>(
            find.byType(Scrollable, skipOffstage: false).at(1),
          )
          .position;
      final pages = <double>[];
      page.addListener(() => pages.add(page.pixels));

      if (call == 'insertItem') {
        harnessOf(tester).insert(0, 99);
      } else {
        harnessOf(tester).remove(0);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 3), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(pages, isEmpty);
      expect(page.pixels, 800);
      expect(list.pixels, 0);
    }, variant: outerShifts);

    // Whether the list gets the app index.
    final foldShifts = ValueVariant<bool>({false, true});
    testWidgets('calls that push a shown focused item '
        "past the fold of the app's page scroll the page to keep it shown", (
      tester,
    ) async {
      final appIndex = foldShifts.currentValue!;
      await tester.pumpWidget(
        app(
          SingleChildScrollView(
            child: Harness(
              count: 20,
              shrinkWrap: true,
              appIndex: appIndex,
              itemsController: ReorderableItemsController(),
            ),
          ),
        ),
      );
      final state = itemState(tester, 6);
      await focusItem(tester, 6);
      final pageView = find.byType(Scrollable).first;
      final page = tester.state<ScrollableState>(pageView).position;

      // Item 6 runs from 240 to 280, whole above the page's 300 px fold.
      harnessOf(tester)
        ..insert(0, 97)
        ..insert(0, 98)
        ..insert(0, 99);
      await tester.pumpAndSettle();

      final view = tester.getRect(pageView);
      final item = tester.getRect(find.byKey(const ValueKey(6)));
      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 6), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(view.intersect(item), item);
      expect(page.pixels, 100);
    }, variant: foldShifts);

    testWidgets('with the app index, a data move of a '
        'focused item laid out but not shown follows it silently', (
      tester,
    ) async {
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      final focused = FocusManager.instance.primaryFocus;
      position.jumpTo(1400);
      await tester.pump();

      harnessOf(tester).moveData(33, 30);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(position.pixels, 1400);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(builtInView(tester, 33), isFalse);
    });

    testWidgets('with no app index, a moveItem of another item past a '
        'focused item laid out but not shown scrolls nothing', (tester) async {
      final (state, position) = await pumpItem(
        tester,
        Harness(count: 1000, itemsController: ReorderableItemsController()),
      );
      final focused = FocusManager.instance.primaryFocus;
      position.jumpTo(1400);
      await tester.pump();

      harnessOf(tester).move(20, 50);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(position.pixels, 1400);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(focused));
    });

    testWidgets('the list asks the app once per built item on '
        'each build, plus once for the focused item, and never while it only '
        'scrolls', (tester) async {
      final (_, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      final harness = harnessOf(tester);
      expect(laidOut(tester).count, 21);

      harness
        ..indexCalls = 0
        ..replaceData(0, 0);
      await tester.pump();
      expect(harness.indexCalls, 21 + 1);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      harness
        ..indexCalls = 0
        ..replaceData(0, 0);
      await tester.pump();
      expect(harness.indexCalls, 21);
      harness.indexCalls = 0;
      for (var frame = 0; frame < 10; frame += 1) {
        position.jumpTo(position.pixels + 15);
        await tester.pump();
      }
      expect(harness.indexCalls, 0);
      await focusItem(tester, 33);
      harness.moveData(33, 200);
      await tester.pump();
      harness.indexCalls = 0;
      for (var frame = 0; frame < 40; frame += 1) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(harness.indexCalls, 0);
    });

    final shapes = ValueVariant<(String, int)>({
      ('reversed', 200),
      ('reversed', 5),
      ('horizontal', 200),
      ('horizontal', 5),
    });
    testWidgets('on a reversed or horizontal list, a focused item the '
        'app moves far keeps its State and focus and shows', (tester) async {
      final (shape, to) = shapes.currentValue!;
      final (state, _) = await pumpItem(
        tester,
        Harness(
          count: 1000,
          appIndex: true,
          reverse: shape == 'reversed',
          axis: shape == 'horizontal' ? Axis.horizontal : Axis.vertical,
        ),
      );

      harnessOf(tester).moveData(33, to);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: shapes);

    // Another item's reorder shifts the focused item one slot: a fully
    // visible item scrolls nothing, a partly hidden one shows whole.
    final shifted = ValueVariant<(int, double, double)>({
      (33, 1200, 1200),
      (30, 1220, 1160),
    });
    testWidgets('a shift of the focused item, when the app moves another '
        'item past it, counts as its move', (tester) async {
      final (id, offset, revealed) = shifted.currentValue!;
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
        id: id,
        offset: offset,
      );

      harnessOf(tester).moveData(10, 200);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, id), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, id), isTrue);
      expect(position.pixels, revealed);
    }, variant: shifted);

    // An item-count change with no call, with the app's index: in the
    // reorder's own turn, in the turn after the build that parks the item,
    // and while the item is dragged. The list keeps following the item by
    // its key.
    final countChange = ValueVariant<String>({
      'in the same turn',
      'after the build',
      'while dragged',
    });
    testWidgets('with the app index, an item-count change with no call '
        'keeps following the focused item by its key: State and focus stay, '
        'and the list shows the item at its slot', (tester) async {
      final timing = countChange.currentValue!;
      final (state, _) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      final harness = harnessOf(tester);
      final gesture = timing == 'while dragged'
          ? await liftItem(tester, 33)
          : null;

      harness.moveData(33, 200);
      if (timing != 'in the same turn') {
        await tester.pump();
        expect(statesOf(tester, 33), [same(state)]);
      }
      harness.removeData(5);
      await gesture?.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids[199], 33);
      expect(harness.moves, isEmpty);
      expect(harness.ends, gesture == null ? isEmpty : [33]);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: countChange);

    // An item-count change with no call in the turn of a moveItem that
    // leaves the moved item's index as the call put it.
    final unshifting = ValueVariant<String>({'an append', 'a remove past it'});
    testWidgets('with the app index, a moveItem of '
        'the focused item far into taller items and an item-count change with '
        'no call that leaves its index in one turn still reach and show it', (
      tester,
    ) async {
      final (state, _) = await pumpItem(
        tester,
        Harness(
          count: 1000,
          appIndex: true,
          heights: taller,
          itemsController: ReorderableItemsController(),
        ),
      );
      final harness = harnessOf(tester)..move(33, 200);
      if (unshifting.currentValue == 'an append') {
        harness.insertData(harness.ids.length, 5000);
      } else {
        harness.removeData(250);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids[200], 33);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: unshifting);

    testWidgets('an unfocused dragged '
        'item the app keeps alive keeps its State when an item-count change '
        'ends the drag and its new slot is not laid out', (tester) async {
      final (state, position) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true, keepAliveIds: {33}),
        focus: false,
      );
      final gesture = await liftItem(tester, 33);

      harnessOf(tester)
        ..moveData(33, 200)
        ..removeData(5);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ends, [33]);
      expect(state.mounted, isTrue);
      expect(statesOf(tester, 33), [same(state)]);
      expect(position.pixels, 1200);
    });

    // The park the count change meets: a moveItem's, or a raw move's, while
    // the reach runs into taller unbuilt items.
    final parkedBy = ValueVariant<String>({'moveItem', 'a raw move'});
    testWidgets('with the app index, an item-count change '
        'during the retry frames re-aims the reach, and the parked item keeps '
        'its State and focus and shows', (tester) async {
      final (state, _) = await pumpItem(
        tester,
        Harness(
          count: 1000,
          appIndex: true,
          heights: taller,
          itemsController: ReorderableItemsController(),
        ),
      );
      final harness = harnessOf(tester);

      if (parkedBy.currentValue == 'moveItem') {
        harness.move(33, 200);
        await tester.pump();
      } else {
        harness.moveData(33, 200);
        await tester.pump();
        await tester.pump();
      }
      expect(statesOf(tester, 33), [same(state)]);
      expect(builtInView(tester, 33), isFalse);
      harness.removeData(5);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids[199], 33);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: parkedBy);

    // The key leaves the data with no call while its item waits off screen:
    // parked by a raw move before its follow runs, or by a same-turn remove
    // and insert while its reach runs; removed, or replaced by another key
    // at the same item count. Focus goes to the item next to the last slot.
    final gone = ValueVariant<(String, String)>({
      ('a raw move', 'removed'),
      ('a raw move', 'replaced'),
      ('remove and insert', 'removed'),
    });
    testWidgets(
      'with the app index, a null answer for the '
      'item kept alive off screen, its key gone from the data at any item '
      'count, ends its State and hands focus to a neighbor from its last slot',
      (tester) async {
        final (parkedBy, how) = gone.currentValue!;
        final raw = parkedBy == 'a raw move';
        final (state, _) = await pumpItem(
          tester,
          Harness(
            count: raw ? 1000 : 200,
            appIndex: true,
            itemsController: ReorderableItemsController(),
          ),
          id: raw ? 33 : 0,
          offset: raw ? 1200 : 0,
        );
        final harness = harnessOf(tester);
        if (raw) {
          harness.moveData(33, 200);
        } else {
          harness
            ..remove(0)
            ..insert(199, 0);
        }
        await tester.pump();
        expect(statesOf(tester, raw ? 33 : 0), [same(state)]);

        final last = raw ? 200 : 199;
        if (how == 'replaced') {
          harness.replaceData(last, 5000);
        } else {
          harness.removeData(last);
        }
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(state.mounted, isFalse);
        final neighbor = how == 'replaced' ? 5000 : (raw ? 201 : 199);
        final primary = FocusManager.instance.primaryFocus;
        expect(primary?.debugLabel, 'item $neighbor');
      },
      variant: gone,
    );

    final countDrag = ValueVariant<bool>({false, true});
    testWidgets('an '
        'item-count change during a drag that shifts the focused dragged item '
        'to a slot the frame does not lay out ends the drag; with no callback '
        'the item loses its State and focus moves to the item at the stand-in '
        'slot of the drag, and with the app index it keeps its State and focus '
        'and shows', (tester) async {
      final appIndex = countDrag.currentValue!;
      final (state, position) = await pumpItem(
        tester,
        Harness(count: 1000, appIndex: appIndex),
      );
      final harness = harnessOf(tester);
      final gesture = await liftItem(tester, 33);

      for (var id = 2000; id < 2020; id += 1) {
        harness.insertData(0, id);
      }
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids[53], 33);
      expect(harness.ends, [33]);
      if (appIndex) {
        expect(statesOf(tester, 33), [same(state)]);
        expect(FocusManager.instance.primaryFocus, same(state.node));
        expect(builtInView(tester, 33), isTrue);
        return;
      }
      expect(state.mounted, isFalse);
      // After the twenty inserts, item 13 sits at slot 33.
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'item 13');
      expect(position.pixels, 1200);
    }, variant: countDrag);

    // A focused dragged item a raw move took to a laid-out slot, then shifted
    // by an item-count change with no call before the drag proxy lets it go:
    // by one slot, still laid out, or by twenty, past the laid-out slots.
    final liftedShift = ValueVariant<int>({1, 20});
    testWidgets('with the app index, an item-count change '
        'before the drag proxy lets go of a focused item a raw move took to a '
        'laid-out slot keeps following the item by its key', (tester) async {
      final shift = liftedShift.currentValue!;
      final (state, _) = await pumpItem(
        tester,
        const Harness(count: 1000, appIndex: true),
      );
      final harness = harnessOf(tester);
      final gesture = await liftItem(tester, 33);

      harness.moveData(33, 41);
      await tester.pump();
      expect(harness.ends, [33]);
      for (var id = 2000; id < 2000 + shift; id += 1) {
        harness.insertData(0, id);
      }
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids[41 + shift], 33);
      expect(harness.ends, [33]);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: liftedShift);

    // A focused item Alt+End sent to a slot the frame does not build, past
    // taller unbuilt items, its reveal still booked, then an item-count
    // change with no call in the same turn: an insert before it leaves
    // another key at the old target index, a remove before it leaves that
    // index past the data, and an insert after it leaves the item where it
    // was.
    final staleTarget = ValueVariant<(String, int)>({
      ('an insert before', 300),
      ('a remove before', 298),
      ('an insert after', 299),
    });
    testWidgets('with the app index, an item-count change '
        'with no call in the turn of a key move drops the booked target, and '
        'the list follows the focused item by its key', (tester) async {
      final (change, at) = staleTarget.currentValue!;
      final (state, _) = await pumpItem(
        tester,
        Harness(
          count: 300,
          appIndex: true,
          heights: taller,
          itemsController: ReorderableItemsController(),
        ),
      );
      final harness = harnessOf(tester);

      await altNow(tester, LogicalKeyboardKey.end);
      expect(harness.moves, [(33, 299)]);
      switch (change) {
        case 'an insert before':
          harness.insertData(0, 2000);
        case 'a remove before':
          harness.removeData(0);
        default:
          harness.insertData(300, 2000);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids[at], 33);
      expect(statesOf(tester, 33), [same(state)]);
      expect(FocusManager.instance.primaryFocus, same(state.node));
      expect(builtInView(tester, 33), isTrue);
    }, variant: staleTarget);

    // Kept alive by the app or not, with no callback or with the app index.
    final keptAliveDragged = ValueVariant<(bool, bool)>({
      (false, false),
      (true, false),
      (false, true),
      (true, true),
    });
    testWidgets('a moveItem that ends a drag moves the '
        'unfocused dragged item to a slot the frame does not lay out, and the '
        'item keeps its State only when the app keeps it alive, with or '
        'without the app index', (tester) async {
      final (keptAlive, appIndex) = keptAliveDragged.currentValue!;
      final (state, position) = await pumpItem(
        tester,
        Harness(
          count: 1000,
          appIndex: appIndex,
          itemsController: ReorderableItemsController(),
          keepAliveIds: keptAlive ? const {33} : null,
        ),
        focus: false,
      );
      final harness = harnessOf(tester);
      final gesture = await liftItem(tester, 33);

      harness.move(33, 200);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      position.jumpTo(200 * 40.0 - 100);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(harness.ends, [33]);
      expect(harness.moves, isEmpty);
      expect(state.mounted, keptAlive);
      expect(statesOf(tester, 33), [
        if (keptAlive) same(state) else isNot(same(state)),
      ]);
    }, variant: keptAliveDragged);
  });

  group('ReorderableListViewLayout focused item gone or scrolled away', () {
    /// A node labeled `outside`, disposed after the test.
    FocusNode outsideNode() {
      final node = FocusNode(debugLabel: 'outside');
      addTearDown(node.dispose);
      return node;
    }

    /// Pumps [harness] below [outside], a focusable box 20 px tall, and
    /// scrolls the list to [offset].
    Future<ScrollPosition> pumpOutside(
      WidgetTester tester,
      Harness harness,
      FocusNode outside, {
      double offset = _nearOffset,
    }) async {
      await tester.pumpWidget(
        app(
          Column(
            children: [
              Focus(
                focusNode: outside,
                child: const SizedBox(width: 40, height: 20),
              ),
              Expanded(child: harness),
            ],
          ),
        ),
      );
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(offset);
      await tester.pump();
      return position;
    }

    // The label of the list's own node that holds focus while a handoff
    // reaches toward a gap with no laid-out neighbor.
    const hold = 'ReorderableListViewLayout hold';

    // Ids from 100 on run 120 px, so a jump into them misses.
    final tall = {for (var id = 100; id < 200; id += 1) id: 120.0};

    /// Focuses item 0 of 200 tall-tailed items, [before] first when given
    /// and [outside] first when [outsideFirst], and in one turn removes it
    /// and inserts it back at slot 199 with the app index, then pumps one
    /// frame: the item waits off screen while the list reaches toward a
    /// slot past its first jump.
    Future<ItemState> parkMidReach(
      WidgetTester tester, {
      FocusNode? outside,
      int? before,
      bool outsideFirst = false,
    }) async {
      final harness = Harness(
        count: 200,
        appIndex: true,
        heights: tall,
        itemsController: ReorderableItemsController(),
      );
      if (outside == null) {
        await pumpScrolled(tester, harness, offset: 0);
      } else {
        await pumpOutside(tester, harness, outside, offset: 0);
      }
      if (before != null) await focusItem(tester, before);
      if (outsideFirst) {
        outside!.requestFocus();
        await tester.pump();
      }
      final state = itemState(tester, 0);
      await focusItem(tester, 0);
      harnessOf(tester)
        ..remove(0)
        ..insert(199, 0);
      await tester.pump();
      return state;
    }

    testWidgets('a focused item the app removes from its '
        'data with no call hands focus to the next item, with or without the '
        'app index', (tester) async {
      final (state, position) = await _pumpFocusedNear(
        tester,
        Harness(count: 1000, appIndex: appIndexVariant.currentValue!),
      );
      final log = focusLog();

      harnessOf(tester).removeData(33);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(log, ['item 34']);
      expect(builtInView(tester, 34), isTrue);
      expect(position.pixels, 1200);
    }, variant: appIndexVariant);

    testWidgets('a focused item the app replaces at the same count with '
        'no call hands focus to the item now at its slot', (tester) async {
      final (state, _) = await _pumpFocusedNear(
        tester,
        Harness(count: 1000, appIndex: appIndexVariant.currentValue!),
      );

      harnessOf(tester).replaceData(33, 5000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(focusedLabel(), 'item 5000');
    }, variant: appIndexVariant);

    final earlier = ValueVariant<String>({'item 32', 'outside'});
    testWidgets('the handoff wins over the node that held focus before '
        'the removed item', (tester) async {
      final outside = outsideNode();
      await pumpOutside(tester, const Harness(count: 1000), outside);
      (earlier.currentValue == 'outside' ? outside : itemState(tester, 32).node)
          .requestFocus();
      await tester.pump();
      await focusItem(tester, 33);

      harnessOf(tester).removeData(33);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item 34');
    }, variant: earlier);

    testWidgets('the only item, focused and removed with no call, hands '
        "focus to the list's own Tab stop when the list is focusable", (
      tester,
    ) async {
      final (state, _) = await pumpFocusedItem(
        tester,
        const Harness(count: 1, focusable: true),
        id: 0,
        offset: 0,
      );

      harnessOf(tester).removeData(0);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(focusedLabel(), 'ScrollFocus');
    });

    testWidgets('the last item, focused and removed with no call, hands '
        'focus to the item before it', (tester) async {
      await pumpFocusedItem(
        tester,
        const Harness(count: 20),
        id: 19,
        offset: 500,
      );

      harnessOf(tester).removeData(19);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item 18');
      expect(builtInView(tester, 18), isTrue);
    });

    // How the focused item leaves, and where it was then.
    final plainNeighbors = ValueVariant<(String, String)>({
      ('a raw remove', 'in view'),
      ('a raw remove', 'kept alive off screen'),
      ('removeItem', 'in view'),
      ('removeItem', 'kept alive off screen'),
    });
    testWidgets('a focused item that leaves '
        'between neighbors with no focusable node hands focus to the nearest '
        "item that has one, before the list's own Tab stop and Flutter's "
        'fallback', (tester) async {
      final (change, place) = plainNeighbors.currentValue!;
      final (state, position) = await _pumpFocusedNear(
        tester,
        Harness(
          count: 1000,
          plainIds: const {31, 32, 34},
          itemsController: ReorderableItemsController(),
        ),
      );
      if (place == 'kept alive off screen') {
        position.jumpTo(5000);
        await tester.pump();
      }

      final harness = harnessOf(tester);
      if (change == 'removeItem') {
        harness.remove(33);
      } else {
        harness.removeData(33);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(focusedLabel(), 'item 35');
      expect(builtInView(tester, 35), isTrue);
    }, variant: plainNeighbors);

    final resized = ValueVariant<bool>({false, true});
    testWidgets('the slot counts the calls of the turn: an '
        'insertItem before the focused item and its raw remove hand focus to '
        'the item after it, also when a LayoutBuilder above resizes in that '
        'turn', (tester) async {
      final harness = Harness(
        count: 1000,
        itemsController: ReorderableItemsController(),
      );
      final height = ValueNotifier<double>(300);
      addTearDown(height.dispose);
      if (resized.currentValue!) {
        await tester.pumpWidget(
          app(
            ValueListenableBuilder<double>(
              valueListenable: height,
              builder: (context, value, child) => SizedBox(
                height: value,
                child: LayoutBuilder(
                  builder: (context, constraints) => harness,
                ),
              ),
            ),
          ),
        );
        tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position
            .jumpTo(1200);
        await tester.pump();
      } else {
        await _pumpNear(tester, harness);
      }
      await focusItem(tester, 33);

      harnessOf(tester)
        ..insert(0, 5000)
        ..removeData(34);
      if (resized.currentValue!) height.value = 290;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harnessOf(tester).ids.contains(33), isFalse);
      expect(focusedLabel(), 'item 34');
    }, variant: resized);

    final appFocus = ValueVariant<String>({'unfocus', 'item 35'});
    testWidgets('a focus the app drops or moves in the '
        'turn of the raw remove stays where the app put it', (tester) async {
      final (state, _) = await _pumpFocusedNear(
        tester,
        const Harness(count: 1000),
      );
      if (appFocus.currentValue == 'unfocus') {
        state.node.unfocus();
      } else {
        itemState(tester, 35).node.requestFocus();
      }

      harnessOf(tester).removeData(33);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final primary = FocusManager.instance.primaryFocus;
      if (appFocus.currentValue == 'unfocus') {
        expect(primary, isA<FocusScopeNode>());
      } else {
        expect(primary?.debugLabel, 'item 35');
      }
    }, variant: appFocus);

    testWidgets('a list that leaves the tree with focus inside hands no '
        'focus on and throws nothing', (tester) async {
      await _pumpFocusedNear(tester, const Harness(count: 1000));

      await tester.pumpWidget(app(const SizedBox()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });

    testWidgets('a parked item whose key the app removes '
        'during the reach is left to the reach, which returns to its origin '
        'and hands focus on from the gap', (tester) async {
      final position = await pumpScrolled(
        tester,
        Harness(
          count: 200,
          heights: tall,
          itemsController: ReorderableItemsController(),
        ),
        offset: 0,
      );
      final state = itemState(tester, 0);
      await focusItem(tester, 0);
      harnessOf(tester)
        ..remove(0)
        ..insert(199, 0);
      await tester.pump();
      await tester.pump();

      harnessOf(tester).removeData(199);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(focusedLabel(), 'item 1');
      expect(position.pixels, 0);
    });

    testWidgets('Tab from a parked item '
        'during the retry frames brings it back, then moves focus from its '
        'slot, and that focus move ends the reach', (tester) async {
      await pumpScrolled(
        tester,
        Harness(
          count: 200,
          heights: tall,
          itemsController: ReorderableItemsController(),
        ),
        offset: 0,
      );
      final state = itemState(tester, 0);
      await focusItem(tester, 0);
      harnessOf(tester)
        ..remove(0)
        ..insert(150, 0);
      await tester.pump();
      expect(statesOf(tester, 0), [same(state)]);
      expect(builtInView(tester, 0), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item 151');
      expect(builtInView(tester, 151), isTrue);
      expect(statesOf(tester, 0), [same(state)]);
    });

    testWidgets('a moveItem whose item the app removes in '
        'the same turn with no call hands focus on once, through the follow', (
      tester,
    ) async {
      await _pumpFocusedNear(
        tester,
        Harness(count: 1000, itemsController: ReorderableItemsController()),
      );
      final log = focusLog();

      harnessOf(tester)
        ..move(33, 200)
        ..removeData(200);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item 34');
      expect(
        [
          for (final label in log)
            if (label != null && label.startsWith('item ')) label,
        ],
        ['item 34'],
      );
    });

    final before = ValueVariant<int?>({null, 3});
    testWidgets('a parked item whose key the app replaces '
        'short of the reach hands focus to the hold node, and the reach then '
        'to the item at the slot', (tester) async {
      final state = await parkMidReach(tester, before: before.currentValue);
      final log = focusLog();

      harnessOf(tester).replaceData(199, 5000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      expect(log, [hold, 'item 5000']);
      expect(builtInView(tester, 5000), isTrue);
    }, variant: before);

    testWidgets('a focus the app requests after the frame '
        'stays while the list would reach toward the gap', (tester) async {
      final outside = outsideNode();
      await parkMidReach(tester, outside: outside);

      harnessOf(tester).replaceData(199, 5000);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => outside.requestFocus(),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'outside');
    });

    testWidgets('a focus the app moves off the hold node during the reach '
        'ends the reach', (tester) async {
      final outside = outsideNode();
      await parkMidReach(tester, outside: outside);
      final log = focusLog();

      harnessOf(tester).replaceData(199, 5000);
      await tester.pump();
      expect(focusedLabel(), hold);
      outside.requestFocus();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'outside');
      expect(log, [hold, 'outside']);
    });

    final appTarget = ValueVariant<String>({'item 35', 'outside'});
    testWidgets('a focus the app requests after the frame '
        'of a raw remove stays', (tester) async {
      final outside = outsideNode();
      await pumpOutside(tester, const Harness(count: 1000), outside);
      await focusItem(tester, 33);
      final target = appTarget.currentValue == 'outside'
          ? outside
          : itemState(tester, 35).node;

      harnessOf(tester).removeData(33);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => target.requestFocus(),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), appTarget.currentValue);
    }, variant: appTarget);

    testWidgets('the list reveals a handoff target only '
        'while that target holds focus', (tester) async {
      final (_, position) = await _pumpFocusedNear(
        tester,
        const Harness(count: 1000),
        id: 37,
      );
      final other = itemState(tester, 31).node;

      harnessOf(tester).removeData(37);
      WidgetsBinding.instance.addPostFrameCallback((_) => other.requestFocus());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), 'item 31');
      expect(position.pixels, 1200);
    });

    final requests = ValueVariant<String>({
      'item 35 before the call',
      'item 35 after the call',
      'outside before the call',
      'outside after the call',
    });
    testWidgets('a focus the app requests after the frame '
        'of a removeItem stays, registered before the call or after it', (
      tester,
    ) async {
      final request = requests.currentValue!;
      final outside = outsideNode();
      await pumpOutside(
        tester,
        Harness(count: 1000, itemsController: ReorderableItemsController()),
        outside,
      );
      await focusItem(tester, 33);
      final target = request.startsWith('outside')
          ? outside
          : itemState(tester, 35).node;
      void requestAfterFrame() => WidgetsBinding.instance.addPostFrameCallback(
        (_) => target.requestFocus(),
      );

      if (request.endsWith('before the call')) requestAfterFrame();
      harnessOf(tester).remove(33);
      if (request.endsWith('after the call')) requestAfterFrame();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(focusedLabel(), target.debugLabel);
    }, variant: requests);

    final fallback = ValueVariant<String>({'route scope', 'outside'});
    testWidgets('when the reach toward the gap finds no '
        'target, the list emptied and no Tab stop of its own, the hold node '
        'lets go and focus falls back as Flutter does: to the node focused '
        'before, else to the route scope', (tester) async {
      final outside = outsideNode();
      await parkMidReach(
        tester,
        outside: outside,
        outsideFirst: fallback.currentValue == 'outside',
      );
      harnessOf(tester).replaceData(199, 5000);
      await tester.pump();
      expect(focusedLabel(), hold);

      final harness = harnessOf(tester);
      for (var index = harness.ids.length - 1; index >= 0; index -= 1) {
        harness.removeData(index);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(harness.ids, isEmpty);
      if (fallback.currentValue == 'outside') {
        expect(FocusManager.instance.primaryFocus, same(outside));
      } else {
        final routeScope = FocusScope.of(harness.context);
        expect(routeScope.debugLabel, contains('_ModalScopeState'));
        expect(FocusManager.instance.primaryFocus, same(routeScope));
      }
    }, variant: fallback);
  });

  group('ReorderableListViewLayout far moves, drops, and focus by input', () {
    testWidgets('a held item the app removes and inserts back in one '
        'turn at a slot the frame does not build keeps its State and focus '
        'and shows there', (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 200, itemsController: ReorderableItemsController()),
      );
      final state = itemState(tester, 33)..expanded = true;
      final node = await focusItem(tester, 33);
      position.jumpTo(0);
      await tester.pump();
      expect(statesOf(tester, 33), [same(state)]);

      harnessOf(tester)
        ..remove(33)
        ..insert(80, 33);
      await tester.pumpAndSettle();

      expectKept(tester, 33, state, node: node);
      expect(builtInView(tester, 33), isTrue);
      expect(harnessOf(tester).ids[80], 33);
    });

    testWidgets('with no callback a focused item a raw move takes '
        'to a laid-out slot keeps its State and focus', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 20)));
      final state = itemState(tester, 2)..expanded = true;
      final node = await focusItem(tester, 2);

      harnessOf(tester).moveData(2, 4);
      await tester.pumpAndSettle();

      expectKept(tester, 2, state, node: node);
      expect(harnessOf(tester).ids.sublist(0, 5), [0, 1, 3, 4, 2]);
    });

    testWidgets('with no callback, a raw reorder of '
        "other items in the turn of a call keeps the held item's State and "
        'focus through the call', (tester) async {
      final position = await _pumpNear(
        tester,
        Harness(count: 1000, itemsController: ReorderableItemsController()),
      );
      final state = itemState(tester, 33)..expanded = true;
      final node = await focusItem(tester, 33);
      position.jumpTo(5000);
      await tester.pump();

      harnessOf(tester)
        ..insert(0, 2000)
        ..moveData(500, 501);
      await tester.pumpAndSettle();

      expectKept(tester, 33, state, node: node);
      expect(builtInView(tester, 33), isFalse);
      expect(harnessOf(tester).ids[34], 33);
    });

    final appFocus = ValueVariant<String>({'moves', 'clears'});
    testWidgets('with no callback, a focus the app '
        '<moves, clears> in the turn of a raw move keeps that outcome', (
      tester,
    ) async {
      final position = await _pumpNear(tester, const Harness(count: 1000));
      await focusItem(tester, 33);
      final other = itemState(tester, 35).node;
      final moves = appFocus.currentValue == 'moves';

      harnessOf(tester).moveData(33, 200);
      if (moves) {
        other.requestFocus();
      } else {
        FocusManager.instance.primaryFocus!.unfocus();
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, 33), isEmpty);
      expect(position.pixels, 1200);
      if (moves) {
        expect(FocusManager.instance.primaryFocus, same(other));
      } else {
        final label = FocusManager.instance.primaryFocus?.debugLabel;
        expect(label ?? '', isNot(startsWith('item ')));
      }
    }, variant: appFocus);

    testWidgets('with no callback, an undragged '
        'focused item a count change shifts to an unbuilt slot loses its '
        'State, and focus moves to an item the list shows', (tester) async {
      await _pumpNear(tester, const Harness(count: 200));
      final state = itemState(tester, 43);
      await focusItem(tester, 43);

      harnessOf(tester).insertData(0, 900);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      final focused = FocusManager.instance.primaryFocus!.debugLabel!;
      expect(focused, startsWith('item '));
      expect(focused, isNot('item 43'));
      expect(builtInView(tester, int.parse(focused.substring(5))), isTrue);
    });

    final turnAppIndex = ValueVariant<bool>({false, true});
    testWidgets('a raw move and an insert call in one turn keep every '
        "item's State, the app's index answering before the calls", (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 11,
            appIndex: turnAppIndex.currentValue!,
            itemsController: ReorderableItemsController(),
          ),
        ),
      );
      final zero = itemState(tester, 0)..expanded = true;
      final three = itemState(tester, 3)..expanded = true;

      harnessOf(tester)
        ..moveData(0, 3)
        ..insert(2, 99);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expectKept(tester, 0, zero);
      expectKept(tester, 3, three);
    }, variant: turnAppIndex);

    testWidgets('findChildIndexCallback '
        'gets only the keys itemBuilder gave, across a settled moveItem and a '
        'remove whose exit ends off screen', (tester) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 30,
            appIndex: true,
            itemsController: ReorderableItemsController(),
          ),
        ),
      );
      final harness = harnessOf(tester);
      // Casts the key as Flutter's own sample does: any other key throws.
      harness.answer = (key) {
        final index = harness.ids.indexOf((key as ValueKey<int>).value);
        return index < 0 ? null : index;
      };

      harness.move(0, 3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      harness.remove(1);
      await tester.pump();
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position
            ..jumpTo(600);
      await tester.pump();
      // The exit ends off screen, so its empty slot stays until it is laid
      // out again and a build drops it.
      await tester.pumpAndSettle();
      position.jumpTo(0);
      await tester.pump();
      harness.replaceData(0, harness.ids[0]);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(harness.ids.take(4), [1, 3, 0, 4]);
    });

    testWidgets('a raw change the app answers for, '
        'in the frame a leaving item ends, puts each key in one slot', (
      tester,
    ) async {
      final theme = normalTheme(const Duration(milliseconds: 250));
      await tester.pumpWidget(
        app(
          Harness(
            count: 20,
            appIndex: true,
            itemsController: ReorderableItemsController(),
          ),
          theme: theme,
        ),
      );
      final harness = harnessOf(tester)..remove(2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // In the frame the exit at gap 2 ends and drops: item 10 moves from
      // index 9 into index 5, item 6 at 5 leaves, and item 99 fills 9.
      harness
        ..replaceData(5, 10)
        ..replaceData(9, 99);
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey(6), skipOffstage: false), findsNothing);
      for (final id in [10, 99]) {
        expect(find.byKey(ValueKey(id), skipOffstage: false), findsOneWidget);
      }
      expect(offsetBetween(tester, 5, 10), 40);
      await tester.pumpAndSettle();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      position.jumpTo(0);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    /// Items past 30 three times the 40 px the list lays out around index
    /// 30, so a far jump's estimate falls short and the reach runs.
    final tall = {for (var id = 31; id < 200; id++) id: 120.0};

    testWidgets('with no callback, a raw move of '
        'the item parked for its slot ends its State and hands focus to an '
        'item the list shows', (tester) async {
      await _pumpNear(
        tester,
        Harness(
          count: 200,
          heights: tall,
          itemsController: ReorderableItemsController(),
        ),
      );
      final state = itemState(tester, 30);
      await focusItem(tester, 30);
      harnessOf(tester).move(30, 80);
      await tester.pump();
      expect(statesOf(tester, 30), [same(state)]);
      expect(builtInView(tester, 30), isFalse);

      harnessOf(tester).moveData(80, 90);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(state.mounted, isFalse);
      final focused = FocusManager.instance.primaryFocus!.debugLabel!;
      expect(focused, startsWith('item '));
      expect(focused, isNot('item 30'));
      expect(builtInView(tester, int.parse(focused.substring(5))), isTrue);
    });

    testWidgets('the list asks findChildIndexCallback at most once per '
        'registered key in a body build, and never on a scroll with no build', (
      tester,
    ) async {
      final position = await _pumpNear(
        tester,
        const Harness(count: 200, appIndex: true),
      );
      final harness = harnessOf(tester)..indexCalls = 0;

      position.jumpTo(1600);
      await tester.pump();
      expect(harness.indexCalls, 0);

      final registered = laidOut(tester).count;
      harness.moveData(40, 41);
      await tester.pump();
      expect(harness.indexCalls, lessThanOrEqualTo(registered));
    });

    /// An insert with no controller at or before the last item a list laid
    /// out to its data's end: the scene, and the item it pushes past the
    /// last frame's laid-out range into a slot the next frame lays out.
    final pushedPastEnd = ValueVariant<({int count, int at, int id})>({
      (count: 5, at: 0, id: 4),
      (count: 3, at: 1, id: 2),
    });

    testWidgets('with no controller, an insert that pushes '
        'the last laid-out item into a slot the next frame lays out keeps its '
        'State', (tester) async {
      final (:count, :at, :id) = pushedPastEnd.currentValue!;
      await tester.pumpWidget(app(Harness(count: count)));
      final state = itemState(tester, id);

      harnessOf(tester).insertData(at, 9);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(statesOf(tester, id), [same(state)]);
    }, variant: pushedPastEnd);

    testWidgets(
      'with no controller and no callback, a short list the app swaps '
      'for a long one costs no itemBuilder call past the slots the next '
      'frame lays out',
      (tester) async {
        var builds = 0;
        await tester.pumpWidget(
          app(Harness(count: 5, onItemBuild: (_) => builds += 1)),
        );
        expect(laidOut(tester).count, 5);

        builds = 0;
        final harness = harnessOf(tester);
        for (var i = 0; i < 5; i++) {
          harness.removeData(0);
        }
        for (var i = 0; i < 500; i++) {
          harness.insertData(i, 1000 + i);
        }
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(builds, lessThanOrEqualTo(laidOut(tester).count));
      },
    );

    /// Items 0 to 3 at 60 px and 9 to 15 at 10 px: seven short items put
    /// before the four tall ones push the last tall one past the slots the
    /// room after them holds at the 60 px laid-out average.
    final shortBeforeTall = {
      for (var id = 0; id < 4; id++) id: 60.0,
      for (var id = 9; id < 16; id++) id: 10.0,
    };

    testWidgets('with no controller and no callback, '
        'inserts of items shorter than the laid-out average that push the last '
        'item of a list laid out to its end past the slots the room holds end '
        "that item's State, though the next frame lays it out on screen", (
      tester,
    ) async {
      await tester.pumpWidget(app(Harness(count: 4, heights: shortBeforeTall)));
      final state = itemState(tester, 3);

      final harness = harnessOf(tester);
      for (var i = 0; i < 7; i++) {
        harness.insertData(0, 9 + i);
      }
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(topOf(tester, 3), 250);
      expect(state.mounted, isFalse);
      expect(statesOf(tester, 3), [isNot(same(state))]);
    });

    testWidgets(
      'under itemExtentBuilder, with no '
      'controller and no callback, the same inserts keep the pushed last '
      "item's State: the read counts the next layout at the builder's extents",
      (tester) async {
        HarnessState? holder;
        double extentOf(int index, SliverLayoutDimensions dimensions) =>
            shortBeforeTall[holder?.ids[index] ?? index]!;
        await tester.pumpWidget(
          app(
            Harness(
              count: 4,
              heights: shortBeforeTall,
              itemExtentBuilder: extentOf,
            ),
          ),
        );
        final state = itemState(tester, 3);

        final harness = holder = harnessOf(tester);
        for (var i = 0; i < 7; i++) {
          harness.insertData(0, 9 + i);
        }
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(topOf(tester, 3), 250);
        expect(statesOf(tester, 3), [same(state)]);
      },
    );

    final rawIndexed = ValueVariant<bool>({false, true});
    testWidgets('a raw move of an item '
        'still growing in ends its grow-in at once, and the item keeps its '
        'State and focus', (tester) async {
      await tester.pumpWidget(
        app(
          Harness(
            count: 5,
            appIndex: rawIndexed.currentValue!,
            itemsController: ReorderableItemsController(),
          ),
        ),
      );
      final harness = harnessOf(tester)..insert(1, 9);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final state = itemState(tester, 9)..expanded = true;
      final node = await focusItem(tester, 9);

      harness.moveData(1, 3);
      await tester.pump();

      expect(runningTransitions(tester), isEmpty);
      expectKept(tester, 9, state, node: node);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, variant: rawIndexed);
  });
}
