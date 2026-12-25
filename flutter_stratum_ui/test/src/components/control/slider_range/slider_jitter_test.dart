import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/vertical_slider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _endHandle = Key('slider_track.handle.end');

/// A text that shows the value beside a track, so a wider one moves the track.
typedef _Player = Widget Function(double value, ValueChanged<double> change);

String _time(double seconds) =>
    '${seconds ~/ 60}:${(seconds.floor() % 60).toString().padLeft(2, '0')}';

final Map<String, (_Player, double, double)> _players = {
  'a time text before a track': (
    (value, change) => Row(
      children: [
        Text(_time(value)),
        Expanded(
          child: StratumTrackHorizontal(
            semanticLabel: 'Position',
            maximum: 1200,
            value: value,
            onChanged: change,
          ),
        ),
      ],
    ),
    // Ten minutes, where the text gains a digit, lies between the two.
    520,
    680,
  ),
  "a slider's side label": (
    (value, change) => StratumHorizontalSlider(
      semanticLabel: 'Volume',
      minLabel: '${value.round()}',
      maxLabel: '100',
      minMaxPosition: StratumSliderMinMaxPosition.leftRight,
      step: 1,
      value: value,
      onChanged: change,
    ),
    4,
    16,
  ),
};

/// A player whose text changes the track's length, and how a finger moves it.
typedef _Resizing = ({
  _Player player,
  double start,
  Offset raising,
  TextDirection textDirection,
});

final Map<String, _Resizing> _resizing = {
  'a remaining time text after a track that shrinks': (
    player: (value, change) => Row(
      children: [
        Expanded(
          child: StratumTrackHorizontal(
            semanticLabel: 'Position',
            maximum: 1200,
            value: value,
            onChanged: change,
          ),
        ),
        Text(_time(1200 - value)),
      ],
    ),
    // Ten minutes left, where the text loses a digit, is here.
    start: 600,
    raising: const Offset(0.5, 0),
    textDirection: TextDirection.ltr,
  ),
  'a side label right to left that widens': (
    player: (value, change) => StratumHorizontalSlider(
      semanticLabel: 'Volume',
      minLabel: '${value.round()}',
      maxLabel: '100',
      minMaxPosition: StratumSliderMinMaxPosition.leftRight,
      step: 1,
      value: value,
      onChanged: change,
    ),
    start: 10,
    raising: const Offset(-0.5, 0),
    textDirection: TextDirection.rtl,
  ),
  "a vertical slider's upper label that gains a line": (
    player: (value, change) => SizedBox(
      height: 500,
      child: Center(
        child: StratumVerticalSlider(
          semanticLabel: 'Volume',
          maxLabel: value >= 10 ? 'a\nb' : 'a',
          step: 1,
          maximum: 20,
          value: value,
          onChanged: change,
        ),
      ),
    ),
    start: 10,
    raising: const Offset(0, -0.5),
    textDirection: TextDirection.ltr,
  ),
};

void main() {
  for (final MapEntry(key: name, value: (player, low, high))
      in _players.entries) {
    for (final (direction, sign) in const [('right', 1.0), ('left', -1.0)]) {
      testWidgets('with $name that widens, a finger moving $direction reports '
          'no value back', (tester) async {
        var value = sign > 0 ? low : high;
        final seen = <double>[];
        await tester.pumpWidget(
          themedHost(
            HitOnlyRegion(
              child: Center(
                child: SizedBox(
                  width: 400,
                  child: StatefulBuilder(
                    builder: (context, setState) => player(
                      value,
                      (next) => setState(() {
                        value = next;
                        seen.add(next);
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final track = find.byType(SliderTrack);
        final left = tester.getTopLeft(track).dx;
        var finger = tester.getCenter(find.byKey(_endHandle));
        final drag = await tester.startGesture(finger);
        // Past the slop, and back to the handle.
        await drag.moveBy(const Offset(20, 0));
        await drag.moveBy(const Offset(-20, 0));
        await tester.pump();
        seen.clear();

        for (var i = 0; i < 120; i++) {
          finger += Offset(sign * 0.5, 0);
          await drag.moveTo(finger);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await drag.up();
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(track).dx, isNot(left));
        expect(seen, hasLength(greaterThan(5)));
        final ordered = [...seen]..sort((a, b) => sign * a > sign * b ? 1 : -1);
        expect(seen, ordered);
      });
    }
  }

  for (final MapEntry(key: name, value: it) in _resizing.entries) {
    for (final (way, sign) in const [('raises', 1.0), ('lowers', -1.0)]) {
      testWidgets(
        'with $name, a finger that $way the value reports none back',
        (tester) async {
          // A few steps on the near side of the text change.
          var value = it.start - sign * (it.start > 100 ? 40 : 4);
          final seen = <double>[];
          await tester.pumpWidget(
            themedHost(
              textDirection: it.textDirection,
              HitOnlyRegion(
                child: Center(
                  child: SizedBox(
                    width: 400,
                    child: StatefulBuilder(
                      builder: (context, setState) => it.player(
                        value,
                        (next) => setState(() {
                          value = next;
                          seen.add(next);
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          final track = find.byType(SliderTrack);
          final rect = tester.getRect(track);
          var finger = tester.getCenter(find.byKey(_endHandle));
          final drag = await tester.startGesture(finger);
          // Past the slop, and back to the handle.
          final slop = it.raising * 40;
          await drag.moveBy(slop);
          await drag.moveBy(-slop);
          await tester.pump();
          seen.clear();

          var resized = false;
          for (var i = 0; i < 160; i++) {
            finger += it.raising * sign;
            await drag.moveTo(finger);
            await tester.pump(const Duration(milliseconds: 16));
            resized = resized || tester.getRect(track).size != rect.size;
          }
          await drag.up();
          await tester.pumpAndSettle();

          expect(resized, isTrue);
          expect(seen, hasLength(greaterThan(3)));
          final ordered = [...seen]
            ..sort((a, b) => sign * a > sign * b ? 1 : -1);
          expect(seen, ordered);
        },
      );
    }
  }

  testWidgets('a track that shortens after the press is read as long as it '
      'was', (tester) async {
    var trailing = 0.0;
    var value = 50.0;
    late StateSetter set;
    await tester.pumpWidget(
      themedHost(
        HitOnlyRegion(
          child: Center(
            child: SizedBox(
              width: 400,
              child: StatefulBuilder(
                builder: (context, setState) {
                  set = setState;
                  return Padding(
                    padding: EdgeInsets.only(right: trailing),
                    child: StratumTrackHorizontal(
                      semanticLabel: 'Position',
                      value: value,
                      onChanged: (next) => setState(() => value = next),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(SliderTrack)),
    );
    set(() => trailing = 100);
    await tester.pump();

    await finger.moveBy(const Offset(96, 0));
    await finger.up();

    // A quarter of the 384 px the handle of the longer track travels.
    expect(value, moreOrLessEquals(75, epsilon: 0.5));
  });

  for (final (gesture, finish)
      in <(String, Future<void> Function(TestGesture))>[
        ('a tap', (finger) => finger.up()),
        (
          'a drag that ends where it began',
          (finger) async {
            await finger.moveBy(const Offset(30, 0));
            await finger.moveBy(const Offset(-30, 0));
            await finger.up();
          },
        ),
      ]) {
    testWidgets(
      'when the track moves after the press, $gesture picks the place '
      'the finger took on the track as it was',
      (tester) async {
        var indent = 0.0;
        var value = 0.0;
        late StateSetter set;
        await tester.pumpWidget(
          themedHost(
            HitOnlyRegion(
              child: Center(
                child: SizedBox(
                  width: 400,
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      set = setState;
                      return Padding(
                        padding: EdgeInsets.only(left: indent),
                        child: StratumTrackHorizontal(
                          semanticLabel: 'Position',
                          value: value,
                          onChanged: (next) => setState(() => value = next),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        final finger = await tester.startGesture(
          tester.getCenter(find.byType(SliderTrack)),
        );
        set(() => indent = 40);
        await tester.pump();
        await finish(finger);
        await tester.pump();

        expect(value, moreOrLessEquals(50, epsilon: 0.5));
      },
    );
  }

  testWidgets(
    'when a range moves and shortens after the press, a tap moves the '
    'handle that was nearer, to the place it pressed',
    (tester) async {
      var insets = EdgeInsets.zero;
      var values = const RangeValues(20, 60);
      late StateSetter set;
      await tester.pumpWidget(
        themedHost(
          HitOnlyRegion(
            child: Center(
              child: SizedBox(
                width: 400,
                child: StatefulBuilder(
                  builder: (context, setState) {
                    set = setState;
                    return Padding(
                      padding: insets,
                      child: StratumTrackHorizontal.range(
                        semanticLabel: 'Clip',
                        startValue: values.start,
                        endValue: values.end,
                        onChanged: (next) => setState(() => values = next),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      // On the 400 px track this is nearer the start handle; on the 300 px one
      // the end handle would be nearer.
      final finger = await tester.startGesture(
        tester.getRect(find.byType(SliderTrack)).centerLeft +
            const Offset(140, 0),
      );
      set(() => insets = const EdgeInsets.only(left: 40, right: 60));
      await tester.pump();
      await finger.up();
      await tester.pump();

      // 135 of the 380 px the handles travel on the longer track.
      expect(values.start, moreOrLessEquals(35.5, epsilon: 0.5));
      expect(values.end, 60);
    },
  );
}
