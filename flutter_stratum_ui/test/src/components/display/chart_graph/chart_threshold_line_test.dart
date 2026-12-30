import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_threshold_line.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';

final _from = DateTime(2026, 1, 1);
final _to = DateTime(2026, 1, 11);

const _name = r'Auto top-up at $250';

/// The space between the label's text and the edge of the plot.
const _labelInset = 4.0;

/// A label no plot of these tests can show whole.
final String _longName = 'Auto top-up at a very low balance ' * 6;

typedef _ChartBuilder = Widget Function(
  StratumChartThreshold threshold, {
  List<num> values,
  DateTime? today,
});

Widget _line(
  StratumChartThreshold threshold, {
  List<num> values = const [100, 1000],
  DateTime? today,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    series: [
      StratumLineSeries(
        points: [
          for (final (day, value) in values.indexed)
            StratumLinePoint(date: DateTime(2026, 1, 1 + day), value: value),
        ],
        color: ColorEnum.brand,
      ),
    ],
    from: _from,
    to: _to,
    today: today,
    threshold: threshold,
  ),
);

Widget _bar(
  StratumChartThreshold threshold, {
  List<num> values = const [100, 1000],
  DateTime? today,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: [for (final value in values) StratumBar(label: 'a', value: value)],
    from: _from,
    to: _to,
    today: today,
    threshold: threshold,
  ),
);

const _charts = <String, _ChartBuilder>{'line chart': _line, 'bar chart': _bar};

final _themes = <String, StratumThemeData>{
  'light': defaultThemeSet.light,
  'dark': defaultThemeSet.dark!,
  'high contrast light': defaultThemeSet.highContrastLight!,
  'high contrast dark': defaultThemeSet.highContrastDark!,
};

Finder _engine() => find.byWidgetPredicate(
  (widget) => widget is LineChart || widget is BarChart,
);

Rect _plot(WidgetTester tester) => tester.getRect(_engine());

/// The y on screen of [value] on the axis the engine draws.
double _yOf(WidgetTester tester, double value) {
  final data = switch (tester.widget(_engine())) {
    LineChart(:final data) => data as AxisChartData,
    BarChart(:final data) => data,
    _ => throw StateError('no engine'),
  };
  final plot = _plot(tester);
  return plot.top + (data.maxY - value) / (data.maxY - data.minY) * plot.height;
}

Finder _dashes() => find.descendant(
  of: find.byType(ChartThresholdLine),
  matching: find.byType(CustomPaint),
);

Finder _label() => find.descendant(
  of: find.byType(ChartThresholdLine),
  matching: find.byType(RichText),
);

/// One dash the line paints, on screen.
class _Dash {
  const new(this.start, this.end, this.paint);

  final Offset start;
  final Offset end;
  final Paint paint;
}

List<_Dash> _paintedDashes(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(_dashes());
  final canvas = TestRecordingCanvas();
  box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  final origin = box.localToGlobal(Offset.zero);
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawLine)
        _Dash(
          (call.invocation.positionalArguments[0] as Offset) + origin,
          (call.invocation.positionalArguments[1] as Offset) + origin,
          call.invocation.positionalArguments[2] as Paint,
        ),
  ];
}

void main() {
  for (final MapEntry(key: name, value: chart) in _charts.entries) {
    testWidgets('a dashed line runs across the plot of a $name at its value, '
        'over the plot and under the markers put on top', (tester) async {
      await tester.pumpWidget(
        themedHost(
          chart(
            const StratumChartThreshold(value: 250),
            today: DateTime(2026, 1, 6),
          ),
        ),
      );

      final plot = _plot(tester);
      final dashes = _paintedDashes(tester);
      expect(dashes.first.start.dx, closeTo(plot.left, 0.01));
      expect(dashes.last.end.dx, inInclusiveRange(plot.right - 4, plot.right));
      for (final (index, dash) in dashes.indexed) {
        expect(dash.start.dx, closeTo(plot.left + index * 8, 0.01));
        expect(dash.start.dy, closeTo(_yOf(tester, 250), 0.01));
        expect(dash.end.dy, dash.start.dy);
        expect(dash.paint.strokeWidth, fakeTheme.border.md);
        expect(dash.paint.strokeCap, StrokeCap.round);
      }
      expect(dashes.first.end.dx - dashes.first.start.dx, closeTo(4, 0.01));
      // A stack paints its children in tree order.
      final layers = [
        for (final widget in tester.widgetList(
          find.byWidgetPredicate(
            (widget) =>
                widget is LineChart ||
                widget is BarChart ||
                widget is ChartThresholdLine ||
                widget is ChartTodayMarker,
          ),
        ))
          widget.runtimeType,
      ];
      expect(layers.sublist(1), [ChartThresholdLine, ChartTodayMarker]);
    });
  }

  final text = fakeTheme.color.text;
  final border = fakeTheme.color.border.color;
  for (final (color, textColor, lineColor) in [
    (StratumChartThresholdColor.warning, text.color.warning, border.warning),
    (StratumChartThresholdColor.negative, text.color.negative, border.negative),
    (StratumChartThresholdColor.positive, text.color.positive, border.positive),
    (StratumChartThresholdColor.brand, text.color.brand, border.brand),
    (StratumChartThresholdColor.neutral, text.defaults.primary, border.gray),
  ]) {
    testWidgets('each color takes its token: ${color.name}', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _line(StratumChartThreshold(value: 250, label: _name, color: color)),
        ),
      );

      expect(tester.widget<RichText>(_label()).text.style!.color, textColor);
      expect(
        _paintedDashes(tester).first.paint.color,
        isSameColorAs(lineColor),
      );
    });
  }

  test('a threshold is a warning unless told otherwise', () {
    expect(
      const StratumChartThreshold(value: 1).color,
      StratumChartThresholdColor.warning,
    );
  });

  testWidgets('the label stands above the start of the line', (tester) async {
    await tester.pumpWidget(
      themedHost(_line(const StratumChartThreshold(value: 250, label: _name))),
    );

    final label = tester.getRect(_label());
    expect(label.left, _plot(tester).left + _labelInset);
    expect(label.bottom, closeTo(_yOf(tester, 250) - 3, 0.01));
  });

  testWidgets("the label stands below the line at the plot's top", (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(_line(const StratumChartThreshold(value: 1000, label: _name))),
    );

    expect(tester.getRect(_label()).top, closeTo(_yOf(tester, 1000) + 3, 0.01));
  });

  test('the label takes the side above as soon as it fits there', () {
    Rect at(double y) => chartThresholdLabelRect(
      plot: const Size(300, 200),
      y: y,
      label: const Size(80, 16),
      gap: 3,
    );

    expect(at(19), const Rect.fromLTWH(0, 0, 80, 16));
    expect(at(18), const Rect.fromLTWH(0, 21, 80, 16));
  });

  testWidgets('a long label stays on one line and ends in an ellipsis', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(_line(const StratumChartThreshold(value: 250, label: _name))),
    );
    final oneLine = tester.getSize(_label()).height;
    await tester.pumpWidget(
      themedHost(_line(StratumChartThreshold(value: 250, label: _longName))),
    );

    final label = tester.getRect(_label());
    expect(label.height, oneLine);
    expect(label.right, closeTo(_plot(tester).right - _labelInset, 0.01));
    final paragraph = tester.renderObject<RenderParagraph>(_label());
    expect(paragraph.overflow, TextOverflow.ellipsis);
    expect(paragraph.didExceedMaxLines, isTrue);
  });

  testWidgets('no label draws the line alone', (tester) async {
    await tester.pumpWidget(
      themedHost(_line(const StratumChartThreshold(value: 250))),
    );

    expect(_dashes(), findsOneWidget);
    expect(_label(), findsNothing);
  });

  test('an empty label asserts', () {
    expect(
      () => StratumChartThreshold(value: 1, label: ''.trim()),
      throwsAssertionError,
    );
  });

  testWidgets('right to left puts the label at the right and starts the '
      'dashes there', (tester) async {
    await tester.pumpWidget(
      themedHost(
        _line(const StratumChartThreshold(value: 250, label: _name)),
        textDirection: TextDirection.rtl,
      ),
    );

    final plot = _plot(tester);
    expect(tester.getRect(_label()).right, plot.right - _labelInset);
    expect(_paintedDashes(tester).first.start.dx, closeTo(plot.right, 0.01));
  });

  testWidgets('text scale: twice the text size shows no overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: _line(StratumChartThreshold(value: 250, label: _longName)),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getRect(_label()).right, lessThan(_plot(tester).right));
    expect(tester.getRect(_label()).bottom, lessThan(_yOf(tester, 250)));
  });

  group('a data change', () {
    Widget host(List<num> values, num value, {bool reduced = false}) =>
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: themedHost(
            _line(StratumChartThreshold(value: value), values: values),
            theme: motionTheme(normal: const Duration(milliseconds: 400)),
          ),
        );

    testWidgets('moves the line with the axis, on its value all the way, and '
        'a rebuild does not restart it', (tester) async {
      await tester.pumpWidget(host([0, 10], 5));
      final from = tester.widget<LineChart>(find.byType(LineChart)).data;
      await tester.pumpWidget(host([0, 80], 35));
      final to = tester.widget<LineChart>(find.byType(LineChart)).data;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final plot = _plot(tester);
      final maxY = (from.maxY + to.maxY) / 2;
      expect(
        _paintedDashes(tester).first.start.dy,
        closeTo(plot.top + (maxY - 20) / maxY * plot.height, 0.1),
      );

      await tester.pumpWidget(host([0, 80], 35));
      await tester.pump(const Duration(milliseconds: 201));
      expect(tester.hasRunningAnimations, isFalse);
      expect(
        _paintedDashes(tester).first.start.dy,
        closeTo(_yOf(tester, 35), 0.01),
      );
    });

    testWidgets('reduced motion: the line takes its new place at once', (
      tester,
    ) async {
      await tester.pumpWidget(host([0, 10], 5, reduced: true));
      await tester.pumpWidget(host([0, 80], 35, reduced: true));

      expect(
        _paintedDashes(tester).first.start.dy,
        closeTo(_yOf(tester, 35), 0.01),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  test('contrast in every theme: each label meets 4.5:1 and each line 3:1 '
      'against the page except the pairs listed', () {
    final misses = <String, String>{};
    for (final MapEntry(key: theme, :value) in _themes.entries) {
      final colors = value.color;
      final page = colors.background.defaults.normal;
      void check(String pair, Color color, double floor) {
        final ratio = contrastRatio(Color.alphaBlend(color, page), page);
        if (ratio < floor) misses['$theme $pair'] = ratio.toStringAsFixed(2);
      }

      check('warning label', colors.text.color.warning, 4.5);
      check('negative label', colors.text.color.negative, 4.5);
      check('positive label', colors.text.color.positive, 4.5);
      check('brand label', colors.text.color.brand, 4.5);
      check('neutral label', colors.text.defaults.primary, 4.5);
      check('warning line', colors.border.color.warning, 3);
      check('negative line', colors.border.color.negative, 3);
      check('positive line', colors.border.color.positive, 3);
      check('brand line', colors.border.color.brand, 3);
      check('neutral line', colors.border.color.gray, 3);
    }

    expect(misses, const <String, String>{});
  });
}
