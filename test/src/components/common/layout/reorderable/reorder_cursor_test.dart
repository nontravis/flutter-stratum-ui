import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../fakes/cursor_probe.dart';
import 'reorderable_test_helpers.dart';

const ValueKey<String> _handleKey = ValueKey('handle');
const ValueKey<String> _bodyKey = ValueKey('body');

Widget _list({required bool longPressDrag}) => app(
  withCursorSentinel(
    ReorderableListViewLayout.builder(
      itemCount: 3,
      longPressDrag: longPressDrag,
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
          SizedBox(key: index == 0 ? _bodyKey : null, width: 100, height: 40),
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
      await tester.pumpWidget(_list(longPressDrag: true));

      expect(
        await cursorAt(tester, tester.getCenter(find.byKey(_handleKey))),
        SystemMouseCursors.grab,
      );
      expect(
        await cursorAt(tester, tester.getCenter(find.byKey(_bodyKey))),
        sentinelCursor,
      );

      final press = await tester.startGesture(
        tester.getCenter(find.byKey(_bodyKey)),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await press.moveBy(const Offset(0, 10));
      await tester.pump();
      final lifted = RendererBinding.instance.mouseTracker
          .debugDeviceActiveCursor(1);
      await press.up();
      await tester.pumpAndSettle();

      expect(lifted, sentinelCursor);
    },
  );
}
