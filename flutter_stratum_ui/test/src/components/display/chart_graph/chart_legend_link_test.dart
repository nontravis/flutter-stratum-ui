import 'dart:ui' show Tristate;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/donut_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import 'chart_mark_probe.dart';
import 'chart_painted_text.dart';
import 'share_bar_probe.dart';

const _dayCount = 10;

DateTime _day(int index) => DateTime(2026, 1, 1 + index);

StratumChartPlace _bar(int index) => StratumChartPlace.bar(index);

StratumChartPlace _line(int index) => StratumChartPlace.series(index);

class _Heard {
  final List<StratumChartHit?> hits = [];

  List<StratumChartPlace?> get places => [for (final hit in hits) hit?.place];

  void call(StratumChartHit? hit) => hits.add(hit);
}

Widget _bars({
  Key? key,
  int count = 4,
  required StratumChartController controller,
  ValueChanged<StratumChartHit?>? onHeard,
  ValueChanged<StratumChartHit?>? onPicked,
  bool showHover = true,
  bool loading = false,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    key: key,
    bars: [
      for (var i = 0; i < count; i++) StratumBar(label: 'bar $i', value: i + 1),
    ],
    from: _day(0),
    to: _day(count - 1),
    controller: controller,
    showHover: showHover,
    loading: loading,
    onHighlightChanged: onHeard,
    onSelectionChanged: onPicked,
  ),
);

/// Two lines, the second one given out of order.
Widget _lines({
  required StratumChartController controller,
  ValueChanged<StratumChartHit?>? onHeard,
  ValueChanged<StratumChartHit?>? onPicked,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    series: [
      StratumLineSeries(
        points: [
          for (var i = 0; i < _dayCount; i++)
            StratumLinePoint(date: _day(i), value: i + 1),
        ],
        color: ColorEnum.blue,
        showArea: true,
        label: 'Income',
      ),
      StratumLineSeries(
        points: [
          StratumLinePoint(date: _day(6), value: 3),
          StratumLinePoint(date: _day(2), value: 7),
        ],
        color: ColorEnum.green,
        label: 'Expense',
      ),
    ],
    from: _day(0),
    to: _day(_dayCount - 1),
    controller: controller,
    onHighlightChanged: onHeard,
    onSelectionChanged: onPicked,
  ),
);

Widget _entry(
  StratumChartController controller,
  StratumChartPlace place, {
  required String label,
  WidgetSize? size,
}) => StratumChartLegend(
  label: label,
  value: '30%',
  controller: controller,
  place: place,
  size: size,
);

/// An entry `e<i>` for each of the first [count] bars.
List<Widget> _barEntries(
  StratumChartController controller, {
  int count = 3,
  WidgetSize? size,
}) => [
  for (var i = 0; i < count; i++)
    _entry(controller, _bar(i), label: 'e$i', size: size),
];

/// An entry `s<i>` for each of the two lines.
List<Widget> _lineEntries(StratumChartController controller) => [
  for (var i = 0; i < 2; i++) _entry(controller, _line(i), label: 's$i'),
];

/// [children] down the one page of an app, with its default keys and focus.
Widget _app(
  List<Widget> children, {
  StratumThemeData? theme,
  bool isHighContrast = false,
}) {
  final data = theme ?? fakeTheme;
  return StratumThemeApplication(
    themes: isHighContrast ? defaultThemeSet : StratumThemeSet(light: data),
    themeMode: ThemeMode.light,
    highContrast: isHighContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: ColoredBox(
        color: data.color.background.defaults.normal,
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    ),
  );
}

StratumChartController _controller({StratumChartPlace? selected}) {
  final controller = StratumChartController(selected: selected);
  addTearDown(controller.dispose);
  return controller;
}

/// The entry labeled [label].
Finder _legend(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(StratumChartLegend),
);

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _rest(WidgetTester tester, TestGesture mouse, Offset at) async {
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
}

/// Rests the mouse on the entry labeled [label].
Future<void> _hover(WidgetTester tester, TestGesture mouse, String label) =>
    _rest(tester, mouse, tester.getCenter(find.text(label)));

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// The point of the plot over the item at [index] of [count].
Offset _over(WidgetTester tester, int index, int count, {Finder? chart}) {
  final plot = chartPlotRect(tester, chart: chart);
  return Offset(plot.left + plot.width * (index + 0.5) / count, plot.center.dy);
}

enum _Look { normal, hovered, selected, faded }

/// The color, opacity, and border the box of an entry is painted in.
_Look _lookOf(WidgetTester tester, String label, {StratumThemeData? theme}) {
  final state = (theme ?? fakeTheme).color.state;
  Iterable<T> under<T extends Widget>() => tester.widgetList<T>(
    find.descendant(of: _legend(label), matching: find.byType(T)),
  );
  final opacity = under<Opacity>().firstOrNull?.opacity ?? 1;
  final decorations = [for (final box in under<DecoratedBox>()) box.decoration];
  final fills = {
    for (final decoration in decorations)
      if (decoration is StyleDecoration) decoration.color,
  };
  final border = [
    for (final decoration in decorations)
      if (decoration is BoxDecoration) ?decoration.border,
  ].firstOrNull;
  if (opacity < 1) {
    expect(opacity, closeTo(0.4, 0.001));
    expect(border, isNull);
    return _Look.faded;
  }
  if (fills.contains(state.press)) {
    expect(
      border,
      Border.all(color: (theme ?? fakeTheme).color.border.muted.gray),
    );
    return _Look.selected;
  }
  expect(border, isNull);
  return fills.contains(state.hover) ? _Look.hovered : _Look.normal;
}

List<_Look> _looksOf(WidgetTester tester, List<String> labels) => [
  for (final label in labels) _lookOf(tester, label),
];

const _threeEntries = ['e0', 'e1', 'e2'];
const _lineLabels = ['s0', 's1'];

/// The opacity of each line, and of the top of its fill, as the engine has it.
List<(double, double)> _lineAlphas(WidgetTester tester) => [
  for (final line
      in tester.widget<LineChart>(find.byType(LineChart)).data.lineBarsData)
    (line.color!.a, line.belowBarData.gradient!.colors.first.a),
];

Matcher _linesAt(List<double> alphas) => equals([
  for (final alpha in alphas)
    isA<(double, double)>()
        .having((line) => line.$1, 'line', closeTo(alpha, 0.001))
        .having((line) => line.$2, 'fill', closeTo(alpha * 0.24, 0.001)),
]);

SemanticsNode _node(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

bool _isButton(WidgetTester tester, String label) =>
    _node(tester, label).flagsCollection.isButton;

final Finder _card = find.byType(ChartCard);

void main() {
  // Tall enough for two charts over their entries.
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.ensureInitialized()
              .platformDispatcher
              .implicitView!
          ..physicalSize = const Size(800, 1400)
          ..devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  group('the item read', () {
    testWidgets('hover on an entry lights its item in the chart, and hover on '
        'the chart lights the entry while the others fade to 40 %', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app([_bars(controller: controller), ..._barEntries(controller)]),
      );
      expect(_looksOf(tester, _threeEntries), everyElement(_Look.normal));

      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      expect(controller.highlighted, _bar(1));
      expect(markedX(tester), closeTo(_over(tester, 1, 4).dx, 0.01));
      const secondLit = [_Look.faded, _Look.hovered, _Look.faded];
      expect(_looksOf(tester, _threeEntries), secondLit);

      await _rest(tester, mouse, _over(tester, 2, 4));
      expect(_looksOf(tester, _threeEntries), const [
        _Look.faded,
        _Look.faded,
        _Look.hovered,
      ]);
      await _rest(tester, mouse, Offset.zero);
      expect(controller.highlighted, isNull);
      expect(_looksOf(tester, _threeEntries), everyElement(_Look.normal));
    });

    testWidgets('leaving an entry clears only what the entry itself lit', (
      tester,
    ) async {
      final heard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(controller: controller, onHeard: heard.call),
          ..._barEntries(controller),
        ]),
      );
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      await _hover(tester, mouse, 'e2');
      controller.highlighted = _bar(0);
      await _rest(tester, mouse, Offset.zero);
      expect(controller.highlighted, _bar(0));
      expect(heard.places, [_bar(1), null, _bar(2)]);
    });

    testWidgets('an item with no entry of its own fades no entry', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app([_bars(controller: controller), ..._barEntries(controller)]),
      );
      final mouse = await _mouse(tester);
      await _rest(tester, mouse, _over(tester, 3, 4));
      expect(controller.highlighted, _bar(3));
      expect(_looksOf(tester, _threeEntries), everyElement(_Look.normal));
    });

    testWidgets('an entry that leaves the page under the mouse, or takes '
        'another place, clears what it lit', (tester) async {
      final heard = _Heard();
      final controller = _controller();
      Widget host(StratumChartPlace? place) => _app([
        _bars(controller: controller, onHeard: heard.call),
        if (place != null) _entry(controller, place, label: 'e'),
      ]);
      await tester.pumpWidget(host(_bar(1)));
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e');
      await tester.pumpWidget(host(_bar(2)));
      await tester.pumpAndSettle();
      expect(heard.places, [_bar(1), null, _bar(2)]);
      await tester.pumpWidget(host(null));
      await tester.pumpAndSettle();
      expect(controller.highlighted, isNull);
      expect(heard.places, [_bar(1), null, _bar(2), null]);
    });

    testWidgets('an item under a mouse on an entry is not spoken by the '
        "chart's adjustable node", (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app([_bars(controller: controller), ..._barEntries(controller)]),
      );
      String value() => _node(tester, 'Read values').value;
      final resting = value();
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      expect(markedX(tester), isNotNull);
      expect(value(), resting);
    });
  });

  group('a mouse that stays on an entry', () {
    testWidgets('lights the item again once its chart has loaded anew, but not '
        'after Escape', (tester) async {
      final heard = _Heard();
      final controller = _controller();
      Future<void> show({bool loading = false}) async {
        await tester.pumpWidget(
          _app([
            _bars(
              controller: controller,
              loading: loading,
              onHeard: heard.call,
            ),
            ..._barEntries(controller),
          ]),
        );
        await tester.pump(const Duration(seconds: 1));
      }

      await show();
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      await show(loading: true);
      expect(controller.highlighted, isNull);
      await show();
      expect(controller.highlighted, _bar(1));
      expect(heard.places, [_bar(1), null, _bar(1)]);

      await _press(tester, .escape);
      await show();
      expect(controller.highlighted, isNull);
      expect(heard.places, [_bar(1), null, _bar(1), null]);
    });

    // The first entry tells of the new controller before the second one ends
    // its reading on the old one.
    for (final (index, isDisposed) in const [
      (0, false),
      (0, true),
      (1, false),
      (1, true),
    ]) {
      testWidgets('goes on reading as entry $index when it and the chart below '
          'it get another controller in place of a '
          '${isDisposed ? 'disposed' : 'live'} one', (tester) async {
        final heard = _Heard();
        final before = StratumChartController();
        if (!isDisposed) addTearDown(before.dispose);
        final after = _controller();
        Widget host(StratumChartController controller) => _app([
          ..._barEntries(controller),
          _bars(controller: controller, onHeard: heard.call),
        ]);
        await tester.pumpWidget(host(before));
        final mouse = await _mouse(tester);
        await _hover(tester, mouse, 'e$index');
        if (isDisposed) before.dispose();
        await tester.pumpWidget(host(after));
        await tester.pumpAndSettle();
        expect(after.highlighted, _bar(index));
        expect(heard.places.last, _bar(index));
        final heardBefore = heard.places;

        await _rest(tester, mouse, Offset.zero);
        expect(after.highlighted, isNull);
        expect(heard.places, [...heardBefore, null]);
      });
    }

    testWidgets('reads through the other chart once the first one has left', (
      tester,
    ) async {
      final heard = _Heard();
      final controller = _controller();
      Widget host({required bool hasFirst}) => _app([
        ..._barEntries(controller),
        SizedBox(
          height: 300,
          child: hasFirst ? _bars(controller: controller) : null,
        ),
        _bars(
          key: const Key('last'),
          controller: controller,
          onHeard: heard.call,
        ),
      ]);
      await tester.pumpWidget(host(hasFirst: true));
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      expect(heard.hits, isEmpty);

      await tester.pumpWidget(host(hasFirst: false));
      await tester.pumpAndSettle();
      expect(controller.highlighted, _bar(1));
      expect(heard.places, [_bar(1)]);
      await _rest(tester, mouse, Offset.zero);
      expect(controller.highlighted, isNull);
      expect(heard.places, [_bar(1), null]);
    });
  });

  testWidgets('an entry of a date given in UTC follows the same moment of a '
      'chart in local time', (tester) async {
    final controller = _controller();
    await tester.pumpWidget(
      _app([
        _lines(controller: controller, onPicked: (_) {}),
        for (final day in [2, 6])
          _entry(
            controller,
            StratumChartPlace.date(_day(day).toUtc()),
            label: 'd$day',
          ),
      ]),
    );
    const labels = ['d2', 'd6'];
    final plot = chartPlotRect(tester);
    final third = Offset(
      plot.left + plot.width * 2.1 / _dayCount,
      plot.center.dy,
    );
    final mouse = await _mouse(tester);
    await _rest(tester, mouse, third);
    expect(_looksOf(tester, labels), [_Look.hovered, _Look.faded]);
    await tester.tapAt(third, kind: PointerDeviceKind.mouse);
    await _rest(tester, mouse, Offset.zero);
    expect(_looksOf(tester, labels), [_Look.selected, _Look.faded]);
  });

  group('two entries for two lines', () {
    testWidgets('reading a date fades none, nor does a picked date; hover on '
        'one of them fades the other', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _lines(controller: controller, onPicked: (_) {}),
          ..._lineEntries(controller),
        ]),
      );
      final mouse = await _mouse(tester);
      await _rest(tester, mouse, _over(tester, 2, _dayCount));
      expect(controller.highlighted, isA<StratumChartDatePlace>());
      expect(_looksOf(tester, _lineLabels), everyElement(_Look.normal));

      await tester.tapAt(
        _over(tester, 2, _dayCount),
        kind: PointerDeviceKind.mouse,
      );
      await _rest(tester, mouse, Offset.zero);
      expect(controller.selected, isA<StratumChartDatePlace>());
      expect(_looksOf(tester, _lineLabels), everyElement(_Look.normal));

      await _hover(tester, mouse, 's1');
      expect(_looksOf(tester, _lineLabels), [_Look.faded, _Look.hovered]);
    });

    testWidgets('both callbacks get a series with its place, its label, and '
        'its points in order, and a second click gives null', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _lines(
            controller: controller,
            onHeard: read.call,
            onPicked: picked.call,
          ),
          ..._lineEntries(controller),
        ]),
      );
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 's1');
      await _tap(tester, 's1');
      for (final heard in [read, picked]) {
        final hit = heard.hits.single!;
        expect(hit.place, _line(1));
        expect(hit.label, 'Expense');
        expect(hit.date, isNull);
        expect([for (final value in hit.values) value.value], [7, 3]);
        expect([for (final value in hit.values) value.index], [1, 0]);
      }
      await _tap(tester, 's1');
      expect(picked.places, [_line(1), null]);
      await _rest(tester, mouse, Offset.zero);
      expect(read.places, [_line(1), null]);
    });

    testWidgets('an entry of a series lights that whole line and dims the '
        'others, with no dot, line, or card for it', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _lines(controller: controller, onPicked: (_) {}),
          ..._lineEntries(controller),
        ]),
      );
      expect(_lineAlphas(tester), _linesAt([1, 1]));

      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 's0');
      expect(controller.highlighted, _line(0));
      expect(_lineAlphas(tester), _linesAt([1, 0.4]));
      final marks = paintedPointMarks(tester);
      expect(marks.dashes, isEmpty);
      expect(marks.solids, isEmpty);
      expect(marks.circles, isEmpty);
      expect(_card, findsNothing);

      await _hover(tester, mouse, 's1');
      expect(_lineAlphas(tester), _linesAt([0.4, 1]));

      await _tap(tester, 's1');
      await _rest(tester, mouse, Offset.zero);
      expect(controller.selected, _line(1));
      expect(_lineAlphas(tester), _linesAt([0.4, 1]));
      expect(_looksOf(tester, _lineLabels), [_Look.faded, _Look.selected]);
      expect(paintedPointMarks(tester).solids, isEmpty);
      expect(_card, findsNothing);

      await _hover(tester, mouse, 's0');
      expect(_lineAlphas(tester), _linesAt([1, 1]));
      expect(_looksOf(tester, _lineLabels), [_Look.hovered, _Look.selected]);
    });

    testWidgets("the lines dim on the theme's fast level, and at once under "
        'reduced motion', (tester) async {
      final theme = motionTheme(
        fast: const Duration(milliseconds: 100),
        normal: const Duration(milliseconds: 400),
      );
      for (final isReduced in [false, true]) {
        final controller = _controller();
        await tester.pumpWidget(
          MediaQuery(
            key: ValueKey(isReduced),
            data: MediaQueryData(disableAnimations: isReduced),
            child: _app([_lines(controller: controller)], theme: theme),
          ),
        );
        controller.highlighted = _line(0);
        await tester.pump();
        expect(
          tester.widget<LineChart>(find.byType(LineChart)).duration,
          isReduced ? Duration.zero : const Duration(milliseconds: 100),
        );
        await tester.pumpAndSettle();
      }
    });
  });

  group('a pick on an entry', () {
    testWidgets("selects as a click on the chart does, by the chart's one "
        'callback; a second click clears it', (tester) async {
      final heard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(controller: controller, onPicked: heard.call),
          ..._barEntries(controller),
        ]),
      );
      await _tap(tester, 'e1');
      expect(controller.selected, _bar(1));
      expect(paintedBands(tester), hasLength(1));
      expect(_looksOf(tester, _threeEntries), const [
        _Look.faded,
        _Look.selected,
        _Look.faded,
      ]);

      await tester.tapAt(_over(tester, 1, 4));
      await tester.pumpAndSettle();
      expect(controller.selected, isNull);
      await tester.tapAt(_over(tester, 1, 4));
      await tester.pumpAndSettle();
      await _tap(tester, 'e1');
      expect(controller.selected, isNull);
      expect(heard.places, [_bar(1), null, _bar(1), null]);
    });

    testWidgets('with showHover off a hover on an entry does nothing, and a '
        'click on it still picks', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(
            controller: controller,
            showHover: false,
            onHeard: read.call,
            onPicked: picked.call,
          ),
          ..._barEntries(controller),
        ]),
      );
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      expect(controller.highlighted, isNull);
      expect(_looksOf(tester, _threeEntries), everyElement(_Look.normal));

      await _tap(tester, 'e1');
      expect(picked.places, [_bar(1)]);
      expect(read.hits, isEmpty);
      expect(_lookOf(tester, 'e1'), _Look.selected);
      expect(_card, findsNothing);
    });
  });

  group('two charts on one controller', () {
    const first = Key('first');
    const second = Key('second');

    testWidgets('a pick on an entry calls back once, from the chart attached '
        'first of those that take a pick', (tester) async {
      final heard = [_Heard(), _Heard(), _Heard()];
      final controller = _controller();
      Widget host({required bool isFirstPicking}) => _app([
        _bars(
          key: first,
          controller: controller,
          onPicked: isFirstPicking ? heard[0].call : null,
        ),
        _bars(key: second, controller: controller, onPicked: heard[1].call),
        ..._barEntries(controller),
      ]);
      await tester.pumpWidget(host(isFirstPicking: true));
      await _tap(tester, 'e1');
      await _tap(tester, 'e1');
      expect(heard[0].places, [_bar(1), null]);
      expect(heard[1].places, isEmpty);

      await tester.pumpWidget(host(isFirstPicking: false));
      await tester.pumpAndSettle();
      await _tap(tester, 'e1');
      expect(heard[0].places, [_bar(1), null]);
      expect(heard[1].places, [_bar(1)]);
    });

    testWidgets('a pick on an entry ends the one made on the second chart, '
        'whose app hears null', (tester) async {
      final firstHeard = _Heard();
      final secondHeard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(key: first, controller: controller, onPicked: firstHeard.call),
          _bars(
            key: second,
            controller: controller,
            onPicked: secondHeard.call,
          ),
          ..._barEntries(controller),
        ]),
      );
      await tester.tapAt(_over(tester, 2, 4, chart: find.byKey(second)));
      await tester.pumpAndSettle();
      await _tap(tester, 'e1');
      expect(secondHeard.places, [_bar(2), null]);
      expect(firstHeard.places, [_bar(1)]);
    });

    testWidgets('new data without the item in one chart keeps it in the '
        'other; once no chart holds it, it clears where it was read and '
        'picked', (tester) async {
      for (final losesFirst in [0, 1]) {
        final read = [_Heard(), _Heard()];
        final picked = _Heard();
        final controller = _controller();
        Widget host(List<int> counts) => _app([
          _bars(
            key: ValueKey((losesFirst, 0)),
            count: counts[0],
            controller: controller,
            onHeard: read[0].call,
            onPicked: picked.call,
          ),
          _bars(
            key: ValueKey((losesFirst, 1)),
            count: counts[1],
            controller: controller,
            onHeard: read[1].call,
          ),
          ..._barEntries(controller),
        ]);
        await tester.pumpWidget(host([4, 4]));
        final chart = find.byKey(ValueKey((losesFirst, 0)));
        await tester.tapAt(_over(tester, 2, 4, chart: chart));
        await tester.pumpAndSettle();

        await tester.pumpWidget(host(losesFirst == 0 ? [2, 4] : [4, 2]));
        await tester.pumpAndSettle();
        expect(controller.highlighted, _bar(2));
        expect(controller.selected, _bar(2));
        final holder = find.byKey(ValueKey((losesFirst, 1 - losesFirst)));
        expect(paintedBands(tester, chart: holder), hasLength(1));
        expect(_lookOf(tester, 'e2'), _Look.selected);

        await tester.pumpWidget(host([2, 2]));
        await tester.pumpAndSettle();
        expect(controller.highlighted, isNull);
        expect(controller.selected, isNull);
        expect(read[0].places, [_bar(2), null]);
        expect(read[1].places, isEmpty);
        expect(picked.places, [_bar(2), null]);
      }
    });

    testWidgets('an entry reads through a chart that reads when the first '
        'one does not', (tester) async {
      final heard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(
            key: first,
            controller: controller,
            showHover: false,
            onPicked: (_) {},
          ),
          _bars(key: second, controller: controller, onHeard: heard.call),
          ..._barEntries(controller),
        ]),
      );
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      expect(heard.places, [_bar(1)]);
    });
  });

  testWidgets('one controller lights the same part in a pie and in a share '
      'bar, and a pick calls back once', (tester) async {
    const part = StratumChartPlace.slice(0, part: 1);
    const parts = [
      StratumChartPart(label: 'Groceries', value: 3),
      StratumChartPart(label: 'Eating out', value: 1),
    ];
    final inPie = _Heard();
    final inBar = _Heard();
    final controller = _controller();
    await tester.pumpWidget(
      _app([
        StratumPieChart(
          customSize: 250,
          slices: const [
            StratumPieSlice(
              label: 'Food',
              value: 4,
              color: ColorEnum.blue,
              parts: parts,
            ),
            StratumPieSlice(label: 'Bills', value: 4, color: ColorEnum.violet),
          ],
          controller: controller,
          onSelectionChanged: inPie.call,
        ),
        const SizedBox(height: 60),
        SizedBox(
          width: 300,
          child: StratumShareBar(
            shares: const [
              StratumShare(
                label: 'Food',
                value: 4,
                color: ColorEnum.blue,
                parts: parts,
              ),
              StratumShare(label: 'Bills', value: 4, color: ColorEnum.violet),
            ],
            controller: controller,
            onSelectionChanged: inBar.call,
          ),
        ),
      ]),
    );
    List<double> inPieAlphas() {
      final alphas = <double>[];
      expect(
        tester.renderObject(
          find.descendant(
            of: find.byType(DonutPlot),
            matching: find.byType(CustomPaint),
          ),
        ),
        paints..everything((method, arguments) {
          if (method == #drawPath) alphas.add((arguments[1] as Paint).color.a);
          return true;
        }),
      );
      return alphas;
    }

    final full = closeTo(1, 0.001);
    final faded = closeTo(0.4, 0.001);
    void expectPartLit() {
      // The pie draws ring by ring, the bar in outline order.
      expect(inPieAlphas(), [full, faded, faded, full]);
      expect(
        [for (final (_, color) in shareBarParts(tester)) color.a],
        [full, faded, full, faded],
      );
    }

    controller.highlighted = part;
    await tester.pumpAndSettle();
    expectPartLit();

    controller.highlighted = null;
    // Eating out ends its half of the bar, in the second of two rows.
    await tester.tapAt(
      tester.getTopLeft(find.byType(StratumShareBar)) + const Offset(130, 30),
    );
    await tester.pumpAndSettle();
    expect(controller.selected, part);
    expectPartLit();
    expect(inBar.places, [part]);
    expect(inPie.places, isEmpty);
  });

  group('the entry as a button', () {
    testWidgets('an entry is a toggle button only when its chart takes a '
        'selection, else it reads as today with no stop; a chart that gains '
        'or loses its callback changes its entries in the next frame', (
      tester,
    ) async {
      final controller = _controller(selected: _bar(0));
      // The entries stand before the chart, so they are built without it.
      Widget host(ValueChanged<StratumChartHit?>? onPicked) => _app([
        ..._barEntries(controller),
        _bars(controller: controller, showHover: false, onPicked: onPicked),
      ]);
      await tester.pumpWidget(host(null));
      await tester.pump();
      expect(_node(tester, 'e0'), matchesSemantics(label: 'e0', value: '30%'));
      expect(tester.getSize(_legend('e0')).height, 16);

      await tester.pumpWidget(host((_) {}));
      await tester.pump();
      for (final (label, isSelected) in [('e0', true), ('e1', false)]) {
        expect(
          _node(tester, label),
          matchesSemantics(
            label: label,
            value: '30%',
            isButton: true,
            hasSelectedState: true,
            isSelected: isSelected,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }

      await tester.pumpWidget(host(null));
      await tester.pump();
      expect(_isButton(tester, 'e0'), isFalse);
      await _press(tester, .tab);
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<StratumChartLegend>(),
        isNull,
      );
    });

    testWidgets('screen reader: a double tap picks the item and the button '
        'says selected; a faded entry stays enabled', (tester) async {
      final heard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(controller: controller, onPicked: heard.call),
          ..._barEntries(controller),
        ]),
      );
      tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
        _node(tester, 'e1').id,
        SemanticsAction.tap,
      );
      await tester.pumpAndSettle();
      expect(heard.places, [_bar(1)]);
      Tristate selected(String label) =>
          _node(tester, label).flagsCollection.isSelected;
      expect(selected('e1'), Tristate.isTrue);
      expect(selected('e0'), Tristate.isFalse);
      expect(_node(tester, 'e0').flagsCollection.isEnabled, Tristate.isTrue);
    });

    testWidgets('keyboard and focus: Tab goes from the chart to each entry '
        'with a ring, and Enter and Space pick and clear', (tester) async {
      final heard = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(controller: controller, onPicked: heard.call),
          ..._barEntries(controller),
        ]),
      );
      List<String> ringed() => [
        for (final label in _threeEntries)
          if (focusRingAlpha(tester, _legend(label)) > 0) label,
      ];
      await _press(tester, .tab);
      expect(ringed(), isEmpty);
      await _press(tester, .tab);
      expect(ringed(), ['e0']);
      await _press(tester, .tab);
      expect(ringed(), ['e1']);
      await _press(tester, .enter);
      await _press(tester, .space);
      expect(heard.places, [_bar(1), null]);
      await _press(tester, .tab);
      expect(ringed(), ['e2']);
    });

    for (final (platform, side) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
    ]) {
      testWidgets('target size: an entry that can be picked takes $side px on '
          '${platform.name} in the layout, one that cannot keeps its height', (
        tester,
      ) async {
        final controller = _controller();
        Widget host(ValueChanged<StratumChartHit?>? onPicked) => _app([
          _bars(controller: controller, onPicked: onPicked),
          _entry(controller, _bar(0), label: 'e'),
          _entry(controller, _bar(1), label: 'm', size: WidgetSize.medium),
        ]);
        await tester.pumpWidget(host((_) {}));
        for (final label in ['e', 'm']) {
          final size = tester.getSize(_legend(label));
          expect(size.height, side, reason: label);
          expect(size.width, greaterThanOrEqualTo(side), reason: label);
        }
        // The edge of the target picks too.
        await tester.tapAt(
          tester.getRect(_legend('e')).topCenter + const Offset(0, 1),
        );
        expect(controller.selected, _bar(0));

        await tester.pumpWidget(host(null));
        await tester.pumpAndSettle();
        expect(tester.getSize(_legend('e')).height, 16);
        expect(tester.getSize(_legend('m')).height, 24);
      }, variant: TargetPlatformVariant.only(platform));
    }

    testWidgets('mouse cursor: an entry that can be picked shows the '
        'clickable cursor, one that cannot the arrow', (tester) async {
      final controller = _controller();
      MouseCursor? given() => tester
          .widgetList<InkWell>(
            find.descendant(of: _legend('e1'), matching: find.byType(InkWell)),
          )
          .firstOrNull
          ?.mouseCursor;
      MouseCursor? cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      await tester.pumpWidget(
        _app([
          _bars(controller: controller, onPicked: (_) {}),
          ..._barEntries(controller),
        ]),
      );
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      expect(given(), WidgetStateMouseCursor.adaptiveClickable);
      expect(
        cursor(),
        WidgetStateMouseCursor.adaptiveClickable.resolve(const {}),
      );

      await tester.pumpWidget(
        _app([_bars(controller: controller), ..._barEntries(controller)]),
      );
      await _hover(tester, mouse, 'e0');
      expect(given(), isNull);
      expect(cursor(), SystemMouseCursors.basic);
    });

    testWidgets('text scale: at twice the text size a narrow entry that can '
        'be picked grows with no overflow', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _app([
            _bars(controller: controller, onPicked: (_) {}),
            SizedBox(
              width: 120,
              child: _entry(controller, _bar(0), label: 'Organic search'),
            ),
          ]),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_legend('Organic search')).height, greaterThan(48));
    });
  });

  group('the looks', () {
    for (final size in [WidgetSize.small, WidgetSize.medium]) {
      testWidgets('the hovered, selected, and faded looks keep the size of '
          'the ${size.name} entry', (tester) async {
        final controller = _controller();
        await tester.pumpWidget(
          _app([
            _bars(controller: controller),
            ..._barEntries(controller, size: size),
          ]),
        );
        final before = tester.getSize(_legend('e0'));
        controller
          ..highlighted = _bar(1)
          ..selected = _bar(0);
        await tester.pumpAndSettle();
        expect(_looksOf(tester, _threeEntries), const [
          _Look.selected,
          _Look.hovered,
          _Look.faded,
        ]);
        expect(tester.getSize(_legend('e0')), before);

        controller.highlighted = _bar(0);
        await tester.pumpAndSettle();
        expect(_looksOf(tester, _threeEntries), const [
          _Look.selected,
          _Look.faded,
          _Look.faded,
        ]);
      });
    }

    testWidgets('color-only meaning: under high contrast a selected entry has '
        'a border and says selected', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(controller: controller, onPicked: (_) {}),
          ..._barEntries(controller),
        ], isHighContrast: true),
      );
      await _tap(tester, 'e1');
      expect(
        _lookOf(tester, 'e1', theme: defaultThemeSet.highContrastLight),
        _Look.selected,
      );
      expect(_node(tester, 'e1').flagsCollection.isSelected, Tristate.isTrue);
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final isReduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion an entry fades '
          "${isReduced ? 'at once' : "on the theme's fast level"}", (
        tester,
      ) async {
        final controller = _controller();
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: _app([
              _bars(controller: controller),
              ..._barEntries(controller),
            ], theme: motionTheme(fast: const Duration(milliseconds: 100))),
          ),
        );
        double opacity() =>
            tester
                .widgetList<Opacity>(
                  find.descendant(
                    of: _legend('e0'),
                    matching: find.byType(Opacity),
                  ),
                )
                .firstOrNull
                ?.opacity ??
            1;
        controller.selected = _bar(1);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(opacity(), closeTo(isReduced ? 0.4 : 0.7, 0.01));
        await tester.pumpAndSettle();
        expect(opacity(), closeTo(0.4, 0.001));
      });
    }

    test('contrast in every theme: the pairs of the lit and faded looks that '
        'miss their floor are the ones listed', () {
      final misses = <String, String>{};
      for (final MapEntry(key: name, value: StratumThemeData(:color))
          in <String, StratumThemeData>{
            'light': defaultThemeSet.light,
            'dark': defaultThemeSet.dark!,
            'high contrast light': defaultThemeSet.highContrastLight!,
            'high contrast dark': defaultThemeSet.highContrastDark!,
          }.entries) {
        final page = color.background.defaults.normal;
        void measure(String pair, Color ink, Color ground, double floor) {
          final ratio = contrastRatio(Color.alphaBlend(ink, ground), ground);
          if (ratio < floor) misses['$name $pair'] = ratio.toStringAsFixed(2);
        }

        final label = color.text.defaults.primary;
        final value = color.text.defaults.secondary;
        for (final (part, ink) in [('label', label), ('value', value)]) {
          final faded = chartFadedColor(ink, isFaded: true);
          measure('faded $part', faded, page, 4.5);
        }
        for (final (look, fill) in [
          ('hovered', color.state.hover),
          ('selected', color.state.press),
        ]) {
          final ground = Color.alphaBlend(fill, page);
          measure('$look label', label, ground, 4.5);
          measure('$look value', value, ground, 4.5);
        }
        measure('selected border', color.border.muted.gray, page, 3);
      }
      expect(misses, _faintPairs);
    });
  });

  group('an entry with no chart for it', () {
    testWidgets('an entry whose place no chart holds stays as today', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app([
          _bars(controller: controller, onPicked: (_) {}),
          ..._barEntries(controller, count: 2),
          _entry(controller, _bar(9), label: 'lost'),
        ]),
      );
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'lost');
      expect(controller.highlighted, isNull);
      expect(_isButton(tester, 'lost'), isFalse);

      await _hover(tester, mouse, 'e0');
      expect(_lookOf(tester, 'e1'), _Look.faded);
      expect(_lookOf(tester, 'lost'), _Look.normal);

      await _rest(tester, mouse, Offset.zero);
      controller.highlighted = _bar(9);
      await tester.pumpAndSettle();
      expect(
        _looksOf(tester, ['e0', 'e1', 'lost']),
        everyElement(_Look.normal),
      );
    });

    testWidgets('a chart disposed before its legend throws nothing', (
      tester,
    ) async {
      final controller = _controller();
      Widget host({required bool hasChart}) => _app([
        if (hasChart)
          _bars(
            key: const Key('chart'),
            controller: controller,
            onPicked: (_) {},
          ),
        KeyedSubtree(
          key: const Key('entries'),
          child: Column(children: _barEntries(controller)),
        ),
      ]);
      await tester.pumpWidget(host(hasChart: true));
      final mouse = await _mouse(tester);
      await _hover(tester, mouse, 'e1');
      await tester.pumpWidget(host(hasChart: false));
      await tester.pumpAndSettle();
      expect(controller.highlighted, isNull);
      expect(_isButton(tester, 'e1'), isFalse);
      expect(_looksOf(tester, _threeEntries), everyElement(_Look.normal));

      await _rest(tester, mouse, Offset.zero);
      controller.selected = _bar(0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    test('a controller with no place, and a place with no controller, stop a '
        'debug build', () {
      expect(
        () => StratumChartLegend(label: 'a', controller: _controller()),
        throwsAssertionError,
      );
      expect(
        () => StratumChartLegend(label: 'a', place: _bar(0)),
        throwsAssertionError,
      );
    });
  });
}

/// The pairs under their floor, in the colors the design draws.
const _faintPairs = {
  'light faded label': '2.23',
  'light faded value': '1.61',
  'light hovered value': '3.91',
  'light selected value': '3.87',
  'light selected border': '2.60',
  'dark faded label': '3.80',
  'dark faded value': '2.17',
  'high contrast light faded label': '2.23',
  'high contrast light faded value': '1.99',
  'high contrast light selected border': '2.60',
  'high contrast dark faded label': '3.80',
  'high contrast dark faded value': '2.51',
};
