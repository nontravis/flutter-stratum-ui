import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_compare_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_loading_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_drawn_rods.dart';
import 'chart_reading_probe.dart';

final _from = DateTime(2026, 1, 1);
final _to = DateTime(2026, 1, 11);

StratumLinePoint _point(int day, num value) =>
    StratumLinePoint(date: DateTime(2026, 1, 1 + day), value: value);

StratumLinePoint _lastDayPoint(num value) =>
    StratumLinePoint(date: DateTime(2026, 1, 11, 23, 59), value: value);

StratumLineSeries _series(
  List<num> values, {
  ColorEnum color = ColorEnum.brand,
  bool showArea = false,
}) => StratumLineSeries(
  points: [for (var i = 0; i < values.length; i++) _point(i, values[i])],
  color: color,
  showArea: showArea,
);

Widget _chart(
  List<StratumLineSeries> series, {
  double? customHeight,
  WidgetStyle? customStyle,
  num? compareValue,
  bool loading = false,
  String? loadingLabel,
  String? noDataLabel,
  String? chartTypeLabel,
  String? semanticsLabel,
  String? upLabel,
  String? downLabel,
  String Function(num value)? formatValue,
  DateTime? from,
  DateTime? to,
  DateTime? today,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    today: today,
    chartTypeLabel: chartTypeLabel,
    semanticsLabel: semanticsLabel,
    upLabel: upLabel,
    downLabel: downLabel,
    formatValue: formatValue,
    series: series,
    from: from ?? _from,
    to: to ?? _to,
    compareValue: compareValue,
    customHeight: customHeight,
    customStyle: customStyle,
    loading: loading,
    loadingLabel: loadingLabel,
    noDataLabel: noDataLabel,
  ),
);

Future<LineChartData> _data(
  WidgetTester tester,
  List<StratumLineSeries> series, {
  StratumThemeData? theme,
}) async {
  await tester.pumpWidget(themedHost(_chart(series), theme: theme));
  return tester.widget<LineChart>(find.byType(LineChart)).data;
}

/// [child] on the page background of [theme], else [fakeTheme], so contrast
/// reads real colors.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

double _ratio(Color a, Color b) {
  final lighter = math.max(a.computeLuminance(), b.computeLuminance());
  final darker = math.min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}

/// The contrast ratio of every text the chart paints, by its string, over
/// [page]; a translucent text color blends over [page], and a text painted in
/// a color of [except] is left out.
Map<String, double> _paintedTextRatios(
  WidgetTester tester,
  Color page, {
  Set<Color> except = const {},
}) {
  final texts = find.descendant(
    of: find.byType(StratumLineChart),
    matching: find.byType(RichText),
  );
  return {
    for (final element in texts.evaluate())
      if (!except.contains((element.widget as RichText).text.style!.color))
        (element.widget as RichText).text.toPlainText(): _ratio(
          Color.alphaBlend(
            (element.widget as RichText).text.style!.color!,
            page,
          ),
          page,
        ),
  };
}

/// A chart drawing every text it owns: numbers, both date rows, the today
/// node, and the change beside the compare marker.
Widget _chartWithAllText(List<StratumLineSeries> series) =>
    _chart(series, compareValue: 4, today: DateTime(2026, 1, 6));

/// The painted text under the 4.5:1 WCAG ratio for small text.
Map<String, double> _lowContrastText(
  WidgetTester tester,
  Color page, {
  Set<Color> except = const {},
}) =>
    Map.of(_paintedTextRatios(tester, page, except: except))
      ..removeWhere((_, ratio) => ratio >= 4.5);

/// The theme and hue pairs whose line sits under 3:1 on the page.
const _pageFailures = <String>{};

/// The arrow the compare marker draws, not its text.
Finder _arrowFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      widget.painter.runtimeType.toString() == '_ArrowPainter',
);

/// The y on screen of [value] on the chart's plot.
double _tipY(WidgetTester tester, num value) {
  final data = tester.widget<LineChart>(find.byType(LineChart)).data;
  final plot = tester.getRect(find.byType(LineChart));
  return plot.top + (data.maxY - value) / (data.maxY - data.minY) * plot.height;
}

/// The height of the compare marker for [percent] at [scale] times the text
/// size, measured under the same host a chart draws in.
Future<double> _markerHeight(
  WidgetTester tester,
  double percent, {
  double scale = 1,
}) async {
  late double height;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: themedHost(
        Builder(
          builder: (context) {
            height = ChartCompareMarker.heightAt(context, percent);
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
  );
  return height;
}

/// The gap the frame leaves between a date row and the plot.
Future<double> _dateRowGap(WidgetTester tester) async {
  late double gap;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          gap = StratumTheme.of(context).space.xs3;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return gap;
}

void main() {
  group('StratumLineChart', () {
    testWidgets('series draw in their colors with optional area', (
      tester,
    ) async {
      final data = await _data(tester, [
        _series([1, 2, 3], color: ColorEnum.red, showArea: true),
        _series([3, 2, 1]),
      ]);
      final context = tester.element(find.byType(LineChart));

      expect(data.lineBarsData, hasLength(2));
      expect(data.lineBarsData[0].color, chartColorOf(context, ColorEnum.red));
      expect(
        data.lineBarsData[1].color,
        chartColorOf(context, ColorEnum.brand),
      );
      expect(data.lineBarsData[0].belowBarData.show, isTrue);
      expect(data.lineBarsData[1].belowBarData.show, isFalse);
      final fill = data.lineBarsData[0].belowBarData.gradient!;
      expect(fill.colors.first.a, greaterThan(fill.colors.last.a));
      expect(fill.colors.last.a, 0);
    });

    testWidgets('points sit at their date between the period ends', (
      tester,
    ) async {
      final data = await _data(tester, [
        _series([1, 2, 3, 4]),
      ]);

      expect(
        [for (final spot in data.lineBarsData.single.spots) spot.x],
        [0, 1 / 11, 2 / 11, 3 / 11],
      );
    });

    testWidgets('equal values draw a flat line', (tester) async {
      for (final value in [5, 0, -2.5]) {
        final data = await _data(tester, [
          _series([value, value, value]),
        ]);
        final spots = data.lineBarsData.single.spots;

        expect({for (final spot in spots) spot.y}, {value.toDouble()});
        expect(data.minY.isFinite && data.maxY.isFinite, isTrue);
        expect(data.maxY, greaterThan(data.minY));
        expect(data.minY, lessThanOrEqualTo(value));
        expect(data.maxY, greaterThanOrEqualTo(value));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('one point, no points, and no series never read NaN', (
      tester,
    ) async {
      for (final series in [
        [
          _series([4]),
        ],
        [_series([])],
        <StratumLineSeries>[],
      ]) {
        final data = await _data(tester, series);

        expect(data.minY.isFinite && data.maxY.isFinite, isTrue);
        expect(data.maxY, greaterThan(data.minY));
        expect(tester.takeException(), isNull);
      }
      final one = await _data(tester, [
        _series([4]),
      ]);
      expect(one.lineBarsData.single.dotData.show, isTrue);
    });

    testWidgets('the y range spans the values of every series', (tester) async {
      final data = await _data(tester, [
        _series([2, 9]),
        _series([-3, 4]),
      ]);

      expect(data.minY, lessThanOrEqualTo(-3));
      expect(data.maxY, greaterThanOrEqualTo(9));
    });

    testWidgets('the chart takes the frame width and height', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([1, 2]),
          ]),
        ),
      );
      expect(
        tester.getSize(find.byType(StratumLineChart)),
        Size(
          400,
          const StratumChartMetrics().defaultHeightOf(
            StratumChartLayout.full,
            isMirrored: false,
          ),
        ),
      );

      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([1, 2]),
          ], customHeight: 120),
        ),
      );
      expect(
        tester.getSize(find.byType(StratumLineChart)),
        const Size(400, 120),
      );
    });

    testWidgets('a line chart over values below zero takes the mirrored '
        'height', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([-10, 0, 10]),
          ]),
        ),
      );
      expect(
        tester.getSize(find.byType(StratumLineChart)),
        const Size(400, 474),
      );
    });

    testWidgets('reduced motion: the engine takes no duration', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(
            _chart([
              _series([1, 2]),
            ]),
          ),
        ),
      );

      expect(
        tester.widget<LineChart>(find.byType(LineChart)).duration,
        Duration.zero,
      );
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion a data change '
          'paints the end value after one frame', (tester) async {
        await expectChangeJumpsToEnd(
          tester,
          app: app,
          platform: platform,
          host: (version, {required app, required platform}) => MediaQuery(
            data: MediaQueryData(
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: themedHost(
              _chart([
                _series(version == 0 ? [2, 4] : [8, 6]),
              ]),
              theme: motionTheme(normal: const Duration(milliseconds: 400)),
            ),
          ),
        );
      });
    }

    testWidgets('text scale: twice the text size at a custom height shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _chart([
              _series([1, 2, 3]),
            ], customHeight: 200),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumLineChart)).height, 200);
      expect(
        tester.getSize(find.byType(LineChart)).height,
        greaterThanOrEqualTo(200 / 2),
      );
      expect(tester.getSize(find.byType(LineChart)).width, greaterThan(0));
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      final series = [
        _series([1, 2]),
      ];
      await tester.pumpWidget(themedHost(_chart(series)));
      final plain = tester.getSize(find.byType(StratumLineChart));

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_chart(series)),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumLineChart)), plain);
    });

    testWidgets('a point late on the final day draws at its time of day', (
      tester,
    ) async {
      final data = await _data(tester, [
        StratumLineSeries(
          points: [
            StratumLinePoint(date: DateTime(2026, 1, 1), value: 1),
            StratumLinePoint(date: DateTime(2026, 1, 11, 10), value: 2),
          ],
          color: ColorEnum.brand,
        ),
      ]);
      final spots = data.lineBarsData.single.spots;

      expect(tester.takeException(), isNull);
      expect(spots, hasLength(2));
      expect(spots.last.x, closeTo((10 + 10 / 24) / 11, 1e-9));
    });

    testWidgets('a point at midnight after the last day asserts and is left '
        'out', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            StratumLineSeries(
              points: [
                _point(0, 1),
                StratumLinePoint(date: DateTime(2026, 1, 12), value: 2),
              ],
              color: ColorEnum.brand,
            ),
          ]),
        ),
      );

      expect(tester.takeException(), isA<AssertionError>());
    });

    testWidgets('a one-day period places its points by time of day', (
      tester,
    ) async {
      final day = DateTime(2026, 1, 2);
      await tester.pumpWidget(
        themedHost(
          _chart(
            [
              StratumLineSeries(
                points: [
                  StratumLinePoint(date: DateTime(2026, 1, 2, 6), value: 1),
                  StratumLinePoint(date: DateTime(2026, 1, 2, 18), value: 2),
                ],
                color: ColorEnum.brand,
              ),
            ],
            from: day,
            to: day,
          ),
        ),
      );
      final spots = tester
          .widget<LineChart>(find.byType(LineChart))
          .data
          .lineBarsData
          .single
          .spots;

      expect([for (final spot in spots) spot.x], [0.25, 0.75]);
    });

    testWidgets('points given newest first still draw left to right', (
      tester,
    ) async {
      final reversed = StratumLineSeries(
        points: [_point(3, 4), _point(2, 3), _point(1, 2), _point(0, 1)],
        color: ColorEnum.brand,
      );
      final data = await _data(tester, [reversed]);
      final spots = data.lineBarsData.single.spots;

      expect([for (final spot in spots) spot.x], [0, 1 / 11, 2 / 11, 3 / 11]);
      expect([for (final spot in spots) spot.y], [1, 2, 3, 4]);
    });

    testWidgets('a value that is not finite never reaches the engine', (
      tester,
    ) async {
      final data = await _data(tester, [
        _series([1, double.nan, 3, double.infinity, 5]),
      ]);
      final spots = data.lineBarsData.single.spots;

      expect([for (final spot in spots) spot.y], [1, 3, 5]);
      expect(data.minY.isFinite && data.maxY.isFinite, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('right to left flips the plot so the period reads from the '
        'right', (tester) async {
      final series = [
        _series([1, 2]),
      ];
      await tester.pumpWidget(themedHost(_chart(series)));
      expect(
        find.ancestor(
          of: find.byType(LineChart),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );

      await tester.pumpWidget(
        themedHost(_chart(series), textDirection: TextDirection.rtl),
      );
      final flip = tester.widget<Transform>(
        find
            .ancestor(
              of: find.byType(LineChart),
              matching: find.byType(Transform),
            )
            .first,
      );

      expect(flip.transform.getRow(0).x, -1);
    });

    testWidgets('compare marker shows the change at the last point', (
      tester,
    ) async {
      // Last value 15 against 12.5 is a rise of 20%; day 2 of an 11-day span is
      // 2 / 11 of the way across the plot.
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([10, 12, 15]),
          ], compareValue: 12.5),
        ),
      );
      final diff = find.byType(StratumChartArrowDiff);
      final plot = tester.getRect(find.byType(LineChart));

      expect(tester.widget<StratumChartArrowDiff>(diff).percent, 20);
      expect(
        tester.getCenter(diff).dx,
        closeTo(plot.left + plot.width * (2 / 11), 0.5),
      );

      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([10, 12, 15]),
          ], compareValue: 20),
        ),
      );
      expect(tester.widget<StratumChartArrowDiff>(diff).percent, -25);

      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([10, 12, 15]),
          ], compareValue: 15),
        ),
      );
      expect(tester.widget<StratumChartArrowDiff>(diff).percent, 0);
      expect(tester.takeException(), isNull);
    });

    test('a change that overflows to infinity reads as no change', () {
      expect(ChartCompare.percentChange(1e-307, 10), isNull);
      expect(ChartCompare.percentChange(4, 5), 25);
    });

    testWidgets('compare marker rests its arrow tip on the last value', (
      tester,
    ) async {
      // Mid-range last value: a rise puts the arrow's base 54 px below the
      // tip, a fall puts its base 54 px above.
      for (final (compare, rises) in [(4, true), (6, false)]) {
        await tester.pumpWidget(
          themedHost(
            _chart([
              _series([0, 10, 5]),
            ], compareValue: compare),
          ),
        );
        final tip = _tipY(tester, 5);
        final diff = tester.getRect(find.byType(StratumChartArrowDiff));

        expect(
          rises ? diff.bottom : diff.top,
          closeTo(
            rises ? tip + StratumChartArrowDiff.arrowHeight : tip - 54,
            0.5,
          ),
        );
      }
    });

    testWidgets('compare marker arrow keeps its fixed height for any compare '
        'value', (tester) async {
      final arrow = _arrowFinder();
      // Mid-range last value, so no edge clamps the tip: a small, a large, and
      // a negative-base rise, then a fall.
      for (final compare in [4.9, 1, -8, 6, 20]) {
        await tester.pumpWidget(
          themedHost(
            _chart([
              _series([0, 10, 5]),
            ], compareValue: compare),
          ),
        );
        final tip = _tipY(tester, 5);
        final drawn = tester.getRect(arrow);
        final rises = compare < 5;

        expect(
          drawn.height,
          StratumChartArrowDiff.arrowHeight,
          reason: 'compare $compare',
        );
        expect(
          rises ? drawn.top : drawn.bottom,
          closeTo(tip, 0.5),
          reason: 'compare $compare',
        );
      }

      // A last value at the top of the plot: a fall's arrow would cross the
      // plot top, so it keeps its height and rests against the top edge.
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([0, 1, 10]),
          ], compareValue: 12),
        ),
      );
      // The new data moves the chart: let the marker reach its place.
      await tester.pumpAndSettle();
      final plot = tester.getRect(find.byType(LineChart));
      final drawn = tester.getRect(arrow);

      expect(
        _tipY(tester, 10) - plot.top,
        lessThan(StratumChartArrowDiff.arrowHeight),
        reason: 'the arrow must cross the plot top for the clamp to act',
      );
      expect(drawn.height, StratumChartArrowDiff.arrowHeight);
      expect(drawn.top, closeTo(plot.top, 0.5));
    });

    testWidgets("percent change sits at the arrow's tip end", (tester) async {
      // Compare, whether an arrow draws, and where the text sits against the
      // tip: above on a rise, below on a fall, centered on no arrow.
      final cases = <(num, bool, String)>[
        (4, true, 'above'),
        (6, true, 'below'),
        (4.99999, false, 'centered'),
      ];
      for (final (compare, hasArrow, place) in cases) {
        await tester.pumpWidget(
          themedHost(
            _chart([
              _series([0, 10, 5]),
            ], compareValue: compare),
          ),
        );
        final tip = _tipY(tester, 5);
        final text = tester.getRect(
          find.descendant(
            of: find.byType(StratumChartArrowDiff),
            matching: find.byType(Text),
          ),
        );
        expect(
          _arrowFinder(),
          hasArrow ? findsOneWidget : findsNothing,
          reason: 'compare $compare',
        );
        switch (place) {
          case 'above':
            expect(text.bottom, lessThanOrEqualTo(tip + 0.5));
          case 'below':
            expect(text.top, greaterThanOrEqualTo(tip - 0.5));
          default:
            expect(text.center.dy, closeTo(tip, 0.5));
        }
      }
    });

    testWidgets('compare marker stays inside a small custom height', (
      tester,
    ) async {
      for (final height in [100.0, 120.0]) {
        for (final compare in [4, 12]) {
          await tester.pumpWidget(
            themedHost(
              _chart(
                [
                  _series([4, 10]),
                ],
                customHeight: height,
                compareValue: compare,
              ),
            ),
          );
          final plot = tester.getRect(find.byType(LineChart));
          final diff = tester.getRect(find.byType(StratumChartArrowDiff));

          expect(tester.takeException(), isNull, reason: '$height $compare');
          expect(
            tester.getSize(find.byType(StratumLineChart)).height,
            height,
            reason: '$height $compare',
          );
          expect(diff.top, greaterThanOrEqualTo(plot.top - 0.5));
          expect(diff.bottom, lessThanOrEqualTo(plot.bottom + 0.5));
        }
      }
    });

    testWidgets('text scale: a frame shorter than the compare marker draws no '
        'marker and no overflow', (tester) async {
      for (final scale in [1.0, 2.0]) {
        final markerHeight = await _markerHeight(tester, 150, scale: scale);
        for (final height in [markerHeight - 1, markerHeight]) {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: themedHost(
                _chart(
                  [
                    _series([4, 10]),
                  ],
                  customHeight: height,
                  compareValue: 4,
                ),
              ),
            ),
          );

          final reason = 'scale $scale, height $height';
          expect(tester.takeException(), isNull, reason: reason);
          expect(
            tester.getSize(find.byType(StratumLineChart)).height,
            height,
            reason: reason,
          );
          if (height < markerHeight) {
            expect(find.byType(StratumChartArrowDiff), findsNothing);
          } else {
            final plot = tester.getRect(find.byType(LineChart));
            final diff = tester.getRect(find.byType(StratumChartArrowDiff));
            expect(diff.top, greaterThanOrEqualTo(plot.top - 0.5));
            expect(diff.bottom, lessThanOrEqualTo(plot.bottom + 0.5));
          }
        }
      }
    });

    testWidgets('compare marker gives way in a parent that clamps the chart '
        'below the marker height', (tester) async {
      final markerHeight = await _markerHeight(tester, 150);
      for (final height in [markerHeight - 1, markerHeight]) {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              height: height,
              child: _chart([
                _series([4, 10]),
              ], compareValue: 4),
            ),
          ),
        );

        expect(tester.takeException(), isNull, reason: 'height $height');
        expect(
          tester.getSize(find.byType(StratumLineChart)).height,
          height,
          reason: 'height $height',
        );
        expect(
          find.byType(StratumChartArrowDiff),
          height < markerHeight ? findsNothing : findsOneWidget,
          reason: 'height $height',
        );
      }
    });

    testWidgets('compare marker appears and disappears at once as the height '
        'crosses the marker height', (tester) async {
      Future<void> pumpAt(double height) => tester.pumpWidget(
        themedHost(
          _chart(
            [
              _series([4, 10]),
            ],
            customHeight: height,
            compareValue: 4,
          ),
        ),
      );

      await pumpAt(40);
      expect(find.byType(StratumChartArrowDiff), findsNothing);

      await pumpAt(200);
      expect(find.byType(StratumChartArrowDiff), findsOneWidget);
      final first = tester.getRect(find.byType(StratumChartArrowDiff));

      await pumpAt(40);
      expect(find.byType(StratumChartArrowDiff), findsNothing);

      await pumpAt(200);
      await tester.pumpAndSettle();
      expect(find.byType(StratumChartArrowDiff), findsOneWidget);
      expect(tester.getRect(find.byType(StratumChartArrowDiff)), first);
      expect(tester.takeException(), isNull);
    });

    testWidgets('compare marker gives way and a date row that fits still '
        'shows', (tester) async {
      final chart = _chart([
        _series([4, 10]),
      ], compareValue: 4);
      await tester.pumpWidget(themedHost(chart));
      final rowCost =
          tester.getSize(find.byType(ChartDateRow).first).height +
          await _dateRowGap(tester);
      final markerHeight = await _markerHeight(tester, 150);
      // The bottom row fits above half the frame, the top row does not.
      final height = rowCost * 3;
      expect(height, lessThan(markerHeight));

      await tester.pumpWidget(
        themedHost(
          _chart(
            [
              _series([4, 10]),
            ],
            customHeight: height,
            compareValue: 4,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumChartArrowDiff), findsNothing);
      expect(find.byType(ChartDateRow), findsOneWidget);
    });

    testWidgets('compare marker with a change that rounds to zero shows in a '
        'frame between its text and arrow heights', (tester) async {
      final textHeight = await _markerHeight(tester, 0);
      final height = textHeight + StratumChartArrowDiff.arrowHeight / 2;

      await tester.pumpWidget(
        themedHost(
          _chart(
            [
              _series([4, 10]),
            ],
            customHeight: height,
            compareValue: 10,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumChartArrowDiff), findsOneWidget);
    });

    testWidgets('compare marker stays inside the plot at the period end, the '
        'top tick, and the base', (tester) async {
      final cases = <(String, List<StratumLinePoint>, num)>[
        ('end rise', [_point(0, 1), _lastDayPoint(8)], 4),
        ('end fall', [_point(0, 1), _lastDayPoint(8)], 12),
        ('top rise', [_point(0, 1), _point(5, 10)], 4),
        ('top fall', [_point(0, 1), _point(5, 10)], 12),
        ('base rise', [_point(0, 10), _point(5, -5)], -9),
        ('base fall', [_point(0, 10), _point(5, -5)], 4),
        ('zero change at the end', [_point(0, 1), _lastDayPoint(8)], 8),
      ];
      for (final direction in TextDirection.values) {
        for (final (name, points, compare) in cases) {
          await tester.pumpWidget(
            themedHost(
              _chart([
                StratumLineSeries(points: points, color: ColorEnum.brand),
              ], compareValue: compare),
              textDirection: direction,
            ),
          );
          final plot = tester.getRect(find.byType(LineChart));
          final diff = tester.getRect(find.byType(StratumChartArrowDiff));

          expect(
            diff.left,
            greaterThanOrEqualTo(plot.left - 0.5),
            reason: '$name $direction',
          );
          expect(
            diff.right,
            lessThanOrEqualTo(plot.right + 0.5),
            reason: '$name $direction',
          );
          expect(
            diff.top,
            greaterThanOrEqualTo(plot.top - 0.5),
            reason: '$name $direction',
          );
          expect(
            diff.bottom,
            lessThanOrEqualTo(plot.bottom + 0.5),
            reason: '$name $direction',
          );
        }
      }
    });

    testWidgets('compare marker measures a negative compare value against its '
        'size', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([-10, -8, -5]),
          ], compareValue: -10),
        ),
      );

      expect(
        tester
            .widget<StratumChartArrowDiff>(find.byType(StratumChartArrowDiff))
            .percent,
        50,
      );
    });

    testWidgets('compare marker follows the start edge in right to left', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([10, 12, 15]),
          ], compareValue: 12.5),
          textDirection: TextDirection.rtl,
        ),
      );

      final plot = tester.getRect(find.byType(LineChart));

      expect(
        tester.getCenter(find.byType(StratumChartArrowDiff)).dx,
        closeTo(plot.right - plot.width * (2 / 11), 0.5),
      );
    });

    testWidgets('compare marker uses the first of two or more series', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([10, 12, 15]),
            _series([9, 5, 1], color: ColorEnum.amber),
          ], compareValue: 10),
        ),
      );

      expect(
        tester
            .widget<StratumChartArrowDiff>(find.byType(StratumChartArrowDiff))
            .percent,
        50,
      );
    });

    testWidgets('no compare value draws no marker', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([10, 12, 15]),
          ]),
        ),
      );

      expect(find.byType(StratumChartArrowDiff), findsNothing);
    });

    testWidgets('a compare value with no change to measure draws no marker', (
      tester,
    ) async {
      final cases = <(List<StratumLineSeries>, num)>[
        (
          [
            _series([10, 15]),
          ],
          0,
        ),
        (
          [
            _series([10, 15]),
          ],
          double.nan,
        ),
        ([_series([])], 10),
        (const [], 10),
      ];
      for (final (series, compare) in cases) {
        await tester.pumpWidget(
          themedHost(_chart(series, compareValue: compare)),
        );

        expect(find.byType(StratumChartArrowDiff), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('loading chart draws the shimmer look', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([1, 2, 3]),
          ], loading: true),
        ),
      );
      final context = tester.element(find.byType(StratumLineChart));

      expect(find.byType(LineChart), findsNothing);
      expect(find.byType(ChartLoadingLine), findsOneWidget);
      expect(chartReadingLabel(tester), builtInLabelsOf(context).loadingLabel);
      handle.dispose();
    });

    testWidgets('empty chart reads no data', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(const <StratumLineSeries>[])));
      final context = tester.element(find.byType(StratumLineChart));

      expect(find.byType(ChartLoadingLine), findsNothing);
      expect(chartReadingLabel(tester), builtInLabelsOf(context).chartNoData);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('loading and no-data label props replace their words', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(
            [
              _series([1, 2, 3]),
            ],
            loading: true,
            loadingLabel: 'Wait',
          ),
        ),
      );
      expect(chartReadingLabel(tester), 'Wait');

      await tester.pumpWidget(
        themedHost(
          _chart(const <StratumLineSeries>[], noDataLabel: 'Nothing here'),
        ),
      );
      expect(chartReadingLabel(tester), 'Nothing here');
      handle.dispose();
    });

    testWidgets('loading line sweeps its shimmer and holds still under '
        'reduced motion', (tester) async {
      Widget loadingChart({required bool reduced}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: themedHost(
          _chart([
            _series([1, 2, 3]),
          ], loading: true),
        ),
      );

      await tester.pumpWidget(loadingChart(reduced: false));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(loadingChart(reduced: true));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('switching loading off shows the chart with no shimmer left', (
      tester,
    ) async {
      final series = [
        _series([1, 2, 3]),
      ];
      await tester.pumpWidget(themedHost(_chart(series, loading: true)));
      await tester.pumpWidget(themedHost(_chart(series)));

      expect(find.byType(LineChart), findsOneWidget);
      expect(find.byType(ChartLoadingLine), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('data changing to empty leaves no stale line and reads no '
        'data', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([1, 2, 3]),
          ]),
        ),
      );
      await tester.pumpWidget(themedHost(_chart([_series(const <num>[])])));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(StratumLineChart));

      expect(
        tester.widget<LineChart>(find.byType(LineChart)).data.lineBarsData,
        isEmpty,
      );
      expect(chartReadingLabel(tester), builtInLabelsOf(context).chartNoData);
      handle.dispose();
    });

    testWidgets('loading chart keeps the size of the normal chart', (
      tester,
    ) async {
      final series = [
        _series([1, 2, 3]),
      ];
      await tester.pumpWidget(themedHost(_chart(series)));
      final normal = tester.getSize(find.byType(StratumLineChart));
      await tester.pumpWidget(themedHost(_chart(series, loading: true)));

      expect(tester.getSize(find.byType(StratumLineChart)), normal);
    });

    test('an empty loading or no-data label asserts', () {
      expect(
        () => StratumLineChart(
          series: const [],
          from: _from,
          to: _to,
          loadingLabel: '',
        ),
        throwsAssertionError,
      );
      expect(
        () => StratumLineChart(
          series: const [],
          from: _from,
          to: _to,
          noDataLabel: '',
        ),
        throwsAssertionError,
      );
    });

    test('contrast in every theme: every chart color line meets 3:1 against '
        'the page except the pairs listed', () {
      final themes = <String, StratumThemeData>{
        'light': defaultThemeSet.light,
        'dark': defaultThemeSet.dark!,
        'high contrast light': defaultThemeSet.highContrastLight!,
        'high contrast dark': defaultThemeSet.highContrastDark!,
      };
      final failures = <String>[];
      for (final MapEntry(:key, :value) in themes.entries) {
        final page = value.color.background.defaults.normal;
        for (final color in ColorEnum.values) {
          final line = value.color.icon.color[color]!;
          if (_ratio(line, page) < 3 &&
              !_pageFailures.contains('$key ${color.name}')) {
            failures.add('$key ${color.name}');
          }
        }
      }

      expect(failures, isEmpty);
    });
  });

  group('semantics', () {
    final values = _series([2, 4, 5]);

    for (final (language, summary, points) in [
      (
        'en',
        'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 5, Up 25.00 percent',
        ['Jan 1, 2026, 2', 'Jan 2, 2026, 4', 'Jan 3, 2026, 5'],
      ),
      (
        'th',
        'แผนภูมิเส้น, 1 ม.ค. 2569 ถึง 11 ม.ค. 2569, ล่าสุด 5, '
            'เพิ่มขึ้น 25.00 เปอร์เซ็นต์',
        ['1 ม.ค. 2569, 2', '2 ม.ค. 2569, 4', '3 ม.ค. 2569, 5'],
      ),
    ]) {
      testWidgets('chart reads a summary and its points: in $language the '
          'line chart reads $summary', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            chartInLocale(language, _chart([values], compareValue: 4)),
          ),
        );
        await tester.pump();

        expect(chartReadingLabel(tester), summary);
        expect(chartReadingPoints(tester), points);
        handle.dispose();
      });
    }

    testWidgets('chart reads a summary and its points: no change and no '
        'compare value leave the change out', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart([values])));
      expect(
        chartReadingLabel(tester),
        'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 5',
      );

      await tester.pumpWidget(themedHost(_chart([values], compareValue: 5)));
      expect(
        chartReadingLabel(tester),
        'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 5, No change',
      );
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: two series read a '
        'node each, then their points in date order with the series name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart([
            StratumLineSeries(
              points: [_point(2, 9), _point(0, 7)],
              color: ColorEnum.brand,
              label: 'Orders',
            ),
            _series([1]),
          ]),
        ),
      );

      expect(chartReadingPoints(tester), [
        'Orders, points: 2, low 7, high 9, latest 9',
        'Series 2, points: 1, low 1, high 1, latest 1',
        'Orders, Jan 1, 2026, 7',
        'Orders, Jan 3, 2026, 9',
        'Series 2, Jan 1, 2026, 1',
      ]);
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: points on one day read '
        'their time of day', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart([
            StratumLineSeries(
              points: [
                StratumLinePoint(date: DateTime(2026, 1, 2, 9), value: 1),
                StratumLinePoint(date: DateTime(2026, 1, 2, 14), value: 2),
              ],
              color: ColorEnum.brand,
            ),
          ]),
        ),
      );

      final points = chartReadingPoints(tester);
      expect(points[0], contains('9:00'));
      expect(points[1], contains('2:00'));
      expect(points.toSet(), hasLength(2));
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: two series read in '
        'Thai with the numbered name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          chartInLocale(
            'th',
            _chart([
              _series([1, 2]),
              _series([3]),
            ]),
          ),
        ),
      );
      await tester.pump();

      expect(
        chartReadingPoints(tester).first,
        'ชุดที่ 1, 2 จุด, ต่ำสุด 1, '
        'สูงสุด 2, ล่าสุด 2',
      );
      expect(chartReadingPoints(tester).last, 'ชุดที่ 2, 1 ม.ค. 2569, 3');
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: a 365-day line with '
        'three series reads at most 32 point nodes in runs', (tester) async {
      final handle = tester.ensureSemantics();
      final year = [
        for (final name in ['A', 'B', 'C'])
          StratumLineSeries(
            points: [
              for (var day = 0; day < 365; day++)
                StratumLinePoint(date: DateTime(2026, 1, 1 + day), value: day),
            ],
            color: ColorEnum.brand,
            label: name,
          ),
      ];
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: StratumLineChart(
              series: year,
              from: DateTime(2026, 1, 1),
              to: DateTime(2026, 12, 31),
            ),
          ),
        ),
      );

      final nodes = chartReadingPoints(tester);
      final points = nodes.skip(3).toList();
      expect(chartReadingLabel(tester), startsWith('Line chart, '));
      expect(nodes.take(3), everyElement(contains('points: 365')));
      expect(points.length, lessThanOrEqualTo(32));
      expect(points, everyElement(matches(RegExp('^[ABC], .* to .*, low'))));
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: a 1000-point line '
        'reads at most 32 point nodes in runs', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: StratumLineChart(
              series: [
                StratumLineSeries(
                  points: [
                    for (var day = 0; day < 1000; day++)
                      StratumLinePoint(
                        date: DateTime(2026, 1, 1 + day),
                        value: day,
                      ),
                  ],
                  color: ColorEnum.brand,
                ),
              ],
              from: DateTime(2026, 1, 1),
              to: DateTime(2026, 1, 1 + 999),
            ),
          ),
        ),
      );

      final nodes = chartReadingPoints(tester);
      expect(chartReadingLabel(tester), startsWith('Line chart, '));
      expect(nodes.length, lessThanOrEqualTo(32));
      expect(nodes, everyElement(contains(' to ')));
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: each point node sits '
        'over its own stretch of the plot and two series take a band each', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart([
            StratumLineSeries(
              points: [_point(0, 1), _point(10, 3)],
              color: ColorEnum.brand,
              label: 'A',
            ),
            StratumLineSeries(
              points: [_point(0, 2), _point(10, 4)],
              color: ColorEnum.red,
              label: 'B',
            ),
          ]),
        ),
      );
      final plot = tester.getRect(find.byType(LineChart));

      final aStart = chartReadingRect(tester, 'A, Jan 1, 2026, 1');
      final aEnd = chartReadingRect(tester, 'A, Jan 11, 2026, 3');
      final bStart = chartReadingRect(tester, 'B, Jan 1, 2026, 2');
      expect(aStart.left, closeTo(plot.left, 1));
      final middle = plot.left + plot.width * (5 / 11);
      expect(aStart.right, closeTo(middle, 1));
      expect(aEnd.left, closeTo(middle, 1));
      expect(aEnd.right, closeTo(plot.right, 1));
      expect(aStart.bottom, lessThanOrEqualTo(bStart.top + 0.5));
      expect(bStart.height, closeTo(plot.height / 2, 1));
      handle.dispose();
    });

    for (final (language, rest) in [
      ('en', 'Jan 1, 2026 to Jan 11, 2026, Latest 5'),
      ('th', '1 ม.ค. 2569 ถึง 11 ม.ค. 2569, ล่าสุด 5'),
    ]) {
      testWidgets('chart label prop replaces the summary: in $language the '
          'prop wins and the points stay', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            chartInLocale(
              language,
              _chart([values], semanticsLabel: 'Sales trend'),
            ),
          ),
        );
        await tester.pump();

        expect(chartReadingLabel(tester), 'Sales trend');
        expect(chartReadingPoints(tester), hasLength(3));
        handle.dispose();
      });

      testWidgets('chart type label prop replaces the type word: in '
          '$language the word changes and the rest stays', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            chartInLocale(language, _chart([values], chartTypeLabel: 'Trend')),
          ),
        );
        await tester.pump();

        expect(chartReadingLabel(tester), 'Trend, $rest');
        handle.dispose();
      });
    }

    testWidgets('up and down label props replace their words: the summary '
        'reads the prop for a rise and a fall', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart([values], compareValue: 4, upLabel: 'Rose', downLabel: 'Fell'),
        ),
      );
      expect(chartReadingLabel(tester), endsWith(', Rose'));

      await tester.pumpWidget(
        themedHost(
          _chart(
            [values],
            compareValue: 10,
            upLabel: 'Rose',
            downLabel: 'Fell',
          ),
        ),
      );
      expect(chartReadingLabel(tester), endsWith(', Fell'));
      handle.dispose();
    });

    testWidgets('formatValue text reads in semantics: the latest value and '
        'every point read the formatted text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_chart([values], formatValue: (value) => '$value kg')),
      );

      expect(chartReadingLabel(tester), endsWith('Latest 5 kg'));
      expect(chartReadingPoints(tester), [
        'Jan 1, 2026, 2 kg',
        'Jan 2, 2026, 4 kg',
        'Jan 3, 2026, 5 kg',
      ]);
      handle.dispose();
    });

    test('an empty chart label or type label asserts', () {
      expect(
        () => StratumLineChart(
          series: const [],
          from: _from,
          to: _to,
          semanticsLabel: '',
        ),
        throwsAssertionError,
      );
      expect(
        () => StratumLineChart(
          series: const [],
          from: _from,
          to: _to,
          chartTypeLabel: '',
        ),
        throwsAssertionError,
      );
    });
  });

  group('StratumLineChart accessibility gate', () {
    final values = _series([2, 4, 5]);

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_chartWithAllText([values])));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      final page = fakeTheme.color.background.defaults.normal;
      expect(_paintedTextRatios(tester, page).keys, hasLength(greaterThan(4)));
      expect(_lowContrastText(tester, page), isEmpty);
      handle.dispose();
    });

    testWidgets('screen reader: one image node reads the summary over its '
        'points', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart([values], compareValue: 4)));

      expect(
        chartReadingNode(tester),
        matchesSemantics(
          isImage: true,
          label:
              'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 5, '
              'Up 25.00 percent',
        ),
      );
      expect(chartReadingPoints(tester), hasLength(3));
      handle.dispose();
    });

    testWidgets('screen reader: the summary reads the change when the compare '
        'marker gives way', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_chart([values], compareValue: 4, customHeight: 40)),
      );

      expect(find.byType(StratumChartArrowDiff), findsNothing);
      expect(
        chartReadingNode(tester),
        matchesSemantics(
          isImage: true,
          label:
              'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 5, '
              'Up 25.00 percent',
        ),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(
          _pageHost(_chartWithAllText([values]), theme: theme),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        final page = theme.color.background.defaults.normal;
        // The default theme draws these text tokens under 4.5:1 as Figma
        // does; every other painted text and theme meets it.
        final except = switch (theme) {
          _ when theme == defaultThemeSet.light => {
            theme.color.text.defaults.secondary,
            theme.color.text.defaults.tertiary,
          },
          _ when theme == defaultThemeSet.dark => {
            theme.color.text.defaults.tertiary,
          },
          _ => const <Color>{},
        };
        for (final (token, ratio) in [
          if (theme == defaultThemeSet.light) ...[
            (theme.color.text.defaults.secondary, '3.98'),
            (theme.color.text.defaults.tertiary, '1.83'),
          ],
          if (theme == defaultThemeSet.dark)
            (theme.color.text.defaults.tertiary, '2.25'),
        ]) {
          expect(
            _ratio(Color.alphaBlend(token, page), page).toStringAsFixed(2),
            ratio,
          );
        }
        expect(_lowContrastText(tester, page, except: except), isEmpty);
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast each series shows '
        'its name in a legend beside its color and reads it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _chart([
                StratumLineSeries(
                  points: [_point(0, 1), _point(1, 2)],
                  color: ColorEnum.brand,
                  label: 'Orders',
                ),
                StratumLineSeries(
                  points: [_point(0, 2), _point(1, 1)],
                  color: ColorEnum.red,
                  label: 'Refunds',
                ),
              ]),
              const StratumChartLegend(label: 'Orders'),
              const StratumChartLegend(label: 'Refunds', color: ColorEnum.red),
            ],
          ),
        ),
      );

      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Refunds'), findsOneWidget);
      expect(find.text('Jan 1, 2026'), findsNWidgets(2));
      expect(
        chartReadingPoints(tester),
        containsAll([
          startsWith('Orders, points'),
          startsWith('Refunds, points'),
        ]),
      );
      handle.dispose();
    });

    testWidgets('theme look: the line color follows the theme', (tester) async {
      final light = (await _data(tester, [
        values,
      ], theme: defaultThemeSet.light)).lineBarsData.single.color;
      final dark = (await _data(tester, [
        values,
      ], theme: defaultThemeSet.dark)).lineBarsData.single.color;

      expect(light, isNot(dark));
    });

    testWidgets('custom style: a passed field shows and the rest keep the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(themedHost(_chart([values])));
      final plain = tester.getSize(find.byType(StratumLineChart));
      await tester.pumpWidget(
        themedHost(
          _chart([
            values,
          ], customStyle: const WidgetStyle(backgroundColor: custom)),
        ),
      );

      final root = find
          .descendant(
            of: find.byType(StratumLineChart),
            matching: find.byType(DecoratedBox),
          )
          .first;
      expect(
        (tester.widget<DecoratedBox>(root).decoration as StyleDecoration).color,
        custom,
      );
      expect(tester.getSize(find.byType(StratumLineChart)), plain);
    });
  });

  group('data motion', () {
    final theme = motionTheme(normal: const Duration(milliseconds: 400));

    Widget host(
      List<num> values, {
      bool reduced = false,
      num? compare,
      DateTime? today,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: themedHost(
        SizedBox(
          width: 400,
          child: StratumLineChart(
            series: [_series(values)],
            from: _from,
            to: _to,
            compareValue: compare,
            today: today,
          ),
        ),
        theme: theme,
      ),
    );

    double compareY(WidgetTester tester) => tester
        .widget<ChartCompareMarker>(find.byType(ChartCompareMarker))
        .compare
        .valueFraction;

    double todayY(WidgetTester tester) =>
        tester.widget<ChartTodayMarker>(find.byType(ChartTodayMarker)).baseline;

    testWidgets('data change animates on the normal level', (tester) async {
      await tester.pumpWidget(host([1, 2, 3]));
      await tester.pumpWidget(host([3, 2, 1]));

      final engine = tester.widget<LineChart>(find.byType(LineChart));
      expect(engine.duration, const Duration(milliseconds: 400));
      expect(engine.curve, Curves.easeInOutSine);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 201));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('first build draws at once', (tester) async {
      await tester.pumpWidget(host([1, 2, 3], compare: 1, today: _to));

      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a rebuild with the same data does not restart the compare '
        'marker', (tester) async {
      await tester.pumpWidget(host([0, 10, 5], compare: 4));
      await tester.pumpWidget(host([0, 80, 75], compare: 4));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.pumpWidget(host([0, 80, 75], compare: 4));
      await tester.pump(const Duration(milliseconds: 201));

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('data change jumps with reduced motion', (tester) async {
      await tester.pumpWidget(host([1, 2, 3], reduced: true));
      await tester.pumpWidget(host([3, 2, 1], reduced: true));

      expect(
        tester.widget<LineChart>(find.byType(LineChart)).duration,
        Duration.zero,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('compare marker follows the data change', (tester) async {
      await tester.pumpWidget(host([1, 2, 3], compare: 1));
      final before = compareY(tester);
      await tester.pumpWidget(host([1, 2, 9], compare: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final during = compareY(tester);
      await tester.pump(const Duration(milliseconds: 201));
      final after = compareY(tester);

      expect(during, isNot(closeTo(before, 0.001)));
      expect(during, isNot(closeTo(after, 0.001)));
      expect(after, isNot(closeTo(before, 0.001)));
    });

    testWidgets('today marker follows the zero row of the data change', (
      tester,
    ) async {
      await tester.pumpWidget(host([1, 2, 3], today: DateTime(2026, 1, 6)));
      final before = todayY(tester);
      await tester.pumpWidget(host([-4, 2, 3], today: DateTime(2026, 1, 6)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final during = todayY(tester);
      await tester.pump(const Duration(milliseconds: 201));
      final after = todayY(tester);

      expect(during, isNot(closeTo(before, 0.001)));
      expect(during, isNot(closeTo(after, 0.001)));
      expect(after, isNot(closeTo(before, 0.001)));
    });

    testWidgets('markers jump with reduced motion', (tester) async {
      await tester.pumpWidget(host([1, 2, 3], reduced: true, compare: 1));
      final before = compareY(tester);
      await tester.pumpWidget(host([1, 2, 9], reduced: true, compare: 1));

      expect(compareY(tester), isNot(closeTo(before, 0.001)));
      expect(tester.hasRunningAnimations, isFalse);
    });

    Widget hostWith(StratumThemeData withTheme, List<num> values) => themedHost(
      SizedBox(
        width: 400,
        child: StratumLineChart(
          series: [_series(values)],
          from: _from,
          to: _to,
        ),
      ),
      theme: withTheme,
    );

    testWidgets('data change takes the curve of the theme', (tester) async {
      final themed = motionTheme(
        normal: const Duration(milliseconds: 400),
        standard: const StratumNamedCurve('easeOutCubic'),
      );
      await tester.pumpWidget(hostWith(themed, [1, 2, 3]));

      expect(
        tester.widget<LineChart>(find.byType(LineChart)).curve,
        Curves.easeOutCubic,
      );
    });

    testWidgets('marker toggled in the pump of a data change keeps the '
        'engine animating', (tester) async {
      await tester.pumpWidget(host([1, 2, 3]));
      final engine = tester.element(find.byType(LineChart));
      await tester.pumpWidget(host([3, 2, 1], compare: 1, today: _to));

      expect(tester.element(find.byType(LineChart)), same(engine));
      await tester.pumpWidget(host([1, 2, 3]));
      expect(tester.element(find.byType(LineChart)), same(engine));
    });

    testWidgets('compare marker keeps its tip on the line tip halfway through '
        'a change that moves the axis max', (tester) async {
      await tester.pumpWidget(host([0, 10, 5], compare: 4));
      final from = tester.widget<LineChart>(find.byType(LineChart)).data;
      await tester.pumpWidget(host([0, 80, 75], compare: 4));
      final to = tester.widget<LineChart>(find.byType(LineChart)).data;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final maxY = (from.maxY + to.maxY) / 2;
      final minY = (from.minY + to.minY) / 2;
      final tip = (maxY - (5 + 75) / 2) / (maxY - minY);
      final straight =
          ((from.maxY - 5) / (from.maxY - from.minY) +
              (to.maxY - 75) / (to.maxY - to.minY)) /
          2;
      expect((tip - straight).abs(), greaterThan(0.01));
      expect(compareY(tester), closeTo(tip, 0.001));
    });

    testWidgets('today marker jumps with reduced motion', (tester) async {
      final today = DateTime(2026, 1, 6);
      await tester.pumpWidget(host([1, 2, 3], reduced: true, today: today));
      final before = todayY(tester);
      await tester.pumpWidget(host([-4, 2, 3], reduced: true, today: today));

      expect(todayY(tester), isNot(closeTo(before, 0.001)));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
