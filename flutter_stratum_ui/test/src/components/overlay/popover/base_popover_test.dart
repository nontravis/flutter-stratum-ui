import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/base_popover.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart'
    show StratumColorTokens;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

const _childSize = Size(240, 160);
const _scanStep = 0.25;
const _tailWidth = 18.0;
const _tailHeight = 8.0;

Finder get _subject => find.byType(StratumBasePopover);

Finder get _shape => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is DecoratedBox && widget.decoration is ShapeDecoration,
  ),
);

Widget _box({double height = 160}) =>
    SizedBox(width: _childSize.width, height: height);

Widget _widget({
  Widget? child,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
  double? customWidth,
  ThemeMode? themeMode,
}) => StratumBasePopover(
  tailSide: tailSide,
  tailOffset: tailOffset,
  customWidth: customWidth,
  themeMode: themeMode,
  child: child ?? _box(),
);

/// [child] under the package default themes, in [mode] and [direction].
Widget _themeHost(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  TextDirection direction = TextDirection.ltr,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  highContrast: highContrast,
  child: Directionality(
    textDirection: direction,
    child: Center(child: child),
  ),
);

/// [child] on the page background of [theme], so text contrast reads
/// against the surface an app paints behind the shell.
Widget _pageHost(Widget child, StratumThemeData theme) => themedHost(
  ColoredBox(color: theme.color.background.defaults.normal, child: child),
  theme: theme,
);

/// Text in the theme's own body style, which draws real glyph shapes.
Widget _label() => Builder(
  builder: (context) => Text(
    'Content',
    textDirection: TextDirection.ltr,
    style: StratumTextStyle.body.build(context),
  ),
);

/// Whether the shell painted a path that [test] accepts.
PaintPattern _paintsPath(bool Function(Paint paint) test) =>
    paints..something((method, arguments) {
      if (method != #drawPath) return false;
      return test(arguments.whereType<Paint>().single);
    });

ShapeDecoration _decoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_shape).decoration as ShapeDecoration;

OverlayBubbleBorder _border(WidgetTester tester) =>
    _decoration(tester).shape as OverlayBubbleBorder;

StratumTheme _theme(WidgetTester tester) =>
    StratumTheme.of(tester.element(_subject));

Path _outline(WidgetTester tester, TextDirection direction) => _border(tester)
    .getOuterPath(
      Offset.zero & tester.getSize(_subject),
      textDirection: direction,
    );

/// The centre, along the edge, of the tail that [path] draws on the physical
/// [edge] of a box of [size], read at half the tail's height from the edge;
/// null when no tail-sized run of the path lies there.
double? _tailCentre(Path path, Size size, AxisDirection edge) {
  const depth = _tailHeight / 2;
  final horizontal = edge == AxisDirection.up || edge == AxisDirection.down;
  final length = horizontal ? size.width : size.height;
  final hits = <double>[];
  for (var along = 0.0; along <= length; along += _scanStep) {
    final point = switch (edge) {
      AxisDirection.up => Offset(along, depth),
      AxisDirection.down => Offset(along, size.height - depth),
      AxisDirection.left => Offset(depth, along),
      AxisDirection.right => Offset(size.width - depth, along),
    };
    if (path.contains(point)) hits.add(along);
  }
  if (hits.isEmpty) return null;
  // A run wider than the tail is the bubble's body, not a tail.
  if (hits.last - hits.first > _tailWidth) return null;
  return (hits.first + hits.last) / 2;
}

AxisDirection _physicalEdge(StratumOverlaySide side, TextDirection direction) {
  final rtl = direction == TextDirection.rtl;
  return switch (side) {
    StratumOverlaySide.top => AxisDirection.up,
    StratumOverlaySide.bottom => AxisDirection.down,
    StratumOverlaySide.start => rtl ? AxisDirection.right : AxisDirection.left,
    StratumOverlaySide.end => rtl ? AxisDirection.left : AxisDirection.right,
  };
}

void main() {
  group('StratumBasePopover', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('draws the shell fill, stroke, radius, and shadow from the '
          '${mode.name} theme', (tester) async {
        await tester.pumpWidget(_themeHost(_widget(), mode: mode));
        final theme = _theme(tester);
        final decoration = _decoration(tester);
        final border = _border(tester);
        expect(
          decoration.color,
          isSameColorAs(theme.color.background.control.popover),
        );
        expect(
          border.side.color,
          isSameColorAs(theme.color.border.defaults.normal),
        );
        expect(border.side.width, 0.5);
        expect(border.radius, BorderRadius.circular(theme.radius.xl3));
        expect(decoration.shadows, theme.shadow.level3);
        expect(
          tester.renderObject(_shape),
          _paintsPath(
            (paint) =>
                paint.style == PaintingStyle.fill &&
                paint.color.toARGB32() ==
                    theme.color.background.control.popover.toARGB32(),
          ),
        );
      });
    }

    for (final side in StratumOverlaySide.values) {
      for (final direction in TextDirection.values) {
        for (final offset in [0.25, 0.5, 0.75]) {
          testWidgets(
            'draws the tail on the ${side.name} side at $offset of the edge '
            'under ${direction.name}',
            (tester) async {
              await tester.pumpWidget(
                _themeHost(
                  _widget(tailSide: side, tailOffset: offset),
                  direction: direction,
                ),
              );
              final size = tester.getSize(_subject);
              final path = _outline(tester, direction);
              final edge = _physicalEdge(side, direction);
              final horizontal =
                  edge == AxisDirection.up || edge == AxisDirection.down;
              final length = horizontal ? size.width : size.height;
              expect(
                _tailCentre(path, size, edge),
                closeTo(length * offset, 0.5),
              );
              for (final other in AxisDirection.values.where(
                (each) => each != edge,
              )) {
                expect(_tailCentre(path, size, other), isNull);
              }
            },
          );
        }
      }
    }

    testWidgets('draws no tail without a side', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final size = tester.getSize(_subject);
      final path = _outline(tester, TextDirection.ltr);
      expect(size, _childSize);
      expect(path.getBounds(), Offset.zero & size);
      for (final corner in [
        const Offset(0.5, 0.5),
        Offset(size.width - 0.5, 0.5),
        Offset(0.5, size.height - 0.5),
        Offset(size.width - 0.5, size.height - 0.5),
      ]) {
        expect(path.contains(corner), isFalse);
      }
    });

    testWidgets('a taller child gives a taller shell', (tester) async {
      await tester.pumpWidget(_themeHost(_widget(child: _box())));
      final short = tester.getSize(_subject).height;
      await tester.pumpWidget(_themeHost(_widget(child: _box(height: 240))));
      expect(tester.getSize(_subject).height, short + 80);
    });

    testWidgets('keeps the tail outside the child on its side', (tester) async {
      await tester.pumpWidget(
        _themeHost(_widget(tailSide: StratumOverlaySide.bottom)),
      );
      expect(tester.getSize(_subject).height, _childSize.height + _tailHeight);
      expect(tester.getSize(_subject).width, _childSize.width);
    });

    testWidgets(
      'draws the tail 8 px below the body and 18 px wide at its base',
      (tester) async {
        await tester.pumpWidget(
          _themeHost(_widget(tailSide: StratumOverlaySide.bottom)),
        );
        final size = tester.getSize(_subject);
        final path = _outline(tester, TextDirection.ltr);
        expect(size.height, _childSize.height + 8);
        var apex = 0.0;
        for (var y = 0.0; y < size.height + 1; y += 0.05) {
          if (path.contains(Offset(size.width / 2, y))) apex = y;
        }
        expect(apex, closeTo(size.height, 0.1));
        final row = size.height - 8 + 0.25;
        final hits = [
          for (var x = 0.0; x <= size.width; x += _scanStep)
            if (path.contains(Offset(x, row))) x,
        ];
        expect(hits.last - hits.first, closeTo(18, 1));
      },
    );

    testWidgets('a custom width sets the shell width', (tester) async {
      await tester.pumpWidget(_themeHost(_widget(customWidth: 320)));
      expect(tester.getSize(_subject).width, 320);
    });

    for (final side in [StratumOverlaySide.start, StratumOverlaySide.end]) {
      testWidgets('a custom width is the body width with the ${side.name} '
          'tail outside it', (tester) async {
        await tester.pumpWidget(
          _themeHost(_widget(tailSide: side, customWidth: 320)),
        );
        final size = tester.getSize(_subject);
        final path = _outline(tester, TextDirection.ltr);
        final row = size.height / 4;
        final body = [
          for (var x = 0.0; x <= size.width; x += _scanStep)
            if (path.contains(Offset(x, row))) x,
        ];
        expect(size.width, 320 + _tailHeight);
        expect(body.last - body.first, closeTo(320, 0.5));
        expect(
          _tailCentre(path, size, _physicalEdge(side, TextDirection.ltr)),
          isNotNull,
        );
      });
    }

    testWidgets('a custom width with a top tail adds only height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themeHost(_widget(tailSide: StratumOverlaySide.top, customWidth: 320)),
      );
      expect(
        tester.getSize(_subject),
        Size(320, _childSize.height + _tailHeight),
      );
    });

    testWidgets('the tail keeps clear of the rounded corners', (tester) async {
      await tester.pumpWidget(
        _themeHost(_widget(tailSide: StratumOverlaySide.top, tailOffset: 0)),
      );
      final centre = _tailCentre(
        _outline(tester, TextDirection.ltr),
        tester.getSize(_subject),
        AxisDirection.up,
      );
      expect(
        centre,
        greaterThanOrEqualTo(_theme(tester).radius.xl3 + _tailWidth / 2 - 0.5),
      );
    });

    for (final offset in [1.0, 1.5]) {
      testWidgets('the tail keeps clear of the end corner at offset $offset', (
        tester,
      ) async {
        await tester.pumpWidget(
          _themeHost(
            _widget(tailSide: StratumOverlaySide.top, tailOffset: offset),
          ),
        );
        final size = tester.getSize(_subject);
        final centre = _tailCentre(
          _outline(tester, TextDirection.ltr),
          size,
          AxisDirection.up,
        );
        expect(
          centre,
          closeTo(size.width - _theme(tester).radius.xl3 - _tailWidth / 2, 0.5),
        );
      });
    }
  });

  group('OverlayBubbleBorder', () {
    OverlayBubbleBorder narrow(double width) => OverlayBubbleBorder(
      radius: BorderRadius.circular(8),
      tailWidth: width,
      tailHeight: 6,
      tailSide: StratumOverlaySide.bottom,
    );

    test(
      'a tail just wider than the tip rounding still ends at its height',
      () {
        const box = Rect.fromLTWH(0, 0, 100, 50);
        final path = narrow(4.5)
            .getOuterPath(box, textDirection: TextDirection.ltr);
        var apex = 0.0;
        for (var y = 0.0; y < 60; y += 0.05) {
          if (path.contains(Offset(50, y))) {
            apex = y;
          }
        }
        expect(apex, closeTo(50, 0.1));
      },
    );

    test('a tail no wider than the tip rounding is refused', () {
      expect(() => narrow(4), throwsAssertionError);
    });
  });

  // The shell moves nothing, takes no gesture of its own, and has no custom
  // style, so the reduced motion, pointer and drag, and custom style rows
  // have no test.
  group('StratumBasePopover accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget(child: _label()), fakeTheme));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: the shell adds no focus node and its child keeps '
      'focus',
      (tester) async {
        final childFocus = FocusNode();
        addTearDown(childFocus.dispose);
        await tester.pumpWidget(
          _themeHost(
            _widget(
              child: Focus(
                focusNode: childFocus,
                autofocus: true,
                child: _box(),
              ),
            ),
          ),
        );
        expect(
          FocusManager.instance.rootScope.traversalDescendants.where(
            (node) => node is! FocusScopeNode,
          ),
          [childFocus],
        );
        expect(childFocus.hasPrimaryFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(childFocus.hasPrimaryFocus, isTrue);
      },
    );

    testWidgets(
      'text scale: twice the text size shows no overflow and grows the shell',
      (tester) async {
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _themeHost(
            _widget(
              tailSide: StratumOverlaySide.top,
              customWidth: 160,
              child: const Text(
                'A long line of popover content that wraps at a larger scale',
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        );
        await tester.pumpWidget(host(1));
        final normal = tester.getSize(_subject).height;
        await tester.pumpWidget(host(2));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).height, greaterThan(normal));
      },
    );

    testWidgets('target size: a child button keeps its size inside the shell', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _themeHost(
          _widget(
            child: Semantics(
              button: true,
              label: 'Action',
              onTap: () {},
              child: const SizedBox(key: Key('action'), width: 48, height: 48),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('action'))),
        const Size(48, 48),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets(
      "screen reader: the child's node reads unchanged under the shell",
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _themeHost(
            _widget(
              tailSide: StratumOverlaySide.bottom,
              child: Semantics(container: true, label: 'Field', child: _box()),
            ),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Field')),
          matchesSemantics(label: 'Field'),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await tester.pumpWidget(_pageHost(_widget(child: _label()), theme));
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    for (final (base, tokens) in [
      (defaultThemeSet.light, defaultThemeConfig.color.light),
      (defaultThemeSet.dark!, defaultThemeConfig.color.dark),
    ]) {
      testWidgets('color-only meaning: the bubble outline is drawn in the '
          'theme stroke color whatever its alpha', (tester) async {
        const stroke = Color(0xCC336699);
        final theme = base.copyWith(
          color: StratumColorTokens.fromMap({
            ...tokens,
            'border.default.normal': stroke,
          }),
        );
        await tester.pumpWidget(
          themedHost(
            _widget(tailSide: StratumOverlaySide.bottom),
            theme: theme,
          ),
        );
        expect(_border(tester).side.color, isSameColorAs(stroke));
        expect(
          tester.renderObject(_shape),
          _paintsPath(
            (paint) =>
                paint.style == PaintingStyle.stroke &&
                paint.color.toARGB32() == stroke.toARGB32(),
          ),
        );
      });
    }

    testWidgets(
      'color-only meaning: the bubble outline shows as a drawn stroke under '
      'high contrast',
      (tester) async {
        await tester.pumpWidget(
          _themeHost(
            _widget(tailSide: StratumOverlaySide.bottom),
            highContrast: StratumHighContrastMode.on,
          ),
        );
        final side = _border(tester).side;
        expect(side.width, greaterThan(0));
        expect(side.color.a, greaterThan(0));
        expect(
          tester.renderObject(_shape),
          _paintsPath(
            (paint) =>
                paint.style == PaintingStyle.stroke &&
                paint.color.toARGB32() == side.color.toARGB32(),
          ),
        );
      },
    );

    testWidgets('mouse cursor: no cursor of its own shows over the shell', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(withCursorSentinel(_widget())));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: tester.getCenter(_subject));
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        sentinelCursor,
      );
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final light = _decoration(tester).color!;
      await tester.pumpWidget(_themeHost(_widget(), mode: ThemeMode.dark));
      expect(_decoration(tester).color, isNot(isSameColorAs(light)));
    });
  });
}
