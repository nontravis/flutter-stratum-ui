import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_point_label.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_mark_probe.dart';
import 'chart_reading_probe.dart';

const _dayCount = 10;
const int _last = _dayCount - 1;

DateTime _day(int index) => DateTime(2026, 1, 1 + index);

StratumChartPlace _date(int index) => StratumChartPlace.date(_day(index));

/// What the app hears: the place of each item, null for a clear.
class _Heard {
  final List<StratumChartPlace?> places = [];

  void call(StratumChartHit? hit) => places.add(hit?.place);
}

/// A line of [count] days whose value is the day's number, from 1.
Widget _line({
  Key? key,
  int count = _dayCount,
  double width = 400,
  ValueChanged<StratumChartHit?>? onHeard,
  StratumChartController? controller,
  String? readerLabel,
  bool showHover = true,
  bool loading = false,
}) => SizedBox(
  width: width,
  child: StratumLineChart(
    key: key,
    series: [
      StratumLineSeries(
        points: [
          for (var i = 0; i < count; i++)
            StratumLinePoint(date: _day(i), value: i + 1),
        ],
        color: ColorEnum.brand,
      ),
    ],
    from: _day(0),
    to: _day(count == 0 ? _last : count - 1),
    readerLabel: readerLabel,
    controller: controller,
    showHover: showHover,
    loading: loading,
    onHighlightChanged: onHeard,
  ),
);

Widget _bars(
  List<StratumBar> bars, {
  String? readerLabel,
  bool showHover = true,
  bool loading = false,
  ValueChanged<StratumChartHit?>? onHeard,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: bars,
    from: _day(0),
    to: _day(_last),
    seriesLabel: 'Income',
    downSeriesLabel: 'Expense',
    readerLabel: readerLabel,
    showHover: showHover,
    loading: loading,
    onHighlightChanged: onHeard,
  ),
);

const List<StratumBar> _week = [
  StratumBar(label: 'Mon', value: 4),
  StratumBar(label: 'Tue', value: 9),
  StratumBar(label: 'Wed', value: 2),
];

StratumLinePoint _march(int day, num value, {String? pinned}) =>
    StratumLinePoint(
      date: DateTime(2026, 3, day),
      value: value,
      pinnedLabel: pinned == null ? null : StratumChartPointLabel(text: pinned),
    );

Widget _marchLine(List<StratumLineSeries> series) => SizedBox(
  width: 400,
  child: StratumLineChart(
    series: series,
    from: DateTime(2026, 3),
    to: DateTime(2026, 3, 31),
  ),
);

/// [chart] on the one page of an app, read in [language].
Widget _app(Widget chart, {String language = 'en'}) => StratumThemeApplication(
  themes: StratumThemeSet(light: fakeTheme),
  themeMode: ThemeMode.light,
  child: WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: chartInLocale(language, Center(child: chart)),
  ),
);

/// Shows [chart] to a screen reader.
Future<void> _pump(
  WidgetTester tester,
  Widget chart, {
  String language = 'en',
}) async {
  await tester.pumpWidget(_app(chart, language: language));
  // The words of a language load after the first frame.
  await tester.pump();
}

SemanticsNode _node(WidgetTester tester) => chartReaderNode(tester)!;

/// Sends [action] to the adjustable node, as a screen reader does.
Future<void> _act(WidgetTester tester, SemanticsAction action) async {
  tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
    _node(tester).id,
    action,
  );
  await tester.pump();
}

Future<void> _increase(WidgetTester tester) =>
    _act(tester, SemanticsAction.increase);

Future<void> _decrease(WidgetTester tester) =>
    _act(tester, SemanticsAction.decrease);

StratumChartController _controller({StratumChartPlace? selected}) {
  final controller = StratumChartController(selected: selected);
  addTearDown(controller.dispose);
  return controller;
}

Offset _over(WidgetTester tester, int day, {Finder? chart}) {
  final plot = chartPlotRect(tester, chart: chart);
  return Offset(
    plot.left + plot.width * (day + 0.5) / _dayCount,
    plot.center.dy,
  );
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

void main() {
  testWidgets('screen reader: the summary, then one adjustable node, then the '
      'point nodes, at most 32', (tester) async {
    await _pump(tester, _line(count: 365));

    final summary = chartReadingNode(tester);
    expect(summary.label, startsWith('Line chart, '));
    final nodes = summary.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    );
    expect(nodes, hasLength(33));
    expect(
      nodes.first,
      matchesSemantics(
        label: 'Read values',
        value: 'Jan 1, 2026 to Dec 31, 2026',
        increasedValue: 'Jan 1, 2026, 1',
        decreasedValue: 'Dec 31, 2026, 365, up 36,400.00 percent',
        isSlider: true,
        isFocusable: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        hasFocusAction: true,
        hasDidLoseAccessibilityFocusAction: true,
      ),
    );
    for (final node in nodes.skip(1)) {
      expect(node.flagsCollection.isSlider, isFalse);
    }
  });

  testWidgets('a reader and a key share one stop', (tester) async {
    final next = FocusNode();
    addTearDown(next.dispose);
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _line(),
          Focus(focusNode: next, child: const SizedBox(width: 40, height: 40)),
        ],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_node(tester).flagsCollection.isFocused, Tristate.isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_node(tester).value, 'Jan 1, 2026, 1');
    await _increase(tester);
    expect(_node(tester).value, startsWith('Jan 2, 2026, 2'));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_node(tester).flagsCollection.isFocused, Tristate.isFalse);
    expect(next.hasFocus, isTrue);
  });

  testWidgets("the reader's focus action gives the chart the key focus", (
    tester,
  ) async {
    await _pump(tester, _line());
    await _act(tester, SemanticsAction.focus);
    await tester.pump();
    expect(_node(tester).flagsCollection.isFocused, Tristate.isTrue);
  });

  group('an increase reads the next item with its mark and card, a decrease '
      'the one before, and each stays at its end', () {
    testWidgets('on a line', (tester) async {
      final heard = _Heard();
      await _pump(tester, _line(count: 3, onHeard: heard.call));
      expect(markedX(tester), isNull);

      await _increase(tester);
      final first = markedX(tester)!;
      await tester.pumpAndSettle();
      expect(find.byType(ChartCard), findsOneWidget);
      await _increase(tester);
      expect(markedX(tester), greaterThan(first));
      await _increase(tester);
      final lastValue = _node(tester).value;
      expect(_node(tester).increasedValue, lastValue);
      await _increase(tester);
      expect(_node(tester).value, lastValue);

      for (var i = 0; i < 3; i++) {
        await _decrease(tester);
      }
      expect(markedX(tester), first);
      expect(heard.places, [_date(0), _date(1), _date(2), _date(1), _date(0)]);
    });

    testWidgets('on bars', (tester) async {
      final heard = _Heard();
      await _pump(tester, _bars(_week, onHeard: heard.call));
      expect(_node(tester).value, 'Mon to Wed');

      final said = <String>[];
      for (var i = 0; i < 4; i++) {
        await _increase(tester);
        said.add(_node(tester).value);
      }
      expect(said, ['Mon, 4', 'Tue, 9', 'Wed, 2', 'Wed, 2']);
      expect(paintedBand(tester), isNotNull);
      expect(heard.places, const [
        StratumChartPlace.bar(0),
        StratumChartPlace.bar(1),
        StratumChartPlace.bar(2),
      ]);
    });
  });

  for (final width in [400.0, 360.0]) {
    testWidgets('365 points are all reached by increases, ${width.round()} px '
        'wide', (tester) async {
      const count = 365;
      final heard = _Heard();
      await _pump(
        tester,
        _line(count: count, width: width, onHeard: heard.call),
      );
      for (var i = 0; i < count; i++) {
        await _increase(tester);
      }
      expect(heard.places, [for (var i = 0; i < count; i++) _date(i)]);
    });
  }

  group('the node speaks the item:', () {
    final trend = _marchLine([
      StratumLineSeries(
        label: 'Revenue',
        points: [_march(1, 3.3), _march(21, 4.4)],
        color: ColorEnum.brand,
      ),
    ]);
    final twoLines = _marchLine([
      StratumLineSeries(
        label: 'Revenue',
        points: [_march(21, 4.4)],
        color: ColorEnum.brand,
      ),
      StratumLineSeries(
        label: 'Orders',
        points: [_march(21, 3.1)],
        color: ColorEnum.red,
      ),
    ]);
    final pinned = _marchLine([
      StratumLineSeries(
        points: [
          _march(1, 3.3),
          _march(21, 4.4, pinned: r'+$1,000 auto top-up'),
        ],
        color: ColorEnum.brand,
      ),
    ]);
    // Only the second line has a point on the last date.
    final oneOfTwo = _marchLine([
      StratumLineSeries(points: [_march(1, 1)], color: ColorEnum.brand),
      StratumLineSeries(points: [_march(21, 3.1)], color: ColorEnum.red),
    ]);
    final fall = _marchLine([
      StratumLineSeries(
        points: [_march(1, 4), _march(9, 4), _march(21, 3)],
        color: ColorEnum.brand,
      ),
    ]);
    final twoWay = _bars(const [
      StratumBar(label: 'May 2026', value: 7000, downValue: 4000),
    ]);

    for (final (name, chart, language, said) in [
      ('a change', trend, 'en', 'Mar 21, 2026, 4.4, up 33.33 percent'),
      (
        'a change',
        trend,
        'th',
        '21 มี.ค. 2569, 4.4, เพิ่มขึ้น 33.33 เปอร์เซ็นต์',
      ),
      ('two lines', twoLines, 'en', 'Mar 21, 2026, Revenue 4.4, Orders 3.1'),
      ('two lines', twoLines, 'th', '21 มี.ค. 2569, Revenue 4.4, Orders 3.1'),
      ('one of two lines', oneOfTwo, 'en', 'Mar 21, 2026, Series 2 3.1'),
      ('one of two lines', oneOfTwo, 'th', '21 มี.ค. 2569, ชุดที่ 2 3.1'),
      ('a two-way bar', twoWay, 'en', 'May 2026, Income 7,000, Expense 4,000'),
      ('a two-way bar', twoWay, 'th', 'May 2026, Income 7,000, Expense 4,000'),
      (
        'a pinned label',
        pinned,
        'en',
        r'Mar 21, 2026, 4.4, up 33.33 percent, +$1,000 auto top-up',
      ),
      (
        'a pinned label',
        pinned,
        'th',
        r'21 มี.ค. 2569, 4.4, เพิ่มขึ้น 33.33 เปอร์เซ็นต์, +$1,000 auto top-up',
      ),
      ('a fall', fall, 'en', 'Mar 21, 2026, 3, down 25.00 percent'),
    ]) {
      testWidgets('$name in $language', (tester) async {
        await _pump(tester, chart, language: language);
        await _decrease(tester);
        expect(_node(tester).value, said);
      });
    }

    testWidgets('no change', (tester) async {
      await _pump(tester, fall);
      await _increase(tester);
      await _increase(tester);
      expect(_node(tester).value, 'Mar 9, 2026, 4, no change');
    });

    testWidgets('dates that share a day with their time', (tester) async {
      await _pump(
        tester,
        _marchLine([
          StratumLineSeries(
            points: [
              StratumLinePoint(date: DateTime(2026, 3, 2, 9), value: 1),
              StratumLinePoint(date: DateTime(2026, 3, 2, 14), value: 2),
            ],
            color: ColorEnum.brand,
          ),
        ]),
      );
      await _increase(tester);
      expect(_node(tester).value, contains('9:00'));
    });

    testWidgets('the words pinned to a step only on its own date', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: StratumLineChart(
            curve: .step,
            series: [
              StratumLineSeries(
                points: [_march(1, 3, pinned: 'Opened')],
                color: ColorEnum.brand,
              ),
              StratumLineSeries(points: [_march(9, 5)], color: ColorEnum.red),
            ],
            from: DateTime(2026, 3),
            to: DateTime(2026, 3, 31),
          ),
        ),
      );
      await _increase(tester);
      expect(_node(tester).value, 'Mar 1, 2026, Series 1 3, Opened');
      await _increase(tester);
      expect(_node(tester).value, 'Mar 9, 2026, Series 1 3, Series 2 5');
    });
  });

  testWidgets('new data under the item read changes what the node says', (
    tester,
  ) async {
    await _pump(tester, _bars(_week));
    await _increase(tester);
    await _pump(tester, _bars(const [StratumBar(label: 'Mon', value: 6)]));
    expect(_node(tester).value, 'Mon, 6');
  });

  for (final (name, chart) in [
    ('line', _line(readerLabel: 'Daily sales')),
    ('bar', _bars(_week, readerLabel: 'Daily sales')),
  ]) {
    testWidgets("readerLabel replaces the node's name on a $name chart", (
      tester,
    ) async {
      await _pump(tester, chart);
      expect(_node(tester).label, 'Daily sales');
    });
  }

  test('an empty readerLabel fails a debug assert', () {
    expect(() => _line(readerLabel: ''), throwsAssertionError);
    expect(() => _bars(_week, readerLabel: ''), throwsAssertionError);
  });

  testWidgets('a hover is not announced, and an increase goes on from it', (
    tester,
  ) async {
    await _pump(tester, _line());
    final resting = _node(tester).value;
    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, _last));
    await tester.pump();
    expect(markedX(tester), isNotNull);
    expect(_node(tester).value, resting);
    expect(_node(tester).flagsCollection.isLiveRegion, isFalse);

    // The hovered item is the last one, so the reader takes it over.
    final promised = _node(tester).increasedValue;
    expect(promised, startsWith('Jan 10, 2026, 10'));
    await _increase(tester);
    expect(_node(tester).value, promised);
  });

  testWidgets('an item a mouse or a finger reads on a second chart of the same '
      'controller is not announced on the first, and one its keys read is', (
    tester,
  ) async {
    const second = Key('second');
    final controller = _controller();
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _line(controller: controller),
          _line(key: second, controller: controller),
        ],
      ),
    );
    // Both charts read one node each; the first is the upper one.
    String firstValue() =>
        tester.semantics.find(find.bySemanticsLabel('Read values').first).value;
    final onSecond = find.byKey(second);
    final resting = firstValue();

    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, 3, chart: onSecond));
    await tester.pump();
    expect(controller.highlighted, isNotNull);
    expect(firstValue(), resting);
    await mouse.moveTo(Offset.zero);
    await tester.pump();

    final finger = await tester.startGesture(_over(tester, 4, chart: onSecond));
    await finger.moveTo(_over(tester, 5, chart: onSecond));
    await finger.moveTo(_over(tester, 6, chart: onSecond));
    await finger.up();
    await tester.pump();
    expect(controller.highlighted, isNotNull);
    expect(firstValue(), resting);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(firstValue(), 'Jan 1, 2026, 1');
  });

  testWidgets('an item the app sets is the value, and stays when the '
      "reader's focus leaves", (tester) async {
    final controller = _controller();
    await _pump(tester, _line(controller: controller));
    controller.highlighted = _date(0);
    await tester.pump();
    expect(_node(tester).value, 'Jan 1, 2026, 1');

    await _act(tester, SemanticsAction.didLoseAccessibilityFocus);
    expect(controller.highlighted, _date(0));
  });

  for (final (name, chart) in [
    ('showHover off', _line(showHover: false)),
    ('no data', _line(count: 0)),
    ('loading on', _line(loading: true)),
    ('showHover off, of bars', _bars(_week, showHover: false)),
    ('no data, of bars', _bars(const [])),
    ('loading on, of bars', _bars(_week, loading: true)),
  ]) {
    testWidgets('a chart with $name has no adjustable node', (tester) async {
      await _pump(tester, chart);
      expect(chartReadingLabel(tester), isNotEmpty);
      expect(chartReaderNode(tester), isNull);
    });
  }

  group("when the reader's focus leaves the node", () {
    testWidgets('the item it read clears and the selected one stays', (
      tester,
    ) async {
      final heard = _Heard();
      final controller = _controller(selected: _date(5));
      await _pump(tester, _line(controller: controller, onHeard: heard.call));
      await _increase(tester);
      expect(controller.highlighted, _date(0));

      await _act(tester, SemanticsAction.didLoseAccessibilityFocus);
      expect(controller.highlighted, isNull);
      expect(controller.selected, _date(5));
      expect(heard.places, [_date(0), null]);
    });

    testWidgets('an item the keys read stays while the keys are there', (
      tester,
    ) async {
      final controller = _controller();
      await _pump(tester, _line(controller: controller));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await _act(tester, SemanticsAction.didLoseAccessibilityFocus);
      expect(controller.highlighted, _date(0));
    });
  });

  for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
    (
      'the key focus leaves the chart',
      (tester) async => FocusManager.instance.primaryFocus!.unfocus(),
    ),
    (
      'a press lands elsewhere',
      (tester) =>
          tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse),
    ),
  ]) {
    testWidgets('the item the reader read clears when $name', (tester) async {
      final controller = _controller();
      await _pump(tester, _line(controller: controller));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _increase(tester);
      expect(controller.highlighted, _date(0));

      await leave(tester);
      await tester.pump();
      expect(controller.highlighted, isNull);
    });
  }

  testWidgets("a touch still reads through the point nodes' boxes", (
    tester,
  ) async {
    final heard = _Heard();
    await _pump(tester, _line(onHeard: heard.call));
    await tester.tapAt(_over(tester, 3));
    await tester.pump();
    expect(heard.places, [_date(3)]);
  });

  testWidgets('a new item builds the node, not the chart or its point nodes', (
    tester,
  ) async {
    await _pump(tester, _line());
    await _increase(tester);
    await tester.pumpAndSettle();
    final built = <Type>{};
    debugOnRebuildDirtyWidget = (element, _) =>
        built.add(element.widget.runtimeType);
    await _increase(tester);
    debugOnRebuildDirtyWidget = null;
    expect(_node(tester).value, startsWith('Jan 2, 2026, 2'));
    expect(built, isNotEmpty);
    expect(
      built.intersection({StratumLineChart, ChartFrame, ChartReadingOverlay}),
      isEmpty,
    );
  });

  testWidgets('a point node knows its item, and one of a run or of a whole '
      'line knows none', (tester) async {
    List<int?> items() => [
      for (final node
          in tester
              .widget<ChartReadingOverlay>(find.byType(ChartReadingOverlay))
              .nodes)
        node.itemIndex,
    ];
    await _pump(tester, _bars(_week));
    expect(items(), [0, 1, 2]);

    await _pump(
      tester,
      _marchLine([
        StratumLineSeries(
          points: [_march(1, 1), _march(9, 2)],
          color: ColorEnum.brand,
        ),
        StratumLineSeries(points: [_march(5, 3)], color: ColorEnum.red),
      ]),
    );
    expect(items(), [null, null, 0, 2, 1]);

    await _pump(tester, _line(count: 40));
    expect(items().nonNulls, isEmpty);
  });
}
