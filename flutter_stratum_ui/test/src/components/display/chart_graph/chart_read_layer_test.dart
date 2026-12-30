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
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_mark_probe.dart';

/// Ten days, each a tenth of the plot across, with a point at each midnight.
const _dayCount = 10;
final DateTime _from = _day(0);
final DateTime _to = _day(_dayCount - 1);

DateTime _day(int index) => DateTime(2026, 1, 1 + index);

StratumChartPlace _date(int index) => StratumChartPlace.date(_day(index));

List<StratumLinePoint> _points(Iterable<int> days, {num add = 1}) => [
  for (final day in days) StratumLinePoint(date: _day(day), value: day + add),
];

final List<int> _allDays = [for (var i = 0; i < _dayCount; i++) i];

/// What the app hears: the place of each item, null for a clear.
class _Heard {
  final List<StratumChartPlace?> places = [];

  void call(StratumChartHit? hit) => places.add(hit?.place);
}

Widget _line({
  Key? key,
  List<StratumLinePoint>? points,
  ValueChanged<StratumChartHit?>? onHeard,
  StratumChartController? controller,
  bool showHover = true,
  bool loading = false,
  StratumLineCurve curve = StratumLineCurve.linear,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    key: key,
    series: [
      StratumLineSeries(
        points: points ?? _points(_allDays),
        color: ColorEnum.brand,
      ),
    ],
    from: _from,
    to: _to,
    curve: curve,
    controller: controller,
    showHover: showHover,
    loading: loading,
    onHighlightChanged: onHeard,
  ),
);

Widget _bars(
  int count, {
  ValueChanged<StratumChartHit?>? onHeard,
  StratumChartController? controller,
  bool showHover = true,
  bool loading = false,
  num add = 1,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: [
      for (var i = 0; i < count; i++) StratumBar(label: 'b$i', value: i + add),
    ],
    from: _from,
    to: _to,
    controller: controller,
    showHover: showHover,
    loading: loading,
    onHighlightChanged: onHeard,
  ),
);

/// The point of the plot over [day], [down] of the way to its bottom.
Offset _over(
  WidgetTester tester,
  double day, {
  double down = 0.5,
  Finder? chart,
}) {
  final plot = chartPlotRect(tester, chart: chart);
  return Offset(
    plot.left + plot.width * day / _dayCount,
    plot.top + plot.height * down,
  );
}

double _dayWidth(WidgetTester tester) =>
    chartPlotRect(tester).width / _dayCount;

/// The day the line chart marks, or null for none.
double? _markedDay(WidgetTester tester, {Finder? chart}) {
  final x = markedX(tester, chart: chart);
  if (x == null) return null;
  final plot = chartPlotRect(tester, chart: chart);
  return (x - plot.left) / plot.width * _dayCount;
}

Matcher _isDay(int day) =>
    isA<double>().having((x) => x, 'day', closeTo(day, 0.001));

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// A finger that dragged sideways to [day] and is still down.
Future<TestGesture> _dragTo(
  WidgetTester tester,
  int day, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  final finger = await tester.startGesture(
    _over(tester, day - 2.0),
    kind: kind,
  );
  await finger.moveTo(_over(tester, day - 1.0));
  await finger.moveTo(_over(tester, day.toDouble()));
  await tester.pump();
  return finger;
}

/// The haptic ticks from now on.
List<Object?> _recordTicks(WidgetTester tester) {
  final ticks = <Object?>[];
  void answer(Future<Object?> Function(MethodCall call)? handler) => tester
      .binding
      .defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, handler);
  answer((call) async {
    if (call.method == 'HapticFeedback.vibrate') ticks.add(call.arguments);
    return null;
  });
  addTearDown(() => answer(null));
  return ticks;
}

/// [chart] first in a list that scrolls.
Widget _inList(Widget chart, ScrollController scroll) => themedHost(
  ListView(
    controller: scroll,
    children: [
      Center(child: chart),
      const SizedBox(height: 2000),
    ],
  ),
);

/// [chart] on the first of two pages, in a list of its own.
Widget _inPage(
  Widget chart, {
  required PageController pages,
  ScrollController? list,
}) => themedHost(
  PageView(
    controller: pages,
    children: [
      ListView(
        controller: list,
        children: [
          Center(child: chart),
          const SizedBox(height: 2000),
        ],
      ),
      const SizedBox.expand(),
    ],
  ),
);

ScrollController _scrollController() {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  return controller;
}

PageController _pageController() {
  final controller = PageController();
  addTearDown(controller.dispose);
  return controller;
}

StratumChartController _chartController() {
  final controller = StratumChartController();
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  group('a mouse', () {
    testWidgets('resting reads the item and leaving clears it', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(themedHost(_line(onHeard: heard.call)));
      final mouse = await _mouse(tester);

      await mouse.moveTo(_over(tester, 3, down: 0));
      await tester.pump();
      expect(_markedDay(tester), _isDay(3));

      await mouse.moveTo(_over(tester, 3.3, down: 0.9));
      await mouse.moveTo(_over(tester, 2.7));
      await tester.pump();
      expect(heard.places, [_date(3)], reason: 'still in the band');

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(_markedDay(tester), isNull);
      expect(heard.places, [_date(3), null]);
    });

    testWidgets('with a button down reads on', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(themedHost(_line(onHeard: heard.call)));
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 3));

      await mouse.down(_over(tester, 3));
      await mouse.moveTo(_over(tester, 4));
      await mouse.up();

      expect(heard.places, [_date(3), _date(4)]);
    });

    testWidgets('pressed on the chart and dragged off it clears the item, and '
        'reads again once it is back', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(themedHost(_line(onHeard: heard.call)));
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 3));

      await mouse.down(_over(tester, 3));
      await mouse.moveTo(Offset.zero);
      await mouse.moveTo(const Offset(5, 5));
      await tester.pump();
      expect(_markedDay(tester), isNull);
      expect(heard.places, [_date(3), null]);

      await mouse.moveTo(_over(tester, 4));
      await mouse.moveTo(Offset.zero);
      await mouse.up();
      await tester.pump();
      expect(_markedDay(tester), isNull);
      expect(heard.places, [_date(3), null, _date(4), null]);
    });

    testWidgets(
      'mouse cursor: a chart that reads shows the arrow, one that does not '
      "leaves its parent's",
      (tester) async {
        Widget host({required bool showHover}) => themedHost(
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: _line(showHover: showHover),
          ),
        );
        await tester.pumpWidget(host(showHover: true));
        final mouse = await _mouse(tester);
        await mouse.moveTo(_over(tester, 3));
        MouseCursor? cursor() =>
            RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
        expect(cursor(), SystemMouseCursors.basic);

        await tester.pumpWidget(host(showHover: false));
        await tester.pump();
        expect(cursor(), SystemMouseCursors.click);
      },
    );
  });

  group('a finger', () {
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.stylus]) {
      testWidgets('a sideways drag reads until the ${kind.name} lifts, and '
          'neither the list nor a swipe page around it moves', (tester) async {
        final heard = _Heard();
        final pages = _pageController();
        final list = _scrollController();
        await tester.pumpWidget(
          _inPage(
            _line(onHeard: heard.call),
            pages: pages,
            list: list,
          ),
        );

        final finger = await _dragTo(tester, 5, kind: kind);
        await finger.moveTo(_over(tester, 6));
        await tester.pump();
        expect(_markedDay(tester), _isDay(6));

        await finger.up();
        await tester.pumpAndSettle();
        expect(heard.places, [_date(4), _date(5), _date(6)]);
        expect(pages.page, 0);
        expect(list.offset, 0);
      });
    }

    testWidgets('a vertical drag scrolls the list and reads nothing', (
      tester,
    ) async {
      final heard = _Heard();
      final scroll = _scrollController();
      await tester.pumpWidget(_inList(_line(onHeard: heard.call), scroll));

      await tester.timedDragFrom(
        _over(tester, 5, down: 0.9),
        const Offset(0, -120),
        const Duration(milliseconds: 200),
      );
      await tester.pumpAndSettle();

      expect(scroll.offset, greaterThan(60));
      expect(heard.places, isEmpty);
    });

    for (final (name, first) in [
      ('of 30 px down', const Offset(0, 30)),
      ('of 4 px down and 3 px across', const Offset(3, 4)),
    ]) {
      testWidgets('with nothing to scroll a vertical drag still reads nothing, '
          'for a first move $name', (tester) async {
        final heard = _Heard();
        await tester.pumpWidget(themedHost(_line(onHeard: heard.call)));

        final finger = await tester.startGesture(_over(tester, 5, down: 0.2));
        await finger.moveBy(first);
        for (var move = 0; move < 4; move++) {
          await finger.moveBy(const Offset(0, 20));
        }
        // It turns sideways too late.
        await finger.moveBy(const Offset(120, 0));
        await finger.up();

        expect(heard.places, isEmpty);
      });
    }

    for (final first in [const Offset(20, 40), const Offset(30, 30)]) {
      testWidgets('a flick whose first move is ${first.dx.round()} px across '
          'and ${first.dy.round()} px down scrolls the list', (tester) async {
        final heard = _Heard();
        final scroll = _scrollController();
        await tester.pumpWidget(_inList(_line(onHeard: heard.call), scroll));

        final finger = await tester.startGesture(_over(tester, 5));
        await finger.moveBy(-first);
        await finger.moveBy(const Offset(0, -40));
        await finger.moveBy(const Offset(0, -40));
        await tester.pump();

        expect(scroll.offset, greaterThan(40));
        expect(heard.places, isEmpty);
        await finger.up();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('with a device touch slop of 8 px the chart still wins a '
        'sideways drag from a swipe page', (tester) async {
      final heard = _Heard();
      final pages = _pageController();
      await tester.pumpWidget(
        themedHost(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                gestureSettings: const DeviceGestureSettings(touchSlop: 8),
              ),
              child: PageView(
                controller: pages,
                children: [
                  Center(child: _line(onHeard: heard.call)),
                  const SizedBox.expand(),
                ],
              ),
            ),
          ),
        ),
      );

      final finger = await tester.startGesture(_over(tester, 5));
      for (var move = 0; move < 10; move++) {
        await finger.moveBy(const Offset(-10, 0));
      }
      await tester.pump();

      expect(pages.page, 0);
      expect(heard.places, isNotEmpty);
      await finger.up();
    });

    testWidgets('a drag that begins sideways and turns down keeps reading', (
      tester,
    ) async {
      final heard = _Heard();
      final scroll = _scrollController();
      await tester.pumpWidget(_inList(_line(onHeard: heard.call), scroll));

      final finger = await _dragTo(tester, 5);
      await finger.moveBy(const Offset(0, 200));
      await finger.moveBy(Offset(_dayWidth(tester), 40));
      await tester.pump();

      expect(heard.places.last, _date(6));
      expect(scroll.offset, 0);
      await finger.up();
    });

    testWidgets('a second finger changes nothing', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(themedHost(_line(onHeard: heard.call)));
      final first = await _dragTo(tester, 5);
      heard.places.clear();

      final second = await tester.startGesture(_over(tester, 1), pointer: 9);
      await second.moveTo(_over(tester, 2));
      await second.moveTo(_over(tester, 3));
      await second.up();
      expect(heard.places, isEmpty);

      await first.moveTo(_over(tester, 6));
      expect(heard.places, [_date(6)]);
      await first.up();
    });

    testWidgets("pointer and drag: a tap reads the item, and the parent's own "
        'tap still runs', (tester) async {
      final heard = _Heard();
      var parentTaps = 0;
      await tester.pumpWidget(
        themedHost(
          GestureDetector(
            onTap: () => parentTaps++,
            child: _line(onHeard: heard.call),
          ),
        ),
      );

      await tester.tapAt(_over(tester, 4));
      await tester.pump();

      expect(heard.places, [_date(4)]);
      expect(_markedDay(tester), _isDay(4));
      expect(parentTaps, 1);
    });

    testWidgets('each new item gives one light tick, one move over several '
        'items gives one, and a mouse none', (tester) async {
      final ticks = _recordTicks(tester);
      await tester.pumpWidget(themedHost(_line()));

      final finger = await _dragTo(tester, 3);
      expect(ticks, hasLength(2));
      await finger.moveTo(_over(tester, 3.2));
      expect(ticks, hasLength(2), reason: 'the same item');
      await finger.moveTo(_over(tester, 9));
      expect(ticks, hasLength(3));
      await finger.up();
      expect(ticks.toSet(), {'HapticFeedbackType.selectionClick'});

      ticks.clear();
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 3));
      await mouse.moveTo(_over(tester, 4));
      expect(ticks, isEmpty);
    });
  });

  group('after the finger lifts the item stays until', () {
    testWidgets('a tap elsewhere', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(themedHost(_line(onHeard: heard.call)));
      await (await _dragTo(tester, 5)).up();
      await tester.pump(const Duration(minutes: 1));
      expect(_markedDay(tester), _isDay(5));

      await tester.tapAt(const Offset(5, 5));
      await tester.pump();

      expect(_markedDay(tester), isNull);
      expect(heard.places, [_date(4), _date(5), null]);
    });

    testWidgets('a scroll of the page by a finger on the chart', (
      tester,
    ) async {
      final heard = _Heard();
      final scroll = _scrollController();
      await tester.pumpWidget(_inList(_line(onHeard: heard.call), scroll));
      await (await _dragTo(tester, 5)).up();
      heard.places.clear();

      await tester.dragFrom(_over(tester, 5), const Offset(0, -100));
      await tester.pump();

      expect(scroll.offset, greaterThan(0));
      expect(heard.places, [null]);
    });

    testWidgets('a scroll of an outer page', (tester) async {
      final heard = _Heard();
      final pages = _pageController();
      await tester.pumpWidget(
        _inPage(_line(onHeard: heard.call), pages: pages),
      );
      await (await _dragTo(tester, 5)).up();
      heard.places.clear();

      final scrolled = pages.animateTo(
        50,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOutSine,
      );
      await tester.pump();

      expect(heard.places, [null]);
      await tester.pumpAndSettle();
      await scrolled;
    });

    testWidgets('data without it', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(themedHost(_line(onHeard: heard.call)));
      await (await _dragTo(tester, 5)).up();
      heard.places.clear();

      await tester.pumpWidget(
        themedHost(
          _line(points: _points(const [0, 1, 2]), onHeard: heard.call),
        ),
      );
      await tester.pump();

      expect(heard.places, [null]);
      expect(_markedDay(tester), isNull);
    });
  });

  group('new data', () {
    /// A mouse on the item of index 5, then [next] in place of [first].
    Future<void> pumpNext(
      WidgetTester tester,
      Widget first,
      Widget next, {
      required double day,
    }) async {
      await tester.pumpWidget(themedHost(first));
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, day));
      await tester.pump();
      expect(markedX(tester), isNotNull);
      await tester.pumpWidget(themedHost(next));
      await tester.pumpAndSettle();
    }

    testWidgets('moves the marks and calls nothing', (tester) async {
      final heard = _Heard();
      await pumpNext(
        tester,
        _line(onHeard: heard.call),
        _line(points: _points(const [2, 5, 7], add: 30), onHeard: heard.call),
        day: 5,
      );

      expect(_markedDay(tester), _isDay(5));
      expect(heard.places, [_date(5)]);
    });

    for (final (name, first, next, day)
        in <(String, Widget Function(_Heard), Widget Function(_Heard), double)>[
          (
            'by date',
            (heard) => _line(onHeard: heard.call),
            (heard) =>
                _line(points: _points(const [4, 6]), onHeard: heard.call),
            5,
          ),
          (
            'by bar',
            (heard) => _bars(5, onHeard: heard.call),
            (heard) => _bars(4, onHeard: heard.call),
            9.5,
          ),
          (
            'by an empty list',
            (heard) => _line(onHeard: heard.call),
            (heard) => _line(points: const [], onHeard: heard.call),
            5,
          ),
        ]) {
      testWidgets('without the item clears it and the app hears null once, '
          '$name', (tester) async {
        final heard = _Heard();
        await pumpNext(tester, first(heard), next(heard), day: day);
        await tester.pump();

        expect(markedX(tester), isNull);
        expect(heard.places, hasLength(2));
        expect(heard.places.last, isNull);
      });
    }

    testWidgets('an equal new list from inside the callback keeps the item and '
        'does not loop', (tester) async {
      final heard = _Heard();
      var builds = 0;
      await tester.pumpWidget(
        themedHost(
          StatefulBuilder(
            builder: (context, setState) {
              builds++;
              return _line(
                onHeard: (hit) {
                  heard(hit);
                  setState(() {});
                },
              );
            },
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 5));
      await tester.pumpAndSettle();

      expect(heard.places, [_date(5)]);
      expect(builds, 2);
      expect(_markedDay(tester), _isDay(5));
    });

    testWidgets('that loses the item under a finger throws nothing, and the '
        'next move reads the new data', (tester) async {
      final heard = _Heard();
      final controller = _chartController();
      // The app rebuilds on each change of the controller, so a change told
      // while the chart builds would throw.
      Widget host(List<int> days) => themedHost(
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => _line(
            points: _points(days),
            controller: controller,
            onHeard: heard.call,
          ),
        ),
      );
      await tester.pumpWidget(host(_allDays));
      final finger = await _dragTo(tester, 5);
      heard.places.clear();

      await tester.pumpWidget(host(const [0, 1, 8]));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(heard.places, [null]);

      await finger.moveTo(_over(tester, 7));
      await tester.pump();
      expect(heard.places, [null, _date(8)]);
      await finger.up();
    });
  });

  group('a chart that can read nothing', () {
    for (final (name, chart) in <(String, Widget Function(_Heard))>[
      ('a loading chart', (heard) => _line(loading: true, onHeard: heard.call)),
      (
        'one with no data',
        (heard) => _line(points: const [], onHeard: heard.call),
      ),
      (
        'one with showHover off',
        (heard) => _line(showHover: false, onHeard: heard.call),
      ),
      (
        'a bar chart with showHover off',
        (heard) => _bars(5, showHover: false, onHeard: heard.call),
      ),
    ]) {
      testWidgets('$name reads nothing and leaves a drag to its page', (
        tester,
      ) async {
        final heard = _Heard();
        final ticks = _recordTicks(tester);
        final pages = _pageController();
        await tester.pumpWidget(_inPage(chart(heard), pages: pages));
        // The plot of a loading chart is no engine plot.
        final frame = tester.getRect(
          find.byWidgetPredicate(
            (widget) => widget is StratumLineChart || widget is StratumBarChart,
          ),
        );

        final mouse = await _mouse(tester);
        await mouse.moveTo(frame.center);
        await tester.tapAt(frame.center);
        await tester.pump();
        expect(markedX(tester), isNull);

        final finger = await tester.startGesture(frame.center);
        await finger.moveBy(const Offset(-30, 0));
        await finger.moveBy(const Offset(-60, 0));
        await tester.pump();
        expect(pages.page, greaterThan(0));
        expect(heard.places, isEmpty);
        expect(ticks, isEmpty);
        await finger.up();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      });
    }

    for (final (name, showHover, loading) in [
      ('loading that starts on a read item', true, true),
      ('showHover turned off on a read item', false, false),
    ]) {
      testWidgets('$name clears it', (tester) async {
        final heard = _Heard();
        final controller = _chartController();
        Widget host({bool showHover = true, bool loading = false}) =>
            themedHost(
              _line(
                controller: controller,
                showHover: showHover,
                loading: loading,
                onHeard: heard.call,
              ),
            );
        await tester.pumpWidget(host());
        final mouse = await _mouse(tester);
        await mouse.moveTo(_over(tester, 5));
        await tester.pump();

        await tester.pumpWidget(host(showHover: showHover, loading: loading));
        await tester.pump();
        expect(heard.places, [_date(5), null]);
        expect(controller.highlighted, isNull);
        expect(markedX(tester), isNull);

        await tester.pumpWidget(host());
        await tester.pump();
        expect(markedX(tester), isNull, reason: 'the mouse has not moved');
      });
    }
  });

  group('an item the app sets', () {
    testWidgets(
      'shows with no callback, and one the data lacks shows nothing',
      (tester) async {
        final heard = _Heard();
        final controller = _chartController();
        await tester.pumpWidget(
          themedHost(_line(controller: controller, onHeard: heard.call)),
        );

        controller.highlighted = _date(4);
        await tester.pump();
        expect(_markedDay(tester), _isDay(4));

        for (final place in <StratumChartPlace>[
          StratumChartPlace.date(DateTime(2027)),
          const StratumChartPlace.bar(2),
        ]) {
          controller.highlighted = place;
          await tester.pump();
          expect(_markedDay(tester), isNull);
        }

        // Data that lacks it still, then data that has it.
        final late = StratumChartPlace.date(DateTime(2026, 1, 3, 12));
        controller.highlighted = late;
        await tester.pumpWidget(
          themedHost(
            _line(
              points: _points(const [1, 2]),
              controller: controller,
              onHeard: heard.call,
            ),
          ),
        );
        await tester.pump();
        expect(controller.highlighted, late, reason: 'no data ever had it');
        await tester.pumpWidget(
          themedHost(
            _line(
              points: [
                StratumLinePoint(date: DateTime(2026, 1, 3, 12), value: 3),
              ],
              controller: controller,
              onHeard: heard.call,
            ),
          ),
        );
        await tester.pump();
        expect(markedX(tester), isNotNull);
        expect(heard.places, isEmpty);
      },
    );

    testWidgets('shows with showHover off too, and a mouse that passes leaves '
        'it', (tester) async {
      final heard = _Heard();
      final controller = _chartController()
        ..highlighted = const StratumChartPlace.bar(2);
      await tester.pumpWidget(
        themedHost(
          _bars(
            5,
            controller: controller,
            showHover: false,
            onHeard: heard.call,
          ),
        ),
      );
      final plot = chartPlotRect(tester);
      expect(markedX(tester), closeTo(plot.center.dx, 0.01));

      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 1));
      await mouse.moveTo(Offset.zero);
      await tester.pump();

      expect(markedX(tester), closeTo(plot.center.dx, 0.01));
      expect(heard.places, isEmpty);
    });

    testWidgets('is told once when a mouse takes it over, and null when the '
        'mouse leaves', (tester) async {
      final heard = _Heard();
      final controller = _chartController();
      await tester.pumpWidget(
        themedHost(_line(controller: controller, onHeard: heard.call)),
      );
      controller.highlighted = _date(5);
      final mouse = await _mouse(tester);

      await mouse.moveTo(_over(tester, 5));
      await mouse.moveTo(_over(tester, 5.2));
      expect(heard.places, [_date(5)]);

      await mouse.moveTo(Offset.zero);
      expect(heard.places, [_date(5), null]);
    });

    testWidgets('while a mouse rests on another item stays when the mouse '
        'leaves', (tester) async {
      final heard = _Heard();
      final controller = _chartController();
      await tester.pumpWidget(
        themedHost(_line(controller: controller, onHeard: heard.call)),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 5));

      controller.highlighted = _date(2);
      await mouse.moveTo(Offset.zero);
      await tester.pump();

      expect(_markedDay(tester), _isDay(2));
      expect(heard.places, [_date(5)]);
    });
  });

  group('two charts on one controller', () {
    const first = Key('first');
    const second = Key('second');

    Widget host(
      StratumChartController controller, {
      _Heard? firstHeard,
      _Heard? secondHeard,
      bool showsFirst = true,
    }) => themedHost(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showsFirst)
            _line(
              key: first,
              controller: controller,
              onHeard: firstHeard?.call,
            ),
          _line(
            key: second,
            controller: controller,
            onHeard: secondHeard?.call,
            points: _points(_allDays, add: 20),
          ),
        ],
      ),
    );

    testWidgets('mark the same date, and only the one the mouse is on calls '
        'back', (tester) async {
      final firstHeard = _Heard();
      final secondHeard = _Heard();
      await tester.pumpWidget(
        host(
          _chartController(),
          firstHeard: firstHeard,
          secondHeard: secondHeard,
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 6, chart: find.byKey(first)));
      await tester.pump();

      for (final key in [first, second]) {
        expect(_markedDay(tester, chart: find.byKey(key)), _isDay(6));
      }

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      for (final key in [first, second]) {
        expect(_markedDay(tester, chart: find.byKey(key)), isNull);
      }
      expect(firstHeard.places, [_date(6), null]);
      expect(secondHeard.places, isEmpty);
    });

    testWidgets('lose the mark of one that leaves the page while it reads', (
      tester,
    ) async {
      final controller = _chartController();
      await tester.pumpWidget(host(controller));
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 6, chart: find.byKey(first)));
      await tester.pump();

      await tester.pumpWidget(host(controller, showsFirst: false));
      await tester.pump();

      expect(controller.highlighted, isNull);
      expect(_markedDay(tester, chart: find.byKey(second)), isNull);
    });
  });

  testWidgets('a page that goes with its controller while a mouse reads throws '
      'nothing', (tester) async {
    await tester.pumpWidget(themedHost(const _Page()));
    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, 5));

    await tester.pumpWidget(themedHost(const SizedBox()));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('an item set while widgets build is told after the frame', (
    tester,
  ) async {
    final controller = _chartController();
    final reader = ChartReader()
      ..update(
        map: BarReadMap(
          bars: const [
            StratumBar(label: 'a', value: 1),
            StratumBar(label: 'b', value: 2),
          ],
          color: ColorEnum.brand,
          downColor: ColorEnum.red,
        ),
        isLoading: false,
        controller: controller,
        isReadable: true,
      );
    addTearDown(reader.dispose);

    await tester.pumpWidget(
      themedHost(
        Column(
          children: [
            ValueListenableBuilder(
              valueListenable: reader,
              builder: (context, view, _) => Text('read ${view.read}'),
            ),
            Builder(
              builder: (context) {
                controller.highlighted = const StratumChartPlace.bar(1);
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('read 1'), findsOneWidget);
  });

  testWidgets('right to left reads the item under the finger', (tester) async {
    final heard = _Heard();
    await tester.pumpWidget(
      themedHost(_line(onHeard: heard.call), textDirection: TextDirection.rtl),
    );
    final point = _over(tester, 3);

    await tester.tapAt(point);
    await tester.pump();

    expect(heard.places, [_date(7)]);
    expect(markedX(tester), closeTo(point.dx, 0.001));
  });

  testWidgets('before the first point of a line in steps nothing is read', (
    tester,
  ) async {
    final heard = _Heard();
    await tester.pumpWidget(
      themedHost(
        _line(
          curve: StratumLineCurve.step,
          points: _points(const [3, 6]),
          onHeard: heard.call,
        ),
      ),
    );
    final mouse = await _mouse(tester);

    await mouse.moveTo(_over(tester, 2));
    expect(heard.places, isEmpty);
    await mouse.moveTo(_over(tester, 5.9));
    await mouse.moveTo(_over(tester, 2));
    expect(heard.places, [_date(3), null]);
  });

  testWidgets('a move repaints no plot', (tester) async {
    final from = DateTime(2026, 3);
    await tester.pumpWidget(
      themedHost(
        SizedBox(
          width: 400,
          child: StratumLineChart(
            series: [
              StratumLineSeries(
                points: [
                  for (var i = 0; i < 30; i++)
                    StratumLinePoint(date: DateTime(2026, 3, 1 + i), value: i),
                ],
                color: ColorEnum.brand,
              ),
            ],
            from: from,
            to: DateTime(2026, 3, 30),
          ),
        ),
      ),
    );
    final engine = tester.widget(chartPlots());
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(of: chartPlots(), matching: find.byType(RepaintBoundary))
          .first,
    );
    int paints() =>
        boundary.debugSymmetricPaintCount + boundary.debugAsymmetricPaintCount;
    final plot = chartPlotRect(tester);
    final mouse = await _mouse(tester);
    // The card that opens repaints the page around the plot once.
    await mouse.moveTo(plot.centerLeft);
    await tester.pumpAndSettle();
    final before = paints();

    final marked = <double?>{};
    for (var day = 0; day < 30; day++) {
      await mouse.moveTo(plot.centerLeft + Offset(plot.width * day / 30, 0));
      await tester.pump();
      marked.add(markedX(tester));
    }

    expect(marked, hasLength(30));
    expect(marked, isNot(contains(null)));
    expect(paints(), before);
    expect(tester.widget(chartPlots()), same(engine));
  });
}

/// A page that owns its chart's controller, as an app's page does.
class _Page extends StatefulWidget {
  const new();

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final StratumChartController _controller = StratumChartController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _line(controller: _controller);
}
