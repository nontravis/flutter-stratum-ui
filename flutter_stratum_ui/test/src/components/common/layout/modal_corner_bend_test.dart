import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_test/flutter_test.dart';

const _own = BorderRadius.all(Radius.circular(8));

/// A part that records the corners it took each time it painted, behind a
/// repaint boundary, so a scroll alone never paints it again.
class _Part extends StatelessWidget {
  const new({required this.painted, this.child});

  final List<BorderRadius> painted;
  final Widget? child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: BentRadius(
      scope: ModalShapeScope.maybeOf(context)!,
      child: _Painter(painted: painted, child: child),
    ),
  );
}

class _Painter extends SingleChildRenderObjectWidget {
  const new({required this.painted, super.child});

  final List<BorderRadius> painted;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPainter(painted);
}

class _RenderPainter extends RenderProxyBox {
  new(this.painted);

  final List<BorderRadius> painted;

  @override
  void paint(PaintingContext context, Offset offset) {
    painted.add(BentRadius.of(this)!.resolve(_own));
    super.paint(context, offset);
  }
}

void main() {
  const surface = Size(400, 600);
  final shape = ModalShape(corners: BorderRadius.circular(54), size: surface);
  final own = BorderRadius.circular(8);

  test('a layout flush to the side is capped at half its shorter side', () {
    final bent = bendCorners(
      own: own,
      part: const Rect.fromLTWH(0, 20, 200, 40),
      shape: shape,
    );

    expect(bent.topLeft, const Radius.circular(20));
    expect(bent.topRight, own.topRight);
    expect(bent.bottomLeft, own.bottomLeft);
    expect(bent.bottomRight, own.bottomRight);
  });

  test(
    'a layout inside a floating sheet corner takes R - d on that corner only',
    () {
      final sheet = ModalShape(
        corners: BorderRadius.circular(40),
        size: const Size(300, 500),
      );

      final bent = bendCorners(
        own: own,
        part: const Rect.fromLTWH(10, 5, 200, 100),
        shape: sheet,
      );

      expect(bent.topLeft, const Radius.circular(30));
      expect(bent.topRight, own.topRight);
      expect(bent.bottomLeft, own.bottomLeft);
      expect(bent.bottomRight, own.bottomRight);
    },
  );

  test('a corner whose R - d is at or below its own radius keeps it', () {
    final large = BorderRadius.circular(30);

    final bent = bendCorners(
      own: large,
      part: const Rect.fromLTWH(24, 0, 200, 80),
      shape: shape,
    );

    expect(bent, same(large));
  });

  test(
    'a layout touching no modal corner returns its own radius identical',
    () {
      final bent = bendCorners(
        own: own,
        part: const Rect.fromLTWH(100, 200, 200, 100),
        shape: shape,
      );

      expect(bent, same(own));
    },
  );

  test('a layout in a bottom-right corner bends that corner', () {
    final bent = bendCorners(
      own: own,
      part: const Rect.fromLTWH(200, 520, 200, 80),
      shape: shape,
    );

    expect(bent.bottomRight, const Radius.circular(40));
    expect(bent.topLeft, own.topLeft);
  });

  test('a layout in a bottom-left corner bends that corner', () {
    final bent = bendCorners(
      own: own,
      part: const Rect.fromLTWH(10, 510, 200, 70),
      shape: shape,
    );

    expect(bent.bottomLeft, const Radius.circular(34));
    expect(bent.topLeft, own.topLeft);
    expect(bent.bottomRight, own.bottomRight);
  });

  test('corners resolved for right-to-left bend the corner they name', () {
    const rtl = ModalShape(
      corners: BorderRadius.only(
        topLeft: Radius.circular(10),
        topRight: Radius.circular(54),
        bottomLeft: Radius.circular(10),
        bottomRight: Radius.circular(54),
      ),
      size: surface,
    );

    final bent = bendCorners(
      own: own,
      part: const Rect.fromLTWH(200, 14, 200, 100),
      shape: rtl,
    );

    expect(bent.topRight, const Radius.circular(40));
    expect(bent.topLeft, own.topLeft);
  });

  test('each resolved corner stays inside the modal curve bar the cap', () {
    const modalRadius = 54.0;
    const ownRadius = 8.0;
    const partSize = Size(300, 200);
    for (var dx = 0.0; dx <= 70; dx += 5) {
      for (var dy = 0.0; dy <= 70; dy += 5) {
        final part = Offset(dx, dy) & partSize;
        final bent = bendCorners(
          own: BorderRadius.circular(ownRadius),
          part: part,
          shape: shape,
        );
        final radius = bent.topLeft.x;
        final capped = radius >= math.min(part.width, part.height) / 2;
        final arcCentre = Offset(dx + radius, dy + radius);
        final distance =
            (arcCentre - const Offset(modalRadius, modalRadius)).distance;
        final inside = distance + radius <= modalRadius + 1e-9;
        final ownWins = radius == ownRadius;
        expect(
          inside || ownWins || capped,
          isTrue,
          reason: 'dx=$dx dy=$dy radius=$radius',
        );
      }
    }
  });

  test('an elliptical modal corner bends by its larger radius', () {
    const elliptical = ModalShape(
      corners: BorderRadius.only(
        topLeft: Radius.elliptical(20, 40),
        topRight: Radius.elliptical(40, 20),
      ),
      size: surface,
    );

    final bent = bendCorners(
      own: own,
      part: const Rect.fromLTWH(10, 10, 380, 200),
      shape: elliptical,
    );

    expect(bent.topLeft, const Radius.circular(30));
    expect(bent.topRight, const Radius.circular(30));
  });

  test('bentRRect applies the bent corners to a rounded rectangle', () {
    final rrect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 20, 200, 40),
      const Radius.circular(8),
    );

    final bent = bentRRect(rrect, rrect.outerRect, shape);

    expect(bent.tlRadius, const Radius.circular(20));
    expect(bent.trRadius, const Radius.circular(8));
  });

  test('a modal shape compares by corners and size', () {
    final same = ModalShape(corners: BorderRadius.circular(54), size: surface);

    expect(shape, same);
    expect(shape.hashCode, same.hashCode);
    expect(
      shape == const ModalShape(corners: BorderRadius.zero, size: surface),
      isFalse,
    );
  });

  testWidgets('each part scrolled through a modal corner paints the corners '
      'of its place in that frame, whatever part comes before it', (
    tester,
  ) async {
    final corners = BorderRadius.circular(40);
    const viewport = Size(300, 200);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final painted = {
      for (final name in [
        'first',
        'outer',
        'inner',
        'scaled',
        'undone',
        'last',
      ])
        name: <BorderRadius>[],
    };
    Widget part(String name, {Widget? child}) => KeyedSubtree(
      key: ValueKey(name),
      child: _Part(
        painted: painted[name]!,
        child: child ?? const SizedBox(height: 60, width: 300),
      ),
    );
    Widget scaled(double scale, Widget child) => Transform.scale(
      scale: scale,
      alignment: Alignment.topLeft,
      child: child,
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox.fromSize(
            size: viewport,
            child: ModalShapeSurface(
              corners: corners,
              builder: (mark) => mark(
                corners,
                SingleChildScrollView(
                  controller: controller,
                  child: Column(
                    children: [
                      part('first'),
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: part(
                          'outer',
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: part('inner'),
                          ),
                        ),
                      ),
                      scaled(0.5, part('scaled')),
                      scaled(2, scaled(0.5, part('undone'))),
                      part('last'),
                      const SizedBox(height: 200),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final bends = <String>{};
    final end = controller.position.maxScrollExtent;
    for (var offset = 0.0; offset <= end; offset += 5) {
      controller.jumpTo(offset);
      await tester.pump();
      for (final MapEntry(key: name, value: taken) in painted.entries) {
        final expected = name == 'scaled'
            ? _own
            : bendCorners(
                own: _own,
                part: tester.getRect(find.byKey(ValueKey(name))),
                shape: ModalShape(corners: corners, size: viewport),
              );
        expect(taken.last, expected, reason: '$name at $offset');
        if (expected != _own) bends.add(name);
      }
    }
    expect(bends, {'first', 'outer', 'inner', 'undone', 'last'});
  });
}
