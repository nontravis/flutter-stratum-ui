import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';

const _rail = Key('slider_track.rail');
const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

/// The app around a track: it holds the values, records each callback in one
/// list, and passes each new value back.
class _App {
  new({
    this.start,
    this.end = 50,
    this.scale = const SliderScale(min: 0, max: 100, step: 1),
  });

  double? start;
  double end;
  SliderScale scale;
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

/// The Tab stops on either side of a track.
class _Around {
  new() {
    addTearDown(before.dispose);
    addTearDown(after.dispose);
  }

  final FocusNode before = FocusNode();
  final FocusNode after = FocusNode();
}

/// [child] between two Tab stops, under the app's key shortcuts.
Widget _host(
  Widget child, {
  _Around? around,
  TextDirection textDirection = TextDirection.ltr,
  Duration? glide,
}) {
  Widget stop(FocusNode node) =>
      Focus(focusNode: node, child: const SizedBox(width: 10, height: 10));
  return themedHost(
    HitOnlyRegion(
      child: Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: FocusScope(
            autofocus: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (around != null) stop(around.before),
                child,
                if (around != null) stop(around.after),
              ],
            ),
          ),
        ),
      ),
    ),
    theme: glide == null ? null : motionTheme(fast: glide),
    textDirection: textDirection,
  );
}

const _boundary = Key('boundary');

/// [track] in [_host], inside a box a test can read pixels of.
Widget _painted(Widget track) => _host(
  RepaintBoundary(
    key: _boundary,
    child: Padding(padding: const EdgeInsets.all(20), child: track),
  ),
);

/// The color painted at [point] of the screen.
Future<Color> _pixel(WidgetTester tester, Offset point) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final local = boundary.globalToLocal(point);
  final color = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData())!;
    final index = (local.dy.floor() * image.width + local.dx.floor()) * 4;
    image.dispose();
    return Color.fromARGB(
      bytes.getUint8(index + 3),
      bytes.getUint8(index),
      bytes.getUint8(index + 1),
      bytes.getUint8(index + 2),
    );
  });
  return color!;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester) =>
    _press(tester, LogicalKeyboardKey.tab);

bool _ringed(WidgetTester tester, [Key handle = _endHandle]) =>
    focusRingAlpha(tester, find.byKey(handle)) > 0;

/// The outer edge of the focus ring around [handle].
RRect _ringEdge(WidgetTester tester, Key handle) {
  RRect? outer;
  expect(
    tester.renderObject(
      find.descendant(
        of: find.byKey(handle),
        matching: find.byType(StratumFocusBorder),
      ),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) outer = arguments.whereType<RRect>().first;
      return true;
    }),
  );
  return outer!;
}

/// The point [along] px from the left or bottom end of the rail.
Offset _along(WidgetTester tester, double along) {
  final rail = tester.getRect(find.byKey(_rail));
  return Offset(rail.left + along, rail.center.dy);
}

/// Where the handle of a one-value track centers on [value].
Offset _at(WidgetTester tester, double value) =>
    _along(tester, 10 + value * 2.6);

void main() {
  group('tab', () {
    testWidgets('keyboard and focus: Tab reaches a one-value track once, and '
        'its focused look differs from idle', (tester) async {
      final around = _Around();
      await tester.pumpWidget(_host(_App().track(), around: around));

      await _tab(tester);
      expect(around.before.hasPrimaryFocus, isTrue);
      expect(_ringed(tester), isFalse);

      await _tab(tester);
      expect(_ringed(tester), isTrue);

      await _tab(tester);
      expect(around.after.hasPrimaryFocus, isTrue);
      expect(_ringed(tester), isFalse);
    });

    for (final (name, axis, direction) in const [
      ('horizontal', Axis.horizontal, TextDirection.ltr),
      ('vertical', Axis.vertical, TextDirection.ltr),
      ('right to left', Axis.horizontal, TextDirection.rtl),
    ]) {
      testWidgets('a $name range takes two Tab stops, start first', (
        tester,
      ) async {
        final around = _Around();
        await tester.pumpWidget(
          _host(
            _App(start: 20, end: 80).track(axis: axis),
            around: around,
            textDirection: direction,
          ),
        );
        await _tab(tester);

        await _tab(tester);
        expect(_ringed(tester, _startHandle), isTrue);
        expect(_ringed(tester), isFalse);

        await _tab(tester);
        expect(_ringed(tester, _startHandle), isFalse);
        expect(_ringed(tester), isTrue);

        await _tab(tester);
        expect(around.after.hasPrimaryFocus, isTrue);
      });
    }

    for (final (name, stop) in <(String, void Function(_App app))>[
      ('a disabled track', (app) => app.disabled = true),
      ('a track with no callback', (app) => app.hasCallbacks = false),
      (
        'a track on a reversed scale',
        (app) => app.scale = const SliderScale(min: 100, max: 0),
      ),
      (
        'a track with a step of 0',
        (app) => app.scale = const SliderScale(min: 0, max: 100, step: 0),
      ),
      (
        'a track on an endless scale',
        (app) => app.scale = const SliderScale(min: 0, max: double.infinity),
      ),
    ]) {
      testWidgets('$name takes no Tab stop', (tester) async {
        final around = _Around();
        final app = _App(start: 20, end: 80);
        stop(app);
        await tester.pumpWidget(_host(app.track(), around: around));

        await _tab(tester);
        await _tab(tester);

        expect(around.after.hasPrimaryFocus, isTrue);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('keys', () {
    for (final axis in Axis.values) {
      for (final (name, step, amounts) in const [
        ('a step', 2.0, [52.0, 52.0, 48.0, 48.0, 70.0, 30.0, 0.0, 100.0]),
        ('no step', null, [51.0, 51.0, 49.0, 49.0, 60.0, 40.0, 0.0, 100.0]),
      ]) {
        testWidgets('each key moves the value by its amount on a ${axis.name} '
            'track with $name', (tester) async {
          final app = _App(scale: SliderScale(min: 0, max: 100, step: step));
          await tester.pumpWidget(_host(app.track(axis: axis)));
          await _tab(tester);
          const keys = [
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowUp,
            LogicalKeyboardKey.arrowLeft,
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.pageUp,
            LogicalKeyboardKey.pageDown,
            LogicalKeyboardKey.home,
            LogicalKeyboardKey.end,
          ];

          for (final (index, key) in keys.indexed) {
            app.change(() => app.end = 50);
            await tester.pump();
            app.log.clear();

            await _press(tester, key);

            final value = amounts[index];
            expect(app.log, [
              'change $value',
              'end $value',
            ], reason: key.keyLabel);
          }
        });
      }
    }

    testWidgets('a key press and each repeat run change, then change end', (
      tester,
    ) async {
      final app = _App();
      await tester.pumpWidget(_host(app.track()));
      await _tab(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);

      expect(app.log, [
        'change 51.0',
        'end 51.0',
        'change 52.0',
        'end 52.0',
        'change 53.0',
        'end 53.0',
      ]);
    });

    testWidgets('a key at an end runs neither and keeps focus on the handle', (
      tester,
    ) async {
      final around = _Around();
      final app = _App(end: 100);
      await tester.pumpWidget(_host(app.track(), around: around));
      await _tab(tester);
      await _tab(tester);

      for (final key in const [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.pageUp,
        LogicalKeyboardKey.end,
      ]) {
        await _press(tester, key);
      }

      expect(app.log, isEmpty);
      expect(_ringed(tester), isTrue);
    });

    for (final modifier in const [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      testWidgets('an arrow with ${modifier.keyLabel} held does nothing', (
        tester,
      ) async {
        final app = _App();
        await tester.pumpWidget(_host(app.track()));
        await _tab(tester);

        await tester.sendKeyDownEvent(modifier);
        await _press(tester, LogicalKeyboardKey.arrowRight);
        await _press(tester, LogicalKeyboardKey.arrowUp);
        await _press(tester, LogicalKeyboardKey.home);
        await tester.sendKeyUpEvent(modifier);

        expect(app.log, isEmpty);
      });
    }

    for (final (axis, right, left) in const [
      (Axis.horizontal, 49.0, 51.0),
      (Axis.vertical, 51.0, 49.0),
    ]) {
      testWidgets('right to left swaps the sideways arrows of a horizontal '
          'track alone: ${axis.name}', (tester) async {
        final app = _App();
        await tester.pumpWidget(
          _host(app.track(axis: axis), textDirection: TextDirection.rtl),
        );
        await _tab(tester);

        for (final (key, value) in [
          (LogicalKeyboardKey.arrowRight, right),
          (LogicalKeyboardKey.arrowLeft, left),
          (LogicalKeyboardKey.arrowUp, 51.0),
          (LogicalKeyboardKey.arrowDown, 49.0),
        ]) {
          app.change(() => app.end = 50);
          await tester.pump();
          app.log.clear();

          await _press(tester, key);

          expect(app.log.last, 'end $value', reason: key.keyLabel);
        }
      });
    }

    testWidgets('Home and End on a range stop at the other handle', (
      tester,
    ) async {
      final app = _App(start: 20, end: 80);
      await tester.pumpWidget(_host(app.track()));
      await _tab(tester);

      for (final (key, expected) in [
        (LogicalKeyboardKey.end, '80.0..80.0'),
        (LogicalKeyboardKey.home, '0.0..80.0'),
      ]) {
        app.change(() => app.start = 20);
        await tester.pump();
        await _press(tester, key);
        expect(app.log.last, 'end $expected');
      }
      await _tab(tester);
      for (final (key, expected) in [
        (LogicalKeyboardKey.home, '20.0..20.0'),
        (LogicalKeyboardKey.end, '20.0..100.0'),
      ]) {
        app.change(() {
          app
            ..start = 20
            ..end = 80;
        });
        await tester.pump();
        await _press(tester, key);
        expect(app.log.last, 'end $expected');
      }
    });

    testWidgets('a reversed range moves the lower value as the start', (
      tester,
    ) async {
      final app = _App(start: 80, end: 20);
      await tester.pumpWidget(_host(app.track()));
      await _tab(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);

      expect(app.log, ['change 21.0..80.0', 'end 21.0..80.0']);
    });
  });

  group('during a drag', () {
    testWidgets('a key does nothing and is still taken', (tester) async {
      final app = _App(end: 20);
      await tester.pumpWidget(_host(app.track()));
      await _tab(tester);
      final gesture = await tester.startGesture(_at(tester, 20));
      await gesture.moveTo(_at(tester, 70));
      await tester.pump();

      final isTaken = await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(isTaken, isTrue);
      expect(app.log, ['change 70.0', 'end 70.0']);
      expect(app.end, 70);
    });
  });

  group('held off the scale or off a stop', () {
    for (final (key, expected) in const [
      (LogicalKeyboardKey.arrowRight, <String>[]),
      (LogicalKeyboardKey.pageUp, <String>[]),
      (LogicalKeyboardKey.end, <String>[]),
      (LogicalKeyboardKey.arrowLeft, ['change 99.0', 'end 99.0']),
      (LogicalKeyboardKey.home, ['change 0.0', 'end 0.0']),
    ]) {
      testWidgets('${key.keyLabel} on a value past the maximum counts only '
          'past the shown value', (tester) async {
        final app = _App(end: 150);
        await tester.pumpWidget(_host(app.track()));
        await _tab(tester);

        await _press(tester, key);

        expect(app.log, expected);
      });
    }

    testWidgets('a key never moves a handle against its direction', (
      tester,
    ) async {
      final app = _App(
        start: 52,
        end: 52,
        scale: const SliderScale(min: 0, max: 100, step: 5),
      );
      await tester.pumpWidget(_host(app.track()));
      await _tab(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.pageUp);

      expect(app.log, isEmpty);
    });
  });

  group('a range held off a stop', () {
    for (final (name, held, tabs, key) in const [
      ('End on the start handle', 52.0, 1, LogicalKeyboardKey.end),
      ('Home on the end handle', 53.0, 2, LogicalKeyboardKey.home),
    ]) {
      testWidgets('$name at ${held.round()} twice runs neither callback', (
        tester,
      ) async {
        final app = _App(
          start: held,
          end: held,
          scale: const SliderScale(min: 0, max: 100, step: 5),
        );
        await tester.pumpWidget(_host(app.track()));
        for (var tab = 0; tab < tabs; tab++) {
          await _tab(tester);
        }

        await _press(tester, key);

        expect(app.log, isEmpty);
      });
    }

    testWidgets('a key on one handle reports stops for both values', (
      tester,
    ) async {
      final app = _App(
        start: 52,
        end: 80,
        scale: const SliderScale(min: 0, max: 100, step: 5),
      );
      await tester.pumpWidget(_host(app.track()));
      await _tab(tester);
      await _tab(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);

      expect(app.log, ['change 50.0..85.0', 'end 50.0..85.0']);
    });
  });

  group('focus ring', () {
    testWidgets('the ring shows after a key and not after a tap', (
      tester,
    ) async {
      final app = _App();
      await tester.pumpWidget(_host(app.track()));

      await tester.tapAt(_at(tester, 60));
      await tester.pumpAndSettle();
      expect(_ringed(tester), isFalse);

      // The tapped handle has the focus, so a key moves it with no Tab.
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(app.log.last, 'end 61.0');
      expect(_ringed(tester), isTrue);

      await tester.tapAt(_at(tester, 61));
      await tester.pumpAndSettle();
      expect(_ringed(tester), isFalse);
    });

    testWidgets('a tap and a drag leave the moved handle focused', (
      tester,
    ) async {
      final app = _App(start: 20, end: 80);
      await tester.pumpWidget(_host(app.track()));

      await tester.tapAt(_along(tester, 6 + 30 * 2.56));
      await tester.pumpAndSettle();
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(app.log.last, 'end 31.0..80.0');

      await tester.dragFrom(
        _along(tester, 18 + 80 * 2.56),
        const Offset(-25.6, 0),
      );
      await tester.pumpAndSettle();
      expect(_ringed(tester), isFalse);
      await _press(tester, LogicalKeyboardKey.arrowRight);

      expect(app.log.last, 'end 31.0..71.0');
    });

    testWidgets('the ring of a one-value handle is a circle', (tester) async {
      await tester.pumpWidget(_host(_App().track()));
      await _tab(tester);

      final ring = _ringEdge(tester, _endHandle);

      expect(ring.tlRadiusX, greaterThanOrEqualTo(ring.width / 2));
      expect(ring.brRadiusX, ring.tlRadiusX);
      expect(ring.trRadiusX, ring.tlRadiusX);
    });

    for (final axis in Axis.values) {
      testWidgets('the ring of the start handle is whole beside the end one on '
          'the ${axis.name} track', (tester) async {
        final app = _App(start: 50);
        await tester.pumpWidget(_painted(app.track(axis: axis)));
        await _tab(tester);
        final box = tester.getRect(find.byKey(_startHandle));
        // The middle of the border's side that faces the end handle.
        final shared = axis == Axis.horizontal
            ? Offset(box.right + 3.5, box.center.dy)
            : Offset(box.center.dx, box.top - 3.5);

        final color = await _pixel(tester, shared);

        expect(color, fakeTheme.color.border.subtle.blue);
      });

      testWidgets('a tap leaves the end handle on top on the ${axis.name} '
          'track', (tester) async {
        final app = _App(start: 50);
        await tester.pumpWidget(_painted(app.track(axis: axis)));
        final box = tester.getRect(find.byKey(_startHandle));
        // Just inside the start handle, under the end handle's cut-out band.
        final covered = axis == Axis.horizontal
            ? Offset(box.right - 1.5, box.center.dy)
            : Offset(box.center.dx, box.top + 1.5);

        await tester.tapAt(box.center);
        await tester.pumpAndSettle();

        expect(
          await _pixel(tester, covered),
          fakeTheme.color.background.defaults.normal,
        );
      });
    }

    testWidgets('the ring of a range handle is rounded on its outer side', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_App(start: 20, end: 80).track()));

      await _tab(tester);
      final start = _ringEdge(tester, _startHandle);
      await _tab(tester);
      final end = _ringEdge(tester, _endHandle);

      expect(start.tlRadiusX, greaterThan(start.trRadiusX));
      expect(end.trRadiusX, greaterThan(end.tlRadiusX));
    });
  });

  group('after the lift of a drag', () {
    testWidgets('a key ends the time of drawing at once, so its value glides', (
      tester,
    ) async {
      final app = _App(end: 20);
      await tester.pumpWidget(
        _host(app.track(), glide: const Duration(milliseconds: 500)),
      );
      final gesture = await tester.startGesture(_at(tester, 20));
      await gesture.moveTo(_at(tester, 70));
      await gesture.up();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pump();

      expect(app.log.last, 'end 80.0');
      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(_at(tester, 70).dx, 1),
      );
      await tester.pumpAndSettle();
    });
  });
}
