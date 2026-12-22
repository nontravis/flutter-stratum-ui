import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/reorder_handle/reorder_handle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/reorderable_list_view_layout.stories.dart'
    as reorder;

import '../support/open_story.dart';

const _tripScenario = 'Travel - reorder the stops on a trip';
const _farMoveScenario = 'Podcast - send an episode to the end or the top';

/// The cursor the framework shows for the mouse the test created.
SystemMouseCursor _activeCursor() =>
    RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!
        as SystemMouseCursor;

Future<TestGesture> _mouseAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  await tester.pump();
  return mouse;
}

Finder get _handle => find.byType(StratumReorderHandle);

void main() {
  const scenarios = {
    'a scene with a title and detail on each row': (_tripScenario, 'กรุงเทพฯ'),
    'the far-move scene': (_farMoveScenario, 'เพลงที่ 1'),
  };

  for (final MapEntry(key: name, value: (scenario, rowText))
      in scenarios.entries) {
    group(name, () {
      Future<void> open(WidgetTester tester) =>
          openLayoutScenario<ReorderableListViewLayout>(
            tester,
            reorder.ReorderableListViewLayoutComponent,
            scenario,
          );

      testWidgets('a drag handle shows the grab cursor on hover', (
        tester,
      ) async {
        await open(tester);
        final mouse = await _mouseAt(tester, tester.getCenter(_handle.first));

        expect(_activeCursor(), SystemMouseCursors.grab);
        await mouse.removePointer();
      });

      testWidgets('a drag started from a handle shows the grabbing cursor '
          'until it ends', (tester) async {
        await open(tester);
        final mouse = await _mouseAt(tester, tester.getCenter(_handle.first));

        await mouse.down(tester.getCenter(_handle.first));
        for (var i = 0; i < 6; i++) {
          await mouse.moveBy(const Offset(0, 12));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(_activeCursor(), SystemMouseCursors.grabbing);

        await mouse.up();
        await tester.pumpAndSettle();
        expect(_activeCursor(), isNot(SystemMouseCursors.grabbing));
        await mouse.removePointer();
      });

      testWidgets('a hovered row body keeps the arrow', (tester) async {
        await open(tester);
        final row = tester.getCenter(find.text(rowText).first);
        final mouse = await _mouseAt(tester, row);

        expect(_activeCursor(), SystemMouseCursors.basic);
        await mouse.removePointer();
      });

      testWidgets('a long-press drag of a row shows the grabbing cursor '
          'until the drop', (tester) async {
        await open(tester);
        final row = tester.getCenter(find.text(rowText).first);
        final mouse = await _mouseAt(tester, row);

        await mouse.down(row);
        await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
        for (var i = 0; i < 6; i++) {
          await mouse.moveBy(const Offset(0, 12));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(_activeCursor(), SystemMouseCursors.grabbing);

        await mouse.up();
        await tester.pumpAndSettle();
        expect(_activeCursor(), isNot(SystemMouseCursors.grabbing));
        await mouse.removePointer();
      });
    });
  }
}
