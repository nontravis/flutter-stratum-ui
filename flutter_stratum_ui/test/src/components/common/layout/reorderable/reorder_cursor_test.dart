import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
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
}
