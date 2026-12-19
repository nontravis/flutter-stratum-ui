import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorder/reorder_item_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'reorderable_test_helpers.dart';

/// The scope item [id] reads from the list.
ReorderItemScope scopeOf(WidgetTester tester, int id) =>
    ReorderItemScope.maybeOf(tester.element(find.byKey(ValueKey(id))))!;

/// The text of each announcement the app sends from now on.
List<String> announcements(WidgetTester tester) {
  final log = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
      message,
    ) async {
      final event = message as Map<Object?, Object?>;
      if (event['type'] == 'announce') {
        final data = event['data']! as Map<Object?, Object?>;
        log.add(data['message']! as String);
      }
      return null;
    });
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return log;
}

void main() {
  group('ReorderItemScope', () {
    testWidgets('lists only the moves the item can take', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5)));

      expect(scopeOf(tester, 0).moves, {ReorderMove.next, ReorderMove.toEnd});
      expect(scopeOf(tester, 4).moves, {
        ReorderMove.toStart,
        ReorderMove.previous,
      });
      expect(scopeOf(tester, 2).moves, ReorderMove.values.toSet());
      expect(scopeOf(tester, 2).canMove, isTrue);

      await tester.pumpWidget(app(Harness(key: UniqueKey(), count: 1)));
      final alone = scopeOf(tester, 0);
      expect(alone.canMove, isFalse);
      expect(alone.moves, isEmpty);
    });

    testWidgets('a scope move reports, keeps focus, and is spoken as a '
        'screen-reader move is', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const Harness(count: 5)));
      final log = announcements(tester);
      final state = itemState(tester, 2);
      final node = await focusItem(tester, 2);

      scopeOf(tester, 2).onMove(ReorderMove.previous);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, [(2, 1)]);
      expect(itemState(tester, 2), same(state));
      expect(node.hasPrimaryFocus, isTrue);
      expect(log, ['Moved to position 2 of 5']);
      handle.dispose();
    });

    final interrupted = ValueVariant<String>({'drag', 'settling drop'});
    testWidgets('a scope move during a drag or a settling drop moves from '
        "the app's current data", (tester) async {
      await tester.pumpWidget(app(const Harness(count: 5)));
      final harness = harnessOf(tester);
      final gesture = await liftItem(tester, 0);
      final settling = interrupted.currentValue == 'settling drop';
      if (settling) {
        await dragPastNeighbor(tester, gesture);
        await tester.pumpAndSettle();
        await gesture.up();
        await tester.pump();
        expect(harness.moves, isEmpty);
      }

      scopeOf(tester, 0).onMove(ReorderMove.next);

      expect(harness.ends, hasLength(1));
      expect(harness.moves, settling ? [(0, 1), (1, 2)] : [(0, 1)]);
      await tester.pumpAndSettle();
      if (!settling) await gesture.up();
      expect(tester.takeException(), isNull);
    }, variant: interrupted);

    testWidgets('a far scope move keeps the jump', (tester) async {
      await tester.pumpWidget(app(const Harness(count: 30)));
      final state = itemState(tester, 3)..expanded = true;
      await focusItem(tester, 3);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      final from = position.pixels;

      scopeOf(tester, 3).onMove(ReorderMove.toEnd);
      expect(position.pixels, from);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, [(3, 29)]);
      expect(itemState(tester, 3), same(state));
      expect(state.node.hasPrimaryFocus, isTrue);
      expect(builtInView(tester, 3), isTrue);
    });

    final directions = ValueVariant<(Harness, TextDirection, AxisDirection)>({
      (const Harness(count: 3), TextDirection.ltr, AxisDirection.down),
      (
        const Harness(count: 3, reverse: true),
        TextDirection.ltr,
        AxisDirection.up,
      ),
      (
        const Harness(count: 3, axis: Axis.horizontal),
        TextDirection.ltr,
        AxisDirection.right,
      ),
      (
        const Harness(count: 3, axis: Axis.horizontal),
        TextDirection.rtl,
        AxisDirection.left,
      ),
      (
        const Harness(count: 3, axis: Axis.horizontal, reverse: true),
        TextDirection.ltr,
        AxisDirection.left,
      ),
      (
        const Harness(count: 3, axis: Axis.horizontal, reverse: true),
        TextDirection.rtl,
        AxisDirection.right,
      ),
    });
    testWidgets('publishes the axis direction', (tester) async {
      final (harness, textDirection, expected) = directions.currentValue!;
      await tester.pumpWidget(app(harness, textDirection: textDirection));

      expect(scopeOf(tester, 1).axisDirection, expected);
    }, variant: directions);

    testWidgets('a pointer passed to the scope drag start lifts the item, '
        'not the list', (tester) async {
      // The listener sits inside the item, as a handle does, so it joins the
      // gesture arena after the list's own scroll recognizer.
      await tester.pumpWidget(
        app(
          Harness(
            count: 20,
            longPressDrag: false,
            boundaryAt: 2,
            boundary: (child) => Builder(
              builder: (context) => Listener(
                onPointerDown: (event) =>
                    ReorderItemScope.maybeOf(context)!.onStartDrag(event),
                child: child,
              ),
            ),
          ),
        ),
      );
      final harness = harnessOf(tester);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('2')),
      );
      await tester.pump();
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump();

      expect(harness.starts, [2]);
      expect(position.pixels, 0);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    /// A list whose item 2 holds a listener that hands each pointer down to
    /// the scope's drag start, as a handle does.
    Harness handleList({required bool longPressDrag}) => Harness(
      count: 20,
      longPressDrag: longPressDrag,
      boundaryAt: 2,
      boundary: (child) => Builder(
        builder: (context) => Listener(
          onPointerDown: (event) =>
              ReorderItemScope.maybeOf(context)!.onStartDrag(event),
          child: child,
        ),
      ),
    );

    testWidgets('a drag the scope armed still lifts the item when another '
        'pointer lifts first', (tester) async {
      await tester.pumpWidget(app(handleList(longPressDrag: false)));

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('2')),
      );
      final other = await tester.startGesture(const Offset(10, 10));
      await other.up();
      await tester.pump();
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();

      expect(harnessOf(tester).starts, [2]);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a leaving item has no scope', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );

      harnessOf(tester).remove(1);
      await tester.pump(const Duration(milliseconds: 20));

      final leaving = find.byKey(const ValueKey(1));
      expect(leaving, findsOneWidget);
      expect(ReorderItemScope.maybeOf(tester.element(leaving)), isNull);
      await tester.pumpAndSettle();
    });

    testWidgets('a leaving item keeps its State', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 3, itemsController: controller)),
      );
      final state = itemState(tester, 1);

      harnessOf(tester).remove(1);
      await tester.pump(const Duration(milliseconds: 20));

      expect(itemState(tester, 1), same(state));
      await tester.pumpAndSettle();
    });

    testWidgets('a scope move of an item the app removed this turn is '
        'ignored', (tester) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        app(Harness(count: 5, itemsController: controller)),
      );
      final scope = scopeOf(tester, 2);

      harnessOf(tester).remove(2);
      scope.onMove(ReorderMove.next);
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, isEmpty);
    });
  });
}
