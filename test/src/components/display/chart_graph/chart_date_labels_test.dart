import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

final _from = DateTime(2026, 1, 1);
final _to = DateTime(2026, 1, 11);

typedef _ChartBuilder = Widget Function({bool showDates});

Widget _line({bool showDates = true}) => SizedBox(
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
    showDates: showDates,
  ),
);

Widget _bar({bool showDates = true}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: const [
      StratumBar(label: 'One', value: 4),
      StratumBar(label: 'Two', value: 10),
    ],
    from: _from,
    to: _to,
    showDates: showDates,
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

void main() {
  for (final MapEntry(key: name, value: chart) in _charts.entries) {
    group('the $name dates', () {
      testWidgets('period dates label the plot in Thai and English', (
        tester,
      ) async {
        await tester.pumpWidget(_host(chart(), locale: const Locale('th')));
        expect(find.text('1 ม.ค. 2569'), findsOneWidget);
        expect(find.text('11 ม.ค. 2569'), findsOneWidget);

        await tester.pumpWidget(_host(chart()));
        expect(find.text('Jan 1, 2026'), findsOneWidget);
        expect(find.text('Jan 11, 2026'), findsOneWidget);
      });

      testWidgets('dates hide on request', (tester) async {
        await tester.pumpWidget(_host(chart()));
        final shown = _plotHeight(tester, name);

        await tester.pumpWidget(_host(chart(showDates: false)));

        expect(find.text('Jan 1, 2026'), findsNothing);
        expect(find.text('Jan 11, 2026'), findsNothing);
        expect(_plotHeight(tester, name), greaterThan(shown));
      });

      testWidgets('dates start from the start side in right-to-left', (
        tester,
      ) async {
        await tester.pumpWidget(_host(chart()));
        expect(
          tester.getTopLeft(find.text('Jan 1, 2026')).dx,
          lessThan(tester.getTopLeft(find.text('Jan 11, 2026')).dx),
        );

        await tester.pumpWidget(
          _host(chart(), textDirection: TextDirection.rtl),
        );
        expect(
          tester.getTopLeft(find.text('Jan 1, 2026')).dx,
          greaterThan(tester.getTopLeft(find.text('Jan 11, 2026')).dx),
        );
      });

      testWidgets('labels reserve their scaled size', (tester) async {
        await tester.pumpWidget(_host(chart()));
        final frame = tester.getSize(find.byType(ChartFrame)).height;
        final plot = _plotHeight(tester, name);
        final label = tester.getSize(find.text('Jan 1, 2026')).height;

        await tester.pumpWidget(_host(chart(), textScale: 2));

        final scaled = tester.getSize(find.text('Jan 1, 2026')).height;
        expect(scaled, greaterThan(label));
        expect(tester.getSize(find.byType(ChartFrame)).height, frame);
        expect(plot - _plotHeight(tester, name), closeTo(scaled - label, 1));
        expect(
          tester.getBottomLeft(find.text('Jan 1, 2026')).dy,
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
        final first = tester.getRect(find.textContaining('2569').first);
        final last = tester.getRect(find.textContaining('2569').last);
        expect(tester.takeException(), isNull);
        expect(bounds.contains(first.topLeft), isTrue);
        expect(bounds.contains(first.bottomRight), isTrue);
        expect(bounds.contains(last.topLeft), isTrue);
        expect(bounds.contains(last.bottomRight), isTrue);
        expect(first.overlaps(last), isFalse);
      });
    });
  }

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
