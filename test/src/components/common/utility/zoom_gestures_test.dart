import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/zoom_gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// A listener over a tap handler, so every tap on it is free at once.
Future<List<Offset>> _pumpListener(
  WidgetTester tester, {
  Set<PointerDeviceKind>? kinds,
}) async {
  final doubleTaps = <Offset>[];
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: GestureDetector(
        onTap: () {},
        child: kinds == null
            ? DoubleTapListener(
                onDoubleTap: doubleTaps.add,
                child: const SizedBox.expand(),
              )
            : DoubleTapListener(
                kinds: kinds,
                onDoubleTap: doubleTaps.add,
                child: const SizedBox.expand(),
              ),
      ),
    ),
  );
  return doubleTaps;
}

Future<void> _doubleClick(WidgetTester tester, PointerDeviceKind kind) async {
  final at = tester.getCenter(find.byType(DoubleTapListener));
  await tester.tapAt(at, kind: kind);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tapAt(at, kind: kind);
  await tester.pump();
}

void main() {
  group('the double-tap listener pointer kinds', () {
    testWidgets('the default leaves a mouse double click to the app', (
      tester,
    ) async {
      final doubleTaps = await _pumpListener(tester);

      await _doubleClick(tester, PointerDeviceKind.mouse);

      expect(doubleTaps, isEmpty);
    });

    testWidgets('the default reads a touch double tap', (tester) async {
      final doubleTaps = await _pumpListener(tester);

      await _doubleClick(tester, PointerDeviceKind.touch);

      expect(doubleTaps, hasLength(1));
    });

    testWidgets('a set holding mouse reads a mouse double click', (
      tester,
    ) async {
      final doubleTaps = await _pumpListener(
        tester,
        kinds: {PointerDeviceKind.mouse},
      );

      await _doubleClick(tester, PointerDeviceKind.mouse);

      expect(doubleTaps, hasLength(1));
    });
  });

  group('the double-tap listener reads only a tap pair', () {
    testWidgets('a second tap farther than the double-tap slop reads none', (
      tester,
    ) async {
      final doubleTaps = await _pumpListener(tester);
      final at = tester.getCenter(find.byType(DoubleTapListener));

      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(at + const Offset(kDoubleTapSlop + 1, 0));
      await tester.pump();

      expect(doubleTaps, isEmpty);
    });

    testWidgets('a second tap after the double-tap timeout reads none', (
      tester,
    ) async {
      final doubleTaps = await _pumpListener(tester);
      final at = tester.getCenter(find.byType(DoubleTapListener));

      await tester.tapAt(at);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
      await tester.tapAt(at);
      await tester.pump();

      expect(doubleTaps, isEmpty);
    });

    testWidgets('the window runs from the first press, so a long first press '
        'leaves less of it', (tester) async {
      final doubleTaps = await _pumpListener(tester);
      final at = tester.getCenter(find.byType(DoubleTapListener));

      final first = await tester.startGesture(at);
      await tester.pump(const Duration(milliseconds: 150));
      await first.up();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tapAt(at);
      await tester.pump();

      expect(doubleTaps, isEmpty);
    });

    testWidgets('a second tap inside the window of a long first press reads '
        'a double tap', (tester) async {
      final doubleTaps = await _pumpListener(tester);
      final at = tester.getCenter(find.byType(DoubleTapListener));

      final first = await tester.startGesture(at);
      await tester.pump(const Duration(milliseconds: 100));
      await first.up();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(at);
      await tester.pump();

      expect(doubleTaps, hasLength(1));
    });

    testWidgets('a second pointer down during a tap cancels the pair', (
      tester,
    ) async {
      final doubleTaps = await _pumpListener(tester);
      final at = tester.getCenter(find.byType(DoubleTapListener));

      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 100));
      final second = await tester.startGesture(at);
      final other = await tester.startGesture(at + const Offset(40, 0));
      await second.up();
      await other.up();
      await tester.pump();

      expect(doubleTaps, isEmpty);
    });

    testWidgets('a cancelled second tap reads none, and the next pair reads', (
      tester,
    ) async {
      final doubleTaps = await _pumpListener(tester);
      final at = tester.getCenter(find.byType(DoubleTapListener));

      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 100));
      final second = await tester.startGesture(at);
      await second.cancel();
      await tester.pump();
      expect(doubleTaps, isEmpty);

      await tester.pump(kDoubleTapTimeout);
      await _doubleClick(tester, PointerDeviceKind.touch);

      expect(doubleTaps, hasLength(1));
    });

    testWidgets('a second tap that moves past the touch slop is a drag', (
      tester,
    ) async {
      final doubleTaps = await _pumpListener(tester);
      final at = tester.getCenter(find.byType(DoubleTapListener));

      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 100));
      final second = await tester.startGesture(at);
      await second.moveBy(const Offset(kTouchSlop + 1, 0));
      await second.up();
      await tester.pump();

      expect(doubleTaps, isEmpty);
    });
  });
}
