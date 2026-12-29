import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_threshold_line.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_mark_probe.dart';
import 'chart_painted_text.dart' show contrastRatio;

/// Ten days, each a tenth of the plot across.
const _dayCount = 10;

DateTime _day(int index) => DateTime(2026, 1, 1 + index);

StratumLineSeries _series(
  Map<int, num> values, [
  ColorEnum color = ColorEnum.brand,
]) => StratumLineSeries(
  points: [
    for (final MapEntry(key: day, :value) in values.entries)
      StratumLinePoint(date: _day(day), value: value),
  ],
  color: color,
);

Widget _line(
  List<StratumLineSeries> series, {
  required StratumChartController controller,
  StratumLineCurve curve = StratumLineCurve.linear,
  StratumChartThreshold? threshold,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    series: series,
    from: _day(0),
    to: _day(_dayCount - 1),
    curve: curve,
    threshold: threshold,
    controller: controller,
    // The card runs a fade of its own.
    tooltip: null,
  ),
);

Widget _bars(
  List<StratumBar> bars, {
  required StratumChartController controller,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: bars,
    from: _day(0),
    to: _day(_dayCount - 1),
    controller: controller,
  ),
);

StratumChartController _reading(StratumChartPlace place) {
  final controller = StratumChartController()..highlighted = place;
  addTearDown(controller.dispose);
  return controller;
}

StratumChartController _readingDay(int day) =>
    _reading(StratumChartPlace.date(_day(day)));

LineChartData _data(WidgetTester tester) =>
    tester.widget<LineChart>(find.byType(LineChart)).data;

/// Where [value] stands on the range the engine draws from [data], or halfway
/// on its move from [before].
double _yOf(
  WidgetTester tester,
  double value,
  LineChartData data, {
  LineChartData? before,
}) {
  final plot = chartPlotRect(tester);
  final maxY = (data.maxY + (before ?? data).maxY) / 2;
  final minY = (data.minY + (before ?? data).minY) / 2;
  return plot.top + (maxY - value) / (maxY - minY) * plot.height;
}

/// The widgets of [types] on screen, in paint order.
List<Type> _layers(WidgetTester tester, Set<Type> types) => [
  for (final widget in tester.widgetList(
    find.byWidgetPredicate((widget) => types.contains(widget.runtimeType)),
  ))
    widget.runtimeType,
];

final _themes = <String, StratumThemeData>{
  'light': defaultThemeSet.light,
  'dark': defaultThemeSet.dark!,
  'high contrast light': defaultThemeSet.highContrastLight!,
  'high contrast dark': defaultThemeSet.highContrastDark!,
};

/// The marks under 3:1 on the page, in the colors the design draws. The dot, in
/// the color of its line, and the value handed to the app carry the reading.
const _faintMarks = {
  'light band': '1.09',
  'light selected band': '1.14',
  'light line': '2.60',
  'dark band': '1.10',
  'dark selected band': '1.17',
  'high contrast light band': '1.09',
  'high contrast light selected band': '1.14',
  'high contrast light line': '2.60',
  'high contrast dark band': '1.10',
  'high contrast dark selected band': '1.17',
};

/// The faintest of the faded bars on the page; every hue is under 3:1 there.
/// The selected bar has its band and full color, and a faded one shows its
/// value in the card once it is read.
const _faintestFadedBar = {
  'light': '1.52',
  'dark': '1.94',
  'high contrast light': '1.52',
  'high contrast dark': '1.94',
};

void main() {
  testWidgets('a read date shows a dashed line and a dot for each series with '
      'a value', (tester) async {
    await tester.pumpWidget(
      themedHost(
        _line(
          [
            _series({0: 2, 4: 8, 9: 3}, ColorEnum.blue),
            _series({0: 1, 9: 6}, ColorEnum.orange),
            _series({}, ColorEnum.pink),
            _series({4: 5}, ColorEnum.green),
          ],
          controller: _readingDay(4),
          threshold: const StratumChartThreshold(value: 7),
        ),
      ),
    );

    final plot = chartPlotRect(tester);
    final x = plot.left + plot.width * 4 / _dayCount;
    final marks = paintedPointMarks(tester);
    for (final (index, dash) in marks.dashes.indexed) {
      expect(
        dash.start,
        offsetMoreOrLessEquals(Offset(x, plot.top + index * 8), epsilon: 0.01),
      );
      expect(dash.end.dx, closeTo(x, 0.01));
      expect(dash.paint.strokeWidth, fakeTheme.border.md);
      expect(
        dash.paint.color,
        isSameColorAs(fakeTheme.color.border.muted.gray),
      );
    }
    expect(marks.dashes.first.end.dy, closeTo(plot.top + 4, 0.01));
    expect(
      marks.dashes.last.end.dy,
      inInclusiveRange(plot.bottom - 4, plot.bottom + 0.01),
    );

    final data = _data(tester);
    final expected = [(8.0, ColorEnum.blue), (5.0, ColorEnum.green)];
    expect(marks.dots, hasLength(expected.length));
    for (final (index, (value, color)) in expected.indexed) {
      final dot = marks.dots[index];
      final ring = marks.rings[index];
      expect(
        dot.center,
        offsetMoreOrLessEquals(
          Offset(x, _yOf(tester, value, data)),
          epsilon: 0.01,
        ),
      );
      expect(dot.radius, 5);
      expect(dot.color, isSameColorAs(fakeTheme.color.icon.color[color]!));
      expect(ring.center, dot.center);
      expect(ring.radius, 5 + fakeTheme.border.lg);
      expect(
        ring.color,
        isSameColorAs(fakeTheme.color.background.defaults.normal),
      );
    }
    expect(_layers(tester, {LineChart, ChartThresholdLine, ChartPointMarks}), [
      LineChart,
      ChartThresholdLine,
      ChartPointMarks,
    ]);
  });

  testWidgets('on a line in steps a dot stands on the value each series '
      'holds', (tester) async {
    await tester.pumpWidget(
      themedHost(
        _line(
          [
            _series({0: 2, 6: 8}),
            _series({4: 5}),
          ],
          curve: StratumLineCurve.step,
          controller: _readingDay(4),
        ),
      ),
    );

    final data = _data(tester);
    expect(
      [for (final dot in paintedPointMarks(tester).dots) dot.center.dy],
      [
        closeTo(_yOf(tester, 2, data), 0.01),
        closeTo(_yOf(tester, 5, data), 0.01),
      ],
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets("a bar's band is 4 px wider on each side and stands behind the "
        'bar, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _bars(const [
            StratumBar(label: 'a', value: 4),
            StratumBar(label: 'b', value: 7, downValue: 3),
            StratumBar(label: 'c', value: 5),
            StratumBar(label: 'd', value: 5),
          ], controller: _reading(const StratumChartPlace.bar(1))),
          textDirection: direction,
        ),
      );

      final plot = chartPlotRect(tester);
      final rod = tester
          .widget<BarChart>(find.byType(BarChart))
          .data
          .barGroups[1]
          .barRods
          .first
          .width;
      final along = direction == TextDirection.ltr ? 1.5 / 4 : 2.5 / 4;
      final band = paintedBand(tester)!;
      expect(
        band.box,
        rectMoreOrLessEquals(
          Rect.fromLTRB(
            plot.left + plot.width * along - rod / 2 - 4,
            plot.top,
            plot.left + plot.width * along + rod / 2 + 4,
            plot.bottom,
          ),
          epsilon: 0.01,
        ),
      );
      final corner = Radius.circular(
        StratumTheme.of(tester.element(find.byType(ChartHoverBand))).radius.xs,
      );
      expect(band.shape.tlRadius, corner);
      expect(band.shape.trRadius, corner);
      expect(band.shape.blRadius, Radius.zero);
      expect(band.shape.brRadius, Radius.zero);
      expect(band.color, isSameColorAs(fakeTheme.color.state.hover));
      expect(_layers(tester, {ChartHoverBand, BarChart}), [
        ChartHoverBand,
        BarChart,
      ]);
    });
  }

  testWidgets('a selected date shows a solid line and a ring in the color of '
      'the line around each dot', (tester) async {
    final controller = StratumChartController(
      selected: StratumChartPlace.date(_day(4)),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      themedHost(
        _line([
          _series({0: 2, 4: 8}, ColorEnum.blue),
          _series({4: 5}, ColorEnum.green),
        ], controller: controller),
      ),
    );

    final plot = chartPlotRect(tester);
    final marks = paintedPointMarks(tester);
    expect(marks.dashes, isEmpty);
    final line = marks.solids.single;
    final x = plot.left + plot.width * 4 / _dayCount;
    expect(line.start, offsetMoreOrLessEquals(Offset(x, plot.top)));
    expect(line.end, offsetMoreOrLessEquals(Offset(x, plot.bottom)));
    expect(line.paint.strokeWidth, fakeTheme.border.md);
    expect(line.paint.color, isSameColorAs(fakeTheme.color.border.muted.gray));

    for (final (index, color) in [ColorEnum.blue, ColorEnum.green].indexed) {
      final halo = marks.halos[index];
      final shown = fakeTheme.color.icon.color[color]!;
      expect(halo.radius, 9);
      expect(halo.color, isSameColorAs(shown));
      expect(halo.center, marks.dots[index].center);
      expect(marks.rings[index].radius, 5 + fakeTheme.border.lg);
      expect(marks.dots[index].color, isSameColorAs(shown));
    }
  });

  testWidgets(
    'a selected bar keeps a stronger band while another one is read',
    (tester) async {
      final controller = _reading(const StratumChartPlace.bar(0))
        ..selected = const StratumChartPlace.bar(1);
      await tester.pumpWidget(
        themedHost(
          _bars(const [
            StratumBar(label: 'a', value: 4),
            StratumBar(label: 'b', value: 7),
          ], controller: controller),
        ),
      );
      final plot = chartPlotRect(tester);
      final [read, selected] = paintedBands(tester);
      expect(read.box.center.dx, lessThan(plot.center.dx));
      expect(read.color, isSameColorAs(fakeTheme.color.state.hover));
      expect(selected.box.center.dx, greaterThan(plot.center.dx));
      expect(selected.color, isSameColorAs(fakeTheme.color.state.press));

      controller.highlighted = const StratumChartPlace.bar(1);
      await tester.pump();
      expect(
        paintedBands(tester).single.color,
        isSameColorAs(fakeTheme.color.state.press),
      );
    },
  );

  testWidgets('the marks jump from item to item and move with new data', (
    tester,
  ) async {
    final theme = motionTheme(normal: const Duration(milliseconds: 400));
    final controller = _readingDay(2);
    Widget host(Map<int, num> values) => themedHost(
      _line([_series(values)], controller: controller),
      theme: theme,
    );
    double dotY() => paintedPointMarks(tester).dots.single.center.dy;

    await tester.pumpWidget(host({0: 1, 2: 4, 5: 9}));
    final from = _data(tester);
    expect(dotY(), closeTo(_yOf(tester, 4, from), 0.01));

    controller.highlighted = StratumChartPlace.date(_day(5));
    await tester.pump();
    expect(dotY(), closeTo(_yOf(tester, 9, from), 0.01));
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(host({0: 1, 2: 4, 5: 60}));
    final to = _data(tester);
    await tester.pump();
    expect(dotY(), closeTo(_yOf(tester, 9, from), 0.01));
    await tester.pump(const Duration(milliseconds: 200));
    expect(dotY(), closeTo(_yOf(tester, (9 + 60) / 2, to, before: from), 0.1));
    await tester.pump(const Duration(milliseconds: 201));
    expect(dotY(), closeTo(_yOf(tester, 60, to), 0.01));
  });

  testWidgets('reduced motion: the marks take the place of new data at once', (
    tester,
  ) async {
    final controller = _readingDay(5);
    Widget host(Map<int, num> values) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: themedHost(
        _line([_series(values)], controller: controller),
        theme: motionTheme(normal: const Duration(milliseconds: 400)),
      ),
    );
    await tester.pumpWidget(host({0: 1, 5: 9}));
    await tester.pumpWidget(host({0: 1, 5: 60}));

    expect(
      paintedPointMarks(tester).dots.single.center.dy,
      closeTo(_yOf(tester, 60, _data(tester)), 0.01),
    );
  });

  testWidgets('new data with more lines and points keeps each dot on its '
      'line', (tester) async {
    final controller = _readingDay(4);
    Widget host(List<StratumLineSeries> series) =>
        themedHost(_line(series, controller: controller));
    await tester.pumpWidget(
      host([
        _series({4: 5}),
      ]),
    );
    await tester.pumpWidget(
      host([
        _series({0: 2, 4: 6, 7: 3}),
        _series({4: 9}),
      ]),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(paintedPointMarks(tester).dots, hasLength(2));
    await tester.pumpAndSettle();

    final data = _data(tester);
    expect(
      [for (final dot in paintedPointMarks(tester).dots) dot.center.dy],
      [
        closeTo(_yOf(tester, 6, data), 0.01),
        closeTo(_yOf(tester, 9, data), 0.01),
      ],
    );
  });

  test('contrast in every theme: the bands and the line on the page meet 3:1 '
      'except the pairs listed', () {
    final misses = <String, String>{};
    for (final MapEntry(key: name, value: StratumThemeData(:color))
        in _themes.entries) {
      final page = color.background.defaults.normal;
      for (final (part, mark) in [
        ('band', color.state.hover),
        ('selected band', color.state.press),
        ('line', color.border.muted.gray),
      ]) {
        final ratio = contrastRatio(Color.alphaBlend(mark, page), page);
        if (ratio < 3) misses['$name $part'] = ratio.toStringAsFixed(2);
      }
    }

    expect(misses, _faintMarks);
  });

  test('contrast in every theme: a faded bar on the page is no fainter than '
      'listed', () {
    final faintest = <String, String>{};
    for (final MapEntry(key: name, value: StratumThemeData(:color))
        in _themes.entries) {
      final page = color.background.defaults.normal;
      final ratios = [
        for (final hue in ColorEnum.values)
          contrastRatio(
            Color.alphaBlend(
              chartFadedColor(color.icon.color[hue]!, isFaded: true),
              page,
            ),
            page,
          ),
      ];
      faintest[name] = ratios.reduce(math.min).toStringAsFixed(2);
    }

    expect(faintest, _faintestFadedBar);
  });
}
