import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

Widget _host(Widget child) => themedHost(
  Localizations(
    locale: const Locale('en'),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: HitOnlyRegion(child: Center(child: child)),
  ),
);

/// Pumps a track that keeps the values it reports, and returns every one.
Future<List<double>> _pumpTrack(
  WidgetTester tester, {
  double value = 20,
  double maximum = 51,
  double? step,
  double? keyStep = 5,
}) async {
  var held = value;
  final changes = <double>[];
  await tester.pumpWidget(
    _host(
      StatefulBuilder(
        builder: (context, setState) => StratumTrackHorizontal(
          value: held,
          maximum: maximum,
          step: step,
          keyStep: keyStep,
          semanticLabel: 'Position',
          onChanged: (next) {
            changes.add(next);
            setState(() => held = next);
          },
        ),
      ),
    ),
  );
  return changes;
}

Future<List<RangeValues>> _pumpRange(
  WidgetTester tester, {
  required RangeValues values,
}) async {
  var held = values;
  final changes = <RangeValues>[];
  await tester.pumpWidget(
    _host(
      StatefulBuilder(
        builder: (context, setState) => StratumTrackHorizontal.range(
          startValue: held.start,
          endValue: held.end,
          maximum: 51,
          step: 2,
          keyStep: 5,
          semanticLabel: 'Clip',
          onChanged: (next) {
            changes.add(next);
            setState(() => held = next);
          },
        ),
      ),
    ),
  );
  return changes;
}

Future<void> _focus(WidgetTester tester, [Key handle = _endHandle]) async {
  Focus.of(tester.element(find.byKey(handle))).requestFocus();
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _act(
  WidgetTester tester,
  String label,
  SemanticsAction action,
) async {
  tester.semantics.performAction(find.semantics.byLabel(label), action);
  await tester.pumpAndSettle();
}

void main() {
  group('the key step of a bare track', () {
    testWidgets('an arrow uses keyStep while dragging stays free', (
      tester,
    ) async {
      final changes = await _pumpTrack(tester);
      await _focus(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(changes.last, 25);

      await tester.drag(find.byKey(_endHandle), const Offset(33, 0));
      await tester.pumpAndSettle();
      expect(changes.last, greaterThan(25));
      expect(changes.last % 5, isNot(0));
    });

    testWidgets('the Page keys take the longer move', (tester) async {
      final changes = await _pumpTrack(tester, maximum: 600);
      await _focus(tester);

      await _press(tester, LogicalKeyboardKey.pageUp);
      await _press(tester, LogicalKeyboardKey.pageDown);

      expect(changes, [70, 20]);
    });

    testWidgets('a vertical track takes the key step too', (tester) async {
      final changes = <double>[];
      final ranges = <RangeValues>[];
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 120,
                child: StratumTrackVertical(
                  value: 20,
                  keyStep: 5,
                  semanticLabel: 'Bass',
                  onChanged: changes.add,
                ),
              ),
              SizedBox(
                height: 120,
                child: StratumTrackVertical.range(
                  startValue: 20,
                  endValue: 80,
                  keyStep: 5,
                  semanticLabel: 'Fade',
                  onChanged: ranges.add,
                ),
              ),
            ],
          ),
        ),
      );
      final semantics = tester.ensureSemantics();
      await tester.pump();

      await _act(tester, 'Bass', SemanticsAction.increase);
      await _act(tester, 'Fade Maximum', SemanticsAction.decrease);

      expect(changes, [25]);
      expect(ranges, [const RangeValues(20, 75)]);
      semantics.dispose();
    });

    testWidgets('a screen reader action moves by the key step', (tester) async {
      final semantics = tester.ensureSemantics();
      final changes = await _pumpTrack(tester);
      final data = find.semantics
          .byLabel('Position')
          .evaluate()
          .single
          .getSemanticsData();
      expect(data.increasedValue, '25');
      expect(data.decreasedValue, '15');

      await _act(tester, 'Position', SemanticsAction.increase);
      await _act(tester, 'Position', SemanticsAction.decrease);

      expect(changes, [25, 20]);
      semantics.dispose();
    });

    testWidgets('the last arrow before an end lands on the end', (
      tester,
    ) async {
      final changes = await _pumpTrack(tester, value: 48);
      await _focus(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);

      expect(changes, [51]);
    });

    testWidgets('a fractional key step lands on both ends in ten presses', (
      tester,
    ) async {
      final changes = await _pumpTrack(
        tester,
        value: 1,
        maximum: 1,
        keyStep: 0.1,
      );
      await _focus(tester);

      for (var press = 0; press < 10; press++) {
        await _press(tester, LogicalKeyboardKey.arrowDown);
      }
      expect(changes, [0.9, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2, 0.1, 0]);
      expect('${changes.last}', '0.0');

      changes.clear();
      for (var press = 0; press < 10; press++) {
        await _press(tester, LogicalKeyboardKey.arrowUp);
      }
      expect(changes, [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1]);
    });

    testWidgets('a value held past the end moves back from the end', (
      tester,
    ) async {
      final changes = await _pumpTrack(tester, value: 60);
      await _focus(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(changes, isEmpty);

      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(changes, [46]);
    });

    testWidgets('under right-to-left text Left and Right swap, not Up', (
      tester,
    ) async {
      final changes = <double>[];
      await tester.pumpWidget(
        _host(
          Directionality(
            textDirection: TextDirection.rtl,
            child: StratumTrackHorizontal(
              value: 20,
              keyStep: 5,
              semanticLabel: 'Position',
              onChanged: changes.add,
            ),
          ),
        ),
      );
      await _focus(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      await _press(tester, LogicalKeyboardKey.arrowUp);

      expect(changes, [15, 25, 25]);
    });

    testWidgets('a key step that is no multiple of step is only clamped', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final changes = await _pumpTrack(tester, step: 2);
      await _focus(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _act(tester, 'Position', SemanticsAction.increase);

      expect(changes, [25, 30]);
      semantics.dispose();
    });

    testWidgets('on a range a key or action leaves the other handle as held', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final changes = await _pumpRange(
        tester,
        values: const RangeValues(5, 17),
      );

      await _focus(tester);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(changes.last, const RangeValues(5, 22));

      await _act(tester, 'Clip Minimum', SemanticsAction.increase);
      expect(changes.last, const RangeValues(10, 22));

      await _focus(tester, _startHandle);
      await _press(tester, LogicalKeyboardKey.end);
      expect(changes.last, const RangeValues(22, 22));
      semantics.dispose();
    });

    testWidgets('with no key step the keys move as before', (tester) async {
      for (final (step, moves) in [
        (2.0, [22.0, 42.0]),
        (null, [21.0, 31.0]),
      ]) {
        final changes = await _pumpTrack(
          tester,
          maximum: 100,
          step: step,
          keyStep: null,
        );
        await _focus(tester);

        await _press(tester, LogicalKeyboardKey.arrowRight);
        await _press(tester, LogicalKeyboardKey.pageUp);

        expect(changes, moves, reason: 'step $step');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a key step that is not above zero stops a debug build', (
      tester,
    ) async {
      for (final track in const <Widget>[
        StratumTrackHorizontal(value: 1, keyStep: 0, semanticLabel: 'Position'),
        StratumTrackVertical(value: 1, keyStep: -5, semanticLabel: 'Position'),
      ]) {
        await tester.pumpWidget(_host(track));
        expect(
          tester.takeException(),
          isA<AssertionError>().having(
            (error) => '${error.message}',
            'message',
            contains('keyStep'),
          ),
        );
      }
    });

    testWidgets('a track given a key step it cannot use keeps its own steps', (
      tester,
    ) async {
      final changes = <double>[];
      await tester.pumpWidget(
        _host(
          SliderTrack(
            axis: Axis.horizontal,
            scale: const SliderScale(min: 0, max: 100),
            end: 20,
            keyStep: double.nan,
            lengths: sliderTrackLengths(
              StratumSliderMetrics.of(WidgetSize.medium),
            ),
            look: sliderTrackLook(fakeTheme.color, colored: true),
            semanticLabel: 'Position',
            onChanged: (_, end) => changes.add(end),
          ),
        ),
      );
      await _focus(tester);

      await _press(tester, LogicalKeyboardKey.arrowRight);

      expect(changes, [21]);
    });
  });
}
