import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_loading_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_threshold_line.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';

final _from = DateTime(2026, 1, 1);
final _to = DateTime(2026, 1, 7);

Widget _chart(
  List<StratumBar> bars, {
  ColorEnum color = ColorEnum.brand,
  double? customHeight,
  bool loading = false,
  String? loadingLabel,
  String? noDataLabel,
  StratumChartLayout layout = StratumChartLayout.full,
  String? chartTypeLabel,
  String? semanticsLabel,
  String Function(num value)? formatValue,
  StratumChartThreshold? threshold,
  String? thresholdLabel,
  WidgetStyle? customStyle,
  bool showBackground = false,
  String? seriesLabel,
  String? downSeriesLabel,
  ColorEnum downColor = ColorEnum.red,
}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    chartTypeLabel: chartTypeLabel,
    semanticsLabel: semanticsLabel,
    formatValue: formatValue,
    threshold: threshold,
    thresholdLabel: thresholdLabel,
    customStyle: customStyle,
    showBackground: showBackground,
    seriesLabel: seriesLabel,
    downSeriesLabel: downSeriesLabel,
    downColor: downColor,
    bars: bars,
    from: _from,
    to: _to,
    color: color,
    layout: layout,
    customHeight: customHeight,
    loading: loading,
    loadingLabel: loadingLabel,
    noDataLabel: noDataLabel,
  ),
);

Future<BarChartData> _data(
  WidgetTester tester,
  List<StratumBar> bars, {
  ColorEnum color = ColorEnum.brand,
}) async {
  await tester.pumpWidget(themedHost(_chart(bars, color: color)));
  return tester.widget<BarChart>(find.byType(BarChart)).data;
}

/// The rod that draws the up value of bar [index], between the one that holds
/// its track and the one that draws its down value.
BarChartRodData _rod(BarChartData data, int index) =>
    data.barGroups[index].barRods[1];

/// The track behind bar [index], which a rod of no length holds.
BackgroundBarChartRodData _track(BarChartData data, int index) =>
    data.barGroups[index].barRods.first.backDrawRodData;

/// A bar whose amounts skip the checks of a debug build, as in a release one.
class _UncheckedBar extends Fake implements StratumBar {
  new({required this.label, required this.value, this.downValue});

  @override
  final String label;
  @override
  final num value;
  @override
  final num? downValue;
  @override
  ColorEnum? get color => null;
  @override
  ColorEnum? get downColor => null;
}

const _incomeAndExpense = StratumBar(
  label: 'May 2026',
  value: 7000,
  downValue: 4000,
);

/// Seven bars in a plot 300 px wide: the compact layout draws no value
/// numbers, and its plot sits 2 px in from each side.
Widget _sevenBars({double maxBarWidth = 40, bool loading = false}) => SizedBox(
  width: 304,
  child: StratumBarChart(
    bars: [
      for (var day = 0; day < 7; day++) StratumBar(label: 'd$day', value: 1),
    ],
    from: _from,
    to: _to,
    layout: StratumChartLayout.compact,
    maxBarWidth: maxBarWidth,
    loading: loading,
  ),
);

double _drawnWidth(WidgetTester tester) {
  expect(tester.getSize(find.byType(BarChart)).width, 300);
  return tester
      .widget<BarChart>(find.byType(BarChart))
      .data
      .barGroups
      .first
      .barRods[1]
      .width;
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

void main() {
  group('StratumBarChart', () {
    testWidgets('bars draw in their colors from the baseline', (tester) async {
      final data = await _data(tester, const [
        StratumBar(label: 'Mon', value: 4, color: ColorEnum.red),
        StratumBar(label: 'Tue', value: 9, color: ColorEnum.green),
      ]);
      final context = tester.element(find.byType(BarChart));

      expect(data.barGroups, hasLength(2));
      expect(_rod(data, 0).color, chartColorOf(context, ColorEnum.red));
      expect(_rod(data, 1).color, chartColorOf(context, ColorEnum.green));
      expect([_rod(data, 0).fromY, _rod(data, 1).fromY], [0, 0]);
      expect([_rod(data, 0).toY, _rod(data, 1).toY], [4, 9]);
      expect(data.minY, 0);
      expect(data.maxY, greaterThanOrEqualTo(9));
    });

    testWidgets("bar without a color takes the chart's color", (tester) async {
      final data = await _data(tester, const [
        StratumBar(label: 'Mon', value: 4),
        StratumBar(label: 'Tue', value: 9, color: ColorEnum.green),
      ], color: ColorEnum.amber);
      final context = tester.element(find.byType(BarChart));

      expect(_rod(data, 0).color, chartColorOf(context, ColorEnum.amber));
      expect(_rod(data, 1).color, chartColorOf(context, ColorEnum.green));
    });

    testWidgets('negative bar hangs down', (tester) async {
      final data = await _data(tester, const [
        StratumBar(label: 'Mon', value: 6),
        StratumBar(label: 'Tue', value: -3),
      ]);

      expect(_rod(data, 1).fromY, 0);
      expect(_rod(data, 1).toY, -3);
      expect(data.minY, lessThanOrEqualTo(-3));
      expect(data.maxY, greaterThanOrEqualTo(6));
    });

    testWidgets('no track stands behind the bars by default', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: StratumBarChart(
              bars: const [
                StratumBar(label: 'Mon', value: 4),
                StratumBar(label: 'Tue', value: -3),
              ],
              from: _from,
              to: _to,
            ),
          ),
        ),
      );
      final data = tester.widget<BarChart>(find.byType(BarChart)).data;

      for (var index = 0; index < 2; index++) {
        expect(_track(data, index).show, isFalse, reason: 'bar $index');
      }
    });

    testWidgets('a shown track stands behind each bar as tall as the plot', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumBar(label: 'Mon', value: 4),
            StratumBar(label: 'Tue', value: -3),
          ], showBackground: true),
        ),
      );
      final data = tester.widget<BarChart>(find.byType(BarChart)).data;
      final theme = StratumTheme.of(tester.element(find.byType(BarChart)));

      for (var index = 0; index < 2; index++) {
        final track = _track(data, index);
        expect(track.show, isTrue, reason: 'bar $index');
        expect(track.fromY, data.minY, reason: 'bar $index');
        expect(track.toY, data.maxY, reason: 'bar $index');
        expect(
          track.color,
          theme.color.background.control.progress,
          reason: 'bar $index',
        );
      }
    });

    testWidgets('rods round only the free end', (tester) async {
      final data = await _data(tester, const [
        StratumBar(label: 'Mon', value: 6),
        StratumBar(label: 'Tue', value: -3),
      ]);
      final radius = Radius.circular(
        tester.element(find.byType(BarChart)).theme.radius.xs,
      );

      expect(_rod(data, 0).borderRadius, BorderRadius.vertical(top: radius));
      expect(_rod(data, 1).borderRadius, BorderRadius.vertical(bottom: radius));
      // A track rounds like its bar.
      for (var index = 0; index < 2; index++) {
        expect(
          data.barGroups[index].barRods.first.borderRadius,
          _rod(data, index).borderRadius,
          reason: 'track of bar $index',
        );
      }
    });

    testWidgets('no bars, equal bars, and all-zero bars never read NaN', (
      tester,
    ) async {
      for (final bars in [
        <StratumBar>[],
        const [
          StratumBar(label: 'a', value: 0),
          StratumBar(label: 'b', value: 0),
        ],
        const [
          StratumBar(label: 'a', value: 5),
          StratumBar(label: 'b', value: 5),
        ],
        const [StratumBar(label: 'a', value: double.nan)],
        const [
          StratumBar(label: 'a', value: double.infinity),
          StratumBar(label: 'b', value: double.negativeInfinity),
        ],
      ]) {
        final data = await _data(tester, bars);

        expect(data.minY.isFinite && data.maxY.isFinite, isTrue);
        expect(data.maxY, greaterThan(data.minY));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('many bars in a narrow chart keep their rods apart', (
      tester,
    ) async {
      const width = 360.0;
      final bars = [
        for (var day = 0; day < 31; day++)
          StratumBar(label: 'd$day', value: day.toDouble()),
      ];
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: width,
            child: StratumBarChart(bars: bars, from: _from, to: _to),
          ),
        ),
      );
      final data = tester.widget<BarChart>(find.byType(BarChart)).data;
      final rod = _rod(data, 0).width;

      expect(rod, greaterThan(0));
      expect(rod, lessThan(width / 31));
      expect(rod, lessThanOrEqualTo(12));
    });

    testWidgets('seven bars in 300 px are 30 px wide', (tester) async {
      await tester.pumpWidget(themedHost(_sevenBars()));

      expect(_drawnWidth(tester), closeTo(30, 0.1));
    });

    testWidgets('maxBarWidth caps the bar', (tester) async {
      await tester.pumpWidget(themedHost(_sevenBars(maxBarWidth: 12)));

      expect(_drawnWidth(tester), 12);
    });

    test('a maxBarWidth that is not a finite number above zero asserts', () {
      for (final width in [0.0, -1.0, double.nan, double.infinity]) {
        expect(
          () => _sevenBars(maxBarWidth: width),
          throwsA(
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              contains('maxBarWidth'),
            ),
          ),
          reason: '$width',
        );
      }
    });

    testWidgets('loading bars are as wide as the drawn ones', (tester) async {
      double placeholderWidth() {
        final plot = find.byType(ChartLoadingBars);
        expect(tester.getSize(plot).width, 300);
        final rod = find.descendant(
          of: plot,
          matching: find.byType(SkeletonShape),
        );
        return tester.getSize(rod.first).width;
      }

      await tester.pumpWidget(themedHost(_sevenBars(loading: true)));
      expect(placeholderWidth(), closeTo(30, 0.1));

      await tester.pumpWidget(
        themedHost(_sevenBars(loading: true, maxBarWidth: 20)),
      );
      expect(placeholderWidth(), 20);
    });

    testWidgets('right-to-left text flips the bars to start at the right', (
      tester,
    ) async {
      Finder flipped() => find.byWidgetPredicate(
        (widget) => widget is Transform && widget.transform.entry(0, 0) < 0,
      );
      final chart = _chart(const [StratumBar(label: 'a', value: 1)]);

      await tester.pumpWidget(themedHost(chart));
      expect(flipped(), findsNothing);

      await tester.pumpWidget(
        themedHost(
          Directionality(textDirection: TextDirection.rtl, child: chart),
        ),
      );
      expect(flipped(), findsOneWidget);
    });

    testWidgets('the chart takes the frame width and height', (tester) async {
      await tester.pumpWidget(
        themedHost(_chart(const [StratumBar(label: 'a', value: 1)])),
      );
      expect(
        tester.getSize(find.byType(StratumBarChart)),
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
          _chart(const [StratumBar(label: 'a', value: 1)], customHeight: 120),
        ),
      );
      expect(
        tester.getSize(find.byType(StratumBarChart)),
        const Size(400, 120),
      );
    });

    testWidgets('a compact bar chart with a negative bar takes the compact '
        'mirrored height', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumBar(label: 'a', value: -4),
            StratumBar(label: 'b', value: 6),
          ], layout: StratumChartLayout.compact),
        ),
      );
      expect(
        tester.getSize(find.byType(StratumBarChart)),
        const Size(400, 300),
      );
    });

    testWidgets('reduced motion: the engine takes no duration', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(_chart(const [StratumBar(label: 'a', value: 1)])),
        ),
      );

      expect(
        tester.widget<BarChart>(find.byType(BarChart)).duration,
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
                StratumBar(label: 'a', value: version == 0 ? 3 : 9),
                StratumBar(label: 'b', value: version == 0 ? 8 : 2),
              ]),
              theme: motionTheme(normal: const Duration(milliseconds: 400)),
            ),
          ),
        );
      });
    }

    testWidgets('text scale: twice the text size at a custom height with '
        'several labelled bars shows no overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _chart([
              for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'])
                StratumBar(label: day, value: day.length * 3),
            ], customHeight: 200),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumBarChart)).height, 200);
      expect(
        tester.getSize(find.byType(BarChart)).height,
        greaterThanOrEqualTo(200 / 2),
      );
      expect(tester.getSize(find.byType(BarChart)).width, greaterThan(0));
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_chart(const [StratumBar(label: 'a', value: 1)])),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('loading chart draws the shimmer look', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(const [StratumBar(label: 'Mon', value: 4)], loading: true),
        ),
      );
      final context = tester.element(find.byType(StratumBarChart));

      expect(find.byType(BarChart), findsNothing);
      expect(find.byType(ChartLoadingBars), findsOneWidget);
      expect(find.byType(SkeletonShape), findsWidgets);
      expect(chartReadingLabel(tester), builtInLabelsOf(context).loadingLabel);
      handle.dispose();
    });

    testWidgets('loading rods stand on the bottom row with a stale negative '
        'bar kept', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumBar(label: 'a', value: -5),
            StratumBar(label: 'b', value: 3),
          ], loading: true),
        ),
      );

      final rows = tester
          .widgetList<ChartEstimateLine>(find.byType(ChartEstimateLine))
          .toList();
      // The rows run up from the bottom, so the base row leads.
      expect(rows.first.isBase, isTrue);
      expect(rows.where((row) => row.isBase), hasLength(1));
    });

    testWidgets('loading rods round their top only', (tester) async {
      await tester.pumpWidget(themedHost(_chart(const [], loading: true)));

      final plot = tester.getRect(find.byType(ChartLoadingBars));
      final clips = find.descendant(
        of: find.byType(ChartLoadingBars),
        matching: find.byType(ClipRect),
      );
      expect(clips, findsWidgets);
      for (final clip in clips.evaluate()) {
        final cut = tester.getRect(find.byWidget(clip.widget));
        final shape = tester.getRect(
          find.descendant(
            of: find.byWidget(clip.widget),
            matching: find.byType(SkeletonShape),
          ),
        );
        final radius = StratumTheme.of(
          tester.element(find.byType(ChartLoadingBars)),
        ).radius.xs;
        expect(cut.bottom, closeTo(plot.bottom, 0.5));
        expect(shape.top, closeTo(cut.top, 0.5));
        expect(shape.bottom - cut.bottom, closeTo(radius, 0.5));
      }
    });

    testWidgets('a wide number at a large text scale leaves the plot room', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(3)),
          child: themedHost(
            SizedBox(
              width: 160,
              child: StratumBarChart(
                bars: const [
                  StratumBar(label: 'a', value: 1000000),
                  StratumBar(label: 'b', value: 400000),
                ],
                from: _from,
                to: _to,
                showTopDates: false,
                showBottomDates: false,
                formatValue: (value) => '฿$value',
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(BarChart)).width,
        greaterThanOrEqualTo(160 * 0.6 - 0.5),
      );
    });

    testWidgets('empty chart reads no data', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(const <StratumBar>[])));
      final context = tester.element(find.byType(StratumBarChart));

      expect(find.byType(ChartLoadingBars), findsNothing);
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
            const [StratumBar(label: 'Mon', value: 4)],
            loading: true,
            loadingLabel: 'Wait',
          ),
        ),
      );
      expect(chartReadingLabel(tester), 'Wait');

      await tester.pumpWidget(
        themedHost(_chart(const <StratumBar>[], noDataLabel: 'Nothing here')),
      );
      expect(chartReadingLabel(tester), 'Nothing here');
      handle.dispose();
    });

    testWidgets('loading rods sweep their shimmer and hold still under '
        'reduced motion', (tester) async {
      Widget loadingChart({required bool reduced}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: themedHost(
          _chart(const [StratumBar(label: 'Mon', value: 4)], loading: true),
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
      const bars = [StratumBar(label: 'Mon', value: 4)];
      await tester.pumpWidget(themedHost(_chart(bars, loading: true)));
      await tester.pumpWidget(themedHost(_chart(bars)));

      expect(find.byType(BarChart), findsOneWidget);
      expect(find.byType(SkeletonShape), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('data changing to empty leaves no stale bar and reads no '
        'data', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_chart(const [StratumBar(label: 'Mon', value: 4)])),
      );
      await tester.pumpWidget(themedHost(_chart(const <StratumBar>[])));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(StratumBarChart));

      expect(
        tester.widget<BarChart>(find.byType(BarChart)).data.barGroups,
        isEmpty,
      );
      expect(chartReadingLabel(tester), builtInLabelsOf(context).chartNoData);
      handle.dispose();
    });

    testWidgets('loading chart keeps the size of the normal chart', (
      tester,
    ) async {
      const bars = [StratumBar(label: 'Mon', value: 4)];
      await tester.pumpWidget(themedHost(_chart(bars)));
      final normal = tester.getSize(find.byType(StratumBarChart));
      await tester.pumpWidget(themedHost(_chart(bars, loading: true)));

      expect(tester.getSize(find.byType(StratumBarChart)), normal);
    });

    for (final (layout, height) in [
      (StratumChartLayout.full, 474.0),
      (StratumChartLayout.compact, 300.0),
    ]) {
      testWidgets('loading chart with a negative bar keeps the ${layout.name} '
          'mirrored height', (tester) async {
        const bars = [
          StratumBar(label: 'a', value: -4),
          StratumBar(label: 'b', value: 6),
        ];
        await tester.pumpWidget(
          themedHost(_chart(bars, layout: layout, loading: true)),
        );
        expect(tester.getSize(find.byType(StratumBarChart)).height, height);

        await tester.pumpWidget(themedHost(_chart(bars, layout: layout)));
        expect(tester.getSize(find.byType(StratumBarChart)).height, height);
      });
    }

    testWidgets('loading chart with only positive bars keeps the unmirrored '
        'height', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart(const [StratumBar(label: 'a', value: 6)], loading: true),
        ),
      );

      expect(tester.getSize(find.byType(StratumBarChart)).height, 268);
    });

    test('an empty loading or no-data label asserts', () {
      expect(
        () => StratumBarChart(
          bars: const [],
          from: _from,
          to: _to,
          loadingLabel: '',
        ),
        throwsAssertionError,
      );
      expect(
        () => StratumBarChart(
          bars: const [],
          from: _from,
          to: _to,
          noDataLabel: '',
        ),
        throwsAssertionError,
      );
    });

    test('contrast in every theme: every chart color bar meets 3:1 against '
        'the page', () {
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
          final bar = value.color.icon.color[color]!;
          if (contrastRatio(bar, page) < 3) failures.add('$key ${color.name}');
        }
      }

      expect(failures, isEmpty);
    });
  });

  group('a down value', () {
    testWidgets('a down value hangs from the zero line in its own place', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_chart(const [_incomeAndExpense])));

      final plot = tester.getRect(find.byType(BarChart));
      final [up, down] = drawnRods(tester);
      expect(up.bottom, closeTo(plot.center.dy, 0.01));
      expect(up.height, closeTo(plot.height * 7000 / 20000, 0.01));
      expect(down.top, closeTo(plot.center.dy, 0.01));
      expect(down.height, closeTo(plot.height * 4000 / 20000, 0.01));
      expect((down.left, down.width), (up.left, up.width));
    });

    testWidgets("a down value takes red, then the chart's down color, then "
        "the bar's own", (tester) async {
      Future<void> expectDownColor(
        ColorEnum expected,
        StratumBar bar, {
        ColorEnum downColor = ColorEnum.red,
      }) async {
        await tester.pumpWidget(
          themedHost(_chart([bar], downColor: downColor)),
        );
        final context = tester.element(find.byType(StratumBarChart));
        final rods = tester
            .widget<BarChart>(find.byType(BarChart))
            .data
            .barGroups
            .single
            .barRods;
        expect(
          [for (final rod in rods.skip(1)) rod.color],
          [
            chartColorOf(context, ColorEnum.brand),
            chartColorOf(context, expected),
          ],
        );
      }

      await expectDownColor(ColorEnum.red, _incomeAndExpense);
      await expectDownColor(
        ColorEnum.orange,
        _incomeAndExpense,
        downColor: ColorEnum.orange,
      );
      await expectDownColor(
        ColorEnum.pink,
        const StratumBar(
          label: 'a',
          value: 1,
          downValue: 1,
          downColor: ColorEnum.pink,
        ),
        downColor: ColorEnum.orange,
      );
    });

    testWidgets('the up bar rounds its top and the down bar its bottom', (
      tester,
    ) async {
      final data = await _data(tester, const [_incomeAndExpense]);
      final radius = Radius.circular(
        StratumTheme.of(tester.element(find.byType(BarChart))).radius.xs,
      );

      expect(
        [
          for (final rod in data.barGroups.single.barRods.skip(1))
            rod.borderRadius,
        ],
        [
          BorderRadius.vertical(top: radius),
          BorderRadius.vertical(bottom: radius),
        ],
      );
    });

    testWidgets('the axis counts the down side below zero', (tester) async {
      await tester.pumpWidget(themedHost(_chart(const [_incomeAndExpense])));

      expect(
        [
          for (final row in tester.widgetList<ChartEstimateLine>(
            find.byType(ChartEstimateLine),
          ))
            row.number,
        ],
        ['-10,000', '-5,000', '0', '5,000', '10,000'],
      );
      expect(
        tester.getSize(find.byType(StratumBarChart)).height,
        const StratumChartMetrics().defaultHeightOf(
          StratumChartLayout.full,
          isMirrored: true,
        ),
      );
    });

    testWidgets('a down value of zero, or not finite, draws nothing below '
        'the line', (tester) async {
      for (final downValue in [0, double.nan, double.infinity]) {
        await tester.pumpWidget(
          themedHost(
            _chart([StratumBar(label: 'a', value: 5, downValue: downValue)]),
          ),
        );

        expect(drawnRods(tester), hasLength(1), reason: '$downValue');
        expect(
          tester.widget<BarChart>(find.byType(BarChart)).data.minY,
          0,
          reason: '$downValue',
        );
      }
    });

    test('a down value below zero, and a value below zero beside a down '
        'value, stop a debug build', () {
      for (final (value, downValue) in [(5, -1), (-1, 5)]) {
        expect(
          () => StratumBar(label: 'a', value: value, downValue: downValue),
          throwsAssertionError,
          reason: '$value and $downValue',
        );
      }
    });

    testWidgets('an amount below zero that reaches the chart draws as zero', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _UncheckedBar(label: 'a', value: 5, downValue: -3),
            _UncheckedBar(label: 'b', value: -3, downValue: 5),
          ]),
        ),
      );

      final zeroRow = tester.getRect(find.byType(BarChart)).center.dy;
      final [up, down] = drawnRods(tester);
      expect(up.bottom, closeTo(zeroRow, 0.01));
      expect(down.top, closeTo(zeroRow, 0.01));
      expect(down.left, greaterThan(up.right));
    });

    testWidgets('one track stands behind both, rounded at both ends', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_chart(const [_incomeAndExpense], showBackground: true)),
      );
      final data = tester.widget<BarChart>(find.byType(BarChart)).data;
      final radius = Radius.circular(
        StratumTheme.of(tester.element(find.byType(BarChart))).radius.xs,
      );
      final rods = data.barGroups.single.barRods;

      expect(
        [for (final rod in rods) rod.backDrawRodData.show],
        [true, false, false],
      );
      final track = _track(data, 0);
      expect((track.fromY, track.toY), (data.minY, data.maxY));
      expect(rods.first.toY, rods.first.fromY, reason: 'it draws no bar');
      expect(rods.first.borderRadius, BorderRadius.all(radius));
    });

    testWidgets('a down value that comes or goes on a live chart moves inside '
        'the plot', (tester) async {
      final theme = motionTheme(normal: const Duration(milliseconds: 400));
      Widget host({num? downValue}) => themedHost(
        _chart([StratumBar(label: 'a', value: 7000, downValue: downValue)]),
        theme: theme,
      );

      void expectInsidePlot(String when) {
        final plot = tester.getRect(find.byType(BarChart));
        for (final rod in drawnRods(tester)) {
          expect(rod.top, greaterThanOrEqualTo(plot.top - 0.01), reason: when);
          expect(
            rod.bottom,
            lessThanOrEqualTo(plot.bottom + 0.01),
            reason: when,
          );
        }
      }

      await tester.pumpWidget(host());
      await tester.pumpWidget(host(downValue: 4000));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expectInsidePlot('early in coming');
      await tester.pump(const Duration(milliseconds: 200));
      expectInsidePlot('halfway in');
      await tester.pumpAndSettle();
      expect(drawnRods(tester), hasLength(2));

      await tester.pumpWidget(host());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expectInsidePlot('early in going');
      expect(drawnRods(tester), hasLength(2), reason: 'it shrinks away');
      await tester.pump(const Duration(milliseconds: 200));
      expectInsidePlot('halfway out');
      await tester.pumpAndSettle();
      expect(drawnRods(tester), hasLength(1));
    });

    testWidgets('a reader hears both amounts as given', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(
            const [
              StratumBar(label: 'Apr 2026', value: 900),
              _incomeAndExpense,
            ],
            seriesLabel: 'Income',
            downSeriesLabel: 'Expense',
          ),
        ),
      );
      expect(chartReadingPoints(tester), [
        'Apr 2026, 900',
        'May 2026, Income 7,000, Expense 4,000',
      ]);
      expect(
        chartReadingLabel(tester),
        endsWith('Latest Income 7,000, Expense 4,000'),
      );

      await tester.pumpWidget(themedHost(_chart(const [_incomeAndExpense])));
      expect(chartReadingPoints(tester), ['May 2026, 7,000, 4,000']);
      handle.dispose();
    });

    testWidgets('a run of many bars reads the low and high of each series', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(
            [
              for (var i = 0; i < 40; i++)
                StratumBar(
                  label: 'd$i',
                  value: i,
                  downValue: i < 20 ? null : 200 - i,
                ),
            ],
            seriesLabel: 'Income',
            downSeriesLabel: 'Expense',
          ),
        ),
      );

      final runs = chartReadingPoints(tester);
      expect(runs, hasLength(32));
      expect(runs.first, 'd0 to d0, low 0, high 0, last 0');
      expect(
        runs.last,
        'd38 to d39, low Income 38, Expense 161, '
        'high Income 39, Expense 162, last Income 39, Expense 161',
      );

      await tester.pumpWidget(
        themedHost(
          _chart(
            [
              for (var i = 0; i < 40; i++)
                StratumBar(
                  label: 'd$i',
                  value: i,
                  downValue: i < 20 || i == 39 ? null : 200 - i,
                ),
            ],
            seriesLabel: 'Income',
            downSeriesLabel: 'Expense',
          ),
        ),
      );

      expect(
        chartReadingPoints(tester).last,
        'd38 to d39, low Income 38, Expense 162, '
        'high Income 39, Expense 162, last Income 39',
        reason: 'the last bar has no down value',
      );
      handle.dispose();
    });

    test('an empty series label asserts', () {
      expect(() => _chart(const [], seriesLabel: ''), throwsAssertionError);
      expect(() => _chart(const [], downSeriesLabel: ''), throwsAssertionError);
    });
  });

  group('semantics', () {
    const bars = [
      StratumBar(label: 'Mon', value: 4),
      StratumBar(label: 'Tue', value: 9),
    ];

    for (final (language, summary) in [
      ('en', 'Bar chart, Jan 1, 2026 to Jan 7, 2026, Latest 9'),
      ('th', 'แผนภูมิแท่ง, 1 ม.ค. 2569 ถึง 7 ม.ค. 2569, ล่าสุด 9'),
    ]) {
      testWidgets('chart reads a summary and its points: in $language the '
          'bar chart reads $summary', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(chartInLocale(language, _chart(bars))),
        );
        await tester.pump();

        expect(chartReadingLabel(tester), summary);
        expect(chartReadingPoints(tester), ['Mon, 4', 'Tue, 9']);
        handle.dispose();
      });

      testWidgets('chart label prop replaces the summary: in $language the '
          'prop wins and the points stay', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            chartInLocale(language, _chart(bars, semanticsLabel: 'Orders')),
          ),
        );
        await tester.pump();

        expect(chartReadingLabel(tester), 'Orders');
        expect(chartReadingPoints(tester), ['Mon, 4', 'Tue, 9']);
        handle.dispose();
      });

      testWidgets('chart type label prop replaces the type word: in '
          '$language the word changes and the rest stays', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            chartInLocale(language, _chart(bars, chartTypeLabel: 'Orders')),
          ),
        );
        await tester.pump();

        expect(
          chartReadingLabel(tester),
          'Orders${summary.substring(summary.indexOf(','))}',
        );
        handle.dispose();
      });
    }

    testWidgets('chart reads a summary and its points: a non-finite value '
        'reads as zero', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumBar(label: 'a', value: double.nan),
            StratumBar(label: 'b', value: double.infinity),
            StratumBar(label: 'c', value: double.negativeInfinity),
          ]),
        ),
      );

      expect(chartReadingPoints(tester), ['a, 0', 'b, 0', 'c, 0']);
      expect(chartReadingLabel(tester), endsWith('Latest 0'));
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: 31 bars read 31 '
        'nodes and 40 bars read 32 runs', (tester) async {
      final handle = tester.ensureSemantics();
      List<StratumBar> many(int count) => [
        for (var i = 0; i < count; i++) StratumBar(label: 'd$i', value: i),
      ];
      await tester.pumpWidget(themedHost(_chart(many(31))));
      expect(chartReadingPoints(tester), hasLength(31));

      await tester.pumpWidget(themedHost(_chart(many(40))));
      final runs = chartReadingPoints(tester);
      expect(runs, hasLength(32));
      expect(runs.first, 'd0 to d0, low 0, high 0, last 0');
      expect(runs, everyElement(contains(' to ')));
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: each bar node sits '
        'over its own slot of the plot', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumBar(label: 'a', value: 1),
            StratumBar(label: 'b', value: 2),
            StratumBar(label: 'c', value: 3),
            StratumBar(label: 'd', value: 4),
          ]),
        ),
      );
      final plot = tester.getRect(find.byType(BarChart));

      for (final (index, label) in ['a, 1', 'b, 2', 'c, 3', 'd, 4'].indexed) {
        final node = chartReadingRect(tester, label);
        expect(node.left, closeTo(plot.left + index * plot.width / 4, 1));
        expect(node.width, closeTo(plot.width / 4, 1));
        expect(node.height, closeTo(plot.height, 1));
      }
      handle.dispose();
    });

    testWidgets('chart reads a summary and its points: right to left puts '
        'the first bar node at the right and keeps the reading order', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(const [
            StratumBar(label: 'Mon', value: 4),
            StratumBar(label: 'Tue', value: 9),
          ]),
          textDirection: TextDirection.rtl,
        ),
      );

      expect(chartReadingPoints(tester), ['Mon, 4', 'Tue, 9']);
      expect(
        chartReadingRect(tester, 'Mon, 4').center.dx,
        greaterThan(chartReadingRect(tester, 'Tue, 9').center.dx),
      );
      handle.dispose();
    });

    testWidgets('formatValue text reads in semantics: the latest value and '
        'every point read the formatted text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_chart(bars, formatValue: (value) => '$value orders')),
      );

      expect(chartReadingLabel(tester), endsWith('Latest 9 orders'));
      expect(chartReadingPoints(tester), ['Mon, 4 orders', 'Tue, 9 orders']);
      handle.dispose();
    });

    test('an empty chart label or type label asserts', () {
      expect(
        () => StratumBarChart(
          bars: const [],
          from: _from,
          to: _to,
          semanticsLabel: '',
        ),
        throwsAssertionError,
      );
      expect(
        () => StratumBarChart(
          bars: const [],
          from: _from,
          to: _to,
          chartTypeLabel: '',
        ),
        throwsAssertionError,
      );
    });
  });

  group('StratumBarChart accessibility gate', () {
    const bars = [
      StratumBar(label: 'Mon', value: 4),
      StratumBar(label: 'Tue', value: 9),
    ];

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_chart(bars)));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('screen reader: one image node reads the summary over its '
        'points', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart(bars)));

      expect(
        chartReadingNode(tester),
        matchesSemantics(
          isImage: true,
          label: 'Bar chart, Jan 1, 2026 to Jan 7, 2026, Latest 9',
        ),
      );
      expect(chartReadingPoints(tester), ['Mon, 4', 'Tue, 9']);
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
        await tester.pumpWidget(_pageHost(_chart(bars), theme: theme));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: painted bar chart text holds the '
        'text floor', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark!,
        defaultThemeSet.highContrastLight!,
        defaultThemeSet.highContrastDark!,
      ];
      for (final theme in themes) {
        final page = theme.color.background.defaults.normal;
        await tester.pumpWidget(
          _pageHost(
            SizedBox(
              width: 400,
              child: StratumBarChart(
                bars: bars,
                from: _from,
                to: _to,
                today: DateTime(2026, 1, 4),
              ),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final chart = find.byType(StratumBarChart);

        expect(paintedTextRatios(page, within: chart), isNotEmpty);
        expectListedTextGapRatios(theme);
        expect(
          lowContrastText(page, within: chart, except: listedTextGaps(theme)),
          isEmpty,
        );
      }
    });

    testWidgets('color-only meaning: under high contrast each bar reads its '
        'label and value and the dates show as text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _chart(bars),
              const StratumChartLegend(label: 'Orders', value: '13'),
            ],
          ),
        ),
      );

      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Jan 1, 2026'), findsNWidgets(2));
      expect(find.text('Jan 7, 2026'), findsNWidgets(2));
      expect(chartReadingPoints(tester), ['Mon, 4', 'Tue, 9']);
      handle.dispose();
    });

    testWidgets('theme look: the bar color follows the theme', (tester) async {
      Future<Color?> rod(StratumThemeData theme) async {
        await tester.pumpWidget(themedHost(_chart(bars), theme: theme));
        return _rod(
          tester.widget<BarChart>(find.byType(BarChart)).data,
          0,
        ).color;
      }

      final light = await rod(defaultThemeSet.light);
      final dark = await rod(defaultThemeSet.dark!);

      expect(light, isNot(dark));
    });

    testWidgets('custom style: a passed field shows and the rest keep the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(themedHost(_chart(bars)));
      final plain = tester.getSize(find.byType(StratumBarChart));
      await tester.pumpWidget(
        themedHost(
          _chart(bars, customStyle: const WidgetStyle(backgroundColor: custom)),
        ),
      );

      final root = find
          .descendant(
            of: find.byType(StratumBarChart),
            matching: find.byWidgetPredicate(
              (box) => box is DecoratedBox && box.decoration is StyleDecoration,
            ),
          )
          .first;
      expect(
        (tester.widget<DecoratedBox>(root).decoration as StyleDecoration).color,
        custom,
      );
      expect(tester.getSize(find.byType(StratumBarChart)), plain);
    });
  });

  group('a threshold', () {
    const zeroToEight = [
      StratumBar(label: 'a', value: 0),
      StratumBar(label: 'b', value: 8),
    ];
    Future<List<String?>> numbersWith(
      WidgetTester tester,
      StratumChartThreshold threshold,
    ) async {
      await tester.pumpWidget(
        themedHost(_chart(zeroToEight, threshold: threshold)),
      );
      return [
        for (final row in tester.widgetList<ChartEstimateLine>(
          find.byType(ChartEstimateLine),
        ))
          row.number,
      ];
    }

    testWidgets('a threshold outside the values widens the range by whole '
        'ticks', (tester) async {
      expect(
        await numbersWith(tester, const StratumChartThreshold(value: 12)),
        ['0', '5', '10', '15'],
      );
      expect(
        await numbersWith(tester, const StratumChartThreshold(value: -4)),
        ['-10', '-5', '0', '5', '10'],
      );
      expect(
        tester.getSize(find.byType(StratumBarChart)).height,
        const StratumChartMetrics().defaultHeightOf(
          StratumChartLayout.full,
          isMirrored: true,
        ),
      );
    });

    testWidgets('a threshold that is not finite, a chart with no data, and a '
        'loading chart draw none', (tester) async {
      final handle = tester.ensureSemantics();
      const threshold = StratumChartThreshold(value: 12, label: 'Limit');
      await tester.pumpWidget(
        themedHost(_chart(zeroToEight, threshold: threshold)),
      );
      expect(find.byType(ChartThresholdLine), findsOneWidget);

      for (final (chart, reading) in [
        (
          _chart(
            zeroToEight,
            threshold: const StratumChartThreshold(
              value: double.infinity,
              label: 'Limit',
            ),
          ),
          'Bar chart, Jan 1, 2026 to Jan 7, 2026, Latest 8',
        ),
        (_chart(const [], threshold: threshold), 'No data'),
        (_chart(zeroToEight, threshold: threshold, loading: true), 'Loading'),
      ]) {
        await tester.pumpWidget(themedHost(chart));
        expect(find.byType(ChartThresholdLine), findsNothing);
        expect(chartReadingLabel(tester), reading);
      }
      handle.dispose();
    });

    for (final (language, summary, word) in [
      ('en', 'Bar chart, Jan 1, 2026 to Jan 7, 2026, Latest 8', 'Threshold'),
      ('th', 'แผนภูมิแท่ง, 1 ม.ค. 2569 ถึง 7 ม.ค. 2569, ล่าสุด 8', 'เกณฑ์'),
    ]) {
      testWidgets('the summary ends with the threshold in $language', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        Future<String> reading(Widget chart) async {
          await tester.pumpWidget(themedHost(chartInLocale(language, chart)));
          await tester.pump();
          return chartReadingLabel(tester);
        }

        const bare = StratumChartThreshold(value: 250);
        expect(
          await reading(_chart(zeroToEight, threshold: bare)),
          '$summary, $word 250',
        );
        expect(
          await reading(
            _chart(zeroToEight, threshold: bare, thresholdLabel: 'Limit'),
          ),
          '$summary, Limit 250',
        );
        expect(
          await reading(
            _chart(
              zeroToEight,
              threshold: const StratumChartThreshold(
                value: 250,
                label: 'Auto top-up',
              ),
              thresholdLabel: 'Limit',
            ),
          ),
          '$summary, Auto top-up',
        );
        expect(
          await reading(
            _chart(
              zeroToEight,
              threshold: bare,
              formatValue: (value) => '$value kg',
            ),
          ),
          '$summary kg, $word 250 kg',
        );
        handle.dispose();
      });
    }

    test('an empty threshold label asserts', () {
      expect(
        () => _chart(zeroToEight, thresholdLabel: ''),
        throwsAssertionError,
      );
    });
  });

  testWidgets(
    'a bar that is read hands the app its label and its amounts in the '
    'colors drawn',
    (tester) async {
      final heard = <StratumChartHit?>[];
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: StratumBarChart(
              bars: const [
                StratumBar(label: 'Apr', value: 1),
                StratumBar(
                  label: 'May',
                  value: 7,
                  downValue: 4,
                  downColor: ColorEnum.orange,
                ),
              ],
              from: DateTime(2026, 4),
              to: DateTime(2026, 5, 31),
              seriesLabel: 'Income',
              downSeriesLabel: 'Expense',
              color: ColorEnum.green,
              onHighlightChanged: heard.add,
            ),
          ),
        ),
      );
      final plot = tester.getRect(find.byType(BarChart));

      await tester.tapAt(plot.topRight - const Offset(5, -5));

      expect(heard, const [
        StratumChartHit(
          place: StratumChartPlace.bar(1),
          label: 'May',
          values: [
            StratumChartHitValue(
              seriesIndex: 0,
              seriesLabel: 'Income',
              index: 1,
              value: 7,
              color: ColorEnum.green,
            ),
            StratumChartHitValue(
              seriesIndex: 1,
              seriesLabel: 'Expense',
              index: 1,
              value: 4,
              color: ColorEnum.orange,
            ),
          ],
        ),
      ]);
    },
  );

  group('data motion', () {
    final theme = motionTheme(normal: const Duration(milliseconds: 400));

    Widget host(List<num> values, {bool reduced = false, DateTime? today}) =>
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: themedHost(
            SizedBox(
              width: 400,
              child: StratumBarChart(
                bars: [
                  for (final value in values)
                    StratumBar(label: 'a', value: value),
                ],
                from: _from,
                to: _to,
                today: today,
              ),
            ),
            theme: theme,
          ),
        );

    double todayY(WidgetTester tester) =>
        tester.widget<ChartTodayMarker>(find.byType(ChartTodayMarker)).baseline;

    testWidgets('data change animates on the normal level', (tester) async {
      await tester.pumpWidget(host([1, 2, 3]));
      await tester.pumpWidget(host([3, 2, 1]));

      final engine = tester.widget<BarChart>(find.byType(BarChart));
      expect(engine.duration, const Duration(milliseconds: 400));
      expect(engine.curve, Curves.easeInOutSine);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 201));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('first build draws at once', (tester) async {
      await tester.pumpWidget(host([1, 2, 3], today: _to));

      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('data change jumps with reduced motion', (tester) async {
      await tester.pumpWidget(host([1, 2, 3], reduced: true));
      await tester.pumpWidget(host([3, 2, 1], reduced: true));

      expect(
        tester.widget<BarChart>(find.byType(BarChart)).duration,
        Duration.zero,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('today marker follows the zero row of the data change', (
      tester,
    ) async {
      final today = DateTime(2026, 1, 4);
      await tester.pumpWidget(host([1, 2, 3], today: today));
      final before = todayY(tester);
      await tester.pumpWidget(host([-4, 2, 3], today: today));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final during = todayY(tester);
      await tester.pump(const Duration(milliseconds: 201));
      final after = todayY(tester);

      expect(during, isNot(closeTo(before, 0.001)));
      expect(during, isNot(closeTo(after, 0.001)));
      expect(after, isNot(closeTo(before, 0.001)));
    });

    testWidgets('data change takes the curve of the theme', (tester) async {
      final themed = motionTheme(
        normal: const Duration(milliseconds: 400),
        standard: const StratumNamedCurve('easeOutCubic'),
      );
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: StratumBarChart(
              bars: const [StratumBar(label: 'a', value: 1)],
              from: _from,
              to: _to,
            ),
          ),
          theme: themed,
        ),
      );

      expect(
        tester.widget<BarChart>(find.byType(BarChart)).curve,
        Curves.easeOutCubic,
      );
    });

    testWidgets('marker toggled in the pump of a data change keeps the '
        'engine animating', (tester) async {
      await tester.pumpWidget(host([1, 2, 3]));
      final engine = tester.element(find.byType(BarChart));
      await tester.pumpWidget(host([3, 2, 1], today: DateTime(2026, 1, 4)));

      expect(tester.element(find.byType(BarChart)), same(engine));
      await tester.pumpWidget(host([1, 2, 3]));
      expect(tester.element(find.byType(BarChart)), same(engine));
    });

    testWidgets('today marker jumps with reduced motion', (tester) async {
      final today = DateTime(2026, 1, 4);
      await tester.pumpWidget(host([1, 2, 3], reduced: true, today: today));
      final before = todayY(tester);
      await tester.pumpWidget(host([-4, 2, 3], reduced: true, today: today));

      expect(todayY(tester), isNot(closeTo(before, 0.001)));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
