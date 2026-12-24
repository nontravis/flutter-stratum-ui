import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_setup.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _rail = Key('slider_track.rail');
const _fill = Key('slider_track.fill');
const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

const SliderScale _scale = SliderScale(min: 0, max: 100);
final SliderTrackLengths _large = sliderTrackLengths(
  StratumSliderMetrics.of(WidgetSize.large),
);

SliderTrack _track({
  Axis axis = Axis.horizontal,
  SliderScale scale = _scale,
  double? start,
  double end = 50,
  SliderTrackLengths? lengths,
  bool colored = true,
  double? length = 280,
  StratumThemeData? theme,
}) {
  return SliderTrack(
    axis: axis,
    scale: scale,
    start: start,
    end: end,
    lengths: lengths ?? _large,
    look: SliderTrackLook.of((theme ?? fakeTheme).color, colored: colored),
    length: length,
    semanticLabel: 'Volume',
  );
}

Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) {
  return themedHost(
    HitOnlyRegion(child: child),
    theme: theme,
    textDirection: textDirection,
  );
}

Rect _rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

Iterable<Decoration> _decorations(WidgetTester tester, Key key) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: find.byKey(key), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration);

Color? _color(WidgetTester tester, Key key) =>
    _decorations(tester, key).whereType<StyleDecoration>().single.color;

BorderSide _ring(WidgetTester tester, Key key) =>
    (_decorations(tester, key).whereType<BoxDecoration>().single.border!
            as Border)
        .top;

/// The distance of the handle's center from the minimum's end of the rail.
double _fromMinimum(
  WidgetTester tester, {
  Axis axis = Axis.horizontal,
  Key handle = _endHandle,
}) {
  final rail = _rect(tester, _rail);
  final center = _rect(tester, handle).center;
  return axis == Axis.horizontal
      ? center.dx - rail.left
      : rail.bottom - center.dy;
}

void main() {
  group('held value', () {
    for (final axis in Axis.values) {
      testWidgets(
        'the handle draws at the held value on a ${axis.name} track',
        (tester) async {
          // 280 long with a 20 handle: the center travels from 10 to 270.
          for (final (value, expected) in [(0.0, 10.0), (50.0, 140.0)]) {
            await tester.pumpWidget(_host(_track(axis: axis, end: value)));
            await tester.pumpAndSettle();
            expect(_fromMinimum(tester, axis: axis), closeTo(expected, 1));
          }
          await tester.pumpWidget(_host(_track(axis: axis, end: 100)));
          await tester.pumpAndSettle();
          expect(_fromMinimum(tester, axis: axis), closeTo(270, 1));
        },
      );
    }

    testWidgets(
      'a value outside the scale draws the handle at the nearer end',
      (tester) async {
        for (final (value, expected) in [(-30.0, 10.0), (170.0, 270.0)]) {
          await tester.pumpWidget(_host(_track(end: value)));
          await tester.pumpAndSettle();
          expect(_fromMinimum(tester), closeTo(expected, 1));
        }
      },
    );

    testWidgets('the fill runs from the minimum end to the handle', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_track(end: 25)));

      final fill = _rect(tester, _fill);
      expect(fill.left, _rect(tester, _rail).left);
      expect(fill.right, closeTo(_rect(tester, _endHandle).center.dx, 0.5));
      expect(fill.height, 8);
    });

    testWidgets('the fill of a range runs between its handles', (tester) async {
      await tester.pumpWidget(_host(_track(start: 20, end: 80)));

      final fill = _rect(tester, _fill);
      expect(fill.left, closeTo(_rect(tester, _startHandle).center.dx, 0.5));
      expect(fill.right, closeTo(_rect(tester, _endHandle).center.dx, 0.5));
    });

    testWidgets('an unusable scale still draws the handles at the minimum', (
      tester,
    ) async {
      for (final scale in const [
        SliderScale(min: 100, max: 0),
        SliderScale(min: 0, max: 100, step: 0),
        SliderScale(min: 0, max: double.infinity),
      ]) {
        await tester.pumpWidget(_host(_track(scale: scale)));
        await tester.pumpAndSettle();
        expect(_fromMinimum(tester), closeTo(10, 1));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(_host(_track(scale: scale, start: 20)));
        await tester.pumpAndSettle();
        final start = _rect(tester, _startHandle);
        expect(start.left, _rect(tester, _rail).left);
        expect(_rect(tester, _endHandle).left, start.right);
      }
    });
  });

  group('length', () {
    testWidgets(
      'a horizontal track fills a bounded width and falls back to its own '
      'length',
      (tester) async {
        await tester.pumpWidget(_host(_track(length: null)));
        expect(tester.getSize(find.byType(SliderTrack)).width, 800);

        await tester.pumpWidget(
          _host(UnconstrainedBox(child: _track(length: null))),
        );
        expect(tester.getSize(find.byType(SliderTrack)).width, 280);
      },
    );

    testWidgets('a vertical track has its own length', (tester) async {
      await tester.pumpWidget(_host(_track(axis: Axis.vertical, length: null)));

      expect(tester.getSize(find.byType(SliderTrack)), const Size(8, 280));
    });

    testWidgets('a vertical track fills a height its parent fixes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 500,
            child: _track(axis: Axis.vertical, length: null),
          ),
        ),
      );

      expect(tester.getSize(find.byType(SliderTrack)).height, 500);
      expect(_rect(tester, _rail).height, 500);
    });

    for (final axis in Axis.values) {
      testWidgets(
        'a parent with no room for the handles still builds a ${axis.name} '
        'track',
        (tester) async {
          for (final room in [0.0, 6.0, 15.0]) {
            for (final start in [null, 20.0]) {
              await tester.pumpWidget(
                _host(
                  SizedBox(
                    width: axis == Axis.horizontal ? room : null,
                    height: axis == Axis.vertical ? room : null,
                    child: _track(axis: axis, start: start, length: null),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              final rail = _rect(tester, _rail);
              expect(axis == Axis.horizontal ? rail.width : rail.height, room);
            }
          }
        },
      );
    }

    testWidgets('the layout keeps the drawn thickness', (tester) async {
      await tester.pumpWidget(_host(_track()));

      expect(tester.getSize(find.byType(SliderTrack)), const Size(280, 8));
      expect(_rect(tester, _rail).height, 8);
      final handle = _rect(tester, _endHandle);
      expect(handle.size, const Size(20, 20));
      expect(handle.center.dy, _rect(tester, _rail).center.dy);
    });
  });

  group('intrinsic size', () {
    // Under a bounded host an intrinsic height leaves the width to fill it.
    for (final (axis, expected, underHeight) in const [
      (Axis.horizontal, Size(280, 8), Size(800, 8)),
      (Axis.vertical, Size(8, 280), Size(8, 280)),
    ]) {
      final track = _track(axis: axis, length: null);

      testWidgets('a ${axis.name} track answers an intrinsic width', (
        tester,
      ) async {
        await tester.pumpWidget(_host(IntrinsicWidth(child: track)));

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(SliderTrack)), expected);
      });

      testWidgets('a ${axis.name} track answers an intrinsic height', (
        tester,
      ) async {
        await tester.pumpWidget(_host(IntrinsicHeight(child: track)));

        expect(tester.takeException(), isNull);
        expect(_rect(tester, _rail).size, underHeight);
      });

      testWidgets('a ${axis.name} track answers a dry layout and both '
          'intrinsic sizes', (tester) async {
        await tester.pumpWidget(_host(track));

        final box = tester.renderObject<RenderBox>(find.byType(SliderTrack));
        expect(box.getMinIntrinsicWidth(double.infinity), expected.width);
        expect(box.getMaxIntrinsicWidth(double.infinity), expected.width);
        expect(box.getMinIntrinsicHeight(double.infinity), expected.height);
        expect(box.getMaxIntrinsicHeight(double.infinity), expected.height);
        expect(box.getDryLayout(const BoxConstraints()), expected);
      });
    }

    testWidgets('a track with a length answers it as its intrinsic width', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(IntrinsicWidth(child: _track(length: 400))),
      );

      expect(tester.getSize(find.byType(SliderTrack)), const Size(400, 8));
    });

    testWidgets('a horizontal track with no length builds in an alert dialog', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Localizations(
            locale: const Locale('en'),
            delegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            child: AlertDialog(
              content: HitOnlyRegion(child: _track(length: null)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final rail = _rect(tester, _rail);
      expect(rail.width, greaterThan(0));
      expect(_fromMinimum(tester), closeTo(10 + 0.5 * (rail.width - 20), 1));
    });
  });

  group('sizes', () {
    testWidgets(
      'a custom length and thickness size the track, and the handle takes the '
      'largest step that fits',
      (tester) async {
        final step = sliderStepOf(
          6,
          thicknessOf: StratumSliderMetrics.thicknessOf,
          steps: _steps,
          orElse: WidgetSize.large,
        );
        final drawn = sliderTrackLengths(StratumSliderMetrics.of(step));
        await tester.pumpWidget(
          _host(
            _track(
              length: 400,
              lengths: (
                thickness: 6,
                length: drawn.length,
                handle: drawn.handle,
                handleRadius: drawn.handleRadius,
                rangeHandle: drawn.rangeHandle,
                ringWidth: drawn.ringWidth,
                rangeRingWidth: drawn.rangeRingWidth,
                railRadius: drawn.railRadius,
                rangeCornerRadius: drawn.rangeCornerRadius,
              ),
            ),
          ),
        );

        expect(tester.getSize(find.byType(SliderTrack)), const Size(400, 6));
        expect(_rect(tester, _endHandle).size, const Size(16, 16));
      },
    );

    test('the step of a thickness is the largest that fits, else the first, '
        'else the fallback without a valid thickness', () {
      WidgetSize of(double? thickness) => sliderStepOf(
        thickness,
        thicknessOf: StratumSliderMetrics.thicknessOf,
        steps: _steps,
        orElse: WidgetSize.medium,
      );

      expect(of(6), WidgetSize.medium);
      expect(of(8), WidgetSize.large);
      expect(of(1), WidgetSize.small);
      expect(of(null), WidgetSize.medium);
      expect(of(double.nan), WidgetSize.medium);
      expect(of(double.infinity), WidgetSize.medium);
      expect(of(0), WidgetSize.medium);
    });

    testWidgets('each step draws its rail, handles, rings, and corners', (
      tester,
    ) async {
      for (final (size, thickness, handle, rangeHandle, ring, rangeRing, corner)
          in const [
            (WidgetSize.large, 8.0, 20.0, 12.0, 3.0, 3.0, 4.0),
            (WidgetSize.medium, 4.0, 16.0, 10.0, 3.0, 3.0, 4.0),
            (WidgetSize.small, 2.0, 12.0, 8.0, 2.0, 3.0, 2.0),
          ]) {
        final lengths = sliderTrackLengths(StratumSliderMetrics.of(size));
        await tester.pumpWidget(_host(_track(lengths: lengths)));
        await tester.pumpAndSettle();
        expect(_rect(tester, _rail).height, thickness);
        expect(_rect(tester, _endHandle).size, Size(handle, handle));
        expect(_ring(tester, _endHandle).width, ring);
        expect(_ring(tester, _endHandle).strokeAlign, 1);

        await tester.pumpWidget(_host(_track(lengths: lengths, start: 20)));
        await tester.pumpAndSettle();
        expect(_rect(tester, _endHandle).size, Size(rangeHandle, handle));
        expect(_ring(tester, _endHandle).width, rangeRing);
        expect(
          _decorations(
            tester,
            _endHandle,
          ).whereType<StyleDecoration>().single.borderRadius,
          BorderRadius.horizontal(right: Radius.circular(corner)),
        );
      }
    });
  });

  group('colors', () {
    testWidgets('the colored flag picks the fill and handle tokens', (
      tester,
    ) async {
      final colors = fakeTheme.color;
      for (final (colored, expected) in [
        (true, colors.button.primary.normal),
        (false, colors.button.filled.normal),
      ]) {
        await tester.pumpWidget(_host(_track(colored: colored)));
        await tester.pumpAndSettle();
        expect(_color(tester, _fill), expected);
        expect(_color(tester, _endHandle), expected);
        expect(_color(tester, _rail), colors.background.defaults.surfaceStrong);
        expect(
          _ring(tester, _endHandle).color,
          colors.background.defaults.normal,
        );
      }
    });

    test('the hovered and pressed handle colors follow the colored flag', () {
      final button = fakeTheme.color.button;

      final colored = SliderTrackLook.of(fakeTheme.color, colored: true);
      expect(colored.handleHovered, button.primary.hover);
      expect(colored.handlePressed, button.primary.active);

      final neutral = SliderTrackLook.of(fakeTheme.color, colored: false);
      expect(neutral.handleHovered, button.filled.hover);
      expect(neutral.handlePressed, button.filled.active);
    });

    test('looks with equal colors are equal, and a copy changes one', () {
      final look = SliderTrackLook.of(fakeTheme.color, colored: true);

      expect(look.copyWith(), look);
      expect(look.copyWith().hashCode, look.hashCode);
      expect(look.copyWith(ring: const Color(0xFF123456)), isNot(look));
    });

    testWidgets('theme look: the rail and fill differ between light and dark', (
      tester,
    ) async {
      final seen = <(Color?, Color?)>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark]) {
        await tester.pumpWidget(_host(_track(theme: theme), theme: theme));
        await tester.pumpAndSettle();
        seen.add((_color(tester, _rail), _color(tester, _fill)));
      }

      expect(seen.first.$1, isNot(seen.last.$1));
      expect(seen.first.$2, isNot(seen.last.$2));
    });
  });

  group('range', () {
    for (final axis in Axis.values) {
      testWidgets('a range draws two handles side by side on one value on a '
          '${axis.name} track', (tester) async {
        await tester.pumpWidget(_host(_track(axis: axis, start: 50, end: 50)));

        final start = _rect(tester, _startHandle);
        final end = _rect(tester, _endHandle);
        expect(start.overlaps(end), isFalse);
        if (axis == Axis.horizontal) {
          expect(start.right, closeTo(end.left, 0.001));
        } else {
          expect(start.top, closeTo(end.bottom, 0.001));
        }
      });
    }

    testWidgets('a reversed range draws in order', (tester) async {
      await tester.pumpWidget(_host(_track(start: 80, end: 20)));

      // 280 long with 12 handles: the value's point travels from 12 to 268.
      expect(
        _fromMinimum(tester, handle: _startHandle),
        closeTo(12 + 0.2 * 256 - 6, 1),
      );
      expect(_fromMinimum(tester), closeTo(12 + 0.8 * 256 + 6, 1));
    });
  });

  group('direction', () {
    testWidgets('right to left mirrors a horizontal track', (tester) async {
      await tester.pumpWidget(
        _host(_track(end: 25), textDirection: TextDirection.rtl),
      );

      final rail = _rect(tester, _rail);
      expect(_fromMinimum(tester), closeTo(280 - (10 + 0.25 * 260), 1));
      expect(_rect(tester, _fill).right, rail.right);
    });

    testWidgets('right to left mirrors the handles of a range', (tester) async {
      await tester.pumpWidget(
        _host(_track(start: 20, end: 80), textDirection: TextDirection.rtl),
      );

      expect(
        _rect(tester, _startHandle).center.dx,
        greaterThan(_rect(tester, _endHandle).center.dx),
      );
      expect(
        _decorations(
          tester,
          _startHandle,
        ).whereType<StyleDecoration>().single.borderRadius,
        const BorderRadius.horizontal(right: Radius.circular(4)),
      );
    });

    testWidgets('right to left leaves a vertical track', (tester) async {
      await tester.pumpWidget(
        _host(
          _track(axis: Axis.vertical, end: 25),
          textDirection: TextDirection.rtl,
        ),
      );

      expect(
        _fromMinimum(tester, axis: Axis.vertical),
        closeTo(10 + 0.25 * 260, 1),
      );
      expect(_rect(tester, _fill).bottom, _rect(tester, _rail).bottom);
    });
  });

  group('disabled', () {
    testWidgets('a disabled track fades once and keeps its colors', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(StratumDisabled(disabled: true, child: _track())),
      );

      final fades = tester
          .widgetList<AnimatedOpacity>(
            find.ancestor(
              of: find.byKey(_rail),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .where((fade) => fade.opacity < 1);
      expect(fades, hasLength(1));
      for (final key in [_rail, _fill, _endHandle]) {
        expect(
          find.descendant(of: find.byKey(key), matching: find.byType(Opacity)),
          findsNothing,
        );
      }
      expect(_color(tester, _fill), fakeTheme.color.button.primary.normal);
      expect(_color(tester, _endHandle), fakeTheme.color.button.primary.normal);
    });
  });

  group('motion', () {
    final theme = motionTheme(fast: const Duration(milliseconds: 200));

    testWidgets('a new value glides, then rests', (tester) async {
      await tester.pumpWidget(_host(_track(end: 0), theme: theme));
      await tester.pumpWidget(_host(_track(end: 100), theme: theme));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(_fromMinimum(tester), closeTo(140, 1));
      expect(_rect(tester, _fill).width, closeTo(140, 1));

      await tester.pump(const Duration(milliseconds: 101));
      expect(_fromMinimum(tester), closeTo(270, 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a value changed mid glide moves on from where it is', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_track(end: 0), theme: theme));
      await tester.pumpWidget(_host(_track(end: 100), theme: theme));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(_host(_track(end: 0), theme: theme));
      expect(_fromMinimum(tester), closeTo(140, 1));
      await tester.pumpAndSettle();
      expect(_fromMinimum(tester), closeTo(10, 1));
    });

    testWidgets('a handle color change crossfades over the same duration', (
      tester,
    ) async {
      final colors = fakeTheme.color.button;
      await tester.pumpWidget(_host(_track(), theme: theme));
      await tester.pumpWidget(_host(_track(colored: false), theme: theme));
      await tester.pump(const Duration(milliseconds: 100));

      final midway = _color(tester, _endHandle);
      expect(midway, isNot(colors.primary.normal));
      expect(midway, isNot(colors.filled.normal));

      await tester.pump(const Duration(milliseconds: 101));
      expect(_color(tester, _endHandle), colors.filled.normal);
    });

    testWidgets('a resized parent moves the handle at once', (tester) async {
      Widget sized(double width) => _host(
        SizedBox(width: width, child: _track(length: null)),
        theme: theme,
      );
      await tester.pumpWidget(sized(280));
      await tester.pumpWidget(sized(400));

      expect(_fromMinimum(tester), closeTo(200, 1));
    });

    for (final (name, app, platform) in const [
      ('app disableAnimations', true, false),
      ('platform reduceMotion', false, true),
    ]) {
      testWidgets('reduced motion: the handle and its color jump under $name', (
        tester,
      ) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget reduced(Widget child) => _host(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: child,
          ),
          theme: theme,
        );

        await tester.pumpWidget(reduced(_track(end: 0)));
        await tester.pumpWidget(reduced(_track(end: 100, colored: false)));
        await tester.pump();

        expect(_fromMinimum(tester), closeTo(270, 1));
        expect(
          _color(tester, _endHandle),
          fakeTheme.color.button.filled.normal,
        );
      });
    }

    final overshooting = motionTheme(
      fast: const Duration(milliseconds: 200),
      standard: const StratumNamedCurve('easeOutBack'),
    );

    for (final (name, curved) in [
      ('the theme curve', theme),
      ('an overshooting curve', overshooting),
    ]) {
      testWidgets('a range that changes both values never crosses while it '
          'glides on $name', (tester) async {
        await tester.pumpWidget(
          _host(_track(start: 0, end: 100), theme: curved),
        );
        for (final (start, end) in [
          (50.0, 50.0),
          (70.0, 90.0),
          (20.0, 20.0),
          (0.0, 100.0),
        ]) {
          await tester.pumpWidget(
            _host(
              _track(start: start, end: end),
              theme: curved,
            ),
          );
          await tester.pump();
          for (var frame = 0; frame < 10; frame++) {
            expect(
              _rect(tester, _startHandle).center.dx,
              lessThan(_rect(tester, _endHandle).center.dx),
            );
            await tester.pump(const Duration(milliseconds: 20));
          }
        }
      });
    }

    testWidgets('a glide to each end stays on the rail on an overshooting '
        'curve', (tester) async {
      await tester.pumpWidget(_host(_track(), theme: overshooting));
      for (final value in [100.0, 0.0]) {
        await tester.pumpWidget(_host(_track(end: value), theme: overshooting));
        await tester.pump();
        for (var frame = 0; frame < 10; frame++) {
          // 280 long with a 20 handle: the center travels from 10 to 270.
          expect(_fromMinimum(tester), inInclusiveRange(9.999, 270.001));
          await tester.pump(const Duration(milliseconds: 20));
        }
      }
    });

    testWidgets('a change between one value and a range jumps', (tester) async {
      await tester.pumpWidget(_host(_track(end: 20), theme: theme));
      await tester.pumpWidget(_host(_track(start: 10, end: 80), theme: theme));

      // 280 long with 12 handles: the value's point travels from 12 to 268.
      expect(_fromMinimum(tester), closeTo(12 + 0.8 * 256 + 6, 1));
      expect(
        _fromMinimum(tester, handle: _startHandle),
        closeTo(12 + 0.1 * 256 - 6, 1),
      );

      await tester.pumpWidget(_host(_track(end: 30), theme: theme));
      expect(_fromMinimum(tester), closeTo(10 + 0.3 * 260, 1));
    });
  });
}

const List<WidgetSize> _steps = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
];
