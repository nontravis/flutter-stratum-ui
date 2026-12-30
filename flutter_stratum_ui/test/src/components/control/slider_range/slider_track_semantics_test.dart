import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_parts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/vertical_slider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/explore_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _rail = Key('slider_track.rail');
const _endHandle = Key('slider_track.handle.end');

/// The app around a track: it holds the values, records each callback in one
/// list, and passes each new value back.
class _App {
  new({
    this.start,
    this.end = 50,
    this.scale = const SliderScale(min: 0, max: 100, step: 5),
    this.startWord,
    this.endWord,
    this.valueText,
  });

  double? start;
  double end;
  SliderScale scale;
  final String? startWord;
  final String? endWord;
  final String Function(double value)? valueText;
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
          startWord: startWord,
          endWord: endWord,
          valueText: valueText,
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

/// [child] under a [Localizations], which gives the semantics tree the text
/// direction an app gives it; without one a screen reader order is not sorted.
Widget _host(
  Widget child, {
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
  Duration? glide,
}) {
  return themedHost(
    Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Directionality(
        textDirection: textDirection,
        child: HitOnlyRegion(child: Center(child: child)),
      ),
    ),
    theme: glide == null ? null : motionTheme(fast: glide),
  );
}

/// The nodes a screen reader stops on, in its order.
List<SemanticsNode> _nodes(WidgetTester tester) =>
    tester.semantics.simulatedAccessibilityTraversal().toList();

List<String> _names(WidgetTester tester) => [
  for (final node in _nodes(tester)) node.label,
];

SemanticsNode _node(WidgetTester tester, [String name = 'Volume']) =>
    _nodes(tester).singleWhere((node) => node.label == name);

Future<void> _act(
  WidgetTester tester,
  SemanticsAction action, [
  String name = 'Volume',
]) async {
  tester.semantics.performAction(find.semantics.byLabel(name), action);
  await tester.pumpAndSettle();
}

bool _offers(SemanticsNode node, SemanticsAction action) =>
    node.getSemanticsData().hasAction(action);

void main() {
  group('one handle', () {
    testWidgets('screen reader: one slider with its name, its value, its '
        'states, and both actions', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(_App().track()));

      expect(_names(tester), ['Volume']);
      expect(
        _node(tester),
        matchesSemantics(
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
          label: 'Volume',
          value: '50',
          increasedValue: '55',
          decreasedValue: '45',
        ),
      );

      await _act(tester, SemanticsAction.focus);
      expect(
        _node(tester).getSemanticsData().flagsCollection.isFocused,
        Tristate.isTrue,
      );
      semantics.dispose();
    });

    for (final (name, step, raised) in const [
      ('a step', 5.0, 55.0),
      ('no step', null, 60.0),
    ]) {
      testWidgets('a screen reader action moves the value and runs both '
          'callbacks with $name', (tester) async {
        final semantics = tester.ensureSemantics();
        final app = _App(scale: SliderScale(min: 0, max: 100, step: step));
        await tester.pumpWidget(_host(app.track()));

        await _act(tester, SemanticsAction.increase);
        await _act(tester, SemanticsAction.decrease);

        expect(app.log, [
          'change $raised',
          'end $raised',
          'change 50.0',
          'end 50.0',
        ]);
        semantics.dispose();
      });
    }

    testWidgets('the value text function words the value and its neighbours', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_App(valueText: (value) => '${value.round()} lbs').track()),
      );

      final node = _node(tester);

      expect(node.value, '50 lbs');
      expect(node.increasedValue, '55 lbs');
      expect(node.decreasedValue, '45 lbs');
      semantics.dispose();
    });

    testWidgets('a value outside the scale reads as the end it draws at', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(_App(end: 150).track()));

      final node = _node(tester);

      expect(node.value, '100');
      expect(_offers(node, SemanticsAction.increase), isFalse);
      expect(_offers(node, SemanticsAction.decrease), isTrue);
      semantics.dispose();
    });
  });

  group('range', () {
    for (final (name, locale, start, end, names) in const [
      (
        'English',
        Locale('en'),
        null,
        null,
        ['Volume Minimum', 'Volume Maximum'],
      ),
      (
        'Thai',
        Locale('th'),
        null,
        null,
        ['Volume ค่าต่ำสุด', 'Volume ค่าสูงสุด'],
      ),
      ('given', Locale('en'), 'from', 'to', ['Volume from', 'Volume to']),
    ]) {
      testWidgets('each range handle reads the name and its $name word, start '
          'before end', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final axis in Axis.values) {
          for (final direction in TextDirection.values) {
            final app = _App(
              start: 20,
              end: 80,
              startWord: start,
              endWord: end,
            );
            await tester.pumpWidget(
              _host(
                app.track(axis: axis),
                locale: locale,
                textDirection: direction,
              ),
            );

            expect(_names(tester), names, reason: '$axis $direction');
            await tester.pumpWidget(const SizedBox.shrink());
          }
        }
        semantics.dispose();
      });
    }

    testWidgets('an action at the other handle is gone', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(_App(start: 50).track()));

      final start = _node(tester, 'Volume Minimum');
      final end = _node(tester, 'Volume Maximum');

      expect(_offers(start, SemanticsAction.increase), isFalse);
      expect(start.increasedValue, isEmpty);
      expect(_offers(start, SemanticsAction.decrease), isTrue);
      expect(_offers(end, SemanticsAction.decrease), isFalse);
      expect(end.decreasedValue, isEmpty);
      expect(_offers(end, SemanticsAction.increase), isTrue);
      semantics.dispose();
    });

    testWidgets('a reversed range reads and moves the lower value as the '
        'start', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = _App(start: 80, end: 20);
      await tester.pumpWidget(_host(app.track()));

      expect(_node(tester, 'Volume Minimum').value, '20');
      expect(_node(tester, 'Volume Maximum').value, '80');
      await _act(tester, SemanticsAction.increase, 'Volume Minimum');

      expect(app.log, ['change 25.0..80.0', 'end 25.0..80.0']);
      semantics.dispose();
    });
  });

  group('no input', () {
    for (final (name, stop, isEnabled) in <(String, void Function(_App), bool)>[
      (
        'a track with no callback reads its name and value',
        (app) => app.hasCallbacks = false,
        true,
      ),
      (
        'a disabled track reads as disabled',
        (app) => app.disabled = true,
        false,
      ),
    ]) {
      testWidgets('$name and offers no action', (tester) async {
        final semantics = tester.ensureSemantics();
        final app = _App();
        stop(app);
        await tester.pumpWidget(_host(app.track()));

        expect(
          _node(tester),
          matchesSemantics(
            isSlider: true,
            hasEnabledState: true,
            isEnabled: isEnabled,
            label: 'Volume',
            value: '50',
          ),
        );
        semantics.dispose();
      });
    }

    testWidgets('an unusable scale reads the minimum and offers no action', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final scale in const [
        SliderScale(min: 100, max: 0),
        SliderScale(min: 0, max: 100, step: 0),
        SliderScale(min: 0, max: double.infinity),
      ]) {
        await tester.pumpWidget(_host(_App(scale: scale).track()));

        final node = _node(tester);

        expect(double.parse(node.value), scale.min, reason: '$scale');
        expect(_offers(node, SemanticsAction.increase), isFalse);
        expect(_offers(node, SemanticsAction.decrease), isFalse);
        expect(tester.takeException(), isNull);
      }
      semantics.dispose();
    });
  });

  group('during a drag', () {
    testWidgets('a screen reader action does nothing', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = _App(end: 20);
      await tester.pumpWidget(_host(app.track()));
      final rail = tester.getRect(find.byKey(_rail));
      Offset at(double value) =>
          Offset(rail.left + 10 + value * 2.6, rail.center.dy);
      final gesture = await tester.startGesture(at(20));
      await gesture.moveTo(at(70));
      await tester.pump();

      tester.semantics.performAction(
        find.semantics.byLabel('Volume'),
        SemanticsAction.increase,
      );
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(app.log, ['change 70.0', 'end 70.0']);
      expect(app.end, 70);
      semantics.dispose();
    });
  });

  group('held off a stop', () {
    testWidgets('no action is offered that would move against its direction', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(_App(start: 52, end: 52).track()));

      final start = _node(tester, 'Volume Minimum');

      expect(_offers(start, SemanticsAction.increase), isFalse);
      expect(start.increasedValue, isEmpty);
      expect(_offers(start, SemanticsAction.decrease), isTrue);
      semantics.dispose();
    });
  });

  group('after the lift of a drag', () {
    testWidgets('a screen reader action ends the time of drawing at once, so '
        'its value glides', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = _App(end: 20);
      await tester.pumpWidget(
        _host(app.track(), glide: const Duration(milliseconds: 500)),
      );
      final rail = tester.getRect(find.byKey(_rail));
      Offset at(double value) =>
          Offset(rail.left + 10 + value * 2.6, rail.center.dy);
      final gesture = await tester.startGesture(at(20));
      await gesture.moveTo(at(70));
      await gesture.up();
      await tester.pump();

      tester.semantics.performAction(
        find.semantics.byLabel('Volume'),
        SemanticsAction.increase,
      );
      await tester.pump();

      expect(app.log.last, 'end 75.0');
      expect(
        tester.getCenter(find.byKey(_endHandle)).dx,
        closeTo(at(70).dx, 1),
      );
      await tester.pumpAndSettle();
      semantics.dispose();
    });
  });

  group('the node a finger explores', () {
    const trackKey = Key('slider_track.rail');
    final handles = {
      SliderHandle.start: const Key('slider_track.handle.start'),
      SliderHandle.end: const Key('slider_track.handle.end'),
    };

    for (final axis in Axis.values) {
      for (final direction in TextDirection.values) {
        for (final (start, end) in const [
          (null, 0.0),
          (null, 50.0),
          (null, 100.0),
          (0.0, 100.0),
          (0.0, 0.0),
          (100.0, 100.0),
          (50.0, 55.0),
        ]) {
          testWidgets('${axis.name} ${direction.name} $start..$end: each node '
              'is 24 px or more along the track and the touch area across '
              'it', (tester) async {
            final semantics = tester.ensureSemantics();
            await tester.pumpWidget(
              _host(
                _App(start: start, end: end).track(axis: axis),
                textDirection: direction,
              ),
            );
            await tester.pumpAndSettle();
            final flat = axis == Axis.horizontal;
            double along(Offset point) => flat ? point.dx : point.dy;
            double across(Offset point) => flat ? point.dy : point.dx;
            final names = start == null
                ? {SliderHandle.end: 'Volume'}
                : {
                    SliderHandle.start: 'Volume Minimum',
                    SliderHandle.end: 'Volume Maximum',
                  };
            final rects = <SliderHandle, Rect>{};
            for (final MapEntry(key: which, value: name) in names.entries) {
              final rect = screenRectOf(tester, _node(tester, name));
              final handle = tester.getCenter(find.byKey(handles[which]!));
              rects[which] = rect;
              // A finger meets the handle over the whole of that rect.
              final node = _node(tester, name);
              for (final MapEntry(key: at, value: point) in probePoints(
                rect,
              ).entries) {
                expect(
                  exploreAt(tester, point)?.id,
                  node.id,
                  reason: '$at of $name $rect',
                );
              }
              final reason = '$name $rect';
              expect(
                along(rect.bottomRight - rect.topLeft),
                moreOrLessEquals(24),
                reason: reason,
              );
              // The platform's minimum, 48 on the Android the test runs as.
              expect(
                across(rect.bottomRight - rect.topLeft),
                moreOrLessEquals(48),
                reason: reason,
              );
              expect(
                across(rect.center),
                moreOrLessEquals(across(handle)),
                reason: reason,
              );
              expect(rect.contains(handle), isTrue, reason: reason);
              final other = names.length == 2
                  ? tester.getCenter(
                      find.byKey(
                        handles[which == SliderHandle.start
                            ? SliderHandle.end
                            : SliderHandle.start]!,
                      ),
                    )
                  : null;
              if (other == null || (other - handle).distance >= 24) {
                expect(
                  along(rect.center),
                  moreOrLessEquals(along(handle)),
                  reason: reason,
                );
              }
            }
            if (rects.length == 2) {
              // No point is both, so the nearer handle is the one met.
              expect(
                rects[SliderHandle.start]!
                    .deflate(0.01)
                    .overlaps(rects[SliderHandle.end]!.deflate(0.01)),
                isFalse,
                reason: '$rects',
              );
            }
            expect(find.byKey(trackKey), findsOneWidget);
            await expectLater(
              tester,
              meetsGuideline(
                const MinimumTapTargetGuideline(
                  size: Size(24, 24),
                  link: 'https://www.w3.org/TR/WCAG22/#target-size-minimum',
                ),
              ),
            );
            semantics.dispose();
          });
        }
      }
    }
  });

  for (final (name, slider, count) in <(String, Widget, int)>[
    (
      'horizontal slider',
      const StratumHorizontalSlider(
        value: 0,
        semanticLabel: 'Volume',
        onChanged: _no,
      ),
      1,
    ),
    (
      'vertical slider',
      const StratumVerticalSlider(
        value: 100,
        semanticLabel: 'Volume',
        onChanged: _no,
      ),
      1,
    ),
    (
      'horizontal range',
      const StratumHorizontalSlider.range(
        startValue: 0,
        endValue: 100,
        semanticLabel: 'Volume',
        onChanged: _noRange,
      ),
      2,
    ),
    (
      'vertical range',
      const StratumVerticalSlider.range(
        startValue: 20,
        endValue: 25,
        semanticLabel: 'Volume',
        onChanged: _noRange,
      ),
      2,
    ),
  ]) {
    testWidgets('$name: a finger meets each handle over its whole node', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(Center(child: SizedBox(width: 300, height: 300, child: slider))),
      );
      await tester.pumpAndSettle();
      final handles = find.byType(SliderHandleNode);
      expect(handles, findsNWidgets(count));

      for (var i = 0; i < count; i++) {
        expectFingerMeets(
          tester,
          tester.getSemantics(handles.at(i)),
          reason: '$name $i',
        );
      }
      semantics.dispose();
    });
  }
}

void _no(double value) {}

void _noRange(RangeValues values) {}
