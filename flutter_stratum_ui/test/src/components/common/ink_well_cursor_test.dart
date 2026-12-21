import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show StratumInkWell;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'fakes/cursor_probe.dart';
import 'fakes/fake_stratum_theme.dart';

const _box = SizedBox(width: 40, height: 20);

void _noop() {}

void main() {
  group('StratumInkWell mouse cursor', () {
    Future<MouseCursor?> hoverCursor(
      WidgetTester tester,
      StratumInkWell surface,
    ) async {
      await tester.pumpWidget(themedHost(surface));
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        pointer: 1,
      );
      await gesture.addPointer(
        location: tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump();
      final cursor = tester.binding.mouseTracker.debugDeviceActiveCursor(1);
      await gesture.removePointer();
      return cursor;
    }

    final activations = <String, StratumInkWell Function(MouseCursor?)>{
      'onTap': (cursor) => StratumInkWell(
        onTap: _noop,
        disabled: true,
        mouseCursor: cursor,
        child: _box,
      ),
      'onDoubleTap': (cursor) => StratumInkWell(
        onDoubleTap: _noop,
        disabled: true,
        mouseCursor: cursor,
        child: _box,
      ),
      'onLongPress': (cursor) => StratumInkWell(
        onLongPress: _noop,
        disabled: true,
        mouseCursor: cursor,
        child: _box,
      ),
      'onSecondaryTap': (cursor) => StratumInkWell(
        onSecondaryTap: _noop,
        disabled: true,
        mouseCursor: cursor,
        child: _box,
      ),
    };

    testWidgets('mouse cursor: an enabled surface with a tap callback and no '
        'mouseCursor shows the enabled tap cursor', (tester) async {
      await tester.pumpWidget(
        themedHost(
          withCursorSentinel(const StratumInkWell(onTap: _noop, child: _box)),
        ),
      );

      expect(
        await cursorAt(tester, tester.getCenter(find.byType(StratumInkWell))),
        enabledTapCursor,
      );
      expect(
        tester.widget<InkWell>(find.byType(InkWell)).mouseCursor,
        WidgetStateMouseCursor.adaptiveClickable,
      );
    });

    testWidgets('mouse cursor: an enabled surface with no activation callback '
        'shows the arrow', (tester) async {
      await tester.pumpWidget(
        themedHost(withCursorSentinel(const StratumInkWell(child: _box))),
      );

      expect(
        await cursorAt(tester, tester.getCenter(find.byType(StratumInkWell))),
        SystemMouseCursors.basic,
      );
    });

    testWidgets('mouse cursor: an enabled surface shows its own mouseCursor', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          withCursorSentinel(
            const StratumInkWell(
              onTap: _noop,
              mouseCursor: SystemMouseCursors.grab,
              child: _box,
            ),
          ),
        ),
      );

      expect(
        await cursorAt(tester, tester.getCenter(find.byType(StratumInkWell))),
        SystemMouseCursors.grab,
      );
    });

    for (final MapEntry(key: name, value: build) in activations.entries) {
      testWidgets('mouse cursor: a disabled surface with $name shows the '
          'forbidden cursor over its own mouseCursor', (tester) async {
        final cursor = await hoverCursor(
          tester,
          build(SystemMouseCursors.text),
        );
        expect(cursor, SystemMouseCursors.forbidden);
      });
    }

    testWidgets('mouse cursor: a disabled surface with no activation callback '
        'keeps its own mouseCursor, or the default', (tester) async {
      expect(
        await hoverCursor(
          tester,
          const StratumInkWell(
            disabled: true,
            mouseCursor: SystemMouseCursors.text,
            child: _box,
          ),
        ),
        SystemMouseCursors.text,
      );
      expect(
        await hoverCursor(
          tester,
          const StratumInkWell(disabled: true, child: _box),
        ),
        SystemMouseCursors.basic,
      );
    });
  });
}
