import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

// Build Gate rows keyboard and focus, target size, and pointer and drag n/a: a
// decorator whose state the owning component supplies.
// Build Gate row text scale n/a: no text; the caret's size comes from size or
// customSize.

/// The one widget that paints a caret glyph; foreground, so a
/// `customStyle` background never hides it.
final Finder _glyph = find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.foregroundPainter is CaretPainter,
);

CaretPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(_glyph).foregroundPainter! as CaretPainter;

/// Expects the glyph to move its center to ([x], [y]) before it turns, and
/// to turn to [turn] radians, whichever way round it got there.
void _expectOffsetThenTurn(
  WidgetTester tester, {
  required double x,
  required double y,
  required double turn,
}) {
  final angle = _painter(tester).angle;
  expect(angle % (2 * math.pi), closeTo(turn, 1e-9));
  expect(
    _glyph,
    paints
      ..translate(x: x, y: y)
      ..rotate(angle: angle),
  );
}

/// The style, color, and angle the glyph paints with.
List<Object> _look(WidgetTester tester) {
  final painter = _painter(tester);
  return [painter.style, painter.color, painter.angle];
}

/// The path and the paint of the glyph's one `drawPath` call.
({Path path, Paint paint}) _drawn() {
  late Path path;
  late Paint paint;
  expect(
    _glyph,
    paints..something((method, arguments) {
      if (method != #drawPath) return false;
      path = arguments[0] as Path;
      paint = arguments[1] as Paint;
      return true;
    }),
  );
  return (path: path, paint: paint);
}

/// The style of the caret's own box, which `customStyle` reaches.
WidgetStyle _box(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find
          .descendant(
            of: find.byType(StratumCaret),
            matching: find.byType(ContainerLayout),
          )
          .first,
    )
    .style!;

/// [caret] on the package default theme, in [mode].
Widget _defaultThemeHost(Widget caret, {ThemeMode mode = ThemeMode.light}) =>
    StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: mode,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: caret),
      ),
    );

const _custom = Color(0xFF123456);

/// A caret pointing [direction] under [textDirection] on [theme], else on
/// [fakeTheme], whose fast level is the package default 100 ms on
/// easeInOutSine.
Widget _turning(
  StratumCaretDirection direction, {
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
  Color? customColor,
}) => themedHost(
  StratumCaret(direction: direction, customColor: customColor),
  theme: theme,
  textDirection: textDirection,
);

double _angle(WidgetTester tester) => _painter(tester).angle;

/// [fakeTheme] with its fast level replaced by [fast].
StratumThemeData _fastLevel(AnimationStyle fast) {
  final motion = fakeTheme.animation;
  return fakeTheme.copyWith(
    animation: StratumAnimation(
      micro: motion.micro,
      veryFast: motion.veryFast,
      fast: fast,
      normal: motion.normal,
      slow: motion.slow,
      verySlow: motion.verySlow,
      macro: motion.macro,
      appear: motion.appear,
      defaultLevel: motion.defaultLevel,
      transition: motion.transition,
    ),
  );
}

void main() {
  group('StratumCaret glyph', () {
    testWidgets('with no values set it draws a '
        '16 px caret pointing down as a 1.5 px round chevron', (tester) async {
      await tester.pumpWidget(themedHost(const StratumCaret()));

      expect(tester.getSize(find.byType(StratumCaret)), const Size(16, 16));
      expect(_painter(tester).angle, 0);
      expect(_painter(tester).style, StratumCaretGlyph.regular);
      final (:path, :paint) = _drawn();
      expect(paint.style, PaintingStyle.stroke);
      expect(paint.strokeWidth, 1.5);
      expect(paint.strokeCap, StrokeCap.round);
      expect(paint.strokeJoin, StrokeJoin.round);
      expect(paint.color, isSameColorAs(fakeTheme.color.icon.defaults.primary));
      expect(
        path.getBounds(),
        rectMoreOrLessEquals(const Rect.fromLTRB(-5, -2.5, 5, 2.5)),
      );
      // Round caps and joins reach half the line past the centerline:
      // the Figma REGULAR outline box.
      expect(
        path.getBounds().inflate(paint.strokeWidth / 2).size,
        const Size(11.5, 6.5),
      );
    });

    testWidgets(
      'a 12 px box draws the small chevron of the design: 7 by 3.5 along '
      'the centerline, 1 px wide, flat-capped, centered',
      (tester) async {
        await tester.pumpWidget(themedHost(const StratumCaret(customSize: 12)));

        final (:path, :paint) = _drawn();
        expect(paint.strokeWidth, 1);
        expect(paint.strokeCap, StrokeCap.butt);
        expect(
          path.getBounds(),
          rectMoreOrLessEquals(const Rect.fromLTRB(-3.5, -1.75, 3.5, 1.75)),
        );
        _expectOffsetThenTurn(tester, x: 6, y: 6, turn: 0);
      },
    );

    for (final side in [9.0, 11.5]) {
      testWidgets('a $side px box draws the small chevron of the design, '
          'scaled to the box', (tester) async {
        await tester.pumpWidget(themedHost(StratumCaret(customSize: side)));

        final (:path, :paint) = _drawn();
        expect(paint.strokeWidth, 1);
        expect(paint.strokeCap, StrokeCap.butt);
        expect(path.getBounds().width, closeTo(7 * side / 12, 0.001));
      });
    }

    testWidgets('a 14 px box keeps the scaled 16 px chevron look', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(const StratumCaret(customSize: 14)));
      final (:path, :paint) = _drawn();

      expect(paint.strokeWidth, 1.5);
      expect(paint.strokeCap, StrokeCap.round);
      expect(path.getBounds().width, closeTo(8.75, 0.001));
    });

    testWidgets('light draws the round chevron '
        '1.0 px wide, 11 x 6 in the 16 px box', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCaret(style: StratumCaretGlyph.light)),
      );

      final (:path, :paint) = _drawn();
      expect(paint.style, PaintingStyle.stroke);
      expect(paint.strokeWidth, 1.0);
      expect(paint.strokeCap, StrokeCap.round);
      expect(paint.strokeJoin, StrokeJoin.round);
      expect(
        path.getBounds().inflate(paint.strokeWidth / 2).size,
        const Size(11, 6),
      );
    });

    testWidgets('fill draws a solid triangle 11 x 6 '
        'with no line', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCaret(style: StratumCaretGlyph.fill)),
      );

      final (:path, :paint) = _drawn();
      expect(paint.style, PaintingStyle.fill);
      expect(
        path.getBounds(),
        rectMoreOrLessEquals(const Rect.fromLTRB(-5.5, -3, 5.5, 3)),
      );
    });

    testWidgets('a fill caret rounds its corners as the design draws '
        'them', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCaret(style: StratumCaretGlyph.fill)),
      );

      final (:path, paint: _) = _drawn();
      // The three sharp corners of the triangle are cut off.
      expect(path.contains(const Offset(-5.4, -2.9)), isFalse);
      expect(path.contains(const Offset(5.4, -2.9)), isFalse);
      expect(path.contains(const Offset(0, 3.1)), isFalse);
      // A point just inside each rounded corner is still filled.
      expect(path.contains(const Offset(-5.2, -2.7)), isTrue);
      expect(path.contains(const Offset(5.2, -2.7)), isTrue);
      expect(path.contains(const Offset(0, 2.7)), isTrue);
      // The straight top edge and the bottom of the apex hold the box.
      expect(path.contains(const Offset(0, -2.9)), isTrue);
      expect(path.contains(const Offset(0, 2.95)), isTrue);
      expect(path.contains(const Offset(0, 3.05)), isFalse);
    });

    for (final unit in [1.0, 2.0]) {
      test('fill rounds each corner of its triangle at unit $unit', () {
        final path = CaretPainter.fillPath(unit);

        expect(
          path.getBounds(),
          rectMoreOrLessEquals(
            Rect.fromLTRB(-5.5 * unit, -3 * unit, 5.5 * unit, 3 * unit),
            epsilon: 0.01,
          ),
        );
        expect(path.contains(Offset(-5.45 * unit, -2.97 * unit)), isFalse);
        expect(path.contains(Offset.zero), isTrue);
      });
    }

    for (final style in StratumCaretGlyph.values) {
      testWidgets('up points the ${style.name} glyph up', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumCaret(style: style, direction: StratumCaretDirection.up),
          ),
        );

        expect(_painter(tester).angle, math.pi);
        expect(
          _glyph,
          paints
            ..translate(x: 8, y: 8.5)
            ..rotate(angle: math.pi),
        );
      });
    }
  });

  group('StratumCaret glyph offset', () {
    for (final style in StratumCaretGlyph.values) {
      for (final direction in [
        StratumCaretDirection.down,
        StratumCaretDirection.up,
      ]) {
        testWidgets("down and up glyphs sit 0.5 px below their square's "
            'center in a 16 px box: ${style.name} ${direction.name}', (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(StratumCaret(style: style, direction: direction)),
          );

          expect(_glyph, paints..translate(x: 8, y: 8.5));
        });
      }
    }

    testWidgets("start and end glyphs sit 0.5 px right of their square's "
        'center', (tester) async {
      for (final (direction, turn) in [
        (StratumCaretDirection.start, math.pi / 2),
        (StratumCaretDirection.end, 3 * math.pi / 2),
      ]) {
        await tester.pumpWidget(themedHost(StratumCaret(direction: direction)));
        await tester.pumpAndSettle();

        _expectOffsetThenTurn(tester, x: 8.5, y: 8, turn: turn);
      }
    });

    testWidgets('under right-to-left text the start glyph sits 0.5 px right of '
        "its square's center", (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumCaret(direction: StratumCaretDirection.start),
          textDirection: TextDirection.rtl,
        ),
      );

      _expectOffsetThenTurn(tester, x: 8.5, y: 8, turn: 3 * math.pi / 2);
    });

    testWidgets('the offset stays 0.5 px at a side past 16', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCaret(size: WidgetSize.large)),
      );
      expect(_glyph, paints..translate(x: 10, y: 10.5));

      await tester.pumpWidget(
        themedHost(
          const StratumCaret(
            size: WidgetSize.large,
            direction: StratumCaretDirection.end,
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectOffsetThenTurn(tester, x: 10.5, y: 10, turn: 3 * math.pi / 2);
    });
  });

  group('StratumCaret size', () {
    const sides = {
      WidgetSize.extraTiny: 8.0,
      WidgetSize.tiny: 10.0,
      WidgetSize.small: 14.0,
      WidgetSize.medium: 16.0,
      WidgetSize.large: 20.0,
      WidgetSize.huge: 24.0,
      WidgetSize.extraHuge: 32.0,
    };
    for (final MapEntry(key: size, value: side) in sides.entries) {
      testWidgets('${size.name} draws its own side, $side px, and a glyph '
          'no bigger than the 16 px one', (tester) async {
        await tester.pumpWidget(themedHost(StratumCaret(size: size)));

        expect(StratumCaretMetrics.of(size).side, side);
        expect(tester.getSize(find.byType(StratumCaret)), Size.square(side));
        final (:path, paint: _) = _drawn();
        // A box of 12 px or less takes the design's small chevron, 7 x 3.5.
        final unit = side <= 12 ? 3.5 * side / 12 : math.min(side, 16) / 16 * 5;
        expect(
          path.getBounds(),
          rectMoreOrLessEquals(
            Rect.fromLTRB(-unit, -unit / 2, unit, unit / 2),
            epsilon: 1e-5,
          ),
        );
      });
    }

    testWidgets('metrics replaces the side for that caret alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumCaret(
                size: WidgetSize.large,
                metrics: StratumCaretMetrics.of(WidgetSize.large)
                    .copyWith(side: 12),
              ),
              const StratumCaret(size: WidgetSize.large),
            ],
          ),
        ),
      );

      final carets = find.byType(StratumCaret);
      expect(tester.getSize(carets.at(0)), const Size.square(12));
      expect(tester.getSize(carets.at(1)), const Size.square(20));
    });

    testWidgets('a custom size still wins over metrics', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumCaret(
            size: WidgetSize.small,
            customSize: 40,
            metrics: StratumCaretMetrics.of(WidgetSize.small)
                .copyWith(side: 12),
          ),
        ),
      );

      expect(tester.getSize(find.byType(StratumCaret)), const Size.square(40));
    });

    testWidgets("no size takes the theme's default widget "
        'size', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumCaret(),
          theme: fakeTheme.copyWith(
            defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.large),
          ),
        ),
      );

      expect(tester.getSize(find.byType(StratumCaret)), const Size(20, 20));
    });

    testWidgets('customSize wins over size', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCaret(size: WidgetSize.small, customSize: 40)),
      );

      expect(tester.getSize(find.byType(StratumCaret)), const Size(40, 40));
      final (:path, paint: _) = _drawn();
      expect(
        path.getBounds(),
        rectMoreOrLessEquals(const Rect.fromLTRB(-5, -2.5, 5, 2.5)),
      );
    });

    testWidgets('customSize of -1 fails the assertion', (tester) async {
      expect(() => StratumCaret(customSize: -1), throwsAssertionError);
    });

    testWidgets('customSize of NaN fails the assertion', (tester) async {
      expect(() => StratumCaret(customSize: double.nan), throwsAssertionError);
    });

    testWidgets('customSize of infinity fails the assertion', (tester) async {
      expect(
        () => StratumCaret(customSize: double.infinity),
        throwsAssertionError,
      );
    });

    testWidgets('customSize of 0 fails the assertion', (tester) async {
      expect(() => StratumCaret(customSize: 0), throwsAssertionError);
    });

    testWidgets('a regular caret at the large size measures '
        '20 px, keeps its 1.5 px line, and draws the 16 px glyph', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const StratumCaret(size: WidgetSize.large)),
      );

      final (:path, :paint) = _drawn();
      expect(tester.getSize(find.byType(StratumCaret)), const Size(20, 20));
      expect(paint.strokeWidth, 1.5);
      expect(
        path.getBounds(),
        rectMoreOrLessEquals(const Rect.fromLTRB(-5, -2.5, 5, 2.5)),
      );
    });

    testWidgets('in a 100 x 100 space the glyph '
        'keeps its 16 px and its square sits centered', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(width: 100, height: 100, child: StratumCaret()),
        ),
      );

      expect(tester.getSize(_glyph), const Size(16, 16));
      expect(_glyph, paints..translate(x: 8, y: 8.5));
      final (:path, paint: _) = _drawn();
      expect(
        path.getBounds(),
        rectMoreOrLessEquals(const Rect.fromLTRB(-5, -2.5, 5, 2.5)),
      );
    });

    testWidgets('a 5 x 5 parent tighter than the 16 px box scales the glyph '
        'to fit it', (tester) async {
      await tester.pumpWidget(
        themedHost(const SizedBox(width: 5, height: 5, child: StratumCaret())),
      );

      expect(tester.getSize(find.byType(StratumCaret)), const Size(5, 5));
      expect(_glyph, paints..translate(x: 2.5, y: 2.5 + 5 / 32));
      final (:path, paint: _) = _drawn();
      expect(
        path.getBounds(),
        rectMoreOrLessEquals(
          const Rect.fromLTRB(
            -5 / 16 * 5,
            -2.5 / 16 * 5,
            5 / 16 * 5,
            2.5 / 16 * 5,
          ),
        ),
      );
    });

    testWidgets('an IntrinsicWidth ancestor lays the caret out at 16 px '
        'with no exception', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const IntrinsicWidth(
            child: RowLayout(
              mainAxisSize: MainAxisSize.min,
              children: [Text('x'), StratumCaret()],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumCaret)), const Size(16, 16));
    });

    testWidgets('a fill caret at the large size keeps its '
        '11 x 6 triangle in the 20 px box', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumCaret(
            style: StratumCaretGlyph.fill,
            size: WidgetSize.large,
          ),
        ),
      );

      final (:path, :paint) = _drawn();
      expect(paint.style, PaintingStyle.fill);
      expect(
        path.getBounds(),
        rectMoreOrLessEquals(const Rect.fromLTRB(-5.5, -3, 5.5, 3)),
      );
    });

    for (final style in StratumCaretGlyph.values) {
      testWidgets('a 24 px ${style.name} caret draws the 16 px glyph '
          'centered in its 24 px box', (tester) async {
        await tester.pumpWidget(themedHost(StratumCaret(style: style)));
        final small = _drawn();

        await tester.pumpWidget(
          themedHost(StratumCaret(style: style, customSize: 24)),
        );
        final big = _drawn();

        expect(tester.getSize(find.byType(StratumCaret)), const Size(24, 24));
        expect(_glyph, paints..translate(x: 12, y: 12.5));
        expect(big.path.getBounds(), small.path.getBounds());
        expect(big.paint.strokeWidth, small.paint.strokeWidth);
      });
    }

    testWidgets('in a row the caret keeps its square box', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const Row(mainAxisSize: MainAxisSize.min, children: [StratumCaret()]),
        ),
      );

      expect(tester.getSize(find.byType(StratumCaret)), const Size(16, 16));
    });
  });

  group('StratumCaret color', () {
    testWidgets('no color draws icon.default.primary, 80% '
        'black on the light default theme', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(const StratumCaret()));

      expect(
        _painter(tester).color,
        isSameColorAs(defaultThemeSet.light.color.icon.defaults.primary),
      );
      expect(
        _painter(tester).color,
        isSameColorAs(StratumTransparentTokens.builtIn.black.p80),
      );
    });

    testWidgets('no color draws 100% white on the dark '
        'default theme', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(const StratumCaret(), mode: ThemeMode.dark),
      );

      expect(
        _painter(tester).color,
        isSameColorAs(StratumTransparentTokens.builtIn.white.p100),
      );
    });

    testWidgets("the caret's own themeMode picks the dark "
        'token under a light app', (tester) async {
      await tester.pumpWidget(
        _defaultThemeHost(const StratumCaret(themeMode: ThemeMode.dark)),
      );

      expect(
        _painter(tester).color,
        isSameColorAs(defaultThemeSet.dark!.color.icon.defaults.primary),
      );
    });

    testWidgets('customColor wins over color', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumCaret(color: ColorEnum.blue, customColor: _custom),
        ),
      );

      expect(_painter(tester).color, _custom);
    });

    testWidgets("blue draws the theme's icon.color.blue", (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCaret(color: ColorEnum.blue)),
      );

      expect(_painter(tester).color, fakeTheme.color.icon.color.blue);
    });

    testWidgets("red draws the theme's negative icon color", (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCaret(color: ColorEnum.red)),
      );

      expect(_painter(tester).color, fakeTheme.color.icon.color.negative);
    });
  });

  group('StratumCaret base props', () {
    Future<(List<Object>, WidgetStyle)> baseline(WidgetTester tester) async {
      await tester.pumpWidget(themedHost(const StratumCaret()));
      return (_look(tester), _box(tester));
    }

    testWidgets('disabled adds no look of its '
        'own; the dimming belongs to StratumDisabled', (tester) async {
      final (look, box) = await baseline(tester);

      await tester.pumpWidget(themedHost(const StratumCaret(disabled: true)));

      expect(_look(tester), look);
      expect(_box(tester), box);
    });

    testWidgets('the caret takes no state, '
        'feedback tone, loading value, or window size', (tester) async {
      // The constructor takes none of the four; the base fields keep
      // their defaults.
      const caret = StratumCaret();

      expect(caret.state, FullWidgetState.normal);
      expect(caret.feedbackState, isNull);
      expect(caret.loading, isFalse);
      expect(caret.windowSize, isNull);
    });

    testWidgets('size changes the caret box', (tester) async {
      await tester.pumpWidget(themedHost(const StratumCaret()));
      final medium = tester.getSize(find.byType(StratumCaret));

      await tester.pumpWidget(
        themedHost(const StratumCaret(size: WidgetSize.extraHuge)),
      );

      expect(medium, const Size(16, 16));
      expect(tester.getSize(find.byType(StratumCaret)), const Size(32, 32));
    });

    testWidgets('color changes the glyph color', (tester) async {
      await tester.pumpWidget(themedHost(const StratumCaret()));
      final plain = _painter(tester).color;

      await tester.pumpWidget(
        themedHost(const StratumCaret(color: ColorEnum.blue)),
      );

      expect(_painter(tester).color, isNot(isSameColorAs(plain)));
    });

    testWidgets('themeMode changes the glyph color', (tester) async {
      Future<Color> paintedIn(ThemeMode mode) async {
        await tester.pumpWidget(
          _defaultThemeHost(StratumCaret(themeMode: mode)),
        );
        return _painter(tester).color;
      }

      expect(
        await paintedIn(ThemeMode.dark),
        isNot(isSameColorAs(await paintedIn(ThemeMode.light))),
      );
    });

    testWidgets('disabled dims the caret through the '
        "base's wrapper", (tester) async {
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(of: _glyph, matching: find.byType(AnimatedOpacity))
                .first,
          )
          .opacity;

      await tester.pumpWidget(themedHost(const StratumCaret()));
      expect(opacity(), 1);

      await tester.pumpWidget(themedHost(const StratumCaret(disabled: true)));
      expect(opacity(), fakeTheme.opacity.disabled);
    });

    testWidgets('customStyle fills the box and the '
        'glyph keeps its style, size, and color', (tester) async {
      const fill = Color(0xFFEEEEEE);
      final (look, _) = await baseline(tester);

      await tester.pumpWidget(
        themedHost(
          const StratumCaret(
            customStyle: StratumCaretStyle(backgroundColor: fill),
          ),
        ),
      );

      expect(_box(tester).backgroundColor, fill);
      expect(_box(tester).width, 16);
      expect(_look(tester), look);
    });

    testWidgets('a customStyle margin leaves the glyph square centered in the '
        'box inside the margin at full size', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumCaret(
            customStyle: StratumCaretStyle(margin: EdgeInsets.all(4)),
          ),
        ),
      );

      expect(tester.getSize(find.byType(StratumCaret)), const Size(24, 24));
      expect(tester.getSize(_glyph), const Size(24, 24));
      expect(_glyph, paints..translate(x: 12, y: 12.5));
      final (:path, paint: _) = _drawn();
      expect(
        path.getBounds(),
        rectMoreOrLessEquals(const Rect.fromLTRB(-5, -2.5, 5, 2.5)),
      );
    });

    testWidgets('a directional customStyle margin '
        'resolves against the ambient text direction, an RTL start '
        'landing on the right', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumCaret(
            customStyle: StratumCaretStyle(
              margin: EdgeInsetsDirectional.only(start: 8),
            ),
          ),
          textDirection: TextDirection.rtl,
        ),
      );

      expect(tester.getSize(find.byType(StratumCaret)), const Size(24, 16));
      expect(tester.getSize(_glyph), const Size(24, 16));
      // The margin's 8 px sits on the right (RTL start = right), so the
      // glyph square centers in the remaining 16 px on the left, not at
      // the 24 px box's own center.
      expect(_glyph, paints..translate(x: 8, y: 8.5));
    });

    for (final (name, style, size, center)
        in <(String, StratumCaretStyle, Size, Offset)>[
          (
            'a width',
            const StratumCaretStyle(width: 40),
            const Size(40, 16),
            const Offset(20, 8.5),
          ),
          (
            'a height',
            const StratumCaretStyle(height: 30),
            const Size(16, 30),
            const Offset(8, 15.5),
          ),
          (
            'a width and a margin',
            const StratumCaretStyle(width: 40, margin: EdgeInsets.all(4)),
            const Size(48, 24),
            const Offset(24, 12.5),
          ),
          (
            'a width below the side',
            const StratumCaretStyle(width: 8),
            const Size(16, 16),
            const Offset(8, 8.5),
          ),
        ]) {
      testWidgets('$name grows the box past '
          'side x side, never below it, and the glyph keeps its size, '
          'its square centered', (tester) async {
        await tester.pumpWidget(themedHost(StratumCaret(customStyle: style)));

        expect(tester.getSize(find.byType(StratumCaret)), size);
        expect(_glyph, paints..translate(x: center.dx, y: center.dy));
        final (:path, paint: _) = _drawn();
        expect(
          path.getBounds(),
          rectMoreOrLessEquals(const Rect.fromLTRB(-5, -2.5, 5, 2.5)),
        );
      });
    }

    testWidgets('an app-wide box style '
        'under StratumCaret restyles every caret, and the instance style wins '
        'field by field', (tester) async {
      const fill = Color(0xFFEEEEEE);
      const ink = Color(0xFF111111);
      Widget host(StratumCaretStyle? own) => themedHost(
        StratumComponentDefaults(
          styles: const {},
          parts: const {
            StratumCaret: StratumCaretStyle(backgroundColor: fill, width: 30),
          },
          child: StratumCaret(customStyle: own),
        ),
      );

      await tester.pumpWidget(host(null));
      expect(_box(tester).backgroundColor, fill);
      expect(tester.getSize(find.byType(StratumCaret)), const Size(30, 16));

      await tester.pumpWidget(
        host(const StratumCaretStyle(backgroundColor: ink)),
      );
      expect(_box(tester).backgroundColor, ink);
      expect(tester.getSize(find.byType(StratumCaret)), const Size(30, 16));
    });

    testWidgets('a WidgetStyle under StratumCaret in '
        'the styles map fails a debug assert naming componentPartDefaults and '
        'StratumCaretStyle', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumComponentDefaults(
            styles: {StratumCaret: WidgetStyle(padding: EdgeInsets.all(4))},
            child: StratumCaret(),
          ),
        ),
      );

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          allOf(
            contains('componentPartDefaults'),
            contains('StratumCaretStyle'),
          ),
        ),
      );
    });
  });

  group('StratumCaret text direction', () {
    // Angles run clockwise from pointing down: a quarter turn points
    // left, three quarters point right.
    const quarter = math.pi / 2;
    for (final (name, textDirection, direction, angle) in [
      (
        'left to right, start points left',
        TextDirection.ltr,
        StratumCaretDirection.start,
        quarter,
      ),
      (
        'left to right, end points right',
        TextDirection.ltr,
        StratumCaretDirection.end,
        3 * quarter,
      ),
      (
        'right to left, start points right',
        TextDirection.rtl,
        StratumCaretDirection.start,
        3 * quarter,
      ),
      (
        'right to left, end points left',
        TextDirection.rtl,
        StratumCaretDirection.end,
        quarter,
      ),
      (
        'right to left, up points up',
        TextDirection.rtl,
        StratumCaretDirection.up,
        math.pi,
      ),
      (
        'right to left, down points down',
        TextDirection.rtl,
        StratumCaretDirection.down,
        0.0,
      ),
    ]) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumCaret(direction: direction),
            textDirection: textDirection,
          ),
        );

        expect(_painter(tester).angle, moreOrLessEquals(angle));
      });
    }
  });

  testWidgets('screen reader: the caret adds nothing '
      "to its owner's semantics", (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themedHost(
        Semantics(
          container: true,
          label: 'Details',
          expanded: true,
          child: const StratumCaret(),
        ),
      ),
    );

    final node = tester.getSemantics(find.bySemanticsLabel('Details'));
    expect(
      node,
      matchesSemantics(
        label: 'Details',
        hasExpandedState: true,
        isExpanded: true,
      ),
    );
    expect(node.childrenCount, 0);
    semantics.dispose();
  });

  testWidgets('a disabled caret adds no '
      'disabled node', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themedHost(
        Semantics(
          container: true,
          label: 'Details',
          child: const StratumCaret(disabled: true),
        ),
      ),
    );

    final node = tester.getSemantics(find.bySemanticsLabel('Details'));
    expect(node, matchesSemantics(label: 'Details', hasEnabledState: false));
    expect(node.childrenCount, 0);
    semantics.dispose();
  });

  group('StratumCaret turn', () {
    testWidgets('the first half turn, down to up, '
        'turns clockwise over the 100 ms fast level', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      await tester.pumpWidget(_turning(StratumCaretDirection.up));
      expect(_angle(tester), 0);

      await tester.pump(const Duration(milliseconds: 50));
      expect(_angle(tester), allOf(greaterThan(0), lessThan(math.pi)));

      await tester.pump(const Duration(milliseconds: 49));
      expect(_angle(tester), lessThan(math.pi));

      // Exactly the 100 ms fast level: t == 1.0 evaluates to the end
      // value exactly.
      await tester.pump(const Duration(milliseconds: 1));
      expect(_angle(tester), math.pi);

      // 1 ms past the 100 ms fast level: AnimationController's isDone is
      // strictly past its duration, so the ticker unregisters one tick
      // after the value already read its end.
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the next half turn, up to down, '
        'turns back counterclockwise', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      await tester.pumpWidget(_turning(StratumCaretDirection.up));
      await tester.pumpAndSettle();
      expect(_angle(tester), math.pi);

      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_angle(tester), allOf(greaterThan(0), lessThan(math.pi)));
      await tester.pumpAndSettle();
      expect(_angle(tester), 0);
    });

    testWidgets('a third half turn goes clockwise again, '
        'opposite to the second', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      for (final direction in [
        StratumCaretDirection.up,
        StratumCaretDirection.down,
        StratumCaretDirection.up,
      ]) {
        await tester.pumpWidget(_turning(direction));
        await tester.pumpAndSettle();
      }

      expect(_angle(tester), math.pi);
    });

    testWidgets('end to down in a left-to-right app '
        'turns a quarter clockwise, never three quarters back', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.end));
      expect(_angle(tester), moreOrLessEquals(3 * math.pi / 2));

      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      await tester.pump(const Duration(milliseconds: 62));
      expect(
        _angle(tester),
        allOf(greaterThan(3 * math.pi / 2), lessThan(2 * math.pi)),
      );
      await tester.pumpAndSettle();
      expect(_angle(tester), moreOrLessEquals(2 * math.pi));
    });

    testWidgets('down to start turns a quarter clockwise, '
        'then start to end, the first half turn, turns clockwise', (
      tester,
    ) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      await tester.pumpWidget(_turning(StratumCaretDirection.start));
      await tester.pumpAndSettle();
      expect(_angle(tester), moreOrLessEquals(math.pi / 2));

      await tester.pumpWidget(_turning(StratumCaretDirection.end));
      await tester.pumpAndSettle();
      expect(_angle(tester), moreOrLessEquals(3 * math.pi / 2));
    });

    testWidgets('a quarter turn between two half turns leaves '
        'the next half turn opposite to the last one', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      for (final direction in [
        StratumCaretDirection.up,
        StratumCaretDirection.start,
        StratumCaretDirection.end,
      ]) {
        await tester.pumpWidget(_turning(direction));
        await tester.pumpAndSettle();
      }

      // down → up: +π, clockwise; up → start: −π/2, the short way;
      // start → end: −π, opposite to the clockwise half turn.
      expect(_angle(tester), moreOrLessEquals(-math.pi / 2));
    });

    testWidgets("a turn runs over the theme's fast level on its "
        'standard curve', (tester) async {
      final theme = motionTheme(
        fast: const Duration(milliseconds: 200),
        standard: const StratumNamedCurve('easeIn'),
      );
      await tester.pumpWidget(
        _turning(StratumCaretDirection.down, theme: theme),
      );
      await tester.pumpWidget(_turning(StratumCaretDirection.up, theme: theme));

      await tester.pump(const Duration(milliseconds: 100));
      expect(
        _angle(tester),
        moreOrLessEquals(math.pi * Curves.easeIn.transform(0.5)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(_angle(tester), math.pi);
    });

    for (final (name, viaMediaQuery) in [
      ('the app disables animations', true),
      (
        'the platform reduce-motion flag is '
            'on',
        false,
      ),
    ]) {
      testWidgets(
        'reduced motion: $name, the new direction shows in the next frame',
        (tester) async {
          if (!viaMediaQuery) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          Widget host(StratumCaretDirection direction) => MediaQuery(
            data: MediaQueryData.fromView(tester.view)
                .copyWith(disableAnimations: viaMediaQuery),
            child: _turning(direction),
          );
          await tester.pumpWidget(host(StratumCaretDirection.down));

          await tester.pumpWidget(host(StratumCaretDirection.up));

          expect(_angle(tester), math.pi);
          expect(tester.hasRunningAnimations, isFalse);
        },
      );
    }

    for (final (name, viaMediaQuery) in [
      ('the app disables animations mid-turn', true),
      (
        'the platform reduce-motion flag turns on '
            'mid-turn',
        false,
      ),
    ]) {
      testWidgets('$name: the live turn snaps to the end angle', (
        tester,
      ) async {
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        Widget host(StratumCaretDirection direction, {required bool reduce}) {
          if (!viaMediaQuery) {
            tester.platformDispatcher.accessibilityFeaturesTestValue = reduce
                ? const FakeAccessibilityFeatures(reduceMotion: true)
                : const FakeAccessibilityFeatures();
          }
          return MediaQuery(
            data: MediaQueryData.fromView(tester.view)
                .copyWith(disableAnimations: viaMediaQuery && reduce),
            child: _turning(direction),
          );
        }

        await tester.pumpWidget(
          host(StratumCaretDirection.down, reduce: false),
        );
        await tester.pumpWidget(host(StratumCaretDirection.up, reduce: false));
        await tester.pump(const Duration(milliseconds: 62));
        expect(_angle(tester), allOf(greaterThan(0), lessThan(math.pi)));

        await tester.pumpWidget(host(StratumCaretDirection.up, reduce: true));
        await tester.pump();

        expect(_angle(tester), math.pi);
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('a direction change turns instead of jumping '
        'when reduced motion turns off in the same frame', (tester) async {
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      await tester.pumpWidget(_turning(StratumCaretDirection.down));

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      await tester.pumpWidget(_turning(StratumCaretDirection.up));

      expect(_angle(tester), 0);
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpAndSettle();
      expect(_angle(tester), math.pi);
    });

    testWidgets('end moves to the left at once when '
        'the app switches to right to left', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.end));

      await tester.pumpWidget(
        _turning(StratumCaretDirection.end, textDirection: TextDirection.rtl),
      );

      expect(_angle(tester) % (2 * math.pi), moreOrLessEquals(math.pi / 2));
      expect(tester.hasRunningAnimations, isFalse);
    });

    for (final direction in [
      StratumCaretDirection.up,
      StratumCaretDirection.down,
    ]) {
      testWidgets('${direction.name} stays as it is when the '
          'text direction flips', (tester) async {
        await tester.pumpWidget(_turning(direction));
        final before = _angle(tester);

        await tester.pumpWidget(
          _turning(direction, textDirection: TextDirection.rtl),
        );

        expect(_angle(tester), before);
        expect(tester.hasRunningAnimations, isFalse);
      });
    }

    testWidgets('a new direction mid-turn turns on from the live '
        'angle with no jump', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      await tester.pumpWidget(_turning(StratumCaretDirection.up));
      await tester.pump(const Duration(milliseconds: 62));
      final live = _angle(tester);

      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      expect(_angle(tester), moreOrLessEquals(live));

      await tester.pump(const Duration(milliseconds: 62));
      expect(_angle(tester), allOf(greaterThan(0), lessThan(live)));
      await tester.pumpAndSettle();
      expect(_angle(tester), 0);
    });

    testWidgets('three overlapping direction changes in one '
        'turn alternate the half-turn way', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      await tester.pumpWidget(_turning(StratumCaretDirection.up));
      await tester.pump(const Duration(milliseconds: 62));
      final afterFirst = _angle(tester);
      // down → up, the first half turn, clockwise.
      expect(afterFirst, allOf(greaterThan(0), lessThan(math.pi)));

      await tester.pumpWidget(_turning(StratumCaretDirection.down));
      await tester.pump(const Duration(milliseconds: 20));
      final afterSecond = _angle(tester);
      // up → down, interrupted before it settles, turns back
      // counterclockwise from the live angle.
      expect(afterSecond, allOf(greaterThan(0), lessThan(afterFirst)));

      await tester.pumpWidget(_turning(StratumCaretDirection.up));
      await tester.pump(const Duration(milliseconds: 20));
      // down → up again, interrupted before it settles too, turns
      // clockwise again: opposite to the second half turn, same as the
      // first.
      expect(_angle(tester), greaterThan(afterSecond));

      await tester.pumpAndSettle();
      expect(_angle(tester), math.pi);
    });

    testWidgets('a rebuild that keeps the direction starts no '
        'turn', (tester) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.up));

      await tester.pumpWidget(
        _turning(StratumCaretDirection.up, customColor: _custom),
      );

      expect(tester.hasRunningAnimations, isFalse);
      expect(_angle(tester), math.pi);
      expect(_painter(tester).color, _custom);
    });

    testWidgets('a direction and a text direction that '
        'change in one frame turn once, the short way to the new side', (
      tester,
    ) async {
      await tester.pumpWidget(_turning(StratumCaretDirection.down));

      await tester.pumpWidget(
        _turning(StratumCaretDirection.start, textDirection: TextDirection.rtl),
      );
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();

      // Right to left, start points right: a quarter counterclockwise
      // from down.
      expect(_angle(tester), moreOrLessEquals(-math.pi / 2));
    });

    testWidgets('a fast level with no duration shows the new '
        'direction at once', (tester) async {
      final theme = _fastLevel(const AnimationStyle());
      await tester.pumpWidget(
        _turning(StratumCaretDirection.down, theme: theme),
      );

      await tester.pumpWidget(_turning(StratumCaretDirection.up, theme: theme));

      expect(_angle(tester), math.pi);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a fast level with no curve turns on '
        'easeInOutSine', (tester) async {
      final theme = _fastLevel(
        const AnimationStyle(duration: Duration(milliseconds: 200)),
      );
      await tester.pumpWidget(
        _turning(StratumCaretDirection.down, theme: theme),
      );
      await tester.pumpWidget(_turning(StratumCaretDirection.up, theme: theme));

      await tester.pump(const Duration(milliseconds: 100));

      expect(
        _angle(tester),
        moreOrLessEquals(math.pi * Curves.easeInOutSine.transform(0.5)),
      );
    });
  });

  group('StratumCaret accessibility gate', () {
    /// The contrast ratio of [foreground] laid over [background].
    double ratio(Color foreground, Color background) {
      final front = Color.alphaBlend(foreground, background).computeLuminance();
      final back = background.computeLuminance();
      final (light, dark) = front > back ? (front, back) : (back, front);
      return (light + 0.05) / (dark + 0.05);
    }

    testWidgets(
      'contrast and labels: the caret paints no text, so text contrast passes',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(_defaultThemeHost(const StratumCaret()));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      },
    );

    test('contrast in every theme: the glyph color holds 3:1 or more against '
        'the page background in the bundled light and dark themes', () {
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        expect(
          ratio(
            theme.color.icon.defaults.primary,
            theme.color.background.defaults.normal,
          ),
          greaterThanOrEqualTo(3),
          reason: '${theme.themeMode}',
        );
      }
    });

    testWidgets(
      'color-only meaning: the direction shows as the glyph angle under high '
      'contrast, never as a color',
      (tester) async {
        Future<(double, Color)> painted(StratumCaretDirection direction) async {
          await tester.pumpWidget(
            StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              highContrast: StratumHighContrastMode.on,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Center(
                  child: StratumCaret(
                    key: ValueKey(direction),
                    direction: direction,
                  ),
                ),
              ),
            ),
          );
          return (_angle(tester), _painter(tester).color);
        }

        final (down, downColor) = await painted(StratumCaretDirection.down);
        final (up, upColor) = await painted(StratumCaretDirection.up);
        expect(up, isNot(moreOrLessEquals(down)));
        expect(upColor, isSameColorAs(downColor));
      },
    );

    testWidgets('theme look: the glyph color follows the theme with no '
        'customStyle', (tester) async {
      await tester.pumpWidget(_defaultThemeHost(const StratumCaret()));
      final light = _painter(tester).color;
      await tester.pumpWidget(
        _defaultThemeHost(const StratumCaret(), mode: ThemeMode.dark),
      );
      expect(_painter(tester).color, isNot(isSameColorAs(light)));
    });

    // Custom style: one test per field of StratumCaretStyle, the caret's own
    // customStyle type: the field reaches the box, and the glyph keeps its
    // look.
    const fill = Color(0xFFEEEEEE);
    const gradient = LinearGradient(colors: [fill, Color(0xFFDDDDDD)]);
    final image = DecorationImage(
      image: MemoryImage(
        Uint8List.fromList(const [
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0x00,
          0x00,
          0x00,
          0x0D,
          0x49,
          0x48,
          0x44,
          0x52,
          0x00,
          0x00,
          0x00,
          0x01,
          0x00,
          0x00,
          0x00,
          0x01,
          0x08,
          0x06,
          0x00,
          0x00,
          0x00,
          0x1F,
          0x15,
          0xC4,
          0x89,
          0x00,
          0x00,
          0x00,
          0x0A,
          0x49,
          0x44,
          0x41,
          0x54,
          0x78,
          0x9C,
          0x63,
          0x00,
          0x01,
          0x00,
          0x00,
          0x05,
          0x00,
          0x01,
          0x0D,
          0x0A,
          0x2D,
          0xB4,
          0x00,
          0x00,
          0x00,
          0x00,
          0x49,
          0x45,
          0x4E,
          0x44,
          0xAE,
          0x42,
          0x60,
          0x82,
        ]),
      ),
    );
    final cases =
        <(String, StratumCaretStyle, Object? Function(WidgetStyle box))>[
          (
            'opacity',
            const StratumCaretStyle(opacity: 0.5),
            (box) => box.opacity,
          ),
          (
            'border',
            StratumCaretStyle(border: Border.all(color: fill)),
            (box) => box.border,
          ),
          (
            'borderRadius',
            const StratumCaretStyle(
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
            (box) => box.borderRadius,
          ),
          (
            'backgroundColor',
            const StratumCaretStyle(backgroundColor: fill),
            (box) => box.backgroundColor,
          ),
          (
            'backgroundGradient',
            const StratumCaretStyle(backgroundGradient: gradient),
            (box) => box.backgroundGradient,
          ),
          (
            'backgroundImage',
            StratumCaretStyle(backgroundImage: image),
            (box) => box.backgroundImage,
          ),
          (
            'backgroundBlur',
            const StratumCaretStyle(
              backgroundBlur: ImageBlurFilter(sigmaX: 2, sigmaY: 2),
            ),
            (box) => box.backgroundBlur,
          ),
          (
            'foregroundColor',
            const StratumCaretStyle(foregroundColor: fill),
            (box) => box.foregroundColor,
          ),
          (
            'foregroundGradient',
            const StratumCaretStyle(foregroundGradient: gradient),
            (box) => box.foregroundGradient,
          ),
          (
            'foregroundImage',
            StratumCaretStyle(foregroundImage: image),
            (box) => box.foregroundImage,
          ),
          (
            'innerShadow',
            const StratumCaretStyle(innerShadow: [BoxShadow(blurRadius: 2)]),
            (box) => box.innerShadow,
          ),
          (
            'dropShadow',
            const StratumCaretStyle(dropShadow: [BoxShadow(blurRadius: 2)]),
            (box) => box.dropShadow,
          ),
          (
            'animationStyle',
            const StratumCaretStyle(animationStyle: AnimationStyle.noAnimation),
            (box) => box.animationStyle,
          ),
        ];
    for (final (field, style, read) in cases) {
      testWidgets(
        'custom style: $field reaches the box, and the glyph keeps its '
        'look',
        (tester) async {
          await tester.pumpWidget(themedHost(const StratumCaret()));
          final look = _look(tester);

          await tester.pumpWidget(themedHost(StratumCaret(customStyle: style)));

          expect(read(_box(tester)), read(style.toWidgetStyle()));
          expect(_look(tester), look);
        },
      );
    }

    for (final (field, style, size) in <(String, StratumCaretStyle, Size)>[
      ('width', const StratumCaretStyle(width: 40), const Size(40, 16)),
      ('height', const StratumCaretStyle(height: 30), const Size(16, 30)),
      (
        'margin',
        const StratumCaretStyle(margin: EdgeInsets.all(4)),
        const Size(24, 24),
      ),
    ]) {
      testWidgets('custom style: $field grows the box, and the glyph keeps its '
          'look', (tester) async {
        await tester.pumpWidget(themedHost(const StratumCaret()));
        final look = _look(tester);

        await tester.pumpWidget(themedHost(StratumCaret(customStyle: style)));

        expect(tester.getSize(find.byType(StratumCaret)), size);
        expect(_look(tester), look);
      });
    }

    for (final (name, edge, drawn) in <(String, double, double)>[
      ('larger than', 30, 30),
      ('smaller than', 12, 20),
    ]) {
      testWidgets('custom style: a width and height $name the customSize side '
          'draw $drawn, and the glyph keeps its 16 px size', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumCaret(
              customSize: 20,
              customStyle: StratumCaretStyle(width: edge, height: edge),
            ),
          ),
        );

        expect(tester.getSize(find.byType(StratumCaret)), Size.square(drawn));
        final (:path, paint: _) = _drawn();
        expect(
          path.getBounds(),
          rectMoreOrLessEquals(const Rect.fromLTRB(-5, -2.5, 5, 2.5)),
        );
      });
    }
  });
}
