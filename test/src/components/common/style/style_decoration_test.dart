import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/style/inner_shadow_split.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/themes/inner_shadow.dart';
import 'package:flutter_test/flutter_test.dart';

const _radius = BorderRadius.all(Radius.circular(16));
const _shadowColor = Color(0x40000000);
const _shadow = [BoxShadow(blurRadius: 4, color: _shadowColor)];
const _innerColor = Color(0x40FF0000);
const _inner = StratumInnerShadow(blurRadius: 4, color: _innerColor);

Widget _box(StyleDecoration decoration) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: DecoratedBox(
        decoration: decoration,
        child: const SizedBox(width: 100, height: 60),
      ),
    ),
  );
}

/// [child] 12 px in from the top-left of a 300 px surface with 40 px
/// corners, which publishes its shape the way a modal layout does.
Widget _inModalSurface(Widget child) {
  const corners = BorderRadius.all(Radius.circular(40));
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: ModalShapeSurface(
        corners: corners,
        builder: (mark) => AnimatedStyledBox(
          style: const WidgetStyle(
            width: 300,
            height: 300,
            padding: EdgeInsets.all(12),
            alignment: Alignment.topLeft,
            borderRadius: corners,
          ),
          boxBuilder: (style, box) => mark(style.borderRadius, box),
          child: child,
        ),
      ),
    ),
  );
}

/// A subtype with no fields of its own, for the `runtimeType` check.
class _TintedDecoration extends StyleDecoration {
  const new({super.color});
}

void main() {
  group('StyleDecoration value semantics', () {
    test('equal fields give equal decorations and hash codes', () {
      const a = StyleDecoration(color: Color(0xFF112233), dropShadow: _shadow);
      // A separate instance and list with equal contents.
      // ignore: prefer_const_constructors
      final b = StyleDecoration(
        color: const Color(0xFF112233),
        // The spread builds a new list on purpose.
        // ignore: prefer_const_literals_to_create_immutables
        dropShadow: [..._shadow],
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('a subtype with equal fields is not equal', () {
      const plain = StyleDecoration(color: Color(0xFF112233));
      const tinted = _TintedDecoration(color: Color(0xFF112233));

      expect(plain == tinted, isFalse);
      expect(tinted == plain, isFalse);
    });

    test('hitTest is false in a rounded corner', () {
      const decoration = StyleDecoration(borderRadius: _radius);
      const size = Size(100, 60);

      expect(decoration.hitTest(size, const Offset(1, 1)), isFalse);
      expect(decoration.hitTest(size, const Offset(50, 30)), isTrue);
    });

    test('isComplex is true only with shadows', () {
      expect(
        const StyleDecoration(color: Color(0xFF000000)).isComplex,
        isFalse,
      );
      expect(const StyleDecoration(dropShadow: _shadow).isComplex, isTrue);
      expect(const StyleDecoration(innerShadow: _shadow).isComplex, isTrue);
    });

    test('isOpaque needs a fill with no transparency', () {
      const opaqueGradient = LinearGradient(
        colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
      );
      const fadingGradient = LinearGradient(
        colors: [Color(0xFF000000), Color(0x00FFFFFF)],
      );

      expect(const StyleDecoration().isOpaque, isFalse);
      expect(const StyleDecoration(color: Color(0xFF000000)).isOpaque, isTrue);
      expect(const StyleDecoration(color: Color(0x80000000)).isOpaque, isFalse);
      expect(const StyleDecoration(gradient: opaqueGradient).isOpaque, isTrue);
      expect(const StyleDecoration(gradient: fadingGradient).isOpaque, isFalse);
      expect(
        const StyleDecoration(
          image: DecorationImage(image: AssetImage('a.png')),
        ).isOpaque,
        isFalse,
      );
    });

    test('debugFillProperties lists the six fields', () {
      const decoration = StyleDecoration(
        color: Color(0xFF112233),
        gradient: LinearGradient(
          colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
        ),
        image: DecorationImage(image: AssetImage('a.png')),
        borderRadius: _radius,
        dropShadow: _shadow,
        innerShadow: _shadow,
      );
      final builder = DiagnosticPropertiesBuilder();
      decoration.debugFillProperties(builder);

      expect(builder.properties.map((property) => property.name), [
        'color',
        'gradient',
        'image',
        'borderRadius',
        'dropShadow',
        'innerShadow',
      ]);
    });

    test('debugFillProperties hides the unset fields', () {
      final builder = DiagnosticPropertiesBuilder();
      const StyleDecoration(color: Color(0xFF112233))
          .debugFillProperties(builder);

      expect(
        builder.properties
            .where((property) => !property.isFiltered(DiagnosticLevel.info))
            .map((property) => property.name),
        ['color'],
      );
    });
  });

  group('StyleDecoration in Container', () {
    testWidgets('clips to the rounded shape when Container asks for a clip', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: Container(
              decoration: const StyleDecoration(
                color: Color(0xFFFFFFFF),
                borderRadius: _radius,
              ),
              clipBehavior: Clip.antiAlias,
              child: const SizedBox(width: 100, height: 60),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(ClipPath), paints..clipPath());
    });
  });

  group('WidgetStyle shadow lerp with an inner-marked layer', () {
    test('lerping toward an inner shadow keeps it inside the box on every '
        'frame', () {
      const from = WidgetStyle();
      const to = WidgetStyle(dropShadow: [_inner]);

      for (final t in [0.25, 0.5, 1.0]) {
        final shadow = WidgetStyle.lerp(from, to, t)!.dropShadow!.single;

        expect(shadow, isA<StratumInnerShadow>(), reason: 't = $t');
      }
      final overshoot = WidgetStyle.lerp(to, from, 1.5)!.dropShadow!.single;
      expect(overshoot, isA<StratumInnerShadow>());
      expect(overshoot.blurRadius, greaterThanOrEqualTo(0));
    });
  });

  group('StyleDecoration painting', () {
    testWidgets('paints the shadow, then the fill, with no clip '
        'when opaque', (tester) async {
      await tester.pumpWidget(
        _box(
          const StyleDecoration(
            color: Color(0xFFFFFFFF),
            borderRadius: _radius,
            dropShadow: _shadow,
          ),
        ),
      );

      final box = find.byType(DecoratedBox);
      expect(
        box,
        paints
          ..rrect(color: _shadowColor)
          ..rrect(color: const Color(0xFFFFFFFF)),
      );
      expect(box, paintsExactlyCountTimes(#clipPath, 0));
    });

    testWidgets(
      'clips the shadow to the outside when the fill is translucent',
      (tester) async {
        await tester.pumpWidget(
          _box(
            const StyleDecoration(
              color: Color(0x80FFFFFF),
              borderRadius: _radius,
              dropShadow: _shadow,
            ),
          ),
        );

        expect(
          find.byType(DecoratedBox),
          paints
            ..save()
            ..clipPath()
            ..rrect(color: _shadowColor)
            ..restore()
            ..rrect(color: const Color(0x80FFFFFF)),
        );
      },
    );

    testWidgets('paints inset shadows inside the box, above the '
        'fill', (tester) async {
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(
          _box(
            const StyleDecoration(
              color: Color(0xFFFFFFFF),
              borderRadius: _radius,
              innerShadow: _shadow,
            ),
          ),
        );

        expect(
          find.byType(DecoratedBox),
          paints
            ..rrect(color: const Color(0xFFFFFFFF))
            ..save()
            ..clipRRect()
            ..path(color: _shadowColor, hasMaskFilter: true)
            ..restore(),
        );
      } finally {
        debugDisableShadows = true;
      }
    });

    testWidgets('an inner-marked layer passed as a drop shadow paints inside '
        'the box', (tester) async {
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(
          _box(
            const StyleDecoration(
              color: Color(0xFFFFFFFF),
              borderRadius: _radius,
              dropShadow: [_inner],
            ),
          ),
        );

        final box = find.byType(DecoratedBox);
        expect(box, paintsExactlyCountTimes(#drawRRect, 1));
        expect(
          box,
          paints
            ..rrect(color: const Color(0xFFFFFFFF))
            ..save()
            ..clipRRect()
            ..path(color: _innerColor, hasMaskFilter: true)
            ..restore(),
        );
      } finally {
        debugDisableShadows = true;
      }
    });

    testWidgets('a plain layer in a mixed level still paints outside the '
        'box', (tester) async {
      await tester.pumpWidget(
        _box(
          const StyleDecoration(
            color: Color(0xFFFFFFFF),
            borderRadius: _radius,
            dropShadow: [
              BoxShadow(blurRadius: 4, color: _shadowColor),
              _inner,
            ],
          ),
        ),
      );

      final box = find.byType(DecoratedBox);
      expect(box, paintsExactlyCountTimes(#drawRRect, 2));
      expect(
        box,
        paints
          ..rrect(color: _shadowColor)
          ..rrect(color: const Color(0xFFFFFFFF)),
      );
    });

    test('a level with no inner layer is split without a copy', () {
      const level = [BoxShadow(blurRadius: 4)];

      expect(identical(outsideLayers(level), level), isTrue);
      expect(insideLayers(level), isEmpty);
      expect(outsideLayers([...level, _inner]), level);
      expect(insideLayers([...level, _inner]), [_inner]);
    });

    testWidgets('a gradient fill with an inner shadow paints the '
        'shadow inside the box edge, on top of the gradient', (tester) async {
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(
          _box(
            const StyleDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFF000000)],
              ),
              borderRadius: _radius,
              innerShadow: _shadow,
            ),
          ),
        );

        expect(
          find.byType(DecoratedBox),
          paints
            ..something(
              (method, arguments) =>
                  method == #drawRRect &&
                  (arguments[1] as Paint).shader != null,
            )
            ..save()
            ..clipRRect()
            ..path(color: _shadowColor, hasMaskFilter: true)
            ..restore(),
        );
      } finally {
        debugDisableShadows = true;
      }
    });

    testWidgets('paints an offset zero-blur inset shadow without error', (
      tester,
    ) async {
      await tester.pumpWidget(
        _box(
          const StyleDecoration(
            color: Color(0xFFFFFFFF),
            innerShadow: [BoxShadow(color: _shadowColor, offset: Offset(0, 2))],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.byType(DecoratedBox),
        paints
          ..clipRRect()
          ..path(color: _shadowColor, hasMaskFilter: false),
      );
    });

    testWidgets('an inner shadow honors its blurStyle', (tester) async {
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(
          _box(
            const StyleDecoration(
              color: Color(0xFFFFFFFF),
              innerShadow: [
                BoxShadow(
                  color: _shadowColor,
                  blurRadius: 4,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
          ),
        );

        expect(
          find.byType(DecoratedBox),
          paints
            ..clipRRect()
            ..something((method, arguments) {
              if (method != #drawPath) return false;
              final filter = (arguments[1] as Paint).maskFilter;
              return '$filter'.contains('BlurStyle.outer');
            }),
        );
      } finally {
        debugDisableShadows = true;
      }
    });

    testWidgets('an inner shadow drops its blur under '
        'debugDisableShadows', (tester) async {
      expect(debugDisableShadows, isTrue);
      await tester.pumpWidget(
        _box(
          const StyleDecoration(
            color: Color(0xFFFFFFFF),
            borderRadius: _radius,
            innerShadow: _shadow,
          ),
        ),
      );

      expect(
        find.byType(DecoratedBox),
        paints
          ..clipRRect()
          ..path(color: _shadowColor, hasMaskFilter: false),
      );
    });
  });

  testWidgets('in a modal corner the drop and inner shadows take the bent '
      'radius while the hit test keeps the own radius', (tester) async {
    const box = Key('box');
    await tester.pumpWidget(
      _inModalSurface(
        const AnimatedStyledBox(
          key: box,
          style: WidgetStyle(
            width: 100,
            height: 64,
            borderRadius: BorderRadius.all(Radius.circular(8)),
            backgroundColor: Color(0x80FFFFFF),
            dropShadow: _shadow,
            innerShadow: [_inner],
          ),
        ),
      ),
    );
    final decorated = find.descendant(
      of: find.byKey(box),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox && widget.decoration is StyleDecoration,
      ),
    );
    final render = tester.renderObject<RenderDecoratedBox>(decorated);
    final bent = RRect.fromRectAndCorners(
      Offset.zero & render.size,
      topLeft: const Radius.circular(28),
      topRight: const Radius.circular(8),
      bottomLeft: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    );
    final rrects = <RRect>[];
    expect(
      render,
      paints..everything((method, arguments) {
        if (method == #drawRRect || method == #clipRRect) {
          rrects.add(arguments[0] as RRect);
        }
        return true;
      }),
    );

    // The drop shadow, the fill, and the inner shadow's clip.
    expect(rrects, [bent, bent, bent]);
    // Inside the own 8 px corner, outside the bent 28 px one.
    expect(
      render.hitTest(BoxHitTestResult(), position: const Offset(3, 3)),
      isTrue,
    );
    expect(
      render.hitTest(BoxHitTestResult(), position: const Offset(0.5, 0.5)),
      isFalse,
    );
  });
}
