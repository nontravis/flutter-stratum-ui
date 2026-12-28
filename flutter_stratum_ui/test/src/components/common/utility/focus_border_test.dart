import 'package:flutter/rendering.dart' show BoxHitTestResult;
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/inner_shadow.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';
import '../fakes/rendered_pixels.dart';

// Build Gate rows target size and pointer and drag n/a: a decorator whose
// state the caller supplies; each host's gate proves its target and gesture.
// Build Gate row keyboard and focus: the ring paints when the caller supplies
// the focused state; each host's gate proves its keys.
// Build Gate row text scale n/a: the ring draws no text; it follows its
// child's size.

const _radius = BorderRadius.all(Radius.circular(10));

/// The owner's red-border example: 5 px of red.
const _red = Color(0xFFFF0000);
const _redStyle = StratumFocusBorderStyle(
  color: WidgetStatePropertyAll(_red),
  width: WidgetStatePropertyAll(5),
);
const _inside = StratumFocusBorderStyle(
  placement: StratumFocusBorderPlacement.inside,
);

class _Probe extends StatefulWidget {
  const new();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 20);
}

Widget _ring({
  FullWidgetState state = FullWidgetState.normal,
  bool insideEdge = false,
  BorderRadiusGeometry? borderRadius = _radius,
  StratumFocusBorderStyle? customStyle,
  Map<Type, Object> parts = const {},
  Map<Type, WidgetStyle> styles = const {},
  StratumThemeData? theme,
  Widget child = const _Probe(),
}) {
  return themedHost(
    StratumComponentDefaults(
      styles: styles,
      parts: parts,
      child: StratumFocusBorder(
        state: state,
        insideEdge: insideEdge,
        borderRadius: borderRadius,
        customStyle: customStyle,
        child: child,
      ),
    ),
    theme: theme,
  );
}

Finder get _ringBox => find
    .descendant(
      of: find.byType(StratumFocusBorder),
      matching: find.byType(DecoratedBox),
    )
    .first;

/// Every ring the one [StratumFocusBorder] paints, in paint order: the
/// second ring, when set, then the first ring, last.
List<({RRect outer, RRect inner, Color color})> _rings(WidgetTester tester) {
  final rings = <({RRect outer, RRect inner, Color color})>[];
  expect(
    tester.renderObject(_ringBox),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        rings.add((
          outer: arguments[0] as RRect,
          inner: arguments[1] as RRect,
          color: (arguments[2] as Paint).color,
        ));
      }
      return true;
    }),
  );
  return rings;
}

/// The glow strokes the ring paints under its child.
List<Paint> _glow(WidgetTester tester) {
  final strokes = <Paint>[];
  expect(
    tester.renderObject(_ringBox),
    paints..everything((method, arguments) {
      if (method == #drawRRect && (arguments[1] as Paint).maskFilter != null) {
        strokes.add(arguments[1] as Paint);
      }
      return true;
    }),
  );
  return strokes;
}

/// The ring the one [StratumFocusBorder] paints, in its child's frame.
({RRect outer, RRect inner, Color color}) _painted(WidgetTester tester) {
  late RRect outer;
  late RRect inner;
  late Color color;
  expect(
    tester.renderObject(_ringBox),
    paints..something((method, arguments) {
      if (method != #drawDRRect) return false;
      outer = arguments[0] as RRect;
      inner = arguments[1] as RRect;
      color = (arguments[2] as Paint).color;
      return true;
    }),
  );
  return (outer: outer, inner: inner, color: color);
}

/// Matches an [RRect] with the edges [l], [t], [r], and [b] and [radius]
/// at every corner, to 1e-9.
Matcher _rrect(double l, double t, double r, double b, double radius) {
  return predicate<RRect>(
    (rrect) => [
      rrect.left - l,
      rrect.top - t,
      rrect.right - r,
      rrect.bottom - b,
      rrect.tlRadiusX - radius,
      rrect.tlRadiusY - radius,
      rrect.trRadiusX - radius,
      rrect.brRadiusX - radius,
      rrect.blRadiusX - radius,
    ].every((delta) => delta.abs() < 1e-9),
    'RRect.fromLTRBR($l, $t, $r, $b, $radius)',
  );
}

/// Whether the one ring paints nothing a user sees.
bool _hidden(WidgetTester tester) => _painted(tester).color.a == 0;

StratumColorTokens get _colors => fakeTheme.color;

/// Pumps [host] for every placement and [FullWidgetState], and expects
/// [_redStyle] on the shown looks only: the focused look of either
/// placement and the inside placement's hovered look.
Future<void> _expectShownLooksOnly(
  WidgetTester tester,
  Widget Function(StratumFocusBorderPlacement placement, FullWidgetState state)
  host,
) async {
  for (final placement in StratumFocusBorderPlacement.values) {
    for (final state in FullWidgetState.values) {
      await tester.pumpWidget(host(placement, state));
      await tester.pumpAndSettle();
      final why = '$placement $state';
      final shown =
          state == FullWidgetState.focused ||
          (state == FullWidgetState.hovered &&
              placement == StratumFocusBorderPlacement.inside);
      final ring = _painted(tester);
      if (!shown) {
        expect(ring.color.a, 0, reason: why);
        continue;
      }
      expect(ring.color, isSameColorAs(_red), reason: why);
      if (placement == StratumFocusBorderPlacement.outside) {
        // The theme's 2 px gap still applies: the style restyles color
        // and width only.
        expect(ring.inner, _rrect(-2, -2, 42, 22, 12), reason: why);
        expect(ring.outer, _rrect(-7, -7, 47, 27, 17), reason: why);
      } else {
        expect(ring.outer, _rrect(0, 0, 40, 20, 10), reason: why);
        expect(ring.inner, _rrect(5, 5, 35, 15, 5), reason: why);
      }
    }
  }
}

const _white = Color(0xFFFFFFFF);
const _blue = Color(0xFF0000FF);
const _partKey = Key('part');
const _boundaryKey = Key('boundary');

/// A focused [StratumFocusBorder] around a transparent 100 x [height] part
/// with an 8 px radius, or [part] in its place, [inset] from the top-left
/// of a centered modal layout whose white surface has [corners] round
/// corners, inside a repaint boundary for pixel reads.
Widget _ringInModal({
  Offset inset = const Offset(12, 12),
  double corners = 40,
  double height = 64,
  StratumFocusBorderStyle? customStyle,
  Widget? part,
  TextDirection textDirection = TextDirection.ltr,
}) {
  return RepaintBoundary(
    key: _boundaryKey,
    child: themedHost(
      textDirection: textDirection,
      ModalLayout(
        style: ModalLayoutStyle.modal,
        showClose: false,
        scrollBody: false,
        borderRadius: BorderRadius.circular(corners),
        customStyle: const ModalLayoutCustomStyle(
          surface: WidgetStyle(
            height: 300,
            padding: EdgeInsets.zero,
            backgroundColor: _white,
          ),
        ),
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: inset.dx, top: inset.dy),
            child:
                part ??
                StratumFocusBorder(
                  state: FullWidgetState.focused,
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  customStyle: customStyle,
                  child: SizedBox(key: _partKey, width: 100, height: height),
                ),
          ),
        ),
      ),
    ),
  );
}

/// The ring [StratumFocusBorder] paints inside a modal layout, in its
/// child's frame.
({RRect outer, RRect inner, Color color}) _bentRing(WidgetTester tester) {
  late RRect outer;
  late RRect inner;
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: find.byType(StratumFocusBorder),
            matching: find.byType(BentRadius),
          )
          .first,
    ),
    paints..something((method, arguments) {
      if (method != #drawDRRect) return false;
      outer = arguments[0] as RRect;
      inner = arguments[1] as RRect;
      color = (arguments[2] as Paint).color;
      return true;
    }),
  );
  return (outer: outer, inner: inner, color: color);
}

/// The color of the pixel at [at] in the boundary, as the last frame
/// painted it.
Future<Color> _pixelAt(WidgetTester tester, Offset at) async {
  final pixels = await pixelsOf(tester, find.byKey(_boundaryKey));
  final i = (at.dy.floor() * pixels.width + at.dx.floor()) * 4;
  return Color.fromARGB(
    pixels.rgba[i + 3],
    pixels.rgba[i],
    pixels.rgba[i + 1],
    pixels.rgba[i + 2],
  );
}

void main() {
  group('StratumFocusBorder look', () {
    testWidgets(
      'an outside ring shows only when focused, 3 px in '
      'border.subtle.blue after a 2 px gap at the child radius plus the gap',
      (tester) async {
        for (final state in [FullWidgetState.normal, FullWidgetState.hovered]) {
          await tester.pumpWidget(_ring(state: state));
          expect(_hidden(tester), isTrue, reason: '$state');
        }

        await tester.pumpWidget(_ring(state: FullWidgetState.focused));
        await tester.pumpAndSettle();

        final ring = _painted(tester);
        expect(ring.color, isSameColorAs(_colors.border.subtle.blue));
        expect(ring.inner, _rrect(-2, -2, 42, 22, 12));
        expect(ring.outer, _rrect(-5, -5, 45, 25, 15));
      },
    );

    testWidgets('an outside ring with insideEdge paints the outside '
        'color and width on the inner edge at the child radius, gap unused', (
      tester,
    ) async {
      for (final gap in [null, 6.0]) {
        await tester.pumpWidget(
          _ring(
            state: FullWidgetState.focused,
            insideEdge: true,
            customStyle: gap == null
                ? null
                : StratumFocusBorderStyle(gap: WidgetStatePropertyAll(gap)),
          ),
        );
        await tester.pumpAndSettle();

        final ring = _painted(tester);
        expect(
          ring.color,
          isSameColorAs(_colors.border.subtle.blue),
          reason: 'gap $gap',
        );
        expect(ring.outer, _rrect(0, 0, 40, 20, 10), reason: 'gap $gap');
        expect(ring.inner, _rrect(3, 3, 37, 17, 7), reason: 'gap $gap');
      }
      for (final state in [FullWidgetState.normal, FullWidgetState.hovered]) {
        await tester.pumpWidget(_ring(state: state, insideEdge: true));
        await tester.pumpAndSettle();
        expect(_hidden(tester), isTrue, reason: '$state');
      }
    });

    testWidgets('an inside ring paints border.default.normal on the inner '
        'edge, 3 px when hovered and 2 px when focused, nothing when normal', (
      tester,
    ) async {
      await tester.pumpWidget(_ring(customStyle: _inside));
      expect(_hidden(tester), isTrue);

      await tester.pumpWidget(
        _ring(customStyle: _inside, state: FullWidgetState.hovered),
      );
      await tester.pumpAndSettle();
      var ring = _painted(tester);
      expect(ring.color, isSameColorAs(_colors.border.defaults.normal));
      expect(ring.outer, _rrect(0, 0, 40, 20, 10));
      expect(ring.inner, _rrect(3, 3, 37, 17, 7));

      await tester.pumpWidget(
        _ring(customStyle: _inside, state: FullWidgetState.focused),
      );
      await tester.pumpAndSettle();
      ring = _painted(tester);
      expect(ring.color, isSameColorAs(_colors.border.defaults.normal));
      expect(ring.outer, _rrect(0, 0, 40, 20, 10));
      expect(ring.inner, _rrect(2, 2, 38, 18, 8));
    });

    testWidgets('every other FullWidgetState value shows the normal '
        'look, no ring, in either placement', (tester) async {
      const shown = {
        FullWidgetState.normal,
        FullWidgetState.hovered,
        FullWidgetState.focused,
      };
      for (final placement in StratumFocusBorderPlacement.values) {
        for (final state in FullWidgetState.values) {
          if (shown.contains(state)) continue;
          await tester.pumpWidget(
            _ring(
              state: state,
              customStyle: StratumFocusBorderStyle(placement: placement),
            ),
          );
          await tester.pumpAndSettle();
          expect(_hidden(tester), isTrue, reason: '$placement $state');
        }
      }
    });

    testWidgets('a ring around a child with no radius takes the gap as '
        'its radius', (tester) async {
      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, borderRadius: null),
      );
      await tester.pumpAndSettle();

      final ring = _painted(tester);
      expect(ring.inner, _rrect(-2, -2, 42, 22, 2));
      expect(ring.outer, _rrect(-5, -5, 45, 25, 5));
    });
  });

  group('StratumFocusBorder levels', () {
    testWidgets('one width for every shown state applies '
        'to both, and a width per state to each', (tester) async {
      for (final state in [FullWidgetState.hovered, FullWidgetState.focused]) {
        await tester.pumpWidget(
          _ring(
            state: state,
            customStyle: _inside.copyWith(
              width: const WidgetStatePropertyAll(4),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _painted(tester).inner,
          _rrect(4, 4, 36, 16, 6),
          reason: '$state',
        );
      }

      final perState = _inside.copyWith(
        width: const WidgetStateProperty.fromMap({
          WidgetState.hovered: 6,
          WidgetState.focused: 1,
        }),
      );
      await tester.pumpWidget(
        _ring(state: FullWidgetState.hovered, customStyle: perState),
      );
      await tester.pumpAndSettle();
      expect(_painted(tester).inner, _rrect(6, 6, 34, 14, 4));

      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, customStyle: perState),
      );
      await tester.pumpAndSettle();
      expect(_painted(tester).inner, _rrect(1, 1, 39, 19, 9));
    });

    testWidgets('each field takes the highest level that '
        'sets it, and a field no level sets keeps level 0', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          parts: const {
            StratumFocusBorder: StratumFocusBorderStyle(
              color: WidgetStatePropertyAll(_red),
              width: WidgetStatePropertyAll(9),
            ),
          },
          customStyle: const StratumFocusBorderStyle(
            width: WidgetStatePropertyAll(5),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ring = _painted(tester);
      expect(ring.color, isSameColorAs(_red));
      // Width 5 from the instance over the app-wide 9; the 2 px gap from
      // the theme's focus group.
      expect(ring.inner, _rrect(-2, -2, 42, 22, 12));
      expect(ring.outer, _rrect(-7, -7, 47, 27, 17));
    });

    testWidgets('a level that sets a field for one '
        'state leaves the other state to the level below', (tester) async {
      final hoveredOnly = _inside.copyWith(
        width: const WidgetStateProperty.fromMap({WidgetState.hovered: 6}),
      );
      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, customStyle: hoveredOnly),
      );
      await tester.pumpAndSettle();
      // The theme's inside focused width, 2 px.
      expect(_painted(tester).inner, _rrect(2, 2, 38, 18, 8));
    });

    testWidgets('a style at any level restyles only the '
        'shown looks', (tester) async {
      await _expectShownLooksOnly(
        tester,
        (placement, state) => _ring(
          state: state,
          customStyle: _redStyle.copyWith(placement: placement),
        ),
      );
      await _expectShownLooksOnly(
        tester,
        (placement, state) => _ring(
          state: state,
          parts: {StratumFocusBorder: _redStyle.copyWith(placement: placement)},
        ),
      );
    });

    testWidgets('a restyled width keeps insideEdge on '
        'the inner edge with no gap', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          insideEdge: true,
          customStyle: _redStyle.copyWith(gap: const WidgetStatePropertyAll(6)),
        ),
      );
      await tester.pumpAndSettle();

      final ring = _painted(tester);
      expect(ring.color, isSameColorAs(_red));
      expect(ring.outer, _rrect(0, 0, 40, 20, 10));
      expect(ring.inner, _rrect(5, 5, 35, 15, 5));
    });

    testWidgets('a level-1 value of another '
        'type is an error that names both types', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          parts: const {StratumFocusBorder: WidgetStyle(opacity: 1)},
        ),
      );

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          contains('partsOf<StratumFocusBorderStyle>(StratumFocusBorder)'),
        ),
      );
    });

    testWidgets('a WidgetStyle under '
        'StratumFocusBorder in the styles map fails a debug assert naming '
        'componentPartDefaults and StratumFocusBorderStyle', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          styles: const {
            StratumFocusBorder: WidgetStyle(
              border: Border.fromBorderSide(BorderSide(color: _red, width: 5)),
            ),
          },
        ),
      );

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          allOf(
            contains('componentPartDefaults'),
            contains('StratumFocusBorderStyle'),
          ),
        ),
      );
    });
  });

  group('StratumFocusBorder second ring and glow', () {
    testWidgets('a second ring color draws a ring '
        'touching the first, outward from an outside ring, at its width '
        'unless set', (tester) async {
      const green = Color(0xFF00FF00);
      for (final (width, outer) in [
        (null, _rrect(-8, -8, 48, 28, 18)),
        (4.0, _rrect(-9, -9, 49, 29, 19)),
      ]) {
        await tester.pumpWidget(
          _ring(
            state: FullWidgetState.focused,
            customStyle: StratumFocusBorderStyle(
              secondRing: WidgetStatePropertyAll((color: green, width: width)),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final [second, first] = _rings(tester);
        expect(first.color, isSameColorAs(_colors.border.subtle.blue));
        expect(first.outer, _rrect(-5, -5, 45, 25, 15));
        expect(second.color, isSameColorAs(green));
        expect(second.inner, _rrect(-5, -5, 45, 25, 15), reason: '$width');
        expect(second.outer, outer, reason: '$width');
      }
    });

    testWidgets('on an inside ring the second '
        'ring stacks inward, touching the first', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          customStyle: _inside.copyWith(
            secondRing: const WidgetStatePropertyAll((
              color: Color(0xFF00FF00),
              width: null,
            )),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final [second, first] = _rings(tester);
      expect(first.outer, _rrect(0, 0, 40, 20, 10));
      expect(first.inner, _rrect(2, 2, 38, 18, 8));
      expect(second.outer, _rrect(2, 2, 38, 18, 8));
      expect(second.inner, _rrect(4, 4, 36, 16, 6));
    });

    testWidgets('on an insideEdge ring the second '
        'ring stacks inward and stays inside the box', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          insideEdge: true,
          customStyle: const StratumFocusBorderStyle(
            secondRing: WidgetStatePropertyAll((
              color: Color(0xFF00FF00),
              width: null,
            )),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final [second, first] = _rings(tester);
      expect(first.outer, _rrect(0, 0, 40, 20, 10));
      expect(first.inner, _rrect(3, 3, 37, 17, 7));
      expect(second.outer, _rrect(3, 3, 37, 17, 7));
      expect(second.inner, _rrect(6, 6, 34, 14, 4));
    });

    testWidgets('a nothing look shows neither ring '
        'nor the glow', (tester) async {
      // debugDisableShadows, on by default in tests, drops the maskFilter
      // _glow reads (test/src/components/common/style/style_decoration_test.dart).
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(
          _ring(
            customStyle: const StratumFocusBorderStyle(
              secondRing: WidgetStatePropertyAll((
                color: Color(0xFF00FF00),
                width: null,
              )),
              glow: WidgetStatePropertyAll([
                BoxShadow(color: Color(0xFF0000FF), blurRadius: 6),
              ]),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_rings(tester).every((ring) => ring.color.a == 0), isTrue);
        expect(_glow(tester).every((paint) => paint.color.a == 0), isTrue);
      } finally {
        debugDisableShadows = true;
      }
    });

    testWidgets('a glow paints a soft halo along the '
        "shown ring and never changes the child's layout size", (tester) async {
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(_ring(state: FullWidgetState.focused));
        final size = tester.getSize(find.byType(_Probe));

        await tester.pumpWidget(
          _ring(
            state: FullWidgetState.focused,
            customStyle: const StratumFocusBorderStyle(
              glow: WidgetStatePropertyAll([
                BoxShadow(color: Color(0xFF0000FF), blurRadius: 6),
              ]),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final [halo] = _glow(tester);
        expect(halo.style, PaintingStyle.stroke);
        expect(halo.color, isSameColorAs(const Color(0xFF0000FF)));
        expect(tester.getSize(find.byType(_Probe)), size);
      } finally {
        debugDisableShadows = true;
      }
    });
  });

  group('StratumFocusBorder glow with an inner layer', () {
    testWidgets('an inner-marked glow layer paints no halo outside the '
        'ring', (tester) async {
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(
          _ring(
            state: FullWidgetState.focused,
            customStyle: const StratumFocusBorderStyle(
              glow: WidgetStatePropertyAll([
                StratumInnerShadow(color: Color(0xFF0000FF), blurRadius: 6),
              ]),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_glow(tester), isEmpty);
      } finally {
        debugDisableShadows = true;
      }
    });
  });

  group('StratumFocusBorder refuses a hidden ring', () {
    for (final (name, style, field) in [
      (
        'a width of 0',
        const StratumFocusBorderStyle(width: WidgetStatePropertyAll(0)),
        'StratumFocusBorderStyle.width',
      ),
      (
        'a fully transparent color',
        const StratumFocusBorderStyle(
          color: WidgetStatePropertyAll(Color(0x00FF0000)),
        ),
        'StratumFocusBorderStyle.color',
      ),
    ]) {
      testWidgets('$name at level 1 or 3 fails a debug '
          'assert naming the field', (tester) async {
        await tester.pumpWidget(
          _ring(state: FullWidgetState.focused, customStyle: style),
        );
        expect(
          tester.takeException(),
          isA<FlutterError>().having(
            (error) => error.message,
            'message',
            contains(field),
          ),
        );

        await tester.pumpWidget(
          _ring(
            state: FullWidgetState.focused,
            parts: {StratumFocusBorder: style},
          ),
        );
        expect(
          tester.takeException(),
          isA<FlutterError>().having(
            (error) => error.message,
            'message',
            contains(field),
          ),
        );
      });
    }

    testWidgets('an inside ring checks both shown states; '
        'an outside ring checks focused only', (tester) async {
      const hoveredZero = WidgetStateProperty<double?>.fromMap({
        WidgetState.hovered: 0,
        WidgetState.focused: 2,
      });
      await tester.pumpWidget(
        _ring(customStyle: _inside.copyWith(width: hoveredZero)),
      );
      expect(tester.takeException(), isA<FlutterError>());

      await tester.pumpWidget(
        _ring(customStyle: const StratumFocusBorderStyle(width: hoveredZero)),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a per-state width for the '
        'focused look only builds in every state of an outside ring', (
      tester,
    ) async {
      const style = StratumFocusBorderStyle(
        width: WidgetStateProperty.fromMap({WidgetState.focused: 4}),
      );
      for (final state in [FullWidgetState.normal, FullWidgetState.hovered]) {
        await tester.pumpWidget(_ring(state: state, customStyle: style));
        expect(tester.takeException(), isNull, reason: '$state');
      }

      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, customStyle: style),
      );
      await tester.pumpAndSettle();
      expect(_painted(tester).outer, _rrect(-6, -6, 46, 26, 16));
    });
  });

  group('StratumFocusBorder reach', () {
    testWidgets('an outside ring reaches its gap plus its '
        "width, plus a second ring's width when one is set", (tester) async {
      double? reach;
      Widget host({
        Map<Type, Object> parts = const {},
        StratumFocusBorderStyle? customStyle,
      }) => themedHost(
        StratumComponentDefaults(
          styles: const {},
          parts: parts,
          child: Builder(
            builder: (context) {
              reach = focusBorderOutsideReach(
                context,
                customStyle: customStyle,
              );
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pumpWidget(host());
      expect(reach, 5);

      await tester.pumpWidget(
        host(
          parts: const {
            StratumFocusBorder: StratumFocusBorderStyle(
              width: WidgetStatePropertyAll(4),
            ),
          },
        ),
      );
      expect(reach, 6);

      await tester.pumpWidget(
        host(
          customStyle: const StratumFocusBorderStyle(
            gap: WidgetStatePropertyAll(1),
            secondRing: WidgetStatePropertyAll((
              color: Color(0xFF00FF00),
              width: null,
            )),
          ),
        ),
      );
      expect(reach, 7);

      await tester.pumpWidget(
        host(
          customStyle: const StratumFocusBorderStyle(
            secondRing: WidgetStatePropertyAll((
              color: Color(0xFF00FF00),
              width: 2,
            )),
            glow: WidgetStatePropertyAll([BoxShadow(blurRadius: 40)]),
          ),
        ),
      );
      expect(reach, 7);
    });

    testWidgets('an inside-placed host style reaches '
        'nothing past its child, not the outside floor', (tester) async {
      double? reach;
      await tester.pumpWidget(
        themedHost(
          Builder(
            builder: (context) {
              reach = focusBorderOutsideReach(
                context,
                customStyle: const StratumFocusBorderStyle(
                  placement: StratumFocusBorderPlacement.inside,
                ),
              );
              return const SizedBox();
            },
          ),
        ),
      );

      // An inside ring paints at `strokeAlignInside` and never protrudes
      // past the child, not the outside floor (gap 2 + width 3 = 5) that
      // ignoring the merged placement would read.
      expect(reach, 0);
    });

    testWidgets('no Stratum theme above, no reach', (tester) async {
      double? reach;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            reach = focusBorderOutsideReach(context);
            return const SizedBox();
          },
        ),
      );
      expect(reach, 0);
    });
  });

  group('StratumFocusBorder motion', () {
    testWidgets("the ring fades over the theme's fast level on its "
        'standard curve', (tester) async {
      final theme = motionTheme(
        fast: const Duration(milliseconds: 100),
        standard: const StratumNamedCurve('easeIn'),
      );
      await tester.pumpWidget(_ring(theme: theme));
      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, theme: theme),
      );

      // _Looks is private to focus_border.dart, so the test reads the
      // TweenAnimationBuilder by its raw, unparameterized type: duration
      // and curve come from ImplicitlyAnimatedWidget, not the type
      // argument.
      final builder = tester.widget<TweenAnimationBuilder>(
        find.byWidgetPredicate((widget) => widget is TweenAnimationBuilder),
      );
      expect(builder.duration, const Duration(milliseconds: 100));
      expect(builder.curve, Curves.easeIn);
      expect(_painted(tester).color.a, 0);

      await tester.pump(const Duration(milliseconds: 50));
      final half = _painted(tester).color.a;
      expect(half, greaterThan(0));
      expect(half, lessThan(1));

      await tester.pump(const Duration(milliseconds: 50));
      expect(_painted(tester).color, isSameColorAs(_colors.border.subtle.blue));
    });

    testWidgets('a state flip before the fade settles continues smoothly '
        'from the live value, not a restart', (tester) async {
      await tester.pumpWidget(_ring());
      await tester.pumpWidget(_ring(state: FullWidgetState.focused));
      await tester.pump(const Duration(milliseconds: 60));
      final rising = _painted(tester).color.a;
      expect(rising, greaterThan(0));
      expect(rising, lessThan(1));

      await tester.pumpWidget(_ring());
      expect(_painted(tester).color.a, moreOrLessEquals(rising));

      await tester.pump(const Duration(milliseconds: 20));
      expect(_painted(tester).color.a, lessThan(rising));
    });
  });

  group('StratumFocusBorder layout', () {
    testWidgets('no style, state, placement, or width changes the '
        "child's layout size, position, or State", (tester) async {
      await tester.pumpWidget(_ring());
      final probe = tester.state(find.byType(_Probe));
      final origin = tester.getTopLeft(find.byType(_Probe));

      for (final placement in StratumFocusBorderPlacement.values) {
        for (final state in [
          FullWidgetState.normal,
          FullWidgetState.hovered,
          FullWidgetState.focused,
        ]) {
          for (final insideEdge in [false, true]) {
            for (final width in [null, 8.0]) {
              await tester.pumpWidget(
                _ring(
                  state: state,
                  insideEdge: insideEdge,
                  customStyle: StratumFocusBorderStyle(
                    placement: placement,
                    width: width == null ? null : WidgetStatePropertyAll(width),
                  ),
                ),
              );
              await tester.pump(const Duration(milliseconds: 60));
              final why = '$placement $state $insideEdge $width';
              expect(
                tester.state(find.byType(_Probe)),
                same(probe),
                reason: why,
              );
              expect(
                tester.getSize(find.byType(StratumFocusBorder)),
                const Size(40, 20),
                reason: why,
              );
              expect(
                tester.getTopLeft(find.byType(_Probe)),
                origin,
                reason: why,
              );
            }
          }
        }
      }
    });
  });

  group('StratumFocusBorder contrast', () {
    for (final (mode, theme) in [
      ('light', defaultThemeSet.light),
      ('dark', defaultThemeSet.dark!),
    ]) {
      testWidgets('in the package default $mode theme the outside '
          'ring paints border.subtle.blue and the inside ring '
          'border.default.normal', (tester) async {
        await tester.pumpWidget(
          _ring(state: FullWidgetState.focused, theme: theme),
        );
        await tester.pumpAndSettle();
        expect(
          _painted(tester).color,
          isSameColorAs(theme.color.border.subtle.blue),
        );
        expect(
          theme.color.border.subtle.blue,
          isSameColorAs(
            mode == 'light' ? const Color(0xFF8EC5FF) : const Color(0xFF193CB8),
          ),
        );

        await tester.pumpWidget(
          _ring(
            customStyle: _inside,
            state: FullWidgetState.focused,
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _painted(tester).color,
          isSameColorAs(theme.color.border.defaults.normal),
        );
      });
    }

    testWidgets('swapping the theme while focused lerps the ring color, '
        'not a pop', (tester) async {
      final light = defaultThemeSet.light;
      final dark = defaultThemeSet.dark!;
      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, theme: light),
      );
      await tester.pumpAndSettle();
      expect(
        _painted(tester).color,
        isSameColorAs(light.color.border.subtle.blue),
      );

      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, theme: dark),
      );
      await tester.pump(const Duration(milliseconds: 60));
      final mid = _painted(tester).color;
      expect(mid, isNot(isSameColorAs(light.color.border.subtle.blue)));
      expect(mid, isNot(isSameColorAs(dark.color.border.subtle.blue)));

      await tester.pumpAndSettle();
      expect(
        _painted(tester).color,
        isSameColorAs(dark.color.border.subtle.blue),
      );
    });
  });

  group('StratumFocusBorder accessibility gate', () {
    testWidgets('keyboard and focus: the focused ring paints and the idle '
        'ring does not', (tester) async {
      await tester.pumpWidget(_ring());
      await tester.pumpAndSettle();
      expect(_hidden(tester), isTrue);
      final idle = _painted(tester).color;

      await tester.pumpWidget(_ring(state: FullWidgetState.focused));
      await tester.pumpAndSettle();
      expect(_hidden(tester), isFalse);
      expect(_painted(tester).color, isNot(isSameColorAs(idle)));
    });

    testWidgets(
      'screen reader: the ring owns no node; its child reads unchanged',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final child = Semantics(
          label: 'Save',
          button: true,
          child: const SizedBox(width: 40, height: 20),
        );
        await tester.pumpWidget(
          _ring(state: FullWidgetState.focused, child: child),
        );

        expect(
          tester.getSemantics(find.byType(SizedBox).last),
          isSemantics(label: 'Save', isButton: true),
        );
        semantics.dispose();
      },
    );

    for (final (name, fromMediaQuery) in [
      ('MediaQuery.disableAnimations', true),
      ('the platform reduceMotion flag', false),
    ]) {
      testWidgets('reduced motion: under $name the ring, its '
          'second ring, and its glow take their new look at once', (
        tester,
      ) async {
        // debugDisableShadows, on by default in tests, drops the
        // maskFilter _glow reads.
        debugDisableShadows = false;
        try {
          const style = StratumFocusBorderStyle(
            secondRing: WidgetStatePropertyAll((
              color: Color(0xFF00FF00),
              width: null,
            )),
            glow: WidgetStatePropertyAll([
              BoxShadow(color: Color(0xFF0000FF), blurRadius: 6),
            ]),
          );
          Widget host(FullWidgetState state) => MediaQuery(
            data: MediaQueryData(
              disableAnimations: fromMediaQuery,
              reduceMotion: !fromMediaQuery,
            ),
            child: _ring(state: state, customStyle: style),
          );
          await tester.pumpWidget(host(FullWidgetState.normal));

          await tester.pumpWidget(host(FullWidgetState.focused));
          final [second, first] = _rings(tester);
          expect(first.color, isSameColorAs(_colors.border.subtle.blue));
          expect(second.color, isSameColorAs(const Color(0xFF00FF00)));
          expect(_glow(tester).single.color.a, 1);

          await tester.pumpWidget(host(FullWidgetState.normal));
          expect(_rings(tester).every((ring) => ring.color.a == 0), isTrue);
          expect(_glow(tester).single.color.a, 0);
        } finally {
          debugDisableShadows = true;
        }
      });
    }

    testWidgets('contrast and labels: an app-wide focus style color '
        'replaces the token that fails 3:1', (tester) async {
      const strong = Color(0xFF1D4ED8);
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          theme: defaultThemeSet.light,
          parts: const {
            StratumFocusBorder: StratumFocusBorderStyle(
              color: WidgetStatePropertyAll(strong),
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(_painted(tester).color, isSameColorAs(strong));
    });

    Widget highContrast(Widget child) => StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      highContrast: StratumHighContrastMode.on,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    );

    testWidgets(
      'contrast in every theme: under high contrast the ring paints the '
      'high-contrast token, and an app-wide focus style still shows its '
      'own color',
      (tester) async {
        await tester.pumpWidget(
          highContrast(
            const StratumFocusBorder(
              state: FullWidgetState.focused,
              child: _Probe(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final contrast = defaultThemeSet.highContrastLight!;
        expect(
          _painted(tester).color,
          isSameColorAs(contrast.focus.outsideColor),
        );

        const own = Color(0xFF7C3AED);
        await tester.pumpWidget(
          highContrast(
            const StratumComponentDefaults(
              styles: {},
              parts: {
                StratumFocusBorder: StratumFocusBorderStyle(
                  color: WidgetStatePropertyAll(own),
                ),
              },
              child: StratumFocusBorder(
                state: FullWidgetState.focused,
                child: _Probe(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(_painted(tester).color, isSameColorAs(own));
      },
    );

    testWidgets(
      'color-only meaning: focus shows as an outline shape under high '
      'contrast, not a color change alone',
      (tester) async {
        await tester.pumpWidget(
          highContrast(
            const StratumFocusBorder(
              state: FullWidgetState.focused,
              borderRadius: _radius,
              child: _Probe(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final ring = _painted(tester);
        expect(ring.color.a, greaterThan(0));
        expect(ring.outer, _rrect(-5, -5, 45, 25, 15));
      },
    );

    testWidgets("theme look: the ring follows the theme's focus group with no "
        'focus style set', (tester) async {
      const teal = Color(0xFF0D9488);
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          theme: fakeTheme.copyWith(
            focus: fakeTheme.focus.copyWith(outsideColor: teal, outsideGap: 4),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ring = _painted(tester);
      expect(ring.color, isSameColorAs(teal));
      expect(ring.inner, _rrect(-4, -4, 44, 24, 14));
    });

    // Custom style, one test per field of StratumFocusBorderStyle: the field
    // shows, and a second probed field keeps the theme default.
    testWidgets('custom style: color', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          customStyle: const StratumFocusBorderStyle(
            color: WidgetStatePropertyAll(_red),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final ring = _painted(tester);
      expect(ring.color, isSameColorAs(_red));
      expect(ring.outer, _rrect(-5, -5, 45, 25, 15));
    });

    testWidgets('custom style: width', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          customStyle: const StratumFocusBorderStyle(
            width: WidgetStatePropertyAll(4),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final ring = _painted(tester);
      expect(ring.outer, _rrect(-6, -6, 46, 26, 16));
      expect(ring.color, isSameColorAs(_colors.border.subtle.blue));
    });

    testWidgets('custom style: gap', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          customStyle: const StratumFocusBorderStyle(
            gap: WidgetStatePropertyAll(6),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final ring = _painted(tester);
      expect(ring.inner, _rrect(-6, -6, 46, 26, 16));
      expect(ring.color, isSameColorAs(_colors.border.subtle.blue));
    });

    testWidgets('custom style: radius', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          customStyle: const StratumFocusBorderStyle(
            radius: WidgetStatePropertyAll(
              BorderRadius.all(Radius.circular(4)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final ring = _painted(tester);
      expect(ring.inner, _rrect(-2, -2, 42, 22, 6));
      expect(ring.color, isSameColorAs(_colors.border.subtle.blue));
    });

    testWidgets('custom style: placement', (tester) async {
      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, customStyle: _inside),
      );
      await tester.pumpAndSettle();
      final ring = _painted(tester);
      expect(ring.outer, _rrect(0, 0, 40, 20, 10));
      expect(ring.color, isSameColorAs(_colors.border.defaults.normal));
    });

    testWidgets('custom style: motion', (tester) async {
      Widget host(FullWidgetState state) => _ring(
        state: state,
        customStyle: const StratumFocusBorderStyle(
          motion: WidgetStatePropertyAll(
            AnimationStyle(
              duration: Duration(milliseconds: 400),
              curve: Curves.easeInOutSine,
            ),
          ),
        ),
      );
      await tester.pumpWidget(host(FullWidgetState.normal));
      await tester.pumpWidget(host(FullWidgetState.focused));
      // The theme's fast level would have settled by now.
      await tester.pump(const Duration(milliseconds: 200));
      expect(_painted(tester).color.a, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_painted(tester).color, isSameColorAs(_colors.border.subtle.blue));
    });

    testWidgets('custom style: secondRing', (tester) async {
      await tester.pumpWidget(
        _ring(
          state: FullWidgetState.focused,
          customStyle: const StratumFocusBorderStyle(
            secondRing: WidgetStatePropertyAll((color: _red, width: null)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final [second, first] = _rings(tester);
      expect(second.color, isSameColorAs(_red));
      expect(first.color, isSameColorAs(_colors.border.subtle.blue));
    });

    testWidgets('custom style: glow', (tester) async {
      // debugDisableShadows, on by default in tests, drops the maskFilter
      // _glow reads.
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(
          _ring(
            state: FullWidgetState.focused,
            customStyle: const StratumFocusBorderStyle(
              glow: WidgetStatePropertyAll([
                BoxShadow(color: _red, blurRadius: 6),
              ]),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(_glow(tester).single.color, isSameColorAs(_red));
        expect(
          _painted(tester).color,
          isSameColorAs(_colors.border.subtle.blue),
        );
      } finally {
        debugDisableShadows = true;
      }
    });
  });

  group('StratumFocusBorder in a modal layout', () {
    const radius16 = StratumFocusBorderStyle(
      radius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(16))),
    );
    const radius32 = StratumFocusBorderStyle(
      radius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(32))),
    );

    testWidgets('a ring whose focus style sets a radius bends from that '
        'radius near a modal corner, and keeps a radius rounder than the '
        'corner needs', (tester) async {
      // 12 px from both edges of a 40 px corner, a corner needs 28 px.
      await tester.pumpWidget(_ringInModal(customStyle: radius16));
      await tester.pump();
      var ring = _bentRing(tester);
      expect(ring.inner.tlRadius, const Radius.circular(28 + 2));
      expect(ring.inner.trRadius, const Radius.circular(16 + 2));

      await tester.pumpWidget(_ringInModal(customStyle: radius32));
      await tester.pumpAndSettle();
      ring = _bentRing(tester);
      expect(ring.inner.tlRadius, const Radius.circular(32 + 2));
    });

    testWidgets('outside a modal layout a focus style radius wins over the '
        'child radius as before', (tester) async {
      await tester.pumpWidget(
        _ring(state: FullWidgetState.focused, customStyle: radius16),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BentRadius), findsNothing);
      expect(_painted(tester).inner, _rrect(-2, -2, 42, 22, 18));
    });

    testWidgets('an outside ring on a part flush with the modal side draws '
        'on the part inner edge, where the clip never hides it', (
      tester,
    ) async {
      const red = StratumFocusBorderStyle(color: WidgetStatePropertyAll(_red));
      await tester.pumpWidget(
        _ringInModal(inset: const Offset(0, 100), customStyle: red),
      );
      await tester.pump();

      final ring = _bentRing(tester);
      expect(ring.outer, _rrect(0, 0, 100, 64, 8));
      expect(ring.inner, _rrect(3, 3, 97, 61, 5));
      final part = tester.getRect(find.byKey(_partKey));
      expect(
        await _pixelAt(tester, part.centerLeft + const Offset(1, 0)),
        isSameColorAs(_red),
      );
    });

    testWidgets('an outside ring away from the modal edges stays around the '
        'part after the gap', (tester) async {
      await tester.pumpWidget(_ringInModal(inset: const Offset(60, 100)));
      await tester.pump();
      expect(_bentRing(tester).inner, _rrect(-2, -2, 102, 66, 10));
    });

    testWidgets('a ring on a part the modal clip trims follows the trimmed '
        'outline inside the modal curve', (tester) async {
      const red = StratumFocusBorderStyle(color: WidgetStatePropertyAll(_red));
      // A 40 px tall part flush with the side, 20 px below the top of a
      // 54 px corner, caps at 20 px, rounder than its half side allows.
      await tester.pumpWidget(
        _ringInModal(
          inset: const Offset(0, 20),
          corners: 54,
          height: 40,
          customStyle: red,
        ),
      );
      await tester.pump();

      final part = tester.getRect(find.byKey(_partKey));
      final surface = part.topLeft - const Offset(0, 20);
      // 10 px down the part the modal curve lies 5.6 px in from the side;
      // the ring strokes the 3 px just inside it.
      expect(
        await _pixelAt(tester, surface + const Offset(7, 30)),
        isSameColorAs(_red),
      );
      // Lower down the side the ring keeps to the part's edge.
      expect(
        await _pixelAt(tester, part.centerLeft + const Offset(1, 10)),
        isSameColorAs(_red),
      );
      // Outside the curve the modal shows nothing.
      expect(
        await _pixelAt(tester, surface + const Offset(1, 21)),
        isNot(isSameColorAs(_red)),
      );
      expect(await _pixelAt(tester, part.center), isSameColorAs(_white));
    });

    testWidgets('under right-to-left text a ring at the start of a modal '
        'bends at the top-right corner it sits in', (tester) async {
      await tester.pumpWidget(_ringInModal(textDirection: TextDirection.rtl));
      await tester.pump();

      final ring = _bentRing(tester);
      expect(ring.inner.trRadius, const Radius.circular(28 + 2));
      expect(ring.inner.tlRadius, const Radius.circular(8 + 2));
    });

    testWidgets('under right-to-left text a ring on a part the modal clip '
        'trims follows the trimmed outline at the top-right corner', (
      tester,
    ) async {
      const red = StratumFocusBorderStyle(color: WidgetStatePropertyAll(_red));
      await tester.pumpWidget(
        _ringInModal(
          inset: const Offset(0, 20),
          corners: 54,
          height: 40,
          customStyle: red,
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump();

      final part = tester.getRect(find.byKey(_partKey));
      final surface = part.topRight - const Offset(0, 20);
      expect(
        await _pixelAt(tester, surface + const Offset(-7.5, 30)),
        isSameColorAs(_red),
      );
      expect(
        await _pixelAt(tester, part.centerRight + const Offset(-1.5, 10)),
        isSameColorAs(_red),
      );
      expect(
        await _pixelAt(tester, surface + const Offset(-1.5, 21)),
        isNot(isSameColorAs(_red)),
      );
    });

    testWidgets('a ring on a part the modal clip trims paints without a '
        'save layer when one opaque band shows', (tester) async {
      const red = StratumFocusBorderStyle(color: WidgetStatePropertyAll(_red));
      await tester.pumpWidget(
        _ringInModal(
          inset: const Offset(0, 20),
          corners: 54,
          height: 40,
          customStyle: red,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.renderObject(find.byType(StratumFocusBorder)),
        isNot(paints..something((method, arguments) => method == #saveLayer)),
      );
      final part = tester.getRect(find.byKey(_partKey));
      expect(
        await _pixelAt(tester, part.centerLeft + const Offset(1, 10)),
        isSameColorAs(_red),
      );
    });

    testWidgets('a translucent ring over a second ring on a part the modal '
        'clip trims blends with the part, never with the second ring', (
      tester,
    ) async {
      const halfRed = Color(0x80FF0000);
      await tester.pumpWidget(
        _ringInModal(
          inset: const Offset(0, 20),
          corners: 54,
          height: 40,
          customStyle: const StratumFocusBorderStyle(
            color: WidgetStatePropertyAll(halfRed),
            secondRing: WidgetStatePropertyAll((color: _blue, width: null)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final part = tester.getRect(find.byKey(_partKey));
      final band = await _pixelAt(
        tester,
        part.centerLeft + const Offset(1, 10),
      );
      final expected = Color.alphaBlend(halfRed, _white);
      expect(band.r, closeTo(expected.r, 0.02));
      expect(band.b, closeTo(expected.b, 0.02));
    });

    testWidgets('a ring near a modal corner takes a pointer anywhere in its '
        'box, as it does outside a modal layout', (tester) async {
      await tester.pumpWidget(_ringInModal());
      await tester.pump();
      final ring = tester.renderObject<RenderBox>(
        find
            .descendant(
              of: find.byType(StratumFocusBorder),
              matching: find.byType(BentRadius),
            )
            .first,
      );

      // The box's very corner, outside both its own and its bent radius,
      // over a child that hits nothing.
      expect(
        ring.hitTest(BoxHitTestResult(), position: const Offset(0.5, 0.5)),
        isTrue,
      );
    });

    testWidgets('a ring around a pill near a modal corner, which would cross '
        'the curve, draws on the pill inner edge', (tester) async {
      // A 32 px tall pill 8 px from both edges of a 40 px corner: a ring
      // 2 px out and 3 px wide would pass the curve by about 3 px.
      await tester.pumpWidget(
        _ringInModal(
          inset: const Offset(8, 8),
          part: const StratumFocusBorder(
            state: FullWidgetState.focused,
            borderRadius: BorderRadius.all(Radius.circular(999)),
            customStyle: StratumFocusBorderStyle(
              color: WidgetStatePropertyAll(_red),
            ),
            child: SizedBox(key: _partKey, width: 100, height: 32),
          ),
        ),
      );
      await tester.pump();

      final part = tester.getRect(find.byKey(_partKey));
      expect(
        await _pixelAt(tester, part.centerLeft + const Offset(1, 0)),
        isSameColorAs(_red),
      );
      expect(
        await _pixelAt(tester, part.centerLeft + const Offset(-4, 0)),
        isNot(isSameColorAs(_red)),
      );
    });

    testWidgets('a ring moved into a modal corner by layout alone, behind a '
        'repaint boundary, bends with its fill in that frame', (tester) async {
      const red = StratumFocusBorderStyle(
        color: WidgetStatePropertyAll(_red),
        radius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(20))),
      );
      final top = ValueNotifier<double>(100);
      addTearDown(top.dispose);
      await tester.pumpWidget(
        _ringInModal(
          inset: const Offset(12, 0),
          part: ValueListenableBuilder<double>(
            valueListenable: top,
            builder: (context, value, child) => Padding(
              padding: EdgeInsets.only(top: value),
              child: child,
            ),
            child: const RepaintBoundary(
              child: StratumFocusBorder(
                state: FullWidgetState.focused,
                borderRadius: BorderRadius.all(Radius.circular(8)),
                customStyle: red,
                child: ContainerLayout(
                  key: _partKey,
                  style: WidgetStyle(
                    width: 100,
                    height: 64,
                    backgroundColor: _blue,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      top.value = 12;
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      final part = tester.getRect(find.byKey(_partKey));
      // The ring now rounds 28 px plus its gap: its stroke crosses the
      // corner's diagonal 5 px in, where a 20 px ring would leave white.
      expect(
        await _pixelAt(tester, part.topLeft + const Offset(5, 5)),
        isSameColorAs(_red),
      );
      expect(
        await _pixelAt(tester, part.topLeft + const Offset(3, 3)),
        isSameColorAs(_white),
      );
      // The fill bent to 28 px too.
      expect(
        await _pixelAt(tester, part.topLeft + const Offset(9, 9)),
        isSameColorAs(_blue),
      );
      expect(
        await _pixelAt(tester, part.topLeft + const Offset(7, 7)),
        isNot(isSameColorAs(_blue)),
      );
    });
  });
}
