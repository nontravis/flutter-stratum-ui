import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';

final _from = DateTime(2026, 1, 1);
final _to = DateTime(2026, 1, 11);

typedef _ChartBuilder = Widget Function({
  bool showTopDates,
  bool showBottomDates,
  double? customHeight,
  StratumChartLayout layout,
});

Widget _line({
  bool showTopDates = true,
  bool showBottomDates = true,
  double? customHeight,
  StratumChartLayout layout = StratumChartLayout.full,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    series: [
      StratumLineSeries(
        points: [
          StratumLinePoint(date: DateTime(2026, 1, 3), value: 4),
          StratumLinePoint(date: DateTime(2026, 1, 8), value: 10),
        ],
        color: ColorEnum.brand,
      ),
    ],
    from: _from,
    to: _to,
    showTopDates: showTopDates,
    showBottomDates: showBottomDates,
    customHeight: customHeight,
    layout: layout,
  ),
);

Widget _bar({
  bool showTopDates = true,
  bool showBottomDates = true,
  double? customHeight,
  StratumChartLayout layout = StratumChartLayout.full,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: const [
      StratumBar(label: 'One', value: 4),
      StratumBar(label: 'Two', value: 10),
    ],
    from: _from,
    to: _to,
    showTopDates: showTopDates,
    showBottomDates: showBottomDates,
    customHeight: customHeight,
    layout: layout,
  ),
);

const _charts = <String, _ChartBuilder>{'line chart': _line, 'bar chart': _bar};

Widget _host(
  Widget chart, {
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1,
}) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Directionality(
      textDirection: textDirection,
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: chart,
      ),
    ),
  ),
  textDirection: textDirection,
);

/// The height of the plot the engine draws.
double _plotHeight(WidgetTester tester, String name) {
  final plot = name == 'line chart' ? LineChart : BarChart;
  return tester.getSize(find.byType(plot)).height;
}

/// The date rows the chart draws, top then bottom.
List<Finder> _dateRows() => [
  find.byType(ChartDateRow).first,
  find.byType(ChartDateRow).last,
];

Finder _in(Finder row, String text) =>
    find.descendant(of: row, matching: find.text(text));

void main() {
  for (final MapEntry(key: name, value: chart) in _charts.entries) {
    group('the $name dates', () {
      testWidgets('period dates label the plot in Thai and English', (
        tester,
      ) async {
        await tester.pumpWidget(_host(chart(), locale: const Locale('th')));
        expect(find.text('1 ม.ค. 2569'), findsNWidgets(2));
        expect(find.text('11 ม.ค. 2569'), findsNWidgets(2));

        await tester.pumpWidget(_host(chart()));
        expect(find.text('Jan 1, 2026'), findsNWidgets(2));
        expect(find.text('Jan 11, 2026'), findsNWidgets(2));
      });

      testWidgets('dates take the secondary text color at 12 px', (
        tester,
      ) async {
        await tester.pumpWidget(_host(chart()));

        for (final row in _dateRows()) {
          final style = tester.widget<Text>(_in(row, 'Jan 1, 2026')).style!;
          expect(style.color, fakeTheme.color.text.defaults.secondary);
          expect(
            style.fontSize,
            StratumTextStyle.body.s12.regular
                .build(tester.element(_in(row, 'Jan 1, 2026')))
                .fontSize,
          );
        }
      });

      testWidgets(
        'at text scale 2.6 a compact frame hides the date rows before the plot '
        'falls under half',
        (tester) async {
          await tester.pumpWidget(
            _host(
              chart(customHeight: 150, layout: StratumChartLayout.compact),
              textScale: 2.6,
            ),
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(ChartDateRow), findsNothing);
          expect(_plotHeight(tester, name), greaterThanOrEqualTo(150 / 2));
          expect(tester.getSize(find.byType(ChartFrame)).height, 150);
        },
      );

      testWidgets('top dates hide on request', (tester) async {
        await tester.pumpWidget(_host(chart()));
        final shown = _plotHeight(tester, name);

        await tester.pumpWidget(_host(chart(showTopDates: false)));

        expect(find.byType(ChartDateRow), findsOneWidget);
        expect(
          tester.getRect(find.byType(ChartDateRow)).top,
          greaterThanOrEqualTo(
            tester
                .getRect(
                  find.byType(name == 'line chart' ? LineChart : BarChart),
                )
                .bottom,
          ),
        );
        expect(_plotHeight(tester, name), greaterThan(shown));
      });

      testWidgets('bottom dates hide on request', (tester) async {
        await tester.pumpWidget(_host(chart()));
        final shown = _plotHeight(tester, name);

        await tester.pumpWidget(_host(chart(showBottomDates: false)));

        expect(find.byType(ChartDateRow), findsOneWidget);
        expect(
          tester.getRect(find.byType(ChartDateRow)).bottom,
          lessThanOrEqualTo(
            tester
                .getRect(
                  find.byType(name == 'line chart' ? LineChart : BarChart),
                )
                .top,
          ),
        );
        expect(_plotHeight(tester, name), greaterThan(shown));
      });

      testWidgets('both date rows hide on request', (tester) async {
        await tester.pumpWidget(_host(chart()));
        final shown = _plotHeight(tester, name);

        await tester.pumpWidget(
          _host(chart(showTopDates: false, showBottomDates: false)),
        );

        expect(find.byType(ChartDateRow), findsNothing);
        expect(find.text('Jan 1, 2026'), findsNothing);
        expect(_plotHeight(tester, name), greaterThan(shown));
      });

      testWidgets('dates start from the start side in right-to-left', (
        tester,
      ) async {
        await tester.pumpWidget(_host(chart()));
        for (final row in _dateRows()) {
          expect(
            tester.getTopLeft(_in(row, 'Jan 1, 2026')).dx,
            lessThan(tester.getTopLeft(_in(row, 'Jan 11, 2026')).dx),
          );
        }

        await tester.pumpWidget(
          _host(chart(), textDirection: TextDirection.rtl),
        );
        for (final row in _dateRows()) {
          expect(
            tester.getTopLeft(_in(row, 'Jan 1, 2026')).dx,
            greaterThan(tester.getTopLeft(_in(row, 'Jan 11, 2026')).dx),
          );
        }
      });

      testWidgets('period dates label the plot above and below', (
        tester,
      ) async {
        await tester.pumpWidget(_host(chart()));

        expect(find.byType(ChartDateRow), findsNWidgets(2));
        final plot = tester.getRect(
          find.byType(name == 'line chart' ? LineChart : BarChart),
        );
        expect(
          tester.getRect(find.byType(ChartDateRow).first).bottom,
          lessThanOrEqualTo(plot.top),
        );
        expect(
          tester.getRect(find.byType(ChartDateRow).last).top,
          greaterThanOrEqualTo(plot.bottom),
        );
        expect(
          tester.getSize(find.byType(ChartFrame)).height,
          const StratumChartMetrics().defaultHeightOf(
            StratumChartLayout.full,
            isMirrored: false,
          ),
        );
      });

      testWidgets('both date rows mirror in right-to-left', (tester) async {
        await tester.pumpWidget(
          _host(chart(), textDirection: TextDirection.rtl),
        );

        final plot = tester.getRect(
          find.byType(name == 'line chart' ? LineChart : BarChart),
        );
        for (final row in _dateRows()) {
          final first = tester.getRect(_in(row, 'Jan 1, 2026'));
          final last = tester.getRect(_in(row, 'Jan 11, 2026'));
          // The dates start 10 before the plot.
          expect(first.right, closeTo(plot.right + 10, 1));
          expect(last.left, closeTo(plot.left, 1));
        }
      });

      for (final (layout, gap) in [
        (StratumChartLayout.full, 12.0),
        (StratumChartLayout.compact, 8.0),
      ]) {
        testWidgets('a ${layout.name} frame counts the $gap gap of each date '
            'row before the plot falls under half', (tester) async {
          await tester.pumpWidget(_host(chart(layout: layout)));
          final row = tester.getSize(find.byType(ChartDateRow).first).height;
          // Two rows and their gaps take exactly half of this height.
          final height = 4 * (row + gap);

          await tester.pumpWidget(
            _host(chart(layout: layout, customHeight: height)),
          );
          expect(find.byType(ChartDateRow), findsNWidgets(2));
          expect(_plotHeight(tester, name), height / 2);

          await tester.pumpWidget(
            _host(chart(layout: layout, customHeight: height - 1)),
          );
          expect(find.byType(ChartDateRow), findsOneWidget);
          expect(tester.getSize(find.byType(ChartFrame)).height, height - 1);
        });
      }

      testWidgets('both date rows fit a custom height at twice the text size', (
        tester,
      ) async {
        await tester.pumpWidget(_host(chart(customHeight: 300), textScale: 2));

        expect(tester.takeException(), isNull);
        expect(find.byType(ChartDateRow), findsNWidgets(2));
        expect(tester.getSize(find.byType(ChartFrame)).height, 300);
        expect(_plotHeight(tester, name), greaterThanOrEqualTo(300 / 2));
      });

      testWidgets(
        'the top date row hides first when the plot would be under half the '
        'frame',
        (tester) async {
          await tester.pumpWidget(
            _host(chart(customHeight: 140), textScale: 2),
          );

          expect(tester.takeException(), isNull);
          expect(tester.getSize(find.byType(ChartFrame)).height, 140);
          expect(find.byType(ChartDateRow), findsOneWidget);
          expect(
            tester.getRect(find.byType(ChartDateRow)).top,
            greaterThanOrEqualTo(
              tester
                  .getRect(
                    find.byType(name == 'line chart' ? LineChart : BarChart),
                  )
                  .bottom,
            ),
          );
          expect(_plotHeight(tester, name), greaterThanOrEqualTo(140 / 2));
        },
      );

      testWidgets(
        'both date rows hide when the plot would still be under half the '
        'frame',
        (tester) async {
          await tester.pumpWidget(_host(chart(customHeight: 40), textScale: 3));

          expect(tester.takeException(), isNull);
          expect(tester.getSize(find.byType(ChartFrame)).height, 40);
          expect(find.byType(ChartDateRow), findsNothing);
          expect(_plotHeight(tester, name), 40);
        },
      );

      testWidgets('a chart keeps its custom height under an intrinsic parent', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            IntrinsicHeight(
              child: SizedBox(width: 150, child: chart(customHeight: 100)),
            ),
            textScale: 2,
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(ChartFrame)).height, 100);
      });

      for (final scale in [2.0, 3.0]) {
        testWidgets('a 100 px wide chart at ${scale}x text keeps its frame in '
            'a bounded parent', (tester) async {
          await tester.pumpWidget(
            _host(
              SizedBox(
                height: 268,
                child: SizedBox(width: 100, child: chart()),
              ),
              textScale: scale,
            ),
          );

          expect(tester.takeException(), isNull);
          expect(tester.getSize(find.byType(ChartFrame)).height, 268);
          expect(_plotHeight(tester, name), greaterThanOrEqualTo(268 / 2));
        });
      }

      testWidgets('a date label shows two lines at most and ends in an '
          'ellipsis when cut', (tester) async {
        await tester.pumpWidget(_host(chart(), textScale: 2));
        final oneLine = tester.getSize(find.text('Jan 1, 2026').first).height;

        await tester.pumpWidget(
          _host(
            SizedBox(width: 120, child: chart()),
            locale: const Locale('th'),
            textScale: 2,
          ),
        );

        expect(tester.takeException(), isNull);
        final label = find
            .descendant(
              of: find.byType(ChartDateRow).first,
              matching: find.textContaining('2569'),
            )
            .first;
        expect(
          tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
          isTrue,
        );
        expect(
          tester.getSize(label).height,
          lessThanOrEqualTo(2 * oneLine + 1),
        );
      });

      testWidgets('labels reserve their scaled size', (tester) async {
        await tester.pumpWidget(_host(chart(customHeight: 300)));
        final frame = tester.getSize(find.byType(ChartFrame)).height;
        final plot = _plotHeight(tester, name);
        final label = tester.getSize(find.text('Jan 1, 2026').first).height;

        await tester.pumpWidget(_host(chart(customHeight: 300), textScale: 2));

        final scaled = tester.getSize(find.text('Jan 1, 2026').first).height;
        expect(scaled, greaterThan(label));
        expect(tester.getSize(find.byType(ChartFrame)).height, frame);
        expect(
          plot - _plotHeight(tester, name),
          closeTo(2 * (scaled - label), 2),
        );
        expect(
          tester.getBottomLeft(find.text('Jan 1, 2026').last).dy,
          lessThanOrEqualTo(tester.getBottomLeft(find.byType(ChartFrame)).dy),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('labels wrap inside a narrow chart at a large text scale', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            SizedBox(width: 150, child: chart()),
            locale: const Locale('th'),
            textScale: 2,
          ),
        );

        final bounds = tester.getRect(find.byType(ChartFrame)).inflate(0.5);
        expect(tester.takeException(), isNull);
        for (final row in _dateRows()) {
          final first = tester.getRect(
            find
                .descendant(of: row, matching: find.textContaining('2569'))
                .first,
          );
          final last = tester.getRect(
            find
                .descendant(of: row, matching: find.textContaining('2569'))
                .last,
          );
          expect(bounds.contains(first.topLeft), isTrue);
          expect(bounds.contains(first.bottomRight), isTrue);
          expect(bounds.contains(last.topLeft), isTrue);
          expect(bounds.contains(last.bottomRight), isTrue);
          expect(first.overlaps(last), isFalse);
        }
      });
    });
  }

  testWidgets('contrast in every theme: dates hold the text floor', (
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
            ColoredBox(color: page, child: chart()),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final dates = find.byType(ChartDateRow);

        expect(paintedTextRatios(page, within: dates), isNotEmpty);
        expectListedTextGapRatios(theme);
        expect(
          lowContrastText(page, within: dates, except: listedTextGaps(theme)),
          isEmpty,
        );
      }
    }
  });

  testWidgets('a date row measures to the height it draws', (tester) async {
    for (final (locale, width, bold, spaced) in [
      (const Locale('en'), 400.0, false, false),
      (const Locale('th'), 100.0, true, false),
      (const Locale('en'), 200.0, false, true),
    ]) {
      late double expected;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQueryData(
                textScaler: const TextScaler.linear(2),
                boldText: bold,
                lineHeightScaleFactorOverride: spaced ? 3.0 : null,
                letterSpacingOverride: spaced ? 6.0 : null,
                wordSpacingOverride: spaced ? 10.0 : null,
              ),
              child: DefaultTextStyle(
                style: const TextStyle(fontSize: 20, height: 2),
                child: Builder(
                  builder: (context) {
                    expected = ChartDateRow.heightAt(
                      context,
                      dates: ChartDates(from: _from, to: _to),
                      style: const TextStyle(),
                      width: width,
                    );
                    return Align(
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: width,
                        child: ChartDateRow(
                          dates: ChartDates(from: _from, to: _to),
                          style: const TextStyle(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          locale: locale,
          textScale: 2,
        ),
      );

      expect(
        expected,
        closeTo(tester.getSize(find.byType(ChartDateRow)).height, 0.01),
        reason: '$locale $width $bold $spaced',
      );
    }
  });

  test('a Buddhist-era leap day keeps its day', () {
    expect(
      chartDateLabel(DateTime(2028, 2, 29), const Locale('th')),
      '29 ก.พ. 2571',
    );
    expect(
      chartDateLabel(DateTime(2028, 2, 29), const Locale('en')),
      'Feb 29, 2028',
    );
  });

  test('a locale the date data lacks reads English', () {
    expect(
      chartDateLabel(DateTime(2026, 3, 1), const Locale('xx')),
      'Mar 1, 2026',
    );
  });
}
