import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kDoubleTapTimeout, kLongPressTimeout;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/reorder_handle/reorder_handle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../fakes/cursor_probe.dart';
import 'reorderable_test_helpers.dart';

const ValueKey<String> _handleKey = ValueKey('handle');
const ValueKey<String> _bodyKey = ValueKey('body');

Widget _list() => withCursorSentinel(
  app(
    ReorderableListViewLayout.builder(
      itemCount: 3,
      onReorderItem: (from, to) {},
      itemBuilder: (context, index) => Row(
        key: ValueKey(index),
        children: [
          ReorderableDragStartListener(
            index: index,
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: SizedBox(
                key: index == 0 ? _handleKey : null,
                width: 20,
                height: 40,
              ),
            ),
          ),
          SizedBox(
            key: index == 0 ? _bodyKey : null,
            width: 100,
            height: 40,
            child: const ColoredBox(color: red),
          ),
        ],
      ),
    ),
  ),
);

/// A list of three items, each a handle and a body; [starts] collects the
/// index of each drag start.
Widget _handleList({required bool longPressDrag, List<int>? starts}) =>
    withCursorSentinel(
      app(
        ReorderableListViewLayout.builder(
          itemCount: 3,
          longPressDrag: longPressDrag,
          onReorderStart: starts?.add,
          onReorderItem: (from, to) {},
          itemBuilder: (context, index) => Row(
            key: ValueKey('item$index'),
            children: [
              StratumReorderHandle(key: index == 0 ? _handleKey : null),
              SizedBox(
                key: index == 0 ? _bodyKey : null,
                width: 100,
                height: 40,
                child: const ColoredBox(color: red),
              ),
            ],
          ),
        ),
      ),
    );

void main() {
  testWidgets(
    'mouse cursor: an app handle keeps its cursor and the list adds none '
    'over an item body',
    (tester) async {
      await tester.pumpWidget(_list());

      expect(
        await cursorAt(tester, tester.getCenter(find.byKey(_handleKey))),
        SystemMouseCursors.grab,
      );
      expect(
        await cursorAt(tester, tester.getCenter(find.byKey(_bodyKey))),
        sentinelCursor,
      );
    },
  );

  testWidgets('a handle drag shows the grabbing cursor until the drop', (
    tester,
  ) async {
    await tester.pumpWidget(_handleList(longPressDrag: false));
    final handle = tester.getCenter(find.byKey(_handleKey));

    expect(await cursorAt(tester, handle), SystemMouseCursors.grab);

    final held = await cursorWhileMouseDrags(
      tester,
      handle,
      const Offset(60, 30),
    );

    expect(held, SystemMouseCursors.grabbing);
    await tester.pumpAndSettle();
    expect(
      await cursorAt(tester, tester.getCenter(find.byKey(_bodyKey))),
      sentinelCursor,
    );
    expect(await cursorAt(tester, handle), SystemMouseCursors.grab);
  });

  testWidgets('a long-press drag shows the grabbing cursor until the drop', (
    tester,
  ) async {
    final starts = <int>[];
    await tester.pumpWidget(_handleList(longPressDrag: true, starts: starts));
    final body = tester.getCenter(find.byKey(_bodyKey));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: body);
    await mouse.down(body);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await mouse.moveBy(const Offset(0, 30));
    await tester.pump();
    expect(starts, [0]);
    final tracker = RendererBinding.instance.mouseTracker;
    final overItem = tracker.debugDeviceActiveCursor(1);
    await mouse.moveTo(const Offset(700, 500));
    await tester.pump();
    final outsideList = tracker.debugDeviceActiveCursor(1);
    await mouse.up();
    await tester.pumpAndSettle();
    final afterDrop = tracker.debugDeviceActiveCursor(1);
    await mouse.removePointer();

    expect(overItem, SystemMouseCursors.grabbing);
    expect(outsideList, SystemMouseCursors.grabbing);
    expect(afterDrop, isNot(SystemMouseCursors.grabbing));
  });

  testWidgets('a canceled long-press drag leaves no grabbing cursor', (
    tester,
  ) async {
    await tester.pumpWidget(_handleList(longPressDrag: true));
    final body = tester.getCenter(find.byKey(_bodyKey));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: body);
    await mouse.down(body);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await mouse.moveBy(const Offset(0, 30));
    await tester.pump();
    final tracker = RendererBinding.instance.mouseTracker;
    final lifted = tracker.debugDeviceActiveCursor(1);
    await mouse.cancel();
    await tester.pumpAndSettle();
    final afterCancel = tracker.debugDeviceActiveCursor(1);
    await mouse.removePointer();

    expect(lifted, SystemMouseCursors.grabbing);
    expect(afterCancel, isNot(SystemMouseCursors.grabbing));
  });

  testWidgets('a list that goes away during a handle drag leaves no grabbing '
      'cursor', (tester) async {
    await tester.pumpWidget(_handleList(longPressDrag: false));
    final handle = tester.getCenter(find.byKey(_handleKey));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: handle);
    await mouse.down(handle);
    await mouse.moveBy(const Offset(60, 30));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.grabbing,
    );

    await tester.pumpWidget(withCursorSentinel(const SizedBox.expand()));
    await mouse.up();
    await mouse.removePointer();
    await tester.pump(kDoubleTapTimeout);

    expect(tester.takeException(), isNull);
    expect(await cursorAt(tester, const Offset(50, 50)), sentinelCursor);
  });
}
