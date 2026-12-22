import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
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
});

Widget _line({
  DateTime? today,
  String? todayLabel,
  DateTime? from,
  DateTime? to,
  bool positive = false,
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
  ),
);

Widget _bar({
  DateTime? today,
  String? todayLabel,
  DateTime? from,
  DateTime? to,
  bool positive = false,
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
      }) async {
        await tester.pumpWidget(
          _host(widget, locale: locale, textDirection: textDirection),
        );
        await tester.pumpAndSettle();
        return (
          _plotRect(tester, name),
          tester.getRect(find.byType(ChartTodayLine)),
          tester.getRect(find.byType(ChartTodayNode)),
        );
      }

      testWidgets("today marker reaches today's place with its label", (
        tester,
      ) async {
        final (plot, line, node) = await pump(tester, chart(today: _middle));

        expect(line.left, closeTo(plot.left, 1));
        expect(line.width, closeTo(plot.width * share(5), 1));
        expect(line.center.dy, closeTo(plot.center.dy, 1));
        expect(node.center.dx, closeTo(line.right, 1));
        expect(node.bottom, lessThan(line.top));
        expect(find.text('Today'), findsOneWidget);
        expect(find.text('Tue 6'), findsOneWidget);
      });

      testWidgets('today marker sits on the zero row of all-positive data', (
        tester,
      ) async {
        final (plot, line, node) = await pump(
          tester,
          chart(today: _middle, positive: true),
        );

        expect(line.center.dy, closeTo(plot.bottom, 1));
        expect(node.bottom, lessThan(plot.bottom));
        expect(node.top, greaterThanOrEqualTo(plot.top));
      });

      testWidgets('today label prop replaces the today word', (tester) async {
        await pump(tester, chart(today: _middle, todayLabel: 'Now'));

        expect(find.text('Now'), findsOneWidget);
        expect(find.text('Today'), findsNothing);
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
        for (final (today, share) in [(_early, share(2)), (_late, share(8))]) {
          final (plot, line, node) = await pump(
            tester,
            chart(today: today),
            textDirection: TextDirection.rtl,
          );

          expect(line.right, closeTo(plot.right, 1));
          expect(line.width, closeTo(plot.width * share, 1));
          expect(node.center.dx, closeTo(line.left, 1));
        }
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

        if (name == 'line chart') {
          expect(line.width, closeTo(0, 1));
          expect(node.left, greaterThanOrEqualTo(plot.left - 0.5));
          expect(node.right, lessThanOrEqualTo(plot.right + 0.5));
        } else {
          expect(node.center.dx, closeTo(plot.center.dx, 1));
        }
      });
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
