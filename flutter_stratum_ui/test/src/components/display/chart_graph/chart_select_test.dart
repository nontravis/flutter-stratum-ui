import 'dart:ui' show SemanticsAction, Tristate;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_mark_probe.dart';
import 'chart_reading_probe.dart';

const _dayCount = 10;

DateTime _day(int index) => DateTime(2026, 1, 1 + index);

StratumChartPlace _date(int index) => StratumChartPlace.date(_day(index));

/// What the app hears: the place of each item, null for a clear.
class _Heard {
  final List<StratumChartPlace?> places = [];

  void call(StratumChartHit? hit) => places.add(hit?.place);
}

StratumLineSeries _series(
  Iterable<int> days, [
  ColorEnum color = ColorEnum.brand,
]) => StratumLineSeries(
  points: [
    for (final day in days) StratumLinePoint(date: _day(day), value: day + 1),
  ],
  color: color,
);

final List<int> _allDays = [for (var i = 0; i < _dayCount; i++) i];

Widget _line({
  Key? key,
  List<StratumLineSeries>? series,
  ValueChanged<StratumChartHit?>? onPicked,
  ValueChanged<StratumChartHit?>? onHeard,
  StratumChartController? controller,
  StratumLineCurve curve = StratumLineCurve.linear,
  bool showHover = true,
  bool loading = false,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    key: key,
    series: series ?? [_series(_allDays)],
    from: _day(0),
    to: _day(_dayCount - 1),
    curve: curve,
    controller: controller,
    showHover: showHover,
    loading: loading,
    onHighlightChanged: onHeard,
    onSelectionChanged: onPicked,
  ),
);

Widget _bars({
  int count = _dayCount,
  num add = 1,
  ValueChanged<StratumChartHit?>? onPicked,
  StratumChartController? controller,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: [
      for (var i = 0; i < count; i++) StratumBar(label: 'b$i', value: i + add),
    ],
    from: _day(0),
    to: _day(_dayCount - 1),
    controller: controller,
    onSelectionChanged: onPicked,
  ),
);

/// [child] on the one page of an app, with its default keys and focus.
Widget _app(
  Widget child, {
  StratumThemeData? theme,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
}) => StratumThemeApplication(
  themes: highContrast == StratumHighContrastMode.on
      ? defaultThemeSet
      : StratumThemeSet(light: theme ?? fakeTheme),
  themeMode: ThemeMode.light,
  highContrast: highContrast,
  child: WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: Center(child: child),
  ),
);

/// [child], with each key it leaves to the page added to [keys].
Widget _heardKeys(List<LogicalKeyboardKey> keys, {required Widget child}) =>
    Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent) keys.add(event.logicalKey);
        return KeyEventResult.ignored;
      },
      child: child,
    );

StratumChartController _controller({StratumChartPlace? selected}) {
  final controller = StratumChartController(selected: selected);
  addTearDown(controller.dispose);
  return controller;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// The point of the plot in the band of the item at [index].
Offset _over(WidgetTester tester, num index, {Finder? chart}) {
  final plot = chartPlotRect(tester, chart: chart);
  // On a line the date itself, off the edge where two bands meet.
  final isBar = tester.any(find.byType(BarChart));
  return Offset(
    plot.left + plot.width * (index + (isBar ? 0.5 : 0.1)) / _dayCount,
    plot.center.dy,
  );
}

Future<void> _tap(WidgetTester tester, num index, {Finder? chart}) async {
  await tester.tapAt(_over(tester, index, chart: chart));
  await tester.pump();
}

/// The day a solid line marks, or null for none.
double? _pickedDay(WidgetTester tester, {Finder? chart}) {
  final line = paintedPointMarks(tester, chart: chart).solids.singleOrNull;
  if (line == null) return null;
  final plot = chartPlotRect(tester, chart: chart);
  return (line.start.dx - plot.left) / plot.width * _dayCount;
}

Matcher _isDay(int day) =>
    isA<double>().having((x) => x, 'day', closeTo(day, 0.001));

/// The opacity each bar is drawn in now, from the last frame of the engine.
List<double> _barAlphas(WidgetTester tester) {
  final leaf = tester.widget(
    find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == 'BarChartLeaf',
    ),
  );
  final data = (leaf as dynamic).data as BarChartData;
  return [for (final group in data.barGroups) group.barRods[1].color!.a];
}

List<Matcher> _fadedBut(int full) => [
  for (var i = 0; i < _dayCount; i++) closeTo(i == full ? 1 : 0.4, 0.001),
];

SemanticsNode _pointNode(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

Future<void> _act(
  WidgetTester tester,
  SemanticsNode node,
  SemanticsAction action,
) async {
  tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
    node.id,
    action,
  );
  await tester.pump();
}

final Finder _card = find.byType(ChartCard);

Finder _inCard(String text) =>
    find.descendant(of: _card, matching: find.textContaining(text));

void main() {
  group('picking', () {
    final picks = <String, Future<void> Function(WidgetTester)>{
      'a click': (tester) async {
        await tester.tapAt(_over(tester, 0), kind: PointerDeviceKind.mouse);
        await tester.pump();
      },
      'a tap': (tester) => _tap(tester, 0),
      'Enter': (tester) async {
        await _press(tester, .home);
        await _press(tester, .enter);
      },
      'Space': (tester) async {
        await _press(tester, .home);
        await _press(tester, .space);
      },
      "a reader's double tap": (tester) async {
        // A decrease from the first item stays there.
        await _act(tester, chartReaderNode(tester)!, .increase);
        await _act(tester, chartReaderNode(tester)!, .decrease);
        await _act(tester, chartReaderNode(tester)!, .tap);
      },
    };
    for (final MapEntry(key: name, value: pick) in picks.entries) {
      testWidgets('$name selects the item and the app hears it; the same again '
          'clears it and the app hears null', (tester) async {
        final heard = _Heard();
        final controller = _controller();
        await tester.pumpWidget(
          _app(_line(onPicked: heard.call, controller: controller)),
        );
        await _press(tester, .tab);

        await pick(tester);
        expect(controller.selected, _date(0));
        expect(_pickedDay(tester), _isDay(0));
        await pick(tester);
        expect(controller.selected, isNull);
        expect(_pickedDay(tester), isNull);
        expect(heard.places, [_date(0), null]);
      });
    }

    testWidgets('a bar gives its own place', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(_app(_bars(onPicked: heard.call)));
      await _tap(tester, 3);
      expect(heard.places, const [StratumChartPlace.bar(3)]);
    });

    testWidgets('a held Enter picks once and leaves nothing to the page', (
      tester,
    ) async {
      final heard = _Heard();
      final keys = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _app(_heardKeys(keys, child: _line(onPicked: heard.call))),
      );
      await _press(tester, .tab);
      await _press(tester, .home);
      keys.clear();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      expect(heard.places, [_date(0)]);
      expect(keys, isEmpty);
    });

    testWidgets('Enter with no item marked goes on to the page', (
      tester,
    ) async {
      final heard = _Heard();
      final keys = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _app(_heardKeys(keys, child: _line(onPicked: heard.call))),
      );
      await _press(tester, .tab);
      keys.clear();
      await _press(tester, .enter);
      expect(keys, [LogicalKeyboardKey.enter]);
      expect(heard.places, isEmpty);
    });
  });

  testWidgets("with a callback the parent's tap does not run; with none it "
      'runs, nothing is selected, and Enter goes on to the page', (
    tester,
  ) async {
    var parentTaps = 0;
    final heard = _Heard();
    final controller = _controller();
    final keys = <LogicalKeyboardKey>[];
    Widget host(ValueChanged<StratumChartHit?>? onPicked) => _app(
      _heardKeys(
        keys,
        child: GestureDetector(
          onTap: () => parentTaps++,
          child: _line(onPicked: onPicked, controller: controller),
        ),
      ),
    );
    await tester.pumpWidget(host(heard.call));
    await _tap(tester, 2);
    expect(parentTaps, 0);
    await _tap(tester, 2);
    expect(heard.places, [_date(2), null]);

    await tester.pumpWidget(host(null));
    await _tap(tester, 2);
    expect(parentTaps, 1);
    await _press(tester, .tab);
    await _press(tester, .home);
    keys.clear();
    await _press(tester, .enter);
    expect(keys, [LogicalKeyboardKey.enter]);
    expect(controller.selected, isNull);
  });

  testWidgets('a drag selects nothing', (tester) async {
    final heard = _Heard();
    await tester.pumpWidget(_app(_line(onPicked: heard.call)));
    for (final step in const [Offset(40, 0), Offset(0, 40)]) {
      final finger = await tester.startGesture(_over(tester, 2));
      await finger.moveBy(step);
      await finger.moveBy(step);
      await finger.up();
      await tester.pump();
    }
    expect(heard.places, isEmpty);
  });

  testWidgets('a second finger that taps during a drag selects nothing', (
    tester,
  ) async {
    final heard = _Heard();
    await tester.pumpWidget(_app(_line(onPicked: heard.call)));
    final finger = await tester.startGesture(_over(tester, 2));
    await finger.moveBy(const Offset(30, 0));
    await finger.moveBy(const Offset(30, 0));
    await tester.tapAt(_over(tester, 8), pointer: 9);
    await finger.up();
    await tester.pump();
    expect(heard.places, isEmpty);
  });

  testWidgets('a tap before the first point of a step line changes nothing', (
    tester,
  ) async {
    final heard = _Heard();
    final controller = _controller(selected: _date(6));
    await tester.pumpWidget(
      _app(
        _line(
          series: [
            _series([4, 6]),
          ],
          curve: StratumLineCurve.step,
          controller: controller,
          onPicked: heard.call,
        ),
      ),
    );
    await _tap(tester, 1);
    expect(controller.selected, _date(6));
    expect(heard.places, isEmpty);
  });

  group('the selected look', () {
    testWidgets(
      'a selected bar dims the others to 40 %, and a hover dims none',
      (tester) async {
        await tester.pumpWidget(_app(_bars(onPicked: (_) {})));
        final mouse = await _mouse(tester);
        await mouse.moveTo(_over(tester, 2));
        await tester.pumpAndSettle();
        expect(paintedBand(tester), isNotNull);
        expect(_barAlphas(tester), everyElement(1));

        await _tap(tester, 2);
        await tester.pumpAndSettle();
        expect(_barAlphas(tester), _fadedBut(2));

        await _tap(tester, 2);
        await tester.pumpAndSettle();
        expect(_barAlphas(tester), everyElement(1));
      },
    );

    testWidgets("the bars fade on the theme's fast level when the app rebuilds "
        'at the pick, and new data moves on the normal one', (tester) async {
      final theme = motionTheme(
        fast: const Duration(milliseconds: 100),
        normal: const Duration(milliseconds: 400),
      );
      final controller = _controller();
      var add = 1;
      late StateSetter rebuild;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return _bars(
                add: add,
                controller: controller,
                onPicked: (_) => setState(() {}),
              );
            },
          ),
          theme: theme,
        ),
      );
      double fadedAlpha() => _barAlphas(tester).last;

      await _tap(tester, 2);
      expect(fadedAlpha(), 1);
      await tester.pump(const Duration(milliseconds: 50));
      expect(fadedAlpha(), closeTo(0.7, 0.01));
      await tester.pump(const Duration(milliseconds: 51));
      expect(fadedAlpha(), closeTo(0.4, 0.001));

      rebuild(() => add = 2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(_barAlphas(tester), _fadedBut(2));
    });

    testWidgets('reduced motion: the bars fade at once', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: _bars(controller: controller),
          ),
        ),
      );
      controller.selected = const StratumChartPlace.bar(4);
      await tester.pump();
      await tester.pump();
      expect(_barAlphas(tester), _fadedBut(4));
    });

    testWidgets(
      'a bar selected from the start is drawn so in the first frame',
      (tester) async {
        await tester.pumpWidget(
          _app(
            _bars(
              controller: _controller(selected: const StratumChartPlace.bar(1)),
            ),
          ),
        );
        expect(_barAlphas(tester), _fadedBut(1));
      },
    );

    testWidgets('a selected date has a solid line and a ring at each dot, and '
        'no line dims', (tester) async {
      await tester.pumpWidget(
        _app(
          _line(
            series: [
              _series(_allDays, ColorEnum.blue),
              _series([2, 5], ColorEnum.green),
            ],
            onPicked: (_) {},
          ),
        ),
      );
      await _tap(tester, 2);
      await tester.pumpAndSettle();
      final marks = paintedPointMarks(tester);
      expect(marks.dashes, isEmpty);
      expect(_pickedDay(tester), _isDay(2));
      expect(marks.halos, hasLength(2));
      expect([
        for (final line
            in tester.widget<LineChart>(chartPlots()).data.lineBarsData)
          line.color!.a,
      ], everyElement(1));
    });

    testWidgets('a pick of a date repaints no plot', (tester) async {
      await tester.pumpWidget(_app(_line(onPicked: (_) {})));
      final engine = tester.widget(chartPlots());
      await _tap(tester, 2);
      expect(tester.widget(chartPlots()), same(engine));
    });

    testWidgets('a move over bars builds no plot again', (tester) async {
      await tester.pumpWidget(_app(_bars(onPicked: (_) {})));
      final engine = tester.widget(chartPlots());
      final mouse = await _mouse(tester);
      for (var i = 0; i < _dayCount; i++) {
        await mouse.moveTo(_over(tester, i));
        await tester.pump();
      }
      expect(tester.widget(chartPlots()), same(engine));
    });

    for (final (name, chart) in [
      ('bar', _bars(onPicked: (_) {})),
      ('date', _line(onPicked: (_) {})),
    ]) {
      testWidgets('color-only meaning: a picked $name and its node each show a '
          'cue but color, under high contrast', (tester) async {
        await tester.pumpWidget(
          _app(chart, highContrast: StratumHighContrastMode.on),
        );
        await _tap(tester, 2);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        if (name == 'bar') {
          expect(paintedBands(tester), hasLength(1));
          expect(_barAlphas(tester), _fadedBut(2));
        } else {
          expect(_pickedDay(tester), _isDay(2));
          expect(paintedPointMarks(tester).halos, hasLength(1));
        }
        final node = _pointNode(
          tester,
          name == 'bar' ? 'b2, 3' : 'Jan 3, 2026, 3',
        );
        expect(node.flagsCollection.isSelected, Tristate.isTrue);
      });
    }
  });

  testWidgets('the card names the selected item until another is read; then it '
      'names that one, and the selected mark stays', (tester) async {
    await tester.pumpWidget(_app(_line(onPicked: (_) {})));
    await _tap(tester, 2);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(markedX(tester), isNull);
    expect(_inCard('Jan 3'), findsOneWidget);

    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, 7));
    await tester.pumpAndSettle();
    expect(_inCard('Jan 8'), findsOneWidget);
    expect(_pickedDay(tester), _isDay(2));

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(_inCard('Jan 3'), findsOneWidget);
  });

  testWidgets('Escape clears the item read, then the selected one, then goes '
      'on, and the app hears null for each', (tester) async {
    final read = _Heard();
    final picked = _Heard();
    final keys = <LogicalKeyboardKey>[];
    await tester.pumpWidget(
      _app(
        _heardKeys(
          keys,
          child: _line(onHeard: read.call, onPicked: picked.call),
        ),
      ),
    );
    await _press(tester, .tab);
    await _press(tester, .home);
    await _press(tester, .enter);
    keys.clear();

    await _press(tester, .escape);
    expect(read.places, [_date(0), null]);
    expect(picked.places, [_date(0)]);
    await _press(tester, .escape);
    expect(picked.places, [_date(0), null]);
    expect(keys, isEmpty);
    await _press(tester, .escape);
    expect(keys, [LogicalKeyboardKey.escape]);
  });

  testWidgets('with no focus on the chart a selected item does not take the '
      "page's Escape", (tester) async {
    final controller = _controller(selected: _date(2));
    const page = Key('page');
    await tester.pumpWidget(_app(const SizedBox(key: page)));
    showGeneralDialog<void>(
      context: tester.element(find.byKey(page)),
      barrierDismissible: true,
      barrierLabel: 'Close',
      pageBuilder: (_, _, _) => Center(
        child: _line(controller: controller, onPicked: (_) {}),
      ),
    ).ignore();
    await tester.pumpAndSettle();
    expect(_card, findsOneWidget);

    await _press(tester, .escape);
    await tester.pumpAndSettle();
    expect(find.byType(StratumLineChart), findsNothing);
    expect(controller.selected, _date(2));
  });

  testWidgets('focus that leaves clears the item read and keeps the pick', (
    tester,
  ) async {
    final controller = _controller();
    await tester.pumpWidget(
      _app(_line(controller: controller, onPicked: (_) {})),
    );
    await _press(tester, .tab);
    await _press(tester, .home);
    await _press(tester, .enter);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(controller.highlighted, isNull);
    expect(controller.selected, _date(0));
  });

  testWidgets('an item the app selects shows with no callback, and calls none '
      'with one', (tester) async {
    final controller = _controller(selected: _date(3));
    final heard = _Heard();
    await tester.pumpWidget(_app(_line(controller: controller)));
    expect(_pickedDay(tester), _isDay(3));

    await tester.pumpWidget(
      _app(_line(controller: controller, onPicked: heard.call)),
    );
    controller.selected = _date(4);
    await tester.pump();
    expect(_pickedDay(tester), _isDay(4));
    controller.selected = null;
    await tester.pump();
    expect(heard.places, isEmpty);
  });

  group('new data', () {
    for (final (name, days) in [
      ('without the selected item', [0, 1]),
      ('that is empty', <int>[]),
    ]) {
      testWidgets('$name clears it, and the app hears null once', (
        tester,
      ) async {
        final heard = _Heard();
        final controller = _controller();
        Widget host(List<int> days) => _app(
          _line(
            series: [_series(days)],
            controller: controller,
            onPicked: heard.call,
          ),
        );
        await tester.pumpWidget(host(_allDays));
        await _tap(tester, 3);

        await tester.pumpWidget(host(days));
        await tester.pump();
        await tester.pumpWidget(host(days));
        await tester.pump();
        expect(controller.selected, isNull);
        expect(heard.places, [_date(3), null]);
      });
    }

    testWidgets('under the selected item keeps it, and a loading chart shows '
        'it again after', (tester) async {
      final heard = _Heard();
      final controller = _controller();
      Widget host({bool loading = false}) => _app(
        _line(
          series: [_series(_allDays)],
          controller: controller,
          onPicked: heard.call,
          loading: loading,
        ),
      );
      await tester.pumpWidget(host());
      await _tap(tester, 3);
      await tester.pumpWidget(host(loading: true));
      await tester.pump();
      expect(controller.selected, _date(3));
      expect(_pickedDay(tester), isNull);

      await tester.pumpWidget(host());
      await tester.pump();
      expect(_pickedDay(tester), _isDay(3));
      expect(heard.places, [_date(3)]);
    });
  });

  testWidgets('two charts on one controller show one pick, and only the chart '
      'it was made on calls back', (tester) async {
    const first = Key('first');
    const second = Key('second');
    final firstHeard = _Heard();
    final secondHeard = _Heard();
    final controller = _controller();
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _line(
              key: first,
              controller: controller,
              onPicked: firstHeard.call,
            ),
            _line(
              key: second,
              controller: controller,
              onPicked: secondHeard.call,
            ),
          ],
        ),
      ),
    );
    await _tap(tester, 6, chart: find.byKey(second));
    expect(_pickedDay(tester, chart: find.byKey(first)), _isDay(6));
    expect(_pickedDay(tester, chart: find.byKey(second)), _isDay(6));
    expect(firstHeard.places, isEmpty);
    expect(secondHeard.places, [_date(6)]);
  });

  group('a pick on one of two charts that share a controller', () {
    const picked = Key('picked');
    const other = Key('other');

    /// Two charts, the one the test picks on under the other one unless
    /// [isPickedFirst].
    Widget pair(
      StratumChartController controller, {
      required ValueChanged<StratumChartHit?>? onPicked,
      required ValueChanged<StratumChartHit?>? onOther,
      bool isPickedFirst = false,
      List<int>? days,
    }) {
      Widget chart(Key key, ValueChanged<StratumChartHit?>? onHeard) => _line(
        key: key,
        series: [_series(days ?? _allDays)],
        controller: controller,
        onPicked: onHeard,
      );
      final charts = [chart(other, onOther), chart(picked, onPicked)];
      return _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: isPickedFirst ? charts.reversed.toList() : charts,
        ),
      );
    }

    /// The first Escape clears what the last tap reads.
    Future<void> escapeOnFirst(WidgetTester tester) async {
      await _press(tester, .tab);
      await _press(tester, .escape);
      await _press(tester, .escape);
    }

    for (final (name, isOtherPicking) in [
      ('one that takes picks too', true),
      ('one that takes none', false),
    ]) {
      testWidgets('is told cleared where it was made at Escape on the other '
          'chart, $name', (tester) async {
        final heard = _Heard();
        final otherHeard = _Heard();
        final controller = _controller();
        await tester.pumpWidget(
          pair(
            controller,
            onPicked: heard.call,
            onOther: isOtherPicking ? otherHeard.call : null,
          ),
        );
        await _tap(tester, 3, chart: find.byKey(picked));
        await escapeOnFirst(tester);
        expect(controller.selected, isNull);
        expect(heard.places, [_date(3), null]);
        expect(otherHeard.places, isEmpty);
      });

      for (final isPickedFirst in [true, false]) {
        testWidgets('is told cleared once where it was made when both lose '
            'the item, the picked chart ${isPickedFirst ? 'first' : 'last'} '
            'beside $name', (tester) async {
          final heard = _Heard();
          final otherHeard = _Heard();
          final controller = _controller();
          Widget host(List<int> days) => pair(
            controller,
            onPicked: heard.call,
            onOther: isOtherPicking ? otherHeard.call : null,
            isPickedFirst: isPickedFirst,
            days: days,
          );
          await tester.pumpWidget(host(_allDays));
          await _tap(tester, 3, chart: find.byKey(picked));
          await tester.pumpWidget(host([0, 1]));
          await tester.pump();
          expect(controller.selected, isNull);
          expect(heard.places, [_date(3), null]);
          expect(otherHeard.places, isEmpty);
        });
      }
    }

    testWidgets('is told cleared where it was made at a tap on the same item '
        'of the other chart', (tester) async {
      final heard = _Heard();
      final otherHeard = _Heard();
      await tester.pumpWidget(
        pair(_controller(), onPicked: heard.call, onOther: otherHeard.call),
      );
      await _tap(tester, 3, chart: find.byKey(picked));
      await _tap(tester, 3, chart: find.byKey(other));
      expect(heard.places, [_date(3), null]);
      expect(otherHeard.places, isEmpty);
    });

    testWidgets('is no longer its own once the app selects another item, so '
        'the chart that clears that one tells its own app', (tester) async {
      final heard = _Heard();
      final otherHeard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        pair(controller, onPicked: heard.call, onOther: otherHeard.call),
      );
      await _tap(tester, 3, chart: find.byKey(picked));
      controller.selected = _date(5);
      await escapeOnFirst(tester);
      expect(controller.selected, isNull);
      expect(heard.places, [_date(3)]);
      expect(otherHeard.places, [null]);
    });

    testWidgets('is told cleared by the chart that stays, once the picked '
        'chart has left', (tester) async {
      final heard = _Heard();
      final otherHeard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        pair(controller, onPicked: heard.call, onOther: otherHeard.call),
      );
      await _tap(tester, 3, chart: find.byKey(picked));
      await tester.pumpWidget(
        _app(_line(controller: controller, onPicked: otherHeard.call)),
      );
      await tester.pump();
      await escapeOnFirst(tester);
      expect(controller.selected, isNull);
      expect(heard.places, [_date(3)]);
      expect(otherHeard.places, [null]);
    });

    testWidgets('ends where it was made when the other chart picks another '
        'item, and each app hears that once', (tester) async {
      final heard = _Heard();
      final otherHeard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        pair(controller, onPicked: heard.call, onOther: otherHeard.call),
      );
      await _tap(tester, 3, chart: find.byKey(picked));
      await _tap(tester, 5, chart: find.byKey(other));
      expect(controller.selected, _date(5));
      expect(heard.places, [_date(3), null]);
      expect(otherHeard.places, [_date(5)]);
    });

    testWidgets('gives null before the hit of the other chart to a callback '
        'both share, and none before the next hit of its own', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(
        pair(_controller(), onPicked: heard.call, onOther: heard.call),
      );
      await _tap(tester, 3, chart: find.byKey(picked));
      await _tap(tester, 4, chart: find.byKey(picked));
      await _tap(tester, 5, chart: find.byKey(other));
      expect(heard.places, [_date(3), _date(4), null, _date(5)]);
    });
  });

  group('a pick on a chart whose app swaps its controller', () {
    const swapped = Key('swapped');
    const other = Key('other');

    testWidgets('ends, and the app hears null once, while the old controller '
        'keeps it for its other chart', (tester) async {
      final picked = _Heard();
      final first = _controller();
      final second = _controller(selected: _date(5));
      Widget host(StratumChartController controller) => _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _line(key: swapped, controller: controller, onPicked: picked.call),
            _line(key: other, controller: first),
          ],
        ),
      );
      await tester.pumpWidget(host(first));
      await _tap(tester, 3, chart: find.byKey(swapped));
      await tester.pumpWidget(host(second));
      await tester.pump();
      expect(picked.places, [_date(3), null]);
      expect(second.selected, _date(5));
      expect(_pickedDay(tester, chart: find.byKey(other)), _isDay(3));
    });

    testWidgets('stays when the new controller holds the same item, and the '
        'app hears null once another chart clears it there', (tester) async {
      final picked = _Heard();
      final second = _controller(selected: _date(3));
      Widget host(StratumChartController? controller) => _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _line(key: swapped, controller: controller, onPicked: picked.call),
            _line(key: other, controller: second, onPicked: (_) {}),
          ],
        ),
      );
      await tester.pumpWidget(host(null));
      await _tap(tester, 3, chart: find.byKey(swapped));
      await tester.pumpWidget(host(second));
      await tester.pump();
      expect(picked.places, [_date(3)]);

      await _tap(tester, 3, chart: find.byKey(other));
      expect(picked.places, [_date(3), null]);

      await tester.pumpWidget(host(null));
      await tester.pump();
      expect(_pickedDay(tester, chart: find.byKey(swapped)), isNull);
    });

    for (final (name, day, last) in [
      ('clears it', 3, null),
      ('picks another', 5, _date(5)),
    ]) {
      testWidgets('stays when the other chart there picked the same item, and '
          'both apps hear its end once when that chart $name', (tester) async {
        final picked = _Heard();
        final pickedOnOther = _Heard();
        final first = _controller();
        final second = _controller();
        Widget host(StratumChartController controller) => _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _line(
                key: swapped,
                controller: controller,
                onPicked: picked.call,
              ),
              _line(
                key: other,
                controller: second,
                onPicked: pickedOnOther.call,
              ),
            ],
          ),
        );
        await tester.pumpWidget(host(first));
        await _tap(tester, 3, chart: find.byKey(swapped));
        await _tap(tester, 3, chart: find.byKey(other));
        await tester.pumpWidget(host(second));
        await tester.pump();
        expect(picked.places, [_date(3)]);

        await _tap(tester, day, chart: find.byKey(other));
        expect(picked.places, [_date(3), null]);
        expect(pickedOnOther.places, [_date(3), last]);
      });
    }
  });

  testWidgets('a chart that gets another controller in place of a disposed one '
      'tells the app once that its item is read no more', (tester) async {
    final heard = _Heard();
    final first = StratumChartController();
    final second = _controller();
    Widget host(StratumChartController controller) =>
        _app(_line(controller: controller, onHeard: heard.call));
    await tester.pumpWidget(host(first));
    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, 3));
    await tester.pump();
    first.dispose();
    await tester.pumpWidget(host(second));
    await tester.pump();
    expect(heard.places, [_date(3), null]);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(heard.places, [_date(3), null]);
  });

  testWidgets('a swap of the controller ends the item the app heard, also when '
      'the app has set another one since', (tester) async {
    final heard = _Heard();
    final first = _controller();
    final second = _controller()..highlighted = _date(1);
    Widget host(StratumChartController controller) =>
        _app(_line(controller: controller, onHeard: heard.call));
    await tester.pumpWidget(host(first));
    await _press(tester, .tab);
    await _press(tester, .home);
    first.highlighted = _date(2);
    await tester.pump();
    await tester.pumpWidget(host(second));
    await tester.pump();
    expect(heard.places, [_date(0), null]);

    await _press(tester, .escape);
    expect(second.highlighted, isNull);
    expect(heard.places, [_date(0), null, null]);
  });

  testWidgets('a chart that gets another controller in the frame another chart '
      'loses the item it reads tells the app null once', (tester) async {
    const losing = Key('losing');
    const reading = Key('reading');
    final heard = _Heard();
    final first = _controller();
    final second = _controller();
    Widget host(List<int> days, StratumChartController controller) => _app(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _line(key: losing, series: [_series(days)], controller: first),
          _line(key: reading, controller: controller, onHeard: heard.call),
        ],
      ),
    );
    await tester.pumpWidget(host(_allDays, first));
    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, 3, chart: find.byKey(reading)));
    await tester.pump();
    await tester.pumpWidget(host([0, 1], second));
    await tester.pump();
    expect(first.highlighted, isNull);
    expect(heard.places, [_date(3), null]);
  });

  group('an item one of two charts lost', () {
    const losing = Key('losing');
    const holding = Key('holding');
    final leaves = <String, Widget Function(StratumChartController)>{
      'leaves the page': (_) => const SizedBox.shrink(),
      'moves to another controller': (controller) =>
          _line(key: holding, controller: controller),
    };

    for (final MapEntry(key: name, value: left) in leaves.entries) {
      testWidgets('clears once the chart that kept it $name, and the app '
          'hears null once', (tester) async {
        final read = _Heard();
        final picked = _Heard();
        final controller = _controller();
        final another = _controller();
        Widget host(List<int> days, Widget second) => _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _line(
                key: losing,
                series: [_series(days)],
                controller: controller,
                onHeard: read.call,
                onPicked: picked.call,
              ),
              second,
            ],
          ),
        );
        final keeps = _line(key: holding, controller: controller);
        await tester.pumpWidget(host(_allDays, keeps));
        await _tap(tester, 3, chart: find.byKey(losing));
        controller.highlighted = _date(3);
        await tester.pumpWidget(host([0, 1], keeps));
        await tester.pump();
        expect(controller.highlighted, _date(3));
        expect(controller.selected, _date(3));

        await tester.pumpWidget(host([0, 1], left(another)));
        await tester.pump();
        expect(controller.highlighted, isNull);
        expect(controller.selected, isNull);
        expect(read.places, [_date(3), null]);
        expect(picked.places, [_date(3), null]);
      });
    }

    testWidgets('that the app set as read clears the same way', (tester) async {
      final read = _Heard();
      final controller = _controller();
      Widget host(List<int> days, {required bool hasSecond}) => _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _line(
              key: losing,
              series: [_series(days)],
              controller: controller,
              onHeard: read.call,
            ),
            if (hasSecond) _line(key: holding, controller: controller),
          ],
        ),
      );
      await tester.pumpWidget(host(_allDays, hasSecond: true));
      controller.highlighted = _date(3);
      await tester.pumpWidget(host([0, 1], hasSecond: true));
      await tester.pump();
      await tester.pumpWidget(host([0, 1], hasSecond: false));
      await tester.pump();
      expect(controller.highlighted, isNull);
      expect(read.places, [null]);
    });

    testWidgets('that the app set on a chart with showHover off tells the app '
        'null', (tester) async {
      final read = _Heard();
      final controller = _controller()..highlighted = _date(3);
      Widget host(List<int> days) => _app(
        _line(
          series: [_series(days)],
          controller: controller,
          showHover: false,
          onHeard: read.call,
        ),
      );
      await tester.pumpWidget(host(_allDays));
      await tester.pumpWidget(host([0, 1]));
      await tester.pump();
      expect(controller.highlighted, isNull);
      expect(read.places, [null]);
    });

    testWidgets('stays when the whole page leaves at once, and is there when '
        'the page returns', (tester) async {
      final picked = _Heard();
      final controller = _controller();
      Widget host(List<int> days) => _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _line(
              key: losing,
              series: [_series(days)],
              controller: controller,
              onPicked: picked.call,
            ),
            _line(key: holding, controller: controller),
          ],
        ),
      );
      await tester.pumpWidget(host(_allDays));
      await _tap(tester, 3, chart: find.byKey(losing));
      await tester.pumpWidget(host([0, 1]));
      await tester.pump();

      await tester.pumpWidget(_app(const SizedBox.shrink()));
      await tester.pump();
      expect(controller.selected, _date(3));

      await tester.pumpWidget(host([0, 1]));
      await tester.pump();
      expect(_pickedDay(tester, chart: find.byKey(holding)), _isDay(3));
      expect(picked.places, [_date(3)]);
    });

    testWidgets('and got back stays when the charts leave, as does one no '
        'data lost', (tester) async {
      final controller = _controller(selected: _date(3));
      Widget chart(Key key, List<int> days) =>
          _line(key: key, series: [_series(days)], controller: controller);
      Future<void> show(List<Widget> charts) async {
        await tester.pumpWidget(
          _app(Column(mainAxisSize: MainAxisSize.min, children: charts)),
        );
        await tester.pump();
      }

      await show([chart(losing, _allDays), chart(holding, _allDays)]);
      await show([
        chart(losing, [0, 1]),
        chart(holding, _allDays),
      ]);
      await show([chart(losing, _allDays), chart(holding, _allDays)]);
      await show([chart(losing, _allDays)]);
      await show([]);
      expect(controller.selected, _date(3));
    });
  });

  group('with showHover off and a selection callback', () {
    testWidgets('the chart stays one Tab stop with its adjustable node: the '
        'arrow keys move the mark with no card and no read callback, Enter '
        'picks, and Escape clears the mark, then the pick', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      final controller = _controller();
      final next = FocusNode();
      addTearDown(next.dispose);
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _line(
                showHover: false,
                controller: controller,
                onHeard: read.call,
                onPicked: picked.call,
              ),
              Focus(
                focusNode: next,
                child: const SizedBox(width: 40, height: 40),
              ),
            ],
          ),
        ),
      );
      await _press(tester, .tab);
      expect(next.hasFocus, isFalse);
      await _press(tester, .arrowRight);
      final first = markedX(tester)!;
      await _press(tester, .arrowRight);
      await tester.pumpAndSettle();
      expect(markedX(tester), greaterThan(first));
      expect(chartReaderNode(tester)!.value, startsWith('Jan 2, 2026, 2'));
      expect(controller.highlighted, isNull);

      await _press(tester, .enter);
      expect(_pickedDay(tester), _isDay(1));
      await _press(tester, .arrowRight);
      expect(markedX(tester), isNotNull);
      await _press(tester, .escape);
      expect(markedX(tester), isNull);
      expect(_pickedDay(tester), _isDay(1));
      await _press(tester, .escape);
      expect(_pickedDay(tester), isNull);

      expect(picked.places, [_date(1), null]);
      expect(read.places, isEmpty);
      expect(_card, findsNothing);
      await _press(tester, .tab);
      expect(next.hasFocus, isTrue);
    });

    testWidgets('a tap picks there too, and the picked look shows with no '
        'card; a hover marks nothing', (tester) async {
      final picked = _Heard();
      await tester.pumpWidget(
        _app(_line(showHover: false, onPicked: picked.call)),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 5));
      await tester.pump();
      expect(markedX(tester), isNull);

      await _tap(tester, 2);
      await tester.pumpAndSettle();
      expect(picked.places, [_date(2)]);
      expect(_pickedDay(tester), _isDay(2));
      expect(markedX(tester), isNull);
      expect(_card, findsNothing);
    });

    final leaves = <String, Future<void> Function(WidgetTester)>{
      'the focus leaves': (tester) async =>
          FocusManager.instance.primaryFocus!.unfocus(),
      'a press lands elsewhere': (tester) => tester.tapAt(const Offset(5, 5)),
      'a tap picks another item': (tester) => _tap(tester, 6),
    };
    for (final MapEntry(key: name, value: leave) in leaves.entries) {
      testWidgets('the mark of the keys goes when $name', (tester) async {
        await tester.pumpWidget(
          _app(_line(showHover: false, onPicked: (_) {})),
        );
        await _press(tester, .tab);
        await _press(tester, .home);
        expect(markedX(tester), isNotNull);
        await leave(tester);
        await tester.pump();
        expect(markedX(tester), isNull);
      });
    }

    testWidgets("a reader's swipe moves the mark, and its lost focus clears "
        'it', (tester) async {
      await tester.pumpWidget(_app(_line(showHover: false, onPicked: (_) {})));
      await _act(tester, chartReaderNode(tester)!, .increase);
      expect(markedX(tester), isNotNull);
      await _act(tester, chartReaderNode(tester)!, .didLoseAccessibilityFocus);
      expect(markedX(tester), isNull);
    });

    testWidgets('new data without the marked item clears the mark, and it '
        'does not come back', (tester) async {
      Widget host(List<int> days) => _app(
        _line(series: [_series(days)], showHover: false, onPicked: (_) {}),
      );
      await tester.pumpWidget(host(_allDays));
      await _press(tester, .tab);
      await _press(tester, .end);
      await tester.pumpWidget(host([0, 1]));
      await tester.pump();
      expect(markedX(tester), isNull);
      await tester.pumpWidget(host(_allDays));
      await tester.pump();
      expect(markedX(tester), isNull);
    });

    testWidgets('with no callback it is no stop and has no node', (
      tester,
    ) async {
      final next = FocusNode();
      addTearDown(next.dispose);
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _line(showHover: false),
              Focus(
                focusNode: next,
                child: const SizedBox(width: 40, height: 40),
              ),
            ],
          ),
        ),
      );
      expect(chartReaderNode(tester), isNull);
      await _press(tester, .tab);
      expect(next.hasFocus, isTrue);
    });
  });

  group('screen reader:', () {
    testWidgets('a point node of one item is a button that selects and says '
        'selected, and so does the adjustable node', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(_app(_bars(count: 3, onPicked: heard.call)));
      expect(
        _pointNode(tester, 'b1, 2'),
        matchesSemantics(
          label: 'b1, 2',
          isButton: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      await _act(tester, _pointNode(tester, 'b1, 2'), .tap);
      expect(heard.places, const [StratumChartPlace.bar(1)]);
      expect(
        _pointNode(tester, 'b1, 2').flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        _pointNode(tester, 'b0, 1').flagsCollection.isSelected,
        Tristate.isFalse,
      );

      Tristate reader() => chartReaderNode(tester)!.flagsCollection.isSelected;
      expect(reader(), Tristate.isFalse);
      await _act(tester, chartReaderNode(tester)!, .increase);
      expect(reader(), Tristate.isFalse);
      await _act(tester, chartReaderNode(tester)!, .increase);
      expect(reader(), Tristate.isTrue);
    });

    testWidgets('a double tap on the adjustable node with nothing read picks '
        'nothing', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(_app(_line(onPicked: heard.call)));
      await _act(tester, chartReaderNode(tester)!, .tap);
      expect(heard.places, isEmpty);
    });

    testWidgets('a node of a run does neither', (tester) async {
      await tester.pumpWidget(_app(_bars(count: 40, onPicked: (_) {})));
      final runs = [
        for (final node in chartReadingNode(
          tester,
        ).debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder))
          if (!node.flagsCollection.isSlider) node,
      ];
      expect(runs, hasLength(32));
      for (final node in runs) {
        expect(node.flagsCollection.isButton, isFalse);
        expect(node.flagsCollection.isSelected, Tristate.none);
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      }
    });

    testWidgets('with several series each node of a date picks that date', (
      tester,
    ) async {
      final heard = _Heard();
      await tester.pumpWidget(
        _app(
          _line(
            series: [
              _series([0, 4]),
              _series([4, 7], ColorEnum.green),
            ],
            onPicked: heard.call,
          ),
        ),
      );
      const nodes = ['Series 1, Jan 5, 2026, 5', 'Series 2, Jan 5, 2026, 5'];
      for (final label in nodes) {
        await _act(tester, _pointNode(tester, label), .tap);
        final isPicked = heard.places.last != null;
        for (final other in nodes) {
          expect(
            _pointNode(tester, other).flagsCollection.isSelected,
            isPicked ? Tristate.isTrue : Tristate.isFalse,
          );
        }
      }
      expect(heard.places, [_date(4), null]);
    });

    testWidgets('a chart that only reads has no button, and names an item the '
        'app selected', (tester) async {
      await tester.pumpWidget(
        _app(
          _bars(
            count: 3,
            controller: _controller(selected: const StratumChartPlace.bar(1)),
          ),
        ),
      );
      expect(_pointNode(tester, 'b0, 1'), matchesSemantics(label: 'b0, 1'));
      expect(
        _pointNode(tester, 'b1, 2'),
        matchesSemantics(
          label: 'b1, 2',
          hasSelectedState: true,
          isSelected: true,
        ),
      );
    });
  });

  for (final (name, wide, narrow, placeOf)
      in <
        (
          String,
          Widget,
          Widget Function(StratumChartController controller),
          StratumChartPlace Function(int index),
        )
      >[
        (
          'line',
          _line(
            // Off both ends, where an item has half a band, too narrow here.
            series: [
              _series(const [2, 5, 8]),
            ],
            onPicked: (_) {},
          ),
          (controller) => _line(controller: controller, onPicked: (_) {}),
          _date,
        ),
        (
          'bar',
          _bars(count: 3, onPicked: (_) {}),
          (controller) => _bars(controller: controller, onPicked: (_) {}),
          StratumChartPlace.bar,
        ),
      ]) {
    testWidgets('target size: each item of a $name chart with wide bands meets '
        'the platform size', (tester) async {
      await tester.pumpWidget(_app(wide));
      for (final guideline in [
        iOSTapTargetGuideline,
        androidTapTargetGuideline,
        const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
      ]) {
        await expectLater(tester, meetsGuideline(guideline));
      }
    });

    testWidgets('target size: the arrow keys and the adjustable node reach '
        'every item of a $name chart whose bands are narrower than any '
        'target', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app(SizedBox(width: 200, child: narrow(controller))),
      );
      expect(chartPlotRect(tester).width / _dayCount, lessThan(24));
      final places = [for (final day in _allDays) placeOf(day)];

      await _press(tester, .tab);
      final byKeys = <StratumChartPlace?>[];
      for (final _ in places) {
        await _press(tester, .arrowRight);
        byKeys.add(controller.highlighted);
      }
      expect(byKeys, places);
      await _press(tester, .enter);
      expect(controller.selected, places.last);

      await _press(tester, .escape);
      final aloud = <StratumChartPlace?>[];
      for (final _ in places) {
        await _act(tester, chartReaderNode(tester)!, .increase);
        aloud.add(controller.highlighted);
      }
      expect(aloud, places);
      await _act(tester, chartReaderNode(tester)!, .decrease);
      await _act(tester, chartReaderNode(tester)!, .tap);
      expect(controller.selected, places[_dayCount - 2]);
    });
  }

  testWidgets('mouse cursor: a chart that can be picked shows the clickable '
      'cursor, one that only reads the arrow', (tester) async {
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    await tester.pumpWidget(_app(_line(onPicked: (_) {})));
    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, 4));
    await tester.pump();
    MouseCursor given() => tester
        .widget<MouseRegion>(
          find
              .ancestor(of: chartPlots(), matching: find.byType(MouseRegion))
              .first,
        )
        .cursor;
    expect(given(), WidgetStateMouseCursor.adaptiveClickable);
    expect(
      cursor(),
      WidgetStateMouseCursor.adaptiveClickable.resolve(const {}),
    );

    await tester.pumpWidget(_app(_line()));
    await mouse.moveTo(_over(tester, 5));
    await tester.pump();
    expect(given(), SystemMouseCursors.basic);
    expect(cursor(), SystemMouseCursors.basic);
  });

  testWidgets('pointer and drag: a tap does what the drag does', (
    tester,
  ) async {
    final heard = _Heard();
    await tester.pumpWidget(_app(_line(onHeard: heard.call, onPicked: (_) {})));
    final finger = await tester.startGesture(_over(tester, 2));
    await finger.moveTo(_over(tester, 4));
    await finger.moveTo(_over(tester, 6));
    await finger.up();
    await tester.pump();
    final dragged = heard.places.last;
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();

    await _tap(tester, 6);
    expect(heard.places.last, dragged);
    expect(markedX(tester), isNull, reason: 'the picked mark covers it');
    expect(_pickedDay(tester), _isDay(6));
  });
}
