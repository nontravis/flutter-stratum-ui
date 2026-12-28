import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _rail = Key('slider_track.rail');
const _fill = Key('slider_track.fill');
const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

const _custom = Color(0xFF123456);

StratumTrackVertical _track({
  WidgetSize? size,
  bool colored = true,
  bool disabled = false,
  double? customWidth,
  double? customHeight,
  StratumTrackCustomStyle? customStyle,
  StratumSliderMetrics? metrics,
}) => StratumTrackVertical(
  value: 50,
  size: size,
  colored: colored,
  disabled: disabled,
  customWidth: customWidth,
  customHeight: customHeight,
  semanticLabel: 'Bass',
  onChanged: (_) {},
  customStyle: customStyle,
  metrics: metrics,
);

StratumTrackVertical _range({
  WidgetSize? size,
  StratumTrackCustomStyle? customStyle,
  StratumSliderMetrics? metrics,
}) => StratumTrackVertical.range(
  startValue: 20,
  endValue: 80,
  size: size,
  semanticLabel: 'Fade range',
  onChanged: (_) {},
  customStyle: customStyle,
  metrics: metrics,
);

Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  HitOnlyRegion(child: child),
  theme: theme,
  textDirection: textDirection,
);

Future<void> _pump(
  WidgetTester tester,
  Widget track, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    _host(track, theme: theme, textDirection: textDirection),
  );
  await tester.pumpAndSettle();
}

Iterable<Decoration> _decorations(WidgetTester tester, Key key) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: find.byKey(key), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration);

StyleDecoration _style(WidgetTester tester, Key key) =>
    _decorations(tester, key).whereType<StyleDecoration>().single;

Color? _color(WidgetTester tester, Key key) => _style(tester, key).color;

BorderSide _ring(WidgetTester tester, Key key) =>
    (_decorations(tester, key).whereType<BoxDecoration>().single.border!
            as Border)
        .top;

Size _size(WidgetTester tester, Key key) => tester.getSize(find.byKey(key));

/// The fades above [finder] that are not fully opaque.
Iterable<AnimatedOpacity> _fadesAbove(WidgetTester tester, Finder finder) =>
    tester
        .widgetList<AnimatedOpacity>(
          find.ancestor(of: finder, matching: find.byType(AnimatedOpacity)),
        )
        .where((fade) => fade.opacity < 1);

/// The colors a track paints at one moment.
class _Colors {
  new(WidgetTester tester)
    : handle = _color(tester, _endHandle),
      fill = _color(tester, _fill),
      rail = _color(tester, _rail);

  final Color? handle;
  final Color? fill;
  final Color? rail;
}

/// The track's colors while a mouse rests on the end handle, then while it
/// presses it.
Future<List<_Colors>> _hoverAndPress(WidgetTester tester) async {
  final center = tester.getCenter(find.byKey(_endHandle));
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(center);
  await tester.pumpAndSettle();
  final hovered = _Colors(tester);
  await mouse.down(center);
  await tester.pumpAndSettle();
  final pressed = _Colors(tester);
  await mouse.up();
  await mouse.removePointer();
  await tester.pumpAndSettle();
  return [hovered, pressed];
}

void main() {
  group('StratumTrackVertical look', () {
    testWidgets('each size draws the rail and the handle of its step', (
      tester,
    ) async {
      for (final (size, thickness, handle, rangeHandle, ring, rangeRing)
          in const [
            (WidgetSize.large, 8.0, 20.0, 12.0, 3.0, 3.0),
            (WidgetSize.medium, 4.0, 16.0, 10.0, 3.0, 3.0),
            (WidgetSize.small, 2.0, 12.0, 8.0, 2.0, 3.0),
          ]) {
        await _pump(tester, _track(size: size));

        expect(_size(tester, _rail).width, thickness, reason: '$size');
        expect(
          _style(tester, _rail).borderRadius,
          BorderRadius.circular(4),
          reason: '$size',
        );
        expect(_size(tester, _endHandle), Size.square(handle));
        expect(_ring(tester, _endHandle).width, ring, reason: '$size');

        await _pump(tester, _range(size: size));

        expect(_size(tester, _endHandle), Size(handle, rangeHandle));
        expect(_ring(tester, _endHandle).width, rangeRing, reason: '$size');
      }
    });

    testWidgets('a range handle rounds only its outer corners', (tester) async {
      for (final (size, corner) in const [
        (WidgetSize.large, 4.0),
        (WidgetSize.small, 2.0),
      ]) {
        final radius = Radius.circular(corner);
        for (final direction in TextDirection.values) {
          await _pump(tester, _range(size: size), textDirection: direction);

          expect(
            _style(tester, _endHandle).borderRadius,
            BorderRadius.vertical(top: radius),
            reason: '$size $direction',
          );
          expect(
            _style(tester, _startHandle).borderRadius,
            BorderRadius.vertical(bottom: radius),
            reason: '$size $direction',
          );
        }
      }
    });

    testWidgets('hover and press recolor the handle alone', (tester) async {
      final dark = defaultThemeSet.dark!;
      final button = fakeTheme.color.button;
      for (final (theme, colored, normal, hover, active) in [
        (
          fakeTheme,
          true,
          button.primary.normal,
          button.primary.hover,
          button.primary.active,
        ),
        (
          fakeTheme,
          false,
          button.filled.normal,
          button.filled.hover,
          button.filled.active,
        ),
        (
          dark,
          true,
          dark.color.button.primary.normal,
          dark.color.button.primary.hover,
          dark.color.button.primary.active,
        ),
      ]) {
        await _pump(tester, _track(colored: colored), theme: theme);
        expect(_color(tester, _endHandle), isSameColorAs(normal));

        final [hovered, pressed] = await _hoverAndPress(tester);

        expect(
          hovered.handle,
          isSameColorAs(hover),
          reason: 'colored: $colored',
        );
        expect(
          pressed.handle,
          isSameColorAs(active),
          reason: 'colored: $colored',
        );
        for (final colors in [hovered, pressed]) {
          expect(colors.fill, isSameColorAs(normal));
          expect(
            colors.rail,
            isSameColorAs(theme.color.background.defaults.surfaceStrong),
          );
        }
      }
    });

    testWidgets('the disabled fade follows the theme', (tester) async {
      final theme = fakeTheme.copyWith(
        opacity: StratumOpacityTokens.fromMap(const {
          'disabled': 0.3,
          'scrim': 0.5,
          'media-plate': 0.6,
        }),
      );
      await _pump(tester, _track(disabled: true), theme: theme);

      for (final part in [_rail, _fill, _endHandle]) {
        final fades = _fadesAbove(tester, find.byKey(part));
        expect(fades.single.opacity, 0.3, reason: '$part');
      }
      final color = theme.color;
      expect(
        _color(tester, _rail),
        isSameColorAs(color.background.defaults.surfaceStrong),
      );
      expect(_color(tester, _fill), isSameColorAs(color.button.primary.normal));
      expect(
        _color(tester, _endHandle),
        isSameColorAs(color.button.primary.normal),
      );
    });

    testWidgets("metrics replace the step's lengths for one track", (
      tester,
    ) async {
      final metrics = StratumSliderMetrics.of(WidgetSize.large).copyWith(
        thickness: 6,
        trackLength: 200,
        railRadius: 1,
        handle: 30,
        handleRadius: 5,
        ringWidth: 1,
      );
      await _pump(
        tester,
        UnconstrainedBox(
          child: _track(size: WidgetSize.small, metrics: metrics),
        ),
      );

      expect(_size(tester, _rail), const Size(6, 200));
      expect(_style(tester, _rail).borderRadius, BorderRadius.circular(1));
      expect(_size(tester, _endHandle), const Size.square(30));
      expect(_style(tester, _endHandle).borderRadius, BorderRadius.circular(5));
      expect(_ring(tester, _endHandle).width, 1);
    });

    testWidgets("metrics replace the step's lengths for one range", (
      tester,
    ) async {
      final metrics = StratumSliderMetrics.of(WidgetSize.large).copyWith(
        handle: 30,
        rangeHandle: 14,
        rangeRingWidth: 1,
        rangeCornerRadius: 7,
      );
      await _pump(tester, _range(metrics: metrics));

      const radius = Radius.circular(7);
      for (final (handle, corners) in const [
        (_startHandle, BorderRadius.vertical(bottom: radius)),
        (_endHandle, BorderRadius.vertical(top: radius)),
      ]) {
        expect(_size(tester, handle), const Size(30, 14));
        expect(_ring(tester, handle).width, 1);
        expect(_style(tester, handle).borderRadius, corners);
      }
    });

    testWidgets('a custom thickness wins over metrics', (tester) async {
      final metrics = StratumSliderMetrics.of(WidgetSize.large)
          .copyWith(thickness: 6);
      await _pump(tester, _track(customWidth: 5, metrics: metrics));

      expect(_size(tester, _rail).width, 5);
      expect(_size(tester, _endHandle), const Size.square(20));
    });

    testWidgets('a custom length wins over metrics', (tester) async {
      final metrics = StratumSliderMetrics.of(WidgetSize.large)
          .copyWith(trackLength: 200);
      await _pump(
        tester,
        UnconstrainedBox(child: _track(customHeight: 150, metrics: metrics)),
      );

      expect(_size(tester, _rail).height, 150);
    });

    testWidgets('custom style: a rail color paints the rail alone', (
      tester,
    ) async {
      await _pump(
        tester,
        _track(customStyle: const StratumTrackCustomStyle(rail: _custom)),
      );

      expect(_color(tester, _rail), isSameColorAs(_custom));
      expect(
        _color(tester, _fill),
        isSameColorAs(fakeTheme.color.button.primary.normal),
      );
    });

    testWidgets('custom style: a fill color paints the fill alone', (
      tester,
    ) async {
      await _pump(
        tester,
        _track(customStyle: const StratumTrackCustomStyle(fill: _custom)),
      );

      expect(_color(tester, _fill), isSameColorAs(_custom));
      expect(
        _color(tester, _endHandle),
        isSameColorAs(fakeTheme.color.button.primary.normal),
      );
    });

    testWidgets(
      'custom style: a handle color covers the rest, hover, and press looks',
      (tester) async {
        await _pump(
          tester,
          _track(customStyle: const StratumTrackCustomStyle(handle: _custom)),
        );
        expect(_color(tester, _endHandle), isSameColorAs(_custom));

        final [hovered, pressed] = await _hoverAndPress(tester);

        for (final colors in [hovered, pressed]) {
          expect(colors.handle, isSameColorAs(_custom));
          expect(
            colors.fill,
            isSameColorAs(fakeTheme.color.button.primary.normal),
          );
        }
      },
    );

    testWidgets('custom style: a ring color paints the ring alone', (
      tester,
    ) async {
      await _pump(
        tester,
        _track(customStyle: const StratumTrackCustomStyle(handleRing: _custom)),
      );

      expect(_ring(tester, _endHandle).color, isSameColorAs(_custom));
      expect(
        _color(tester, _endHandle),
        isSameColorAs(fakeTheme.color.button.primary.normal),
      );
    });

    testWidgets('custom style: a handle color paints both handles of a range', (
      tester,
    ) async {
      await _pump(
        tester,
        _range(customStyle: const StratumTrackCustomStyle(handle: _custom)),
      );

      expect(_color(tester, _startHandle), isSameColorAs(_custom));
      expect(_color(tester, _endHandle), isSameColorAs(_custom));
      expect(
        _color(tester, _fill),
        isSameColorAs(fakeTheme.color.button.primary.normal),
      );
    });

    testWidgets('custom style: a ring color rings both handles of a range', (
      tester,
    ) async {
      await _pump(
        tester,
        _range(customStyle: const StratumTrackCustomStyle(handleRing: _custom)),
      );

      expect(_ring(tester, _startHandle).color, isSameColorAs(_custom));
      expect(_ring(tester, _endHandle).color, isSameColorAs(_custom));
      expect(
        _color(tester, _endHandle),
        isSameColorAs(fakeTheme.color.button.primary.normal),
      );
    });

    testWidgets('theme look: the track follows the theme', (tester) async {
      final looks = <(Color?, Color?, Color?, Color)>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        await _pump(tester, _track(), theme: theme);
        looks.add((
          _color(tester, _rail),
          _color(tester, _fill),
          _color(tester, _endHandle),
          _ring(tester, _endHandle).color,
        ));
      }

      final (light, dark) = (looks.first, looks.last);
      expect(dark.$1, isNot(light.$1));
      expect(dark.$2, isNot(light.$2));
      expect(dark.$3, isNot(light.$3));
      expect(dark.$4, isNot(light.$4));
    });
  });
}
