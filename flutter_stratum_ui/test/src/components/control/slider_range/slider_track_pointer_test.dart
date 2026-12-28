import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_drag_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _rail = Key('slider_track.rail');
const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

const SliderScale _stepped = SliderScale(min: 0, max: 100, step: 1);

/// The app around a track: it holds the values, records each callback in one
/// list, and passes a new value back while [holds].
class _App {
  new({this.start, this.end = 50, this.scale = _stepped, this.holds = true});

  double? start;
  double end;
  SliderScale scale;
  bool holds;
  bool hasCallbacks = true;
  bool disabled = false;
  final List<String> log = [];
  late StateSetter _setState;

  void change(VoidCallback update) => _setState(update);

  Widget track({Axis axis = Axis.horizontal}) => StatefulBuilder(
    builder: (context, setState) {
      _setState = setState;
      return StratumDisabled(
        disabled: disabled,
        child: SliderTrack(
          axis: axis,
          scale: scale,
          start: start,
          end: end,
          lengths: sliderTrackLengths(
            StratumSliderMetrics.of(WidgetSize.large),
          ),
          look: SliderTrackLook.of(fakeTheme.color, colored: true),
          length: 280,
          semanticLabel: 'Volume',
          onChanged: hasCallbacks ? _changed : null,
          onChangeEnd: hasCallbacks ? _ended : null,
        ),
      );
    },
  );

  void _changed(double? newStart, double newEnd) {
    log.add('change ${_text(newStart, newEnd)}');
    if (!holds) return;
    change(() {
      start = newStart;
      end = newEnd;
    });
  }

  void _ended(double? newStart, double newEnd) =>
      log.add('end ${_text(newStart, newEnd)}');

  static String _text(double? start, double end) =>
      start == null ? '$end' : '$start..$end';
}

/// A region larger than the grown area of [child], with [child] centered.
Widget _host(Widget child) =>
    themedHost(HitOnlyRegion(child: Center(child: child)));

/// The scroll view that crosses a track of [axis].
Widget _page(Axis axis, ScrollController controller, Widget child) {
  final isHorizontal = axis == Axis.horizontal;
  return themedHost(
    HitOnlyRegion(
      child: SingleChildScrollView(
        controller: controller,
        scrollDirection: flipAxis(axis),
        child: SizedBox(
          width: isHorizontal ? null : 2000,
          height: isHorizontal ? 2000 : null,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(padding: const EdgeInsets.all(100), child: child),
          ),
        ),
      ),
    ),
  );
}

/// The point [along] px from the minimum's end of the rail, on its center line.
Offset _along(
  WidgetTester tester,
  double along, {
  Axis axis = Axis.horizontal,
}) {
  final rail = tester.getRect(find.byKey(_rail));
  return axis == Axis.horizontal
      ? Offset(rail.left + along, rail.center.dy)
      : Offset(rail.center.dx, rail.bottom - along);
}

/// Where the handle of a one-value track centers on [value]: 280 long with a
/// 20 handle, the center travels from 10 to 270.
Offset _at(WidgetTester tester, double value, {Axis axis = Axis.horizontal}) =>
    _along(tester, 10 + value * 2.6, axis: axis);

/// Where the start or end handle of a range centers on [value]: the value's
/// point travels from 12 to 268, and a 12 handle stands to each side of it.
Offset _atStart(
  WidgetTester tester,
  double value, {
  Axis axis = Axis.horizontal,
}) => _along(tester, 6 + value * 2.56, axis: axis);

Offset _atEnd(
  WidgetTester tester,
  double value, {
  Axis axis = Axis.horizontal,
}) => _along(tester, 18 + value * 2.56, axis: axis);

/// A theme whose glide is long enough to see.
Widget _gliding(Widget child) => themedHost(
  HitOnlyRegion(child: Center(child: child)),
  theme: motionTheme(fast: const Duration(milliseconds: 500)),
);

Color? _color(WidgetTester tester, Key key) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: find.byKey(key), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .single
    .color;

Future<void> _drag(WidgetTester tester, Offset from, List<Offset> to) async {
  final gesture = await tester.startGesture(from);
  for (final point in to) {
    await gesture.moveTo(point);
    await tester.pump();
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

/// A drag that leaves the clock right after its lift: settling would outlast
/// the time in which a change is drawn at once.
Future<void> _liftedDrag(
  WidgetTester tester,
  Offset from,
  List<Offset> to,
) async {
  final gesture = await tester.startGesture(from);
  for (final point in to) {
    await gesture.moveTo(point);
    await tester.pump();
  }
  await gesture.up();
  await tester.pump();
}

void main() {
  group('drag', () {
    for (final axis in Axis.values) {
      testWidgets('the handle follows a drag and stops at the end of the '
          '${axis.name} track', (tester) async {
        final theme = motionTheme(fast: const Duration(milliseconds: 500));
        final app = _App(end: 20);
        await tester.pumpWidget(
          themedHost(
            HitOnlyRegion(
              child: Center(child: app.track(axis: axis)),
            ),
            theme: theme,
          ),
        );
        Offset handle() => tester.getCenter(find.byKey(_endHandle));

        final gesture = await tester.startGesture(_at(tester, 20, axis: axis));
        for (final value in [50.0, 75.0, 30.0]) {
          final pointer = _at(tester, value, axis: axis);
          await gesture.moveTo(pointer);
          await tester.pump();
          expect((handle() - pointer).distance, lessThanOrEqualTo(1));
        }
        final rail = tester.getRect(find.byKey(_rail));
        final past = axis == Axis.horizontal
            ? rail.centerRight + const Offset(60, 0)
            : rail.topCenter - const Offset(0, 60);
        await gesture.moveTo(past);
        await tester.pump();
        expect((handle() - _at(tester, 100, axis: axis)).distance, 0);
        await gesture.up();

        expect(app.log.last, 'end 100.0');
      });
    }

    testWidgets('a drag reports each new value and ends once', (tester) async {
      final app = _App(end: 20);
      await tester.pumpWidget(_host(app.track()));

      await _drag(tester, _at(tester, 20), [
        _at(tester, 40),
        _at(tester, 40) + const Offset(0.5, 0),
        _at(tester, 60),
        _at(tester, 40),
      ]);

      expect(app.log, [
        'change 40.0',
        'change 60.0',
        'change 40.0',
        'end 40.0',
      ]);
    });

    testWidgets('a drag the system cancels ends once with the last value', (
      tester,
    ) async {
      final app = _App(end: 20);
      await tester.pumpWidget(_host(app.track()));

      final gesture = await tester.startGesture(_at(tester, 20));
      await gesture.moveTo(_at(tester, 60));
      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(app.log, ['change 60.0', 'end 60.0']);
    });

    testWidgets('a pointer the system cancels before it drags calls nothing', (
      tester,
    ) async {
      final app = _App();
      await tester.pumpWidget(_host(app.track()));

      final gesture = await tester.startGesture(_at(tester, 80));
      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(app.log, isEmpty);
    });

    testWidgets('a drag lands only on stops', (tester) async {
      final app = _App(
        end: 0,
        scale: const SliderScale(min: 0, max: 100, step: 25),
      );
      await tester.pumpWidget(_host(app.track()));

      await _drag(tester, _at(tester, 0), [
        for (var value = 10.0; value <= 90; value += 10) _at(tester, value),
      ]);

      expect(app.log, [
        'change 25.0',
        'change 50.0',
        'change 75.0',
        'change 100.0',
        'end 100.0',
      ]);
    });

    for (final (where, around) in <(String, Widget Function(Widget))>[
      ('', _host),
      (
        ', in a scope that takes every drag',
        (track) => _host(TrackDragScope(child: track)),
      ),
    ]) {
      testWidgets("a second finger leaves the first one's drag alone$where", (
        tester,
      ) async {
        final app = _App(end: 20);
        await tester.pumpWidget(around(app.track()));

        final first = await tester.startGesture(_at(tester, 20));
        await first.moveTo(_at(tester, 40));
        await tester.pump();
        final second = await tester.startGesture(_at(tester, 80));
        await second.moveTo(_at(tester, 95));
        await tester.pump();
        await second.up();
        final tap = await tester.startGesture(_at(tester, 90));
        await tap.up();
        await first.moveTo(_at(tester, 60));
        await tester.pump();
        await first.up();
        await tester.pumpAndSettle();

        expect(app.log, ['change 40.0', 'change 60.0', 'end 60.0']);
      });
    }
  });

  group('tap', () {
    testWidgets('pointer and drag: a tap alone moves the handle, change first '
        'and then change end', (tester) async {
      final app = _App(end: 20);
      await tester.pumpWidget(_host(app.track()));

      await tester.tapAt(_at(tester, 60));
      await tester.pumpAndSettle();

      expect(app.log, ['change 60.0', 'end 60.0']);
      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(_at(tester, 60).dx, 1),
      );
    });

    testWidgets('a tap on the held value calls neither', (tester) async {
      final app = _App();
      await tester.pumpWidget(_host(app.track()));

      await tester.tapAt(_at(tester, 50));

      expect(app.log, isEmpty);
    });

    testWidgets('a refused value leaves the handle where the app holds it', (
      tester,
    ) async {
      final app = _App(end: 20, holds: false);
      await tester.pumpWidget(_host(app.track()));

      await tester.tapAt(_at(tester, 60));
      await tester.pumpAndSettle();
      await _drag(tester, _at(tester, 20), [
        _at(tester, 80),
        _at(tester, 80) + const Offset(0.5, 0),
      ]);

      expect(app.log, ['change 60.0', 'end 60.0', 'change 80.0', 'end 80.0']);
      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(_at(tester, 20).dx, 1),
      );
    });
  });

  group('target', () {
    for (final (platform, reach) in const [
      (TargetPlatform.iOS, 22.0),
      (TargetPlatform.android, 24.0),
      (TargetPlatform.macOS, 12.0),
    ]) {
      testWidgets('target size: a tap takes up to ${reach.toInt()} px from the '
          'center line on ${platform.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          for (final axis in Axis.values) {
            final across = axis == Axis.horizontal
                ? const Offset(0, 1)
                : const Offset(1, 0);
            final app = _App();
            await tester.pumpWidget(_host(app.track(axis: axis)));
            for (final (along, value) in [(1.0, 0.0), (279.0, 100.0)]) {
              for (final side in [-1.0, 1.0]) {
                final line = _along(tester, along, axis: axis);
                app.change(() => app.end = 50);
                await tester.pumpAndSettle();
                app.log.clear();

                await tester.tapAt(line + across * (side * (reach + 0.5)));
                expect(app.log, isEmpty, reason: '$axis $along $side');

                await tester.tapAt(line + across * (side * (reach - 0.5)));
                await tester.pumpAndSettle();
                expect(app.log, [
                  'change $value',
                  'end $value',
                ], reason: '$axis $along $side');
              }
            }
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }

    for (final axis in Axis.values) {
      testWidgets('a drag that starts beside the ${axis.name} track follows '
          'the pointer and leaves the page', (tester) async {
        final app = _App(end: 20);
        final page = ScrollController();
        addTearDown(page.dispose);
        await tester.pumpWidget(_page(axis, page, app.track(axis: axis)));
        final beside = axis == Axis.horizontal
            ? const Offset(0, 16)
            : const Offset(16, 0);

        final gesture = await tester.startGesture(
          _at(tester, 20, axis: axis) + beside,
        );
        for (final value in [40.0, 70.0]) {
          await gesture.moveTo(_at(tester, value, axis: axis) + beside);
          await tester.pump();
        }
        await gesture.up();

        expect(app.log, ['change 40.0', 'change 70.0', 'end 70.0']);
        expect(page.offset, 0);
      });

      testWidgets('a swipe across the ${axis.name} track scrolls the page and '
          'keeps the value', (tester) async {
        final app = _App();
        final page = ScrollController();
        addTearDown(page.dispose);
        await tester.pumpWidget(_page(axis, page, app.track(axis: axis)));
        final across = axis == Axis.horizontal
            ? const Offset(0, 1)
            : const Offset(1, 0);

        for (final beside in [0.0, 16.0]) {
          page.jumpTo(0);
          await tester.pump();
          await tester.dragFrom(
            _at(tester, 80, axis: axis) + across * beside,
            across * -80,
          );
          await tester.pumpAndSettle();

          expect(page.offset, greaterThan(0), reason: 'beside $beside');
          expect(app.log, isEmpty, reason: 'beside $beside');
        }
      });

      testWidgets('a swipe that starts on the ${axis.name} track with no input '
          'scrolls the page', (tester) async {
        final app = _App()..hasCallbacks = false;
        final page = ScrollController();
        addTearDown(page.dispose);
        await tester.pumpWidget(_page(axis, page, app.track(axis: axis)));
        final along = axis == Axis.horizontal
            ? const Offset(1, 0)
            : const Offset(0, 1);
        final across = Offset(along.dy, along.dx);

        await tester.dragFrom(_at(tester, 80, axis: axis), across * -80);
        await tester.pumpAndSettle();

        expect(page.offset, greaterThan(0));
      });
    }
  });

  group('cursor', () {
    testWidgets('mouse cursor: the tap surface cursor enabled, forbidden '
        'disabled, and the arrow when it only shows its value', (tester) async {
      final app = _App();
      await tester.pumpWidget(_host(withCursorSentinel(app.track())));
      final rail = _at(tester, 80);

      expect(await cursorAt(tester, rail), enabledTapCursor);

      app.change(() => app.disabled = true);
      await tester.pumpAndSettle();
      expect(await cursorAt(tester, rail), SystemMouseCursors.forbidden);

      app.change(
        () => app
          ..disabled = false
          ..hasCallbacks = false,
      );
      await tester.pumpAndSettle();
      expect(await cursorAt(tester, rail), SystemMouseCursors.basic);
    });
  });

  group('handle color', () {
    testWidgets('the handle nearer to a resting mouse takes the hover color', (
      tester,
    ) async {
      final button = fakeTheme.color.button.primary;
      final app = _App(start: 20, end: 80);
      await tester.pumpWidget(_host(app.track()));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(_atStart(tester, 30));
      await tester.pumpAndSettle();
      expect(_color(tester, _startHandle), button.hover);
      expect(_color(tester, _endHandle), button.normal);

      await mouse.moveTo(_atEnd(tester, 70));
      await tester.pumpAndSettle();
      expect(_color(tester, _startHandle), button.normal);
      expect(_color(tester, _endHandle), button.hover);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_color(tester, _endHandle), button.normal);
    });

    testWidgets('the handle a press or drag moves takes the pressed color', (
      tester,
    ) async {
      final button = fakeTheme.color.button.primary;
      final app = _App(start: 20, end: 80);
      await tester.pumpWidget(_host(app.track()));

      final gesture = await tester.startGesture(_atEnd(tester, 80));
      await tester.pumpAndSettle();
      expect(_color(tester, _endHandle), button.active);
      expect(_color(tester, _startHandle), button.normal);

      await gesture.moveTo(_atEnd(tester, 60));
      await tester.pumpAndSettle();
      expect(_color(tester, _endHandle), button.active);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(_color(tester, _endHandle), button.normal);
    });
  });

  group('no input', () {
    testWidgets('a track with no callback takes no pointer', (tester) async {
      final app = _App()..hasCallbacks = false;
      await tester.pumpWidget(_host(app.track()));

      await tester.tapAt(_at(tester, 80));
      await _drag(tester, _at(tester, 50), [_at(tester, 80)]);

      expect(app.log, isEmpty);
    });

    testWidgets('a disabled track takes no pointer', (tester) async {
      final app = _App()..disabled = true;
      await tester.pumpWidget(_host(app.track()));

      await tester.tapAt(_at(tester, 80));
      await _drag(tester, _at(tester, 50), [_at(tester, 80)]);

      expect(app.log, isEmpty);
    });

    testWidgets('an unusable scale takes no drag', (tester) async {
      for (final scale in const [
        SliderScale(min: 100, max: 0),
        SliderScale(min: 0, max: 100, step: 0),
        SliderScale(min: 0, max: double.infinity),
      ]) {
        final app = _App(start: 20, scale: scale);
        await tester.pumpWidget(_host(app.track()));

        await _drag(tester, _atEnd(tester, 0), [_atEnd(tester, 60)]);

        expect(app.log, isEmpty, reason: '$scale');
        expect(tester.takeException(), isNull);
      }
    });

    for (final (name, stop) in <(String, void Function(_App app))>[
      ('disabled', (app) => app.disabled = true),
      ('whose callbacks leave', (app) => app.hasCallbacks = false),
    ]) {
      testWidgets('a track $name during a drag stops and calls nothing more', (
        tester,
      ) async {
        final app = _App(end: 20);
        await tester.pumpWidget(_host(app.track()));
        final gesture = await tester.startGesture(_at(tester, 20));
        await gesture.moveTo(_at(tester, 40));
        await tester.pump();
        app.log.clear();

        app.change(() => stop(app));
        await tester.pump();
        await gesture.moveTo(_at(tester, 80));
        await gesture.up();
        await tester.pumpAndSettle();

        expect(app.log, isEmpty);
        expect(tester.takeException(), isNull);
        expect(
          _color(tester, _endHandle),
          fakeTheme.color.button.primary.normal,
        );
      });
    }

    testWidgets('a scale that changes during a drag gives only values of the '
        'new scale', (tester) async {
      final app = _App(end: 20);
      await tester.pumpWidget(_host(app.track()));
      final gesture = await tester.startGesture(_at(tester, 20));
      await gesture.moveTo(_at(tester, 90));
      await tester.pump();
      app.log.clear();

      app.change(() => app.scale = const SliderScale(min: 0, max: 40, step: 1));
      await tester.pump();
      await gesture.moveTo(_along(tester, 10 + 0.5 * 260));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(app.log, ['change 20.0', 'end 20.0']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a drag ends on the new scale when the scale changes after its '
        'last move', (tester) async {
      final app = _App(end: 20, holds: false);
      await tester.pumpWidget(_host(app.track()));
      final gesture = await tester.startGesture(_at(tester, 20));
      await gesture.moveTo(_at(tester, 90));

      app.change(() => app.scale = const SliderScale(min: 0, max: 40, step: 1));
      await tester.pump();
      await gesture.up();

      expect(app.log, ['change 90.0', 'end 40.0']);
    });
  });

  group('range', () {
    testWidgets('the nearer handle moves and the other value stays', (
      tester,
    ) async {
      final app = _App(start: 20, end: 80);
      await tester.pumpWidget(_host(app.track()));

      await _drag(tester, _atEnd(tester, 75), [_atEnd(tester, 60)]);
      await tester.tapAt(_atStart(tester, 30));

      expect(app.log, [
        'change 20.0..60.0',
        'end 20.0..60.0',
        'change 30.0..60.0',
        'end 30.0..60.0',
      ]);
    });

    testWidgets('a tap as near to both handles moves the end one', (
      tester,
    ) async {
      final app = _App(start: 20, end: 80);
      await tester.pumpWidget(_host(app.track()));

      await tester.tapAt(_along(tester, 140));

      expect(app.log, ['change 20.0..48.0', 'end 20.0..48.0']);
    });

    testWidgets('on one shared value a tap moves the handle on its side', (
      tester,
    ) async {
      for (final (point, value, expected) in [
        (_atStart, 30.0, '30.0..50.0'),
        (_atEnd, 70.0, '50.0..70.0'),
      ]) {
        final app = _App(start: 50);
        await tester.pumpWidget(_host(app.track()));

        await tester.tapAt(point(tester, value));

        expect(app.log, ['change $expected', 'end $expected']);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('on one shared value a drag moves the handle on the side it '
        'heads to', (tester) async {
      // Each drag starts on the side of the other handle.
      for (final (from, point, value, expected) in [
        (_atEnd, _atStart, 30.0, '30.0..50.0'),
        (_atStart, _atEnd, 70.0, '50.0..70.0'),
      ]) {
        final app = _App(start: 50);
        await tester.pumpWidget(_host(app.track()));

        await _drag(tester, from(tester, 50), [point(tester, value)]);

        expect(app.log, ['change $expected', 'end $expected']);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('a handle dragged past the other stops against it', (
      tester,
    ) async {
      for (final (point, value, past, expected) in [
        (_atStart, 40.0, 90.0, '60.0..60.0'),
        (_atEnd, 60.0, 10.0, '40.0..40.0'),
      ]) {
        final app = _App(start: 40, end: 60);
        await tester.pumpWidget(_host(app.track()));

        await _drag(tester, point(tester, value), [point(tester, past)]);

        expect(app.log, ['change $expected', 'end $expected']);
        expect(
          tester.getRect(find.byKey(_startHandle)).right,
          closeTo(tester.getRect(find.byKey(_endHandle)).left, 0.001),
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('a reversed range drags the lower value as the start', (
      tester,
    ) async {
      final app = _App(start: 80, end: 20);
      await tester.pumpWidget(_host(app.track()));

      await _drag(tester, _atStart(tester, 20), [_atStart(tester, 40)]);

      expect(app.log, ['change 40.0..80.0', 'end 40.0..80.0']);
    });
  });

  group('after the lift', () {
    testWidgets('the last move of a drag does not glide when the lift comes '
        'before the next build', (tester) async {
      final app = _App(end: 20);
      await tester.pumpWidget(_gliding(app.track()));
      final gesture = await tester.startGesture(_at(tester, 20));
      await gesture.moveTo(_at(tester, 40));
      await tester.pump();

      await gesture.moveTo(_at(tester, 70));
      await gesture.up();
      await tester.pump();

      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(_at(tester, 70).dx, 1),
      );
    });

    testWidgets('each of three answers that come after the lift is drawn at '
        'once', (tester) async {
      final app = _App(end: 20, holds: false);
      await tester.pumpWidget(_gliding(app.track()));
      await _liftedDrag(tester, _at(tester, 20), [
        _at(tester, 40),
        _at(tester, 50),
        _at(tester, 70),
      ]);

      for (final value in [40.0, 50.0, 70.0]) {
        app.change(() => app.end = value);
        await tester.pump();

        expect(
          tester.getCenter(find.byKey(_endHandle)).dx,
          closeTo(_at(tester, value).dx, 1),
        );
      }
    });

    testWidgets(
      'an answer that also changes the other value is drawn at once',
      (tester) async {
        final app = _App(start: 10, end: 20, holds: false);
        await tester.pumpWidget(_gliding(app.track()));
        await _liftedDrag(tester, _atEnd(tester, 20), [_atEnd(tester, 70)]);

        app.change(
          () => app
            ..start = 15
            ..end = 70,
        );
        await tester.pump();

        expect(
          tester.getCenter(find.byKey(_startHandle)).dx,
          closeTo(_atStart(tester, 15).dx, 1),
        );
        expect(
          tester.getCenter(find.byKey(_endHandle)).dx,
          closeTo(_atEnd(tester, 70).dx, 1),
        );
      },
    );

    for (final (name, update, shown) in <(String, void Function(_App), double)>[
      ('value', (app) => app.end = 70, 70),
      (
        'scale',
        (app) => app.scale = const SliderScale(min: 0, max: 200, step: 1),
        10,
      ),
    ]) {
      testWidgets('a new $name 400 ms after the lift glides', (tester) async {
        final app = _App(end: 20, holds: false);
        await tester.pumpWidget(_gliding(app.track()));
        await _liftedDrag(tester, _at(tester, 20), [_at(tester, 70)]);
        await tester.pump(const Duration(milliseconds: 400));

        app.change(() => update(app));
        await tester.pump();

        expect(
          tester.getCenter(find.byKey(_endHandle)).dx,
          closeTo(_at(tester, 20).dx, 1),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.byKey(_endHandle)).dx,
          closeTo(_at(tester, shown).dx, 1),
        );
      });
    }

    testWidgets('an answer that also takes the callbacks away is drawn at '
        'once', (tester) async {
      final app = _App(end: 20, holds: false);
      await tester.pumpWidget(_gliding(app.track()));
      await _liftedDrag(tester, _at(tester, 20), [_at(tester, 70)]);

      app.change(
        () => app
          ..end = 70
          ..hasCallbacks = false,
      );
      await tester.pump();

      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(_at(tester, 70).dx, 1),
      );
    });

    for (final (wait, shown) in const [(299, 70.0), (300, 20.0)]) {
      testWidgets('a value $wait ms after the lift is drawn '
          '${shown == 70 ? 'at once' : 'with a glide'}', (tester) async {
        final app = _App(end: 20, holds: false);
        await tester.pumpWidget(_gliding(app.track()));
        await _liftedDrag(tester, _at(tester, 20), [_at(tester, 70)]);
        await tester.pump(Duration(milliseconds: wait));

        app.change(() => app.end = 70);
        await tester.pump();

        expect(
          tester.getCenter(find.byKey(_endHandle)).dx,
          closeTo(_at(tester, shown).dx, 1),
        );
        await tester.pumpAndSettle();
      });
    }

    testWidgets('a value after the callbacks left and came back glides', (
      tester,
    ) async {
      final app = _App(end: 20, holds: false);
      await tester.pumpWidget(_gliding(app.track()));
      await _liftedDrag(tester, _at(tester, 20), [_at(tester, 70)]);
      app.change(() => app.hasCallbacks = false);
      await tester.pump();

      app.change(
        () => app
          ..end = 70
          ..hasCallbacks = true,
      );
      await tester.pump();

      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(_at(tester, 20).dx, 1),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('a tap right after a drag glides', (tester) async {
      final app = _App(end: 20);
      await tester.pumpWidget(_gliding(app.track()));
      final gesture = await tester.startGesture(_at(tester, 20));
      await gesture.moveTo(_at(tester, 70));
      await gesture.up();
      await tester.pump();

      await tester.tapAt(_at(tester, 30));
      await tester.pump();

      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(_at(tester, 70).dx, 1),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(_at(tester, 30).dx, 1),
      );
    });

    testWidgets('the change end takes the other value the app holds now', (
      tester,
    ) async {
      for (final (point, from, to, other, expected) in [
        (_atStart, 20.0, 40.0, (_App app) => app.end = 90, '40.0..90.0'),
        (_atEnd, 80.0, 60.0, (_App app) => app.start = 10, '10.0..60.0'),
      ]) {
        final app = _App(start: 20, end: 80);
        await tester.pumpWidget(_host(app.track()));
        final gesture = await tester.startGesture(point(tester, from));
        await gesture.moveTo(point(tester, to));
        await tester.pump();

        app.change(() => other(app));
        await tester.pump();
        await gesture.up();

        expect(app.log.last, 'end $expected');
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('a drag that ends while an earlier finger rests leaves no '
        'pressed handle', (tester) async {
      final app = _App(start: 20, end: 80);
      await tester.pumpWidget(
        _host(GestureDetector(onLongPress: () {}, child: app.track())),
      );
      // A parent's long press takes the first finger, which then stays down.
      final first = await tester.startGesture(_atStart(tester, 20));
      await tester.pump(kLongPressTimeout);

      final second = await tester.startGesture(_atEnd(tester, 80));
      await second.moveTo(_atEnd(tester, 60));
      await second.up();
      await tester.pumpAndSettle();

      expect(app.log.last, 'end 20.0..60.0');
      final normal = fakeTheme.color.button.primary.normal;
      expect(_color(tester, _startHandle), normal);
      expect(_color(tester, _endHandle), normal);
      await first.up();
    });
  });

  group('a track that changes under a pointer', () {
    for (final (name, release)
        in <(String, Future<void> Function(TestGesture))>[
          ('lift', (gesture) => gesture.up()),
          ('cancel', (gesture) => gesture.cancel()),
        ]) {
      testWidgets('a $name after the track left the tree does nothing', (
        tester,
      ) async {
        final app = _App();
        await tester.pumpWidget(_host(app.track()));
        final gesture = await tester.startGesture(_at(tester, 80));
        await tester.pump();

        await tester.pumpWidget(_host(const SizedBox.shrink()));
        await release(gesture);

        expect(tester.takeException(), isNull);
        expect(app.log, isEmpty);
      });
    }

    testWidgets('a new axis in mid-drag leaves the track taking taps', (
      tester,
    ) async {
      final app = _App(end: 20);
      await tester.pumpWidget(_host(app.track()));
      final gesture = await tester.startGesture(_at(tester, 20));
      await gesture.moveTo(_at(tester, 40));
      await tester.pump();

      await tester.pumpWidget(_host(app.track(axis: Axis.vertical)));
      await gesture.up();
      await tester.pumpAndSettle();
      app.log.clear();
      expect(_color(tester, _endHandle), fakeTheme.color.button.primary.normal);
      await tester.tapAt(_at(tester, 70, axis: Axis.vertical));

      expect(app.log, ['change 70.0', 'end 70.0']);
    });

    testWidgets('the hover follows the values and the callbacks under a '
        'resting mouse', (tester) async {
      final button = fakeTheme.color.button.primary;
      final app = _App(start: 20, end: 80);
      await tester.pumpWidget(_host(app.track()));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(_atStart(tester, 45));
      await tester.pumpAndSettle();
      expect(_color(tester, _startHandle), button.hover);

      app.change(() {
        app
          ..start = 0
          ..end = 50;
      });
      await tester.pumpAndSettle();
      expect(_color(tester, _startHandle), button.normal);
      expect(_color(tester, _endHandle), button.hover);

      app.change(() => app.hasCallbacks = false);
      await tester.pumpAndSettle();
      expect(_color(tester, _endHandle), button.normal);

      app.change(() => app.hasCallbacks = true);
      await tester.pumpAndSettle();
      expect(_color(tester, _endHandle), button.hover);
    });
  });

  group('trackpad', () {
    for (final axis in Axis.values) {
      testWidgets('a trackpad scroll along or across the ${axis.name} track '
          'moves no handle', (tester) async {
        final app = _App(end: 20);
        await tester.pumpWidget(_host(app.track(axis: axis)));

        for (final pan in const [Offset(60, 0), Offset(0, -60)]) {
          final point = _at(tester, 20, axis: axis);
          final pad = await tester.createGesture(
            kind: PointerDeviceKind.trackpad,
          );
          await pad.panZoomStart(point);
          await pad.panZoomUpdate(point, pan: pan / 2);
          await pad.panZoomUpdate(point, pan: pan);
          await pad.panZoomEnd();
          await tester.pumpAndSettle();
        }

        expect(app.log, isEmpty);
      });

      testWidgets('a trackpad scroll over the ${axis.name} track scrolls the '
          'page', (tester) async {
        final app = _App(end: 20);
        final page = ScrollController();
        addTearDown(page.dispose);
        await tester.pumpWidget(_page(axis, page, app.track(axis: axis)));
        final point = _at(tester, 20, axis: axis);
        final pan = axis == Axis.horizontal
            ? const Offset(0, -80)
            : const Offset(-80, 0);

        final pad = await tester.createGesture(
          kind: PointerDeviceKind.trackpad,
        );
        await pad.panZoomStart(point);
        await pad.panZoomUpdate(point, pan: pan / 2);
        await pad.panZoomUpdate(point, pan: pan);
        await pad.panZoomEnd();
        await tester.pumpAndSettle();

        expect(page.offset, greaterThan(0));
        expect(app.log, isEmpty);
      });
    }
  });

  group('direction', () {
    Widget rightToLeft(Widget child) => themedHost(
      HitOnlyRegion(child: Center(child: child)),
      textDirection: TextDirection.rtl,
    );

    testWidgets('right to left a tap and a drag raise the value toward the '
        'left', (tester) async {
      final app = _App(end: 20);
      await tester.pumpWidget(rightToLeft(app.track()));

      await tester.tapAt(_at(tester, 100 - 60));
      await tester.pumpAndSettle();
      await _drag(tester, _at(tester, 100 - 60), [_at(tester, 100 - 90)]);

      expect(app.log, ['change 60.0', 'end 60.0', 'change 90.0', 'end 90.0']);
    });

    testWidgets('right to left a drag from one shared value moves the handle '
        'on the side it heads to', (tester) async {
      for (final (value, expected) in [
        (30.0, '30.0..50.0'),
        (70.0, '50.0..70.0'),
      ]) {
        final app = _App(start: 50);
        await tester.pumpWidget(rightToLeft(app.track()));
        // Both handles share the value's point at the middle of the track.
        final point = value < 50 ? _atStart : _atEnd;
        Offset mirrored(Offset at) =>
            Offset(2 * tester.getCenter(find.byKey(_rail)).dx - at.dx, at.dy);

        await _drag(tester, mirrored(point(tester, 50)), [
          mirrored(point(tester, value)),
        ]);

        expect(app.log, ['change $expected', 'end $expected']);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('on one shared value a vertical drag moves the handle on the '
        'side it heads to', (tester) async {
      for (final (from, point, value, expected) in [
        (_atEnd, _atStart, 30.0, '30.0..50.0'),
        (_atStart, _atEnd, 70.0, '50.0..70.0'),
      ]) {
        final app = _App(start: 50);
        await tester.pumpWidget(_host(app.track(axis: Axis.vertical)));

        await _drag(tester, from(tester, 50, axis: Axis.vertical), [
          point(tester, value, axis: Axis.vertical),
        ]);

        expect(app.log, ['change $expected', 'end $expected']);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  });
}
