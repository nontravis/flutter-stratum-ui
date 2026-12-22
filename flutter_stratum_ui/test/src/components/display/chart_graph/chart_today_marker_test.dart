import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_drawn_rods.dart';
import 'chart_painted_text.dart';

final _from = DateTime(2026, 1, 1);
final _to = DateTime(2026, 1, 11);

/// Reaches the middle of the period, a Tuesday.
final _middle = DateTime(2026, 1, 6);

/// Reaches the start of the third day of the period.
final _early = DateTime(2026, 1, 3);

/// Reaches the start of the ninth day of the period.
final _late = DateTime(2026, 1, 9);

typedef _ChartBuilder = Widget Function({
  DateTime? today,
  String? todayLabel,
  DateTime? from,
  DateTime? to,
  bool positive,
  bool compact,
  bool loading,
  String? semanticsLabel,
  bool bottomDates,
});

Widget _line({
  DateTime? today,
  String? todayLabel,
  DateTime? from,
  DateTime? to,
  bool positive = false,
  bool compact = false,
  bool loading = false,
  String? semanticsLabel,
  bool bottomDates = true,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    series: [
      StratumLineSeries(
        points: [
          StratumLinePoint(
            date: from ?? DateTime(2026, 1, 3),
            value: positive ? 4 : -4,
          ),
          StratumLinePoint(date: from ?? DateTime(2026, 1, 8), value: 10),
        ],
        color: ColorEnum.brand,
      ),
    ],
    from: from ?? _from,
    to: to ?? _to,
    today: today,
    todayLabel: todayLabel,
    layout: compact ? StratumChartLayout.compact : StratumChartLayout.full,
    loading: loading,
    semanticsLabel: semanticsLabel,
    showBottomDates: bottomDates,
  ),
);

Widget _bar({
  DateTime? today,
  String? todayLabel,
  DateTime? from,
  DateTime? to,
  bool positive = false,
  bool compact = false,
  bool loading = false,
  String? semanticsLabel,
  bool bottomDates = true,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: [
      StratumBar(label: 'One', value: positive ? 4 : -4),
      const StratumBar(label: 'Two', value: 10),
    ],
    from: from ?? _from,
    to: to ?? _to,
    today: today,
    todayLabel: todayLabel,
    layout: compact ? StratumChartLayout.compact : StratumChartLayout.full,
    loading: loading,
    semanticsLabel: semanticsLabel,
    showBottomDates: bottomDates,
  ),
);

/// Matches the draw of the solid line from [from] to [to].
bool Function(Symbol, List<dynamic>) _drawsLine(Offset from, Offset to) =>
    (method, arguments) =>
        method == #drawLine &&
        ((arguments[0] as Offset) - from).distance < 0.5 &&
        ((arguments[1] as Offset) - to).distance < 0.5;

/// [child] at [scale] times the text size.
Widget _scaled(double scale, Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child,
  ),
);

const _charts = <String, _ChartBuilder>{'line chart': _line, 'bar chart': _bar};

Widget _host(
  Widget chart, {
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Directionality(textDirection: textDirection, child: chart),
  ),
  textDirection: textDirection,
);

/// The rect of the plot the engine draws.
Rect _plotRect(WidgetTester tester, String name) {
  final plot = name == 'line chart' ? LineChart : BarChart;
  return tester.getRect(find.byType(plot));
}

/// The themes whose today line sits under 3:1 on the page.
// WORKAROUND: the `border.muted.gray` token reads 2.60:1 on the light page in
// both light themes; remove when the theme raises its light value to 3:1.
const _pageFailures = <String>{'light', 'high contrast light'};

void main() {
  test('contrast in every theme: the today line meets 3:1 against the page '
      'except the themes listed', () {
    final themes = <String, StratumThemeData>{
      'light': defaultThemeSet.light,
      'dark': defaultThemeSet.dark!,
      'high contrast light': defaultThemeSet.highContrastLight!,
      'high contrast dark': defaultThemeSet.highContrastDark!,
    };
    final ratios = {
      for (final MapEntry(:key, :value) in themes.entries)
        key: contrastRatio(
          Color.alphaBlend(
            value.color.border.muted.gray,
            value.color.background.defaults.normal,
          ),
          value.color.background.defaults.normal,
        ),
    };

    expect([
      for (final MapEntry(:key, :value) in ratios.entries)
        if (value < 3 && !_pageFailures.contains(key)) '$key $value',
    ], isEmpty);
  });

  testWidgets('contrast in every theme: the today label holds the text floor', (
    tester,
  ) async {
    final themes = [
      defaultThemeSet.light,
      defaultThemeSet.dark!,
      defaultThemeSet.highContrastLight!,
      defaultThemeSet.highContrastDark!,
    ];
    for (final theme in themes) {
      final page = theme.color.background.defaults.normal;
      for (final chart in _charts.values) {
        await tester.pumpWidget(
          themedHost(
            ColoredBox(
              color: page,
              child: chart(today: _middle),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final label = find.byType(ChartTodayNode);

        expect(paintedTextRatios(page, within: label), isNotEmpty);
        expectListedTextGapRatios(theme);
        expect(
          lowContrastText(page, within: label, except: listedTextGaps(theme)),
          isEmpty,
        );
      }
    }
  });

  for (final MapEntry(key: name, value: chart) in _charts.entries) {
    group('the $name today marker', () {
      /// The share of the plot [day] days after the start of the period
      /// reaches: a line chart counts whole days, a bar chart counts from the
      /// first day to the last.
      double share(int day) => day / (name == 'line chart' ? 11 : 10);

      Future<(Rect, Rect, Rect)> pump(
        WidgetTester tester,
        Widget widget, {
        Locale locale = const Locale('en'),
        TextDirection textDirection = TextDirection.ltr,
        double textScale = 1,
      }) async {
        await tester.pumpWidget(
          _host(
            _scaled(textScale, widget),
            locale: locale,
            textDirection: textDirection,
          ),
        );
        await tester.pumpAndSettle();
        return (
          _plotRect(tester, name),
          tester.getRect(find.byType(ChartTodayLine)),
          tester.getRect(find.byType(ChartTodayNode)),
        );
      }

      /// The label and the day the card reads.
      (Rect, Rect) texts(
        WidgetTester tester, [
        String label = 'Today',
        String day = 'Tue 6',
      ]) => (tester.getRect(find.text(label)), tester.getRect(find.text(day)));

      /// Expects the card to stack its day under its label, ends aligned.
      void expectStacked(
        WidgetTester tester, {
        String day = 'Tue 6',
        TextDirection textDirection = TextDirection.ltr,
      }) {
        final (label, date) = texts(tester, 'Today', day);
        expect(date.top, lessThanOrEqualTo(label.bottom));
        expect(date.top, greaterThan(label.top + label.height / 2));
        if (textDirection == TextDirection.ltr) {
          expect(date.right, closeTo(label.right, 0.5));
        } else {
          expect(date.left, closeTo(label.left, 0.5));
        }
      }

      testWidgets('today card follows the arrowhead in one row on the line', (
        tester,
      ) async {
        final (plot, line, node) = await pump(tester, chart(today: _middle));
        final (label, date) = texts(tester);
        final reach = line.width;
        final y = line.center.dy - plot.top;

        expect(line.left, closeTo(plot.left, 1));
        expect(reach, closeTo(plot.width * share(5), 1));
        expect(line.center.dy, closeTo(plot.center.dy, 1));
        expect(node.left, closeTo(line.right + 10, 0.5));
        expect(node.center.dy, closeTo(line.center.dy, 0.5));
        expect(date.left, closeTo(label.right + 4, 0.5));
        expect(label.top - node.top, closeTo(4, 0.5));
        expect(
          tester.renderObject(find.byType(ChartTodayMarker)),
          paints
            ..path(
              includes: [Offset(reach + 0.5, y), Offset(reach + 1, y + 2)],
              excludes: [Offset(reach + 5, y + 2.5), Offset(reach - 1, y)],
            )
            ..something(
              _drawsLine(Offset(reach + 6, y), Offset(reach + 10, y)),
            ),
        );
      });

      testWidgets('today card with no room to the end edge sits below the line '
          'on a joint', (tester) async {
        final (plot, line, node) = await pump(tester, chart(today: _late));
        final reach = line.width;
        final y = line.center.dy - plot.top;

        expect(node.top, closeTo(line.center.dy + 12, 0.5));
        expect(node.right, closeTo(math.min(plot.right, line.right + 8), 0.5));
        expect(node.bottom, lessThanOrEqualTo(plot.bottom + 0.5));
        expectStacked(tester, day: 'Fri 9');
        expect(
          tester.renderObject(find.byType(ChartTodayMarker)),
          paints
            ..something(_drawsLine(Offset(reach, y), Offset(reach, y + 12))),
        );
        expect(
          tester.renderObject(find.byType(ChartTodayMarker)),
          isNot(paints..path()),
        );
      });

      testWidgets('today card with no room below sits above the line', (
        tester,
      ) async {
        final (plot, line, node) = await pump(
          tester,
          chart(today: _late, positive: true),
        );
        final reach = line.width;
        final y = line.center.dy - plot.top;

        expect(line.center.dy, closeTo(plot.bottom, 1));
        expect(node.bottom, closeTo(line.center.dy - 12, 0.5));
        expect(node.right, closeTo(math.min(plot.right, line.right + 8), 0.5));
        expect(
          tester.renderObject(find.byType(ChartTodayMarker)),
          paints
            ..something(_drawsLine(Offset(reach, y - 12), Offset(reach, y))),
        );
      });

      testWidgets('today card on the bottom zero row is centered on the line', (
        tester,
      ) async {
        final (plot, line, node) = await pump(
          tester,
          chart(today: _middle, positive: true),
        );

        expect(line.center.dy, closeTo(plot.bottom, 1));
        expect(node.left, closeTo(line.right + 10, 0.5));
        expect(node.center.dy, closeTo(line.center.dy, 0.5));
        expect(
          node.bottom,
          lessThanOrEqualTo(
            tester.getRect(find.byType(ChartDateRow).last).top + 0.5,
          ),
        );
      });

      testWidgets(
        'text scale: a taller today card on the bottom zero row moves '
        'up clear of the date row',
        (tester) async {
          final (plot, line, node) = await pump(
            tester,
            chart(today: _early, positive: true),
            textScale: 2,
          );
          final dates = tester.getRect(find.byType(ChartDateRow).last);

          expect(node.left, closeTo(line.right + 10, 0.5));
          expect(node.height / 2, greaterThan(dates.top - plot.bottom));
          expect(node.bottom, closeTo(dates.top, 0.5));
        },
      );

      testWidgets('today card of a compact chart stops at the date row', (
        tester,
      ) async {
        final (plot, _, node) = await pump(
          tester,
          chart(today: _middle, positive: true, compact: true),
        );
        final dates = tester.getRect(find.byType(ChartDateRow).last);

        expect(dates.top - plot.bottom, closeTo(8, 0.5));
        expect(node.bottom, closeTo(dates.top, 0.5));
      });

      testWidgets(
        'today card with no bottom date row stops at the frame edge',
        (tester) async {
          final (plot, line, node) = await pump(
            tester,
            chart(today: _middle, positive: true, bottomDates: false),
          );
          final y = line.center.dy - plot.top;

          expect(
            node.bottom,
            closeTo(tester.getRect(find.byType(ChartFrame)).bottom, 0.5),
          );
          // Runs on behind the card, so its rounded corner leaves no gap.
          expect(
            tester.renderObject(find.byType(ChartTodayMarker)),
            paints..something(
              _drawsLine(Offset(line.width + 6, y), Offset(line.width + 18, y)),
            ),
          );
        },
      );

      testWidgets('text scale: a today card taller than the plot keeps its top '
          'inside the frame', (tester) async {
        // All-positive data gives the 150 px compact frame.
        final (plot, _, node) = await pump(
          tester,
          chart(
            today: _middle,
            todayLabel: 'Reported up to here ' * 12,
            positive: true,
            compact: true,
          ),
          textScale: 2,
        );
        final frame = tester.getRect(find.byType(ChartFrame));

        expect(frame.height, 150);
        expect(node.height, greaterThan(plot.height));
        expect(node.top, greaterThanOrEqualTo(frame.top - 0.5));
      });

      testWidgets('today card wider than the plot starts at its start edge', (
        tester,
      ) async {
        final label = 'Reported up to here ' * 5;
        for (final direction in TextDirection.values) {
          final (plot, _, node) = await pump(
            tester,
            chart(today: _middle, todayLabel: label),
            textDirection: direction,
          );

          expect(node.left, closeTo(plot.left, 0.5));
          expect(node.right, closeTo(plot.right, 0.5));
        }
      });

      testWidgets('text scale: a today card that no longer fits moves off the '
          'line', (tester) async {
        final (_, line, row) = await pump(tester, chart(today: _middle));
        expect(row.center.dy, closeTo(line.center.dy, 0.5));

        final (plot, scaledLine, node) = await pump(
          tester,
          chart(today: _middle),
          textScale: 2,
        );

        expect(node.top, closeTo(scaledLine.center.dy + 12, 0.5));
        expect(node.right, lessThanOrEqualTo(plot.right + 0.5));
        expect(tester.takeException(), isNull);
      });

      testWidgets('a today card with a long label moves off the line', (
        tester,
      ) async {
        final (_, line, node) = await pump(
          tester,
          chart(today: _middle, todayLabel: 'Reported up to this day'),
        );

        expect(node.top, closeTo(line.center.dy + 12, 0.5));
      });

      testWidgets('text scale: a short compact chart keeps the today card '
          'inside the plot', (tester) async {
        for (final positive in [false, true]) {
          for (final today in [_middle, _late]) {
            final (plot, _, node) = await pump(
              tester,
              chart(today: today, positive: positive, compact: true),
              textScale: 2,
            );

            expect(tester.takeException(), isNull);
            expect(node.left, greaterThanOrEqualTo(plot.left - 0.5));
            expect(node.right, lessThanOrEqualTo(plot.right + 0.5));
            expect(node.bottom, lessThanOrEqualTo(plot.bottom + 0.5));
          }
        }
      });

      testWidgets('today label prop replaces the today word', (tester) async {
        await pump(tester, chart(today: _middle, todayLabel: 'Now'));

        expect(find.text('Now'), findsOneWidget);
        expect(find.text('Today'), findsNothing);
      });

      /// What a screen reader reads for the whole chart.
      Future<String> summary(
        WidgetTester tester,
        Widget widget, {
        Locale locale = const Locale('en'),
      }) async {
        await tester.pumpWidget(_host(widget, locale: locale));
        await tester.pump(const Duration(seconds: 1));
        return tester.getSemantics(find.byType(ChartReading)).label;
      }

      testWidgets('screen reader: the summary names today after the period', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        for (final (locale, label, words) in [
          (const Locale('en'), null, 'Today Tue 6'),
          (const Locale('en'), 'Now', 'Now Tue 6'),
          (const Locale('th'), null, 'วันนี้ อังคารที่ 6'),
        ]) {
          final without = await summary(tester, chart(), locale: locale);
          final latest = locale.languageCode == 'th' ? 'ล่าสุด' : 'Latest';
          final read = await summary(
            tester,
            chart(today: _middle, todayLabel: label),
            locale: locale,
          );

          expect(without, contains(', $latest'));
          expect(read, without.replaceFirst(', $latest', ', $words, $latest'));
        }
        handle.dispose();
      });

      testWidgets('screen reader: the summary names no today the chart does '
          'not draw', (tester) async {
        final handle = tester.ensureSemantics();
        final plain = await summary(tester, chart());

        for (final today in [DateTime(2025, 12, 31), DateTime(2026, 1, 12)]) {
          expect(await summary(tester, chart(today: today)), plain);
        }
        expect(
          await summary(tester, chart(today: _middle, loading: true)),
          await summary(tester, chart(loading: true)),
        );
        expect(
          await summary(tester, chart(today: _middle, semanticsLabel: 'Sales')),
          'Sales',
        );
        handle.dispose();
      });

      testWidgets('today label reads Thai under a Thai locale', (tester) async {
        await pump(tester, chart(today: _middle), locale: const Locale('th'));

        expect(find.text('วันนี้'), findsOneWidget);
        expect(find.text('อังคารที่ 6'), findsOneWidget);
      });

      testWidgets('today outside the period draws nothing', (tester) async {
        for (final today in [
          null,
          DateTime(2025, 12, 31),
          DateTime(2026, 1, 12),
        ]) {
          await tester.pumpWidget(_host(chart(today: today)));
          await tester.pumpAndSettle();

          expect(find.byType(ChartTodayLine), findsNothing);
          expect(find.byType(ChartTodayNode), findsNothing);
          expect(find.text('Today'), findsNothing);
        }
      });

      testWidgets('today with a time of day on the last day still shows', (
        tester,
      ) async {
        final (plot, line, _) = await pump(
          tester,
          chart(today: DateTime(2026, 1, 11, 15, 30)),
        );

        expect(line.width, closeTo(plot.width * share(10), 1));
      });

      testWidgets('today marker mirrors in right-to-left', (tester) async {
        final (plot, line, node) = await pump(
          tester,
          chart(today: _early),
          textDirection: TextDirection.rtl,
        );
        final (label, date) = texts(tester, 'Today', 'Sat 3');
        final end = plot.width - line.width;
        final y = line.center.dy - plot.top;

        expect(line.right, closeTo(plot.right, 1));
        expect(line.width, closeTo(plot.width * share(2), 1));
        expect(node.right, closeTo(line.left - 10, 0.5));
        expect(date.right, closeTo(label.left - 4, 0.5));
        expect(
          tester.renderObject(find.byType(ChartTodayMarker)),
          paints
            ..path(
              includes: [Offset(end - 0.5, y), Offset(end - 1, y + 2)],
              excludes: [Offset(end - 5, y + 2.5), Offset(end + 1, y)],
            )
            ..something(_drawsLine(Offset(end - 6, y), Offset(end - 10, y))),
        );
      });

      testWidgets('a today card below the line mirrors in right-to-left', (
        tester,
      ) async {
        final (plot, line, node) = await pump(
          tester,
          chart(today: _late),
          textDirection: TextDirection.rtl,
        );

        expect(node.top, closeTo(line.center.dy + 12, 0.5));
        expect(node.left, closeTo(math.max(plot.left, line.left - 8), 0.5));
        expectStacked(tester, day: 'Fri 9', textDirection: TextDirection.rtl);
        final end = plot.width - line.width;
        final y = line.center.dy - plot.top;
        expect(
          tester.renderObject(find.byType(ChartTodayMarker)),
          paints..something(_drawsLine(Offset(end, y), Offset(end, y + 12))),
        );
      });

      testWidgets('node stays inside the plot while the line keeps its place', (
        tester,
      ) async {
        for (final direction in TextDirection.values) {
          for (final (today, share) in [(_from, share(0)), (_to, share(10))]) {
            final (plot, line, node) = await pump(
              tester,
              chart(today: today),
              textDirection: direction,
            );

            expect(line.width, closeTo(plot.width * share, 1));
            expect(node.left, greaterThanOrEqualTo(plot.left - 0.5));
            expect(node.right, lessThanOrEqualTo(plot.right + 0.5));
          }
        }
      });

      testWidgets('node of a one-day period stays inside the plot', (
        tester,
      ) async {
        final (plot, line, node) = await pump(
          tester,
          chart(today: _middle, from: _middle, to: _middle),
        );

        expect(
          line.width,
          closeTo(name == 'line chart' ? 0 : plot.width / 2, 1),
        );
        expect(node.left, greaterThanOrEqualTo(plot.left - 0.5));
        expect(node.right, lessThanOrEqualTo(plot.right + 0.5));
      });
    });
  }

  final emptyCharts =
      <String, Widget Function(DateTime? today, {String? semanticsLabel})>{
        'line chart': (today, {semanticsLabel}) => StratumLineChart(
          series: const [],
          from: _from,
          to: _to,
          today: today,
          semanticsLabel: semanticsLabel,
        ),
        'bar chart': (today, {semanticsLabel}) => StratumBarChart(
          bars: const [],
          from: _from,
          to: _to,
          today: today,
          semanticsLabel: semanticsLabel,
        ),
      };

  for (final MapEntry(key: name, value: chart) in emptyCharts.entries) {
    testWidgets('screen reader: an empty $name names the today it marks', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final (locale, words) in [
        (const Locale('en'), 'Today Tue 6'),
        (const Locale('th'), 'วันนี้ อังคารที่ 6'),
      ]) {
        Future<String> summary(DateTime? today) async {
          await tester.pumpWidget(
            _host(SizedBox(width: 400, child: chart(today)), locale: locale),
          );
          await tester.pumpAndSettle();
          return tester.getSemantics(find.byType(ChartReading)).label;
        }

        final plain = await summary(null);
        expect(await summary(DateTime(2026, 2, 1)), plain);
        final read = await summary(_middle);

        expect(find.byType(ChartTodayNode), findsOneWidget);
        expect(read, '$plain, $words');
      }
      handle.dispose();
    });
  }

  testWidgets('today joint reaches the card under a rounded corner at the '
      'end', (tester) async {
    await tester.pumpWidget(_host(_bar(today: _to)));
    await tester.pumpAndSettle();

    final plot = tester.getRect(find.byType(BarChart));
    final line = tester.getRect(find.byType(ChartTodayLine));
    final node = tester.getRect(find.byType(ChartTodayNode));
    final y = line.center.dy - plot.top;
    expect(node.right, closeTo(line.right, 0.5));
    expect(
      tester.renderObject(find.byType(ChartTodayMarker)),
      paints..something(
        _drawsLine(Offset(plot.width, y), Offset(plot.width, y + 20)),
      ),
    );
  });

  for (final MapEntry(key: name, value: chart) in emptyCharts.entries) {
    testWidgets("screen reader: an empty $name with a caller's semantics label "
        'reads the no-data word alone', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          SizedBox(width: 400, child: chart(_middle, semanticsLabel: 'Sales')),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSemantics(find.byType(ChartReading)).label, 'No data');
      handle.dispose();
    });
  }

  testWidgets(
    'today line ends on the spot at the start of its day, last day included',
    (tester) async {
      for (var day = 1; day <= 11; day++) {
        final date = DateTime(2026, 1, day);
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 400,
              child: StratumLineChart(
                series: [
                  StratumLineSeries(
                    points: [StratumLinePoint(date: date, value: 5)],
                    color: ColorEnum.brand,
                  ),
                ],
                from: _from,
                to: _to,
                today: date,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final plot = tester.getRect(find.byType(LineChart));
        final spot = tester
            .widget<LineChart>(find.byType(LineChart))
            .data
            .lineBarsData
            .single
            .spots
            .single;
        final line = tester.getRect(find.byType(ChartTodayLine));

        expect(line.right, closeTo(plot.left + spot.x * plot.width, 1));
      }
    },
  );

  testWidgets('node stays inside a short chart whose zero row is at the top', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 400,
          child: StratumBarChart(
            bars: const [
              StratumBar(label: 'One', value: -4),
              StratumBar(label: 'Two', value: -10),
            ],
            from: _from,
            to: _to,
            today: _middle,
            customHeight: 80,
          ),
        ),
      ),
    );

    final chart = tester.getRect(find.byType(StratumBarChart));
    final node = tester.getRect(find.byType(ChartTodayNode));
    expect(node.top, greaterThanOrEqualTo(chart.top - 0.5));
  });

  testWidgets(
    'bar chart marker stands on the bar of today with one bar a day',
    (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 400,
            child: StratumBarChart(
              bars: [
                for (var day = 0; day < 11; day++)
                  StratumBar(label: 'Day $day', value: day + 1),
              ],
              from: _from,
              to: _to,
              today: _early,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final line = tester.getRect(find.byType(ChartTodayLine));
      final rod = drawnRods(tester)[2];
      expect(line.right, closeTo(rod.center.dx, 1));
    },
  );
}
