import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

const _boxWidth = 48.0;
const _boxHeight = 400.0;
const _hovered = SplitDividerState(hovered: true);
const _dragging = SplitDividerState(dragging: true);
const _focused = SplitDividerState(focused: true);
const _red = Color(0xFFFF0000);

StratumThemeData get _light => defaultThemeSet.light;

/// [state] and [handle] in a 48 x 400 box, the shape of a split's hit area.
Widget _divider({
  SplitDividerState state = const SplitDividerState(),
  StratumSideDividerHandle handle = StratumSideDividerHandle.center,
  WidgetStyle? customStyle,
}) => SizedBox(
  width: _boxWidth,
  height: _boxHeight,
  child: StratumSideDivider(
    state: state,
    handle: handle,
    customStyle: customStyle,
  ),
);

/// [child] under the package default's themes.
Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  highContrast: highContrast,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

Finder get _subject => find.byType(StratumSideDivider);

Finder get _parts =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout));

StyleDecoration _decoration(WidgetTester tester, [int index = 0]) {
  final box = find
      .descendant(of: _parts.at(index), matching: find.byType(DecoratedBox))
      .first;
  return tester.widget<DecoratedBox>(box).decoration as StyleDecoration;
}

/// The fill a pill or the line paints.
Color _color(WidgetTester tester, [int index = 0]) =>
    _decoration(tester, index).color!;

/// The opacity a part paints at; 1 when it builds no [Opacity].
double _opacity(WidgetTester tester, [int index = 0]) {
  final opacity = find.descendant(
    of: _parts.at(index),
    matching: find.byType(Opacity),
  );
  return opacity.evaluate().isEmpty
      ? 1
      : tester.widget<Opacity>(opacity.first).opacity;
}

/// The theme's `full` radius, read where the divider reads it.
double _fullRadius(WidgetTester tester) =>
    StratumTheme.of(tester.element(_subject)).radius.full;

Rect _box(WidgetTester tester) => tester.getRect(_subject);

void _expectColor(Color actual, Color expected) {
  expect(actual.a, closeTo(expected.a, 0.01));
  expect(actual.r, closeTo(expected.r, 0.01));
  expect(actual.g, closeTo(expected.g, 0.01));
  expect(actual.b, closeTo(expected.b, 0.01));
}

/// One number that moves with every channel of [color].
double _sum(Color color) => color.a + color.r + color.g + color.b;

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(_host(child));
  await tester.pumpAndSettle();
}

void main() {
  group('StratumSideDivider', () {
    testWidgets('center draws one pill 3 wide and 40 tall centered on the seam '
        'in the tertiary icon color', (tester) async {
      await _pump(tester, _divider());
      expect(_parts, findsOneWidget);
      final pill = tester.getRect(_parts);
      expect(pill.size, const Size(3, 40));
      expect(pill.center, _box(tester).center);
      _expectColor(_color(tester), _light.color.icon.defaults.tertiary);
      expect(
        _decoration(tester).borderRadius,
        BorderRadius.circular(_fullRadius(tester)),
      );
    });

    testWidgets('topBottom draws two pills 3 wide and 20 tall, flush with the '
        'top and the bottom', (tester) async {
      await _pump(tester, _divider(handle: StratumSideDividerHandle.topBottom));
      expect(_parts, findsNWidgets(2));
      final box = _box(tester);
      final top = tester.getRect(_parts.at(0));
      final bottom = tester.getRect(_parts.at(1));
      expect(top.size, const Size(3, 20));
      expect(bottom.size, const Size(3, 20));
      expect(top.top, box.top);
      expect(bottom.bottom, box.bottom);
      expect(top.center.dx, box.center.dx);
      expect(bottom.center.dx, box.center.dx);
    });

    for (final handle in [
      StratumSideDividerHandle.topBottom,
      StratumSideDividerHandle.topBottomHide,
    ]) {
      testWidgets('each end pill of $handle is square on the seam end it '
          'touches and fully rounded on its inner end', (tester) async {
        await _pump(tester, _divider(state: _focused, handle: handle));
        final full = Radius.circular(_fullRadius(tester));
        final ends = [
          BorderRadius.vertical(bottom: full),
          BorderRadius.vertical(top: full),
        ];
        for (final (index, radius) in ends.indexed) {
          final box = tester.renderObject(
            find
                .descendant(
                  of: _parts.at(index),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          final size = tester.getSize(_parts.at(index));
          expect(
            box,
            paints..rrect(rrect: radius.toRRect(Offset.zero & size)),
            reason: 'pill $index',
          );
        }
      });
    }

    testWidgets('divider draws one line 1 wide over the full height, centered, '
        'in the normal border color', (tester) async {
      await _pump(tester, _divider(handle: StratumSideDividerHandle.divider));
      expect(_parts, findsOneWidget);
      final line = tester.getRect(_parts);
      final box = _box(tester);
      expect(line.size, const Size(1, _boxHeight));
      expect(line.center, box.center);
      _expectColor(_color(tester), _light.color.border.defaults.normal);
    });

    testWidgets('hovered blends the strong hover overlay over the pill, and a '
        'hide handle keeps the plain tertiary color', (tester) async {
      final tertiary = _light.color.icon.defaults.tertiary;
      final blended = Color.alphaBlend(
        _light.color.state.hoverStrong,
        tertiary,
      );
      for (final handle in [
        StratumSideDividerHandle.center,
        StratumSideDividerHandle.topBottom,
      ]) {
        await _pump(tester, _divider(state: _hovered, handle: handle));
        _expectColor(_color(tester), blended);
      }
      for (final handle in [
        StratumSideDividerHandle.centerHide,
        StratumSideDividerHandle.topBottomHide,
      ]) {
        await _pump(tester, _divider(state: _hovered, handle: handle));
        _expectColor(_color(tester), tertiary);
      }
      await _pump(
        tester,
        _divider(state: _hovered, handle: StratumSideDividerHandle.divider),
      );
      _expectColor(_color(tester), _light.color.border.defaults.hover);
    });

    testWidgets('dragging wins over hovered: the pill takes the secondary icon '
        'color and the line the active border color', (tester) async {
      const both = SplitDividerState(hovered: true, dragging: true);
      await _pump(tester, _divider(state: both));
      _expectColor(_color(tester), _light.color.icon.defaults.secondary);
      await _pump(
        tester,
        _divider(state: both, handle: StratumSideDividerHandle.divider),
      );
      _expectColor(_color(tester), _light.color.border.defaults.active);
    });

    for (final (handle, count) in [
      (StratumSideDividerHandle.centerHide, 1),
      (StratumSideDividerHandle.topBottomHide, 2),
    ]) {
      testWidgets(
        'keyboard and focus: a hide handle paints no pill at rest and shows '
        'its pills while hovered, dragging, or focused ($handle)',
        (tester) async {
          await _pump(tester, _divider(handle: handle));
          expect(_parts, findsNWidgets(count));
          for (var i = 0; i < count; i++) {
            expect(_opacity(tester, i), 0);
          }
          for (final state in [_hovered, _dragging, _focused]) {
            await _pump(tester, _divider(state: state, handle: handle));
            for (var i = 0; i < count; i++) {
              expect(_opacity(tester, i), 1);
            }
          }
        },
      );
    }

    testWidgets(
      "a state change runs over the fast level on the default theme's "
      'ease-in-out sine curve',
      (tester) async {
        final from = _light.color.icon.defaults.tertiary;
        final to = Color.alphaBlend(_light.color.state.hoverStrong, from);
        await _pump(tester, _divider());
        await tester.pumpWidget(_host(_divider(state: _hovered)));
        const share = 0.25;
        final fast = StratumTheme.of(tester.element(_subject))
            .animation
            .fast
            .duration!;
        await tester.pump(
          Duration(microseconds: (fast.inMicroseconds * share).round()),
        );
        final eased = Curves.easeInOutSine.transform(share);
        final channel = _sum(_color(tester));
        expect(channel, closeTo(_sum(Color.lerp(from, to, eased)!), 0.002));
        expect(
          channel,
          isNot(closeTo(_sum(Color.lerp(from, to, share)!), 0.0005)),
        );
        expect(channel, isNot(closeTo(_sum(from), 0.0005)));
        expect(channel, isNot(closeTo(_sum(to), 0.0005)));
        await tester.pumpAndSettle();
        _expectColor(_color(tester), to);
      },
    );

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion a state change '
          'shows the new look after one pump', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host(Widget child) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(child),
        );
        final from = _light.color.icon.defaults.tertiary;
        final to = Color.alphaBlend(_light.color.state.hoverStrong, from);
        await tester.pumpWidget(host(_divider()));
        await tester.pumpAndSettle();
        await tester.pumpWidget(host(_divider(state: _hovered)));
        await tester.pump();
        _expectColor(_color(tester), to);
        await tester.pumpWidget(
          host(_divider(handle: StratumSideDividerHandle.centerHide)),
        );
        await tester.pumpAndSettle();
        await tester.pumpWidget(
          host(
            _divider(
              state: _hovered,
              handle: StratumSideDividerHandle.centerHide,
            ),
          ),
        );
        await tester.pump();
        expect(_opacity(tester), 1);
      });
    }

    const slow = WidgetStyle(
      animationStyle: AnimationStyle(duration: Duration(seconds: 1)),
    );
    for (final (name, style) in [
      ('a customStyle animationStyle', slow),
      (
        'a desktop window override of a customStyle animationStyle',
        const WidgetStyle().at(desktop: slow),
      ),
    ]) {
      testWidgets('reduced motion: $name does not bring the fade back', (
        tester,
      ) async {
        Widget host(Widget child) => MediaQuery(
          data: const MediaQueryData(
            size: Size(1280, 800),
            disableAnimations: true,
          ),
          child: _host(child),
        );
        final from = _light.color.icon.defaults.tertiary;
        final to = Color.alphaBlend(_light.color.state.hoverStrong, from);
        await tester.pumpWidget(host(_divider(customStyle: style)));
        await tester.pumpAndSettle();
        await tester.pumpWidget(
          host(_divider(state: _hovered, customStyle: style)),
        );
        await tester.pump();
        _expectColor(_color(tester), to);
        await tester.pumpWidget(
          host(
            _divider(
              handle: StratumSideDividerHandle.centerHide,
              customStyle: style,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.pumpWidget(
          host(
            _divider(
              state: _hovered,
              handle: StratumSideDividerHandle.centerHide,
              customStyle: style,
            ),
          ),
        );
        await tester.pump();
        expect(_opacity(tester), 1);
      });
    }

    testWidgets(
      'text scale: at twice the text size the divider renders with no overflow',
      (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _host(_divider()),
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('screen reader: the divider adds no semantics node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _divider(state: _hovered));
      expect(
        find.descendant(of: _subject, matching: find.byType(Semantics)),
        findsNothing,
      );
      // The nearest node above the divider holds no child node.
      expect(tester.getSemantics(_subject).hasChildren, isFalse);
      handle.dispose();
    });

    testWidgets(
      'color-only meaning: a focused hide handle shows its pill shape '
      'under high contrast',
      (tester) async {
        await tester.pumpWidget(
          _host(
            _divider(
              state: _focused,
              handle: StratumSideDividerHandle.centerHide,
            ),
            highContrast: StratumHighContrastMode.on,
          ),
        );
        await tester.pumpAndSettle();
        expect(_opacity(tester), 1);
        expect(_color(tester).a, greaterThan(0));
        expect(tester.getRect(_parts).size, const Size(3, 40));
      },
    );

    testWidgets('theme look: the pill color follows the theme', (tester) async {
      await tester.pumpWidget(_host(_divider()));
      await tester.pumpAndSettle();
      final light = _color(tester);
      await tester.pumpWidget(_host(_divider(), mode: ThemeMode.dark));
      await tester.pumpAndSettle();
      final dark = _color(tester);
      _expectColor(light, defaultThemeSet.light.color.icon.defaults.tertiary);
      _expectColor(dark, defaultThemeSet.dark!.color.icon.defaults.tertiary);
      expect(dark, isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: customStyle sets the pill color and the pill '
        'keeps its full radius', (tester) async {
      await _pump(
        tester,
        _divider(customStyle: const WidgetStyle(backgroundColor: _red)),
      );
      expect(_color(tester), isSameColorAs(_red));
      expect(
        _decoration(tester).borderRadius,
        BorderRadius.circular(_fullRadius(tester)),
      );
    });
  });
}
