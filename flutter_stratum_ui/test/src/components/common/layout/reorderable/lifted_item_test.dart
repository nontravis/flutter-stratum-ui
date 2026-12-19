import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../fakes/fake_stratum_theme.dart';
import 'reorderable_test_helpers.dart';

const _padding = 16.0;
const _paddedStyle = WidgetStyle(
  backgroundColor: red,
  padding: EdgeInsets.all(_padding),
);

/// [Harness] 200 by 300 under an ancestor that scales it by [scale]. The
/// overlay the lifted item mounts in is scaled with it, or, with
/// [overlayOutside], left at 1 with the scale between the overlay and the
/// list.
Widget _scaledApp(
  Harness harness, {
  double scale = 1,
  bool overlayOutside = false,
  TextDirection textDirection = TextDirection.ltr,
}) {
  Widget scaled(Widget child) =>
      Transform.scale(scale: scale, alignment: Alignment.topLeft, child: child);
  final list = SizedBox(width: 200, height: 300, child: harness);
  return MaterialApp(
    home: Material(
      child: overlayOutside
          ? themedHost(scaled(list), textDirection: textDirection)
          : scaled(themedHost(list, textDirection: textDirection)),
    ),
  );
}

Future<void> _settleLift(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  group('lifted item', () {
    testWidgets('a drag style with padding keeps the content at the '
        "item's size and grows the card around it", (tester) async {
      await tester.pumpWidget(
        _scaledApp(const Harness(count: 3, dragStyle: _paddedStyle)),
      );
      final row = tester.getRect(find.byKey(const ValueKey(1)));

      final gesture = await liftItem(tester, 1);
      await _settleLift(tester);

      final image = find.byType(RawImage);
      final imageRect = tester.getRect(image);
      final card = tester.getRect(
        find
            .ancestor(of: image, matching: find.byType(AnimatedStyledBox))
            .first,
      );
      expect(imageRect.size, row.size);
      expect(imageRect.left, closeTo(row.left, 0.01));
      expect(card, _closeToRect(imageRect.inflate(_padding)));

      await gesture.up();
      await tester.pumpAndSettle();
    });

    for (final byHandle in [false, true]) {
      testWidgets('under a scaled ancestor a lift by '
          '${byHandle ? 'a handle drag' : 'a long press'} keeps the grab '
          'point under the pointer', (tester) async {
        await tester.pumpWidget(
          _scaledApp(
            Harness(
              count: 3,
              handles: byHandle,
              longPressDrag: !byHandle,
              dragStyle: const WidgetStyle(backgroundColor: red),
            ),
            scale: 0.5,
          ),
        );
        final row = tester.getRect(find.byKey(const ValueKey(1)));

        final start = tester.getCenter(
          byHandle ? find.byKey(const ValueKey('handle 1')) : find.text('1'),
        );
        final gesture = byHandle
            ? await grabHandle(tester, 1)
            : await liftItem(tester, 1);
        // The moves each helper makes after the grab.
        final pointer = start + Offset(0, byHandle ? 30 : 10);
        await _settleLift(tester);

        final imageRect = tester.getRect(find.byType(RawImage));
        expect(imageRect.left, closeTo(row.left, 0.01));
        expect(imageRect.contains(pointer), isTrue);

        await gesture.up();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('under a scaled ancestor the drop lands on the slot under '
        'the pointer', (tester) async {
      await tester.pumpWidget(
        _scaledApp(
          const Harness(count: 4, dragStyle: WidgetStyle(backgroundColor: red)),
          scale: 0.5,
        ),
      );
      final first = tester.getRect(find.byKey(const ValueKey(0)));

      final gesture = await tester.startGesture(first.center);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      // The fourth slot, 3 rows of 20 px below the first.
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(0, 5));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();
      // The raster as the last frame of its settle draws it.
      var settled = tester.getRect(find.byType(RawImage));
      while (find.byType(RawImage).evaluate().isNotEmpty) {
        settled = tester.getRect(find.byType(RawImage));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();

      expect(harnessOf(tester).moves, [(0, 3)]);
      expect(settled.top, closeTo(first.top + 3 * first.height, 2));
      expect(settled.left, closeTo(first.left, 2));
    });

    testWidgets('with the scale between the overlay and the list the lifted '
        'item draws at the list scale under the pointer', (tester) async {
      await tester.pumpWidget(
        _scaledApp(
          const Harness(count: 3, dragStyle: WidgetStyle(backgroundColor: red)),
          scale: 0.5,
          overlayOutside: true,
        ),
      );
      final row = tester.getRect(find.byKey(const ValueKey(1)));

      final gesture = await liftItem(tester, 1);
      await _settleLift(tester);

      final imageRect = tester.getRect(find.byType(RawImage));
      expect(imageRect.size, row.size);
      expect(imageRect.left, closeTo(row.left, 0.01));
      expect(
        imageRect.contains(tester.getCenter(find.byKey(const ValueKey(1)))),
        isTrue,
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a drag style that fills its space lifts with a finite '
        'size and no error', (tester) async {
      await tester.pumpWidget(
        _scaledApp(
          const Harness(
            count: 3,
            dragStyle: WidgetStyle(
              backgroundColor: red,
              minWidth: double.infinity,
              minHeight: double.infinity,
            ),
          ),
        ),
      );

      final gesture = await liftItem(tester, 1);
      await _settleLift(tester);

      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byType(RawImage)).size.isFinite, isTrue);

      await gesture.up();
      await tester.pumpAndSettle();
    });

    for (final overlayOutside in [false, true]) {
      testWidgets('a horizontal reversed list in a right-to-left app under a '
          'scale of one half drops on the slot under the pointer '
          '${overlayOutside ? 'with the overlay outside the scale' : ''}', (
        tester,
      ) async {
        await tester.pumpWidget(
          _scaledApp(
            const Harness(
              count: 4,
              axis: Axis.horizontal,
              reverse: true,
              dragStyle: WidgetStyle(backgroundColor: red),
            ),
            scale: 0.5,
            overlayOutside: overlayOutside,
            textDirection: TextDirection.rtl,
          ),
        );
        final first = tester.getRect(find.byKey(const ValueKey(0)));
        final target = tester.getRect(find.byKey(const ValueKey(3)));

        final gesture = await tester.startGesture(first.center);
        await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
        final steps = ((target.center.dx - first.center.dx).abs() / 5).ceil();
        final step = Offset((target.center.dx - first.center.dx).sign * 5, 0);
        for (var i = 0; i < steps; i++) {
          await gesture.moveBy(step);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await tester.pump();
        var settled = tester.getRect(find.byType(RawImage));
        while (find.byType(RawImage).evaluate().isNotEmpty) {
          settled = tester.getRect(find.byType(RawImage));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();

        expect(harnessOf(tester).moves, [(0, 3)]);
        expect(settled.center.dx, closeTo(target.center.dx, 2));
      });
    }
  });
}

Matcher _closeToRect(Rect expected) => isA<Rect>()
    .having((r) => r.left, 'left', closeTo(expected.left, 0.01))
    .having((r) => r.top, 'top', closeTo(expected.top, 0.01))
    .having((r) => r.right, 'right', closeTo(expected.right, 0.01))
    .having((r) => r.bottom, 'bottom', closeTo(expected.bottom, 0.01));
