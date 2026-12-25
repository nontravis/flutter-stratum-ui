import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const boxKey = Key('box');
  const boxSize = Size(300, 8);
  const moveCount = 10;
  const swipeStep = Offset(0, -10);
  const dragStep = Offset(10, 0);
  // Off center, so the nearest point of the box and its center differ on both
  // axes.
  const besideCenter = Offset(-50, 0);

  late ScrollController scroll;
  late int taps;
  late double dragged;
  late Offset pressed;
  late List<Offset> followed;

  Future<void> pump(WidgetTester tester, {required bool hitOnly}) async {
    scroll = ScrollController();
    addTearDown(scroll.dispose);
    taps = 0;
    dragged = 0;
    followed = [];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: HitOnlyRegion(
          child: ListView(
            controller: scroll,
            children: [
              const SizedBox(height: 200),
              Center(
                child: TapTargetPadding(
                  minSize: const Size(48, 48),
                  hitOnly: hitOnly,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                    onHorizontalDragDown: (details) =>
                        pressed = details.localPosition,
                    onHorizontalDragUpdate: (details) {
                      dragged += details.delta.dx;
                      followed.add(details.localPosition);
                    },
                    child: SizedBox.fromSize(key: boxKey, size: boxSize),
                  ),
                ),
              ),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      ),
    );
  }

  Offset startPoint(WidgetTester tester, double belowCenter) =>
      tester.getCenter(find.byKey(boxKey)) + Offset(0, belowCenter);

  Future<void> move(WidgetTester tester, Offset from, Offset step) async {
    final gesture = await tester.startGesture(from);
    for (var i = 0; i < moveCount; i++) {
      await gesture.moveBy(step);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  for (final (mode, hitOnly) in [('hit-only', true), ('padded', false)]) {
    for (final (area, belowCenter) in [
      ('on the box', 0.0),
      ('in the grown area', 14.0),
    ]) {
      group('$mode, a start $area', () {
        testWidgets('a tap reaches the child', (tester) async {
          await pump(tester, hitOnly: hitOnly);
          await tester.tapAt(startPoint(tester, belowCenter));
          expect(taps, 1);
        });

        testWidgets('a swipe across the child scrolls the page', (
          tester,
        ) async {
          await pump(tester, hitOnly: hitOnly);
          await move(tester, startPoint(tester, belowCenter), swipeStep);
          expect(scroll.offset, greaterThan(0));
          expect(followed, isEmpty);
        });

        testWidgets('a drag along the child moves it', (tester) async {
          await pump(tester, hitOnly: hitOnly);
          await move(tester, startPoint(tester, belowCenter), dragStep);
          expect(dragged, greaterThan(0));
          expect(scroll.offset, 0);
        });

        if (belowCenter == 0) return;

        testWidgets(
          'a drag reports a local position that follows the pointer',
          (tester) async {
            await pump(tester, hitOnly: hitOnly);
            final from = startPoint(tester, belowCenter) + besideCenter;
            await move(tester, from, dragStep);
            expect(
              pressed,
              // The region stops a hair short of the box's far edge.
              hitOnly
                  ? within<Offset>(distance: 0.0011, from: const Offset(100, 8))
                  : const Offset(150, 4),
            );
            expect(followed, hasLength(greaterThan(1)));
            expect(followed[1] - followed[0], dragStep);
          },
        );
      });
    }
  }
}
