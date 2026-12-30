import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_point_label.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_compare_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_loading_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_point_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_threshold_line.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_today_marker.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_drawn_rods.dart';
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';

final _from = DateTime(2026, 1, 1);
final _to = DateTime(2026, 1, 11);

/// The radius of the dot a one-point series draws, stroke included.
const _dotRadius = 4.5;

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
  bool? showDiff,
  bool loading = false,
  String? loadingLabel,
  String? noDataLabel,
  String? chartTypeLabel,
  String? semanticsLabel,
  String? upLabel,
  String? downLabel,
  String Function(num value)? formatValue,
  StratumChartThreshold? threshold,
  String? thresholdLabel,
  DateTime? from,
  DateTime? to,
  DateTime? today,
  StratumLineCurve curve = StratumLineCurve.linear,
  bool showDots = false,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    curve: curve,
    showDots: showDots,
    today: today,
    chartTypeLabel: chartTypeLabel,
    semanticsLabel: semanticsLabel,
    upLabel: upLabel,
    downLabel: downLabel,
    formatValue: formatValue,
    threshold: threshold,
    thresholdLabel: thresholdLabel,
    series: series,
    from: from ?? _from,
    to: to ?? _to,
    compareValue: compareValue,
    showDiff: showDiff ?? compareValue != null,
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

const _pinnedWords = r'+$1,000 auto top-up';

/// Points of [values], one a day, with [label] pinned to the one at [pinned].
StratumLineSeries _pinnedSeries(
  List<num> values, {
  required int pinned,
  StratumChartPointLabel label = const StratumChartPointLabel(
    text: _pinnedWords,
  ),
}) => StratumLineSeries(
  points: [
    for (final (day, value) in values.indexed)
      _point(day, value).copyWith(pinnedLabel: day == pinned ? label : null),
  ],
  color: ColorEnum.brand,
);

/// The dots the pinned labels draw.
Finder _pinnedDots() => find.descendant(
  of: find.byType(ChartPointLabels),
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter != null,
  ),
);

/// The place on screen of the point [day] days in with [value].
Offset _pointAt(WidgetTester tester, double day, num value) =>
    Offset(_dayX(tester, day), _tipY(tester, value));

/// A chart drawing every text it owns: numbers, both date rows, the today
/// node, and the change beside the compare marker.
Widget _chartWithAllText(List<StratumLineSeries> series) =>
    _chart(series, compareValue: 4, today: DateTime(2026, 1, 6));

/// The theme and hue pairs whose line sits under 3:1 on the page.
const _pageFailures = <String>{};

/// The arrow the compare marker draws, not its text.
Finder _arrowFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      widget.painter.runtimeType.toString() == '_ArrowPainter',
);

/// The percent text of the compare marker.
Finder _textFinder() => find.descendant(
  of: find.byType(StratumChartArrowDiff),
  matching: find.byType(Text),
);

/// Expects the marker's text, and its arrow when one draws, inside the plot.
void _expectMarkerInPlot(WidgetTester tester, {String? reason}) {
  expect(_textFinder(), findsOneWidget, reason: reason);
  final plot = tester.getRect(find.byType(LineChart)).inflate(0.5);
  for (final finder in [_textFinder(), _arrowFinder()]) {
    for (final element in finder.evaluate()) {
      final drawn = tester.getRect(
        find.byElementPredicate((e) => e == element),
      );
      expect(plot.contains(drawn.topLeft), isTrue, reason: '$reason $drawn');
      expect(
        plot.contains(drawn.bottomRight),
        isTrue,
        reason: '$reason $drawn',
      );
    }
  }
}

/// The percent's face in this file. The engine keeps a loaded font for every
/// later test file of a shard, so no theme may name it.
const _digitFamily = 'GeistLineChart';

/// Draws the percent's face in a real font for this file's tests, since the
/// test font paints its digits below the baseline.
void _useRealDigitFont() {
  final saved = GoogleFontsLookup.family;
  setUpAll(() async {
    final bytes = File('test/fixtures/fonts/Inter-Regular.ttf')
        .readAsBytesSync();
    final loader = FontLoader(_digitFamily)
      ..addFont(Future.syncValue(ByteData.sublistView(bytes)));
    await loader.load();
    GoogleFontsLookup.family =
        (name, {required weight, required style, required opticalCenter}) =>
            name == 'Geist'
            ? _digitFamily
            : saved(
                name,
                weight: weight,
                style: style,
                opticalCenter: opticalCenter,
              );
    // Drops the styles resolved before the swap, and below those it resolved.
    PatchedFontMetrics.clear();
  });
  tearDownAll(() {
    GoogleFontsLookup.family = saved;
    PatchedFontMetrics.clear();
  });
}

/// The box on screen of the pixels the percent's digits paint.
Future<Rect> _paintedDigits(WidgetTester tester) async {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: _textFinder(), matching: find.byType(RichText)),
  );
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: TextDirection.ltr,
    textScaler: paragraph.textScaler,
  )..layout();
  // Drawn large, so a pixel's rounding does not move the box.
  const zoom = 8;
  final width = painter.width.ceil() * zoom;
  final height = painter.height.ceil() * zoom;
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder)..scale(zoom.toDouble()), Offset.zero);
  final bytes = await tester.runAsync(() async {
    final image = await recorder.endRecording().toImage(width, height);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  });
  painter.dispose();
  Rect? ink;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (bytes![(y * width + x) * 4 + 3] < 128) continue;
      final pixel = Rect.fromLTWH(x / zoom, y / zoom, 1 / zoom, 1 / zoom);
      ink = ink?.expandToInclude(pixel) ?? pixel;
    }
  }
  return ink!.shift(tester.getTopLeft(_textFinder()));
}

/// Expects the middle of every painted line over 1 px from the painted
/// digits, so a 2 px line never meets them.
Future<void> _expectTextClearOfLine(
  WidgetTester tester, {
  String? reason,
}) async {
  final plot = tester.getRect(find.byType(LineChart));
  final data = tester.widget<LineChart>(find.byType(LineChart)).data;
  final isRtl =
      Directionality.of(tester.element(find.byType(StratumLineChart))) ==
      TextDirection.rtl;
  Offset onScreen(FlSpot spot) => Offset(
    plot.left + (isRtl ? 1 - spot.x : spot.x) * plot.width,
    plot.top + (data.maxY - spot.y) / (data.maxY - data.minY) * plot.height,
  );
  final kept = (await _paintedDigits(tester)).inflate(1.4);
  for (final line in data.lineBarsData) {
    final points = line.spots.map(onScreen).toList();
    for (var i = 1; i < points.length; i++) {
      for (var step = 0; step <= 500; step++) {
        final point = Offset.lerp(points[i - 1], points[i], step / 500)!;
        expect(kept.contains(point), isFalse, reason: '$reason at $point');
      }
    }
  }
}

/// Expects the arrow's foot on the level [foot] and its tip on the level
/// [tip], both on screen, with the flat foot painted at the [foot] end.
void _expectArrow(
  WidgetTester tester, {
  required double foot,
  required double tip,
  String? reason,
}) {
  final drawn = tester.getRect(_arrowFinder());
  final rises = tip < foot;
  expect(drawn.top, closeTo(rises ? tip : foot, 0.5), reason: reason);
  expect(drawn.bottom, closeTo(rises ? foot : tip, 0.5), reason: reason);
  final footTop = rises ? drawn.height - 1 : 0.0;
  final color = rises
      ? fakeTheme.color.icon.color.positive
      : fakeTheme.color.icon.color.negative;
  expect(
    tester.renderObject(_arrowFinder()),
    paints..something((method, arguments) {
      if (method != #drawRect) return false;
      final rect = arguments[0] as Rect;
      return (rect.top - footTop).abs() < 0.01 &&
          (rect.height - 1).abs() < 0.01 &&
          (arguments[1] as Paint).color.toARGB32() == color.toARGB32();
    }),
    reason: reason,
  );
}

/// What the plot engine paints now, in screen coordinates.
class _PaintedPlot {
  new(WidgetTester tester) {
    final box = tester.renderObject<RenderBox>(
      find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == 'LineChartLeaf',
      ),
    );
    final canvas = TestRecordingCanvas();
    box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
    toLocal = box.globalToLocal;
    for (final call in canvas.invocations) {
      final arguments = call.invocation.positionalArguments;
      switch (call.invocation.memberName) {
        case #drawPath:
          final path = arguments[0] as Path;
          final paint = arguments[1] as Paint;
          if (paint.style == PaintingStyle.stroke) {
            line.addAll(_along(path).map(box.localToGlobal));
          } else if (paint.blendMode == BlendMode.srcOver) {
            // Any other mode clears the part past the baseline.
            fills.add(path);
          }
        case #drawCircle:
          circles.add((
            center: box.localToGlobal(arguments[0] as Offset),
            radius: arguments[1] as double,
            paint: arguments[2] as Paint,
          ));
      }
    }
  }

  late final Offset Function(Offset) toLocal;

  /// Points under half a px apart along every line.
  final List<Offset> line = [];
  final List<Path> fills = [];
  final List<({Offset center, double radius, Paint paint})> circles = [];

  static Iterable<Offset> _along(Path path) sync* {
    for (final metric in path.computeMetrics()) {
      final steps = (metric.length * 2).ceil();
      for (var step = 0; step <= steps; step++) {
        yield metric
            .getTangentForOffset(metric.length * step / steps)!
            .position;
      }
    }
  }

  /// Expects every line at [x] to stand at the height [y].
  void expectLineAt(double x, double y, {double within = 0.1, String? reason}) {
    final there = line.where((point) => (point.dx - x).abs() < 0.5);
    expect(there, isNotEmpty, reason: reason);
    for (final point in there) {
      expect(point.dy, closeTo(y, within), reason: reason);
    }
  }

  bool fillsAt(Offset point) =>
      fills.any((path) => path.contains(toLocal(point)));

  double get left => line.map((point) => point.dx).reduce(math.min);
  double get right => line.map((point) => point.dx).reduce(math.max);
}

/// The x on screen of a place [days] after the start of the eleven days.
double _dayX(WidgetTester tester, double days) {
  final plot = tester.getRect(find.byType(LineChart));
  final isRtl =
      Directionality.of(tester.element(find.byType(StratumLineChart))) ==
      TextDirection.rtl;
  return plot.left + (isRtl ? 1 - days / 11 : days / 11) * plot.width;
}

/// The y on screen of [value] on the chart's plot.
double _tipY(WidgetTester tester, num value) {
  final data = tester.widget<LineChart>(find.byType(LineChart)).data;
  final plot = tester.getRect(find.byType(LineChart));
  return plot.top + (data.maxY - value) / (data.maxY - data.minY) * plot.height;
}

/// The height of the compare marker, its percent text, at [scale] times the
/// text size, measured under the same host a chart draws in.
Future<double> _markerHeight(WidgetTester tester, {double scale = 1}) async {
  late double height;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: themedHost(
        Builder(
          builder: (context) {
            height = ChartCompareMarker.heightAt(context);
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
          gap = StratumTheme.of(context).space.sm;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return gap;
}

void main() {
  _useRealDigitFont();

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
        tester.getCenter(_arrowFinder()).dx,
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

    testWidgets('the arrow runs from the first value of the first series to '
        'its last one', (tester) async {
      for (final (values, start, last) in [
        ([2, 9, 6], 2, 6),
        ([8, 2, 5], 8, 5),
      ]) {
        await tester.pumpWidget(
          themedHost(_chart([_series(values)], showDiff: true)),
        );
        await tester.pumpAndSettle();

        _expectArrow(
          tester,
          foot: _tipY(tester, start),
          tip: _tipY(tester, last),
          reason: '$values',
        );
      }
    });

    testWidgets('the arrow runs from a compare value inside or outside the '
        'range of the line, and the axis takes it in', (tester) async {
      for (final compare in [2, 8, 20, -10]) {
        await tester.pumpWidget(
          themedHost(
            _chart([
              _series([4, 6, 5]),
            ], compareValue: compare),
          ),
        );
        await tester.pumpAndSettle();
        final data = tester.widget<LineChart>(find.byType(LineChart)).data;

        expect(data.maxY, greaterThanOrEqualTo(compare));
        expect(data.minY, lessThanOrEqualTo(compare));
        _expectArrow(
          tester,
          foot: _tipY(tester, compare),
          tip: _tipY(tester, 5),
          reason: 'compare $compare',
        );
        _expectMarkerInPlot(tester, reason: 'compare $compare');
      }
    });

    testWidgets('one point measures its change from the compare value and '
        'keeps the percent off its dot', (tester) async {
      for (final (compare, percent) in [(10, 50), (20, -25)]) {
        for (final day in [0, 5, 10]) {
          for (final layout in StratumChartLayout.values) {
            for (final direction in TextDirection.values) {
              await tester.pumpWidget(
                themedHost(
                  SizedBox(
                    width: 400,
                    child: StratumLineChart(
                      series: [
                        StratumLineSeries(
                          points: [_point(day, 15)],
                          color: ColorEnum.brand,
                        ),
                      ],
                      from: _from,
                      to: _to,
                      layout: layout,
                      compareValue: compare,
                      showDiff: true,
                    ),
                  ),
                  textDirection: direction,
                ),
              );
              await tester.pumpAndSettle();
              final reason = '$compare, day $day, $layout, $direction';

              expect(tester.takeException(), isNull, reason: reason);
              _expectMarkerInPlot(tester, reason: reason);
              expect(
                tester
                    .widget<StratumChartArrowDiff>(
                      find.byType(StratumChartArrowDiff),
                    )
                    .percent,
                percent,
                reason: reason,
              );
              _expectArrow(
                tester,
                foot: _tipY(tester, compare),
                tip: _tipY(tester, 15),
                reason: reason,
              );
              final plot = tester.getRect(find.byType(LineChart));
              final along = day / 11;
              final dot = Offset(
                plot.left +
                    (direction == TextDirection.rtl ? 1 - along : along) *
                        plot.width,
                _tipY(tester, 15),
              );
              expect(
                (await _paintedDigits(tester))
                    .overlaps(Rect.fromCircle(center: dot, radius: _dotRadius)),
                isFalse,
                reason: reason,
              );
            }
          }
        }
      }
    });

    testWidgets('a change too short for the head and the foot of the arrow '
        'keeps its signed percent with no arrow', (tester) async {
      // Each last value is the far end of its line on the percent's side.
      for (final (values, side, sign) in [
        ([0, 4, 5], 1, '+'),
        ([10, 6, 5], -1, '\u2212'),
      ]) {
        Widget chart(num compare) =>
            themedHost(_chart([_series(values)], compareValue: compare));
        await tester.pumpWidget(chart(5 - side * 0.01));
        await tester.pumpAndSettle();
        final data = tester.widget<LineChart>(find.byType(LineChart)).data;
        final unit =
            (data.maxY - data.minY) /
            tester.getRect(find.byType(LineChart)).height;

        await tester.pumpWidget(chart(5 - side * 8 * unit));
        await tester.pumpAndSettle();
        _expectArrow(
          tester,
          foot: _tipY(tester, 5 - side * 8 * unit),
          tip: _tipY(tester, 5),
          reason: sign,
        );

        await tester.pumpWidget(chart(5 - side * 3 * unit));
        await tester.pumpAndSettle();
        final tip = _tipY(tester, 5);
        final text = tester.getRect(_textFinder());

        expect(_arrowFinder(), findsNothing, reason: sign);
        expect(tester.widget<Text>(_textFinder()).data, startsWith(sign));
        expect(
          side > 0 ? tip - text.bottom : text.top - tip,
          closeTo(0, 0.5),
          reason: sign,
        );
      }
    });

    testWidgets('right to left and twice the text size keep the foot and the '
        'tip on their values', (tester) async {
      for (final scale in [1.0, 2.0]) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: themedHost(
                _chart([
                  _series([2, 9, 6]),
                ], showDiff: true),
                textDirection: direction,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final plot = tester.getRect(find.byType(LineChart));
          final along = plot.width * (2 / 11);
          final reason = '$direction scale $scale';

          _expectArrow(
            tester,
            foot: _tipY(tester, 2),
            tip: _tipY(tester, 6),
            reason: reason,
          );
          expect(
            tester.getCenter(_arrowFinder()).dx,
            closeTo(
              direction == TextDirection.ltr
                  ? plot.left + along
                  : plot.right - along,
              0.5,
            ),
            reason: reason,
          );
        }
      }
    });

    testWidgets('the percent never crosses a line, however the lines run '
        'under it', (tester) async {
      StratumLineSeries days(List<(int, num)> points) => StratumLineSeries(
        points: [for (final (day, value) in points) _point(day, value)],
        color: ColorEnum.brand,
      );
      final cases = <(String, List<StratumLineSeries>, num?)>[
        (
          'a last point below an earlier peak',
          [
            days([(0, 24), (9, 40), (10, 36)]),
          ],
          null,
        ),
        (
          'a steep last rise',
          [
            days([(0, 24), (9, 24), (10, 40)]),
          ],
          null,
        ),
        (
          'a fall',
          [
            days([(0, 40), (9, 8), (10, 30)]),
          ],
          null,
        ),
        (
          'no change',
          [
            days([(0, 36), (9, 40), (10, 36)]),
          ],
          null,
        ),
        (
          'a second line over the first',
          [
            days([(0, 10), (10, 20)]),
            days([(0, 30), (10, 24)]),
          ],
          null,
        ),
        (
          'a last value at the top tick',
          [
            days([(0, 2), (10, 40)]),
          ],
          null,
        ),
        (
          'a fall to near zero',
          [
            days([(0, 40), (10, 1)]),
          ],
          null,
        ),
        (
          'a fall below zero',
          [
            days([(0, 10), (10, -20)]),
          ],
          null,
        ),
      ];
      for (final scale in [1.0, 2.0]) {
        for (final layout in StratumChartLayout.values) {
          for (final direction in TextDirection.values) {
            for (final (name, series, compare) in cases) {
              await tester.pumpWidget(
                MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                  child: themedHost(
                    SizedBox(
                      width: 400,
                      child: StratumLineChart(
                        series: series,
                        from: _from,
                        to: _to,
                        layout: layout,
                        compareValue: compare,
                        showDiff: true,
                      ),
                    ),
                    textDirection: direction,
                  ),
                ),
              );
              await tester.pumpAndSettle();
              final reason = '$name, $layout, $direction, scale $scale';

              expect(tester.takeException(), isNull, reason: reason);
              await _expectTextClearOfLine(tester, reason: reason);
              _expectMarkerInPlot(tester, reason: reason);
              final values = [for (final p in series.first.points) p.value];
              if (_arrowFinder().evaluate().isNotEmpty) {
                _expectArrow(
                  tester,
                  foot: _tipY(tester, values.first),
                  tip: _tipY(tester, values.last),
                  reason: reason,
                );
              }
            }
          }
        }
      }
    });

    testWidgets('room for the percent adds whole steps to the axis, never a '
        'coarser one', (tester) async {
      // A compact chart draws 0, 5, 10; a fresh tick run past 10 would jump
      // to 20 and halve the line.
      Future<LineChartData> drawn({required bool showDiff}) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 400,
              child: StratumLineChart(
                series: [
                  _series([2, 9]),
                ],
                from: _from,
                to: _to,
                layout: StratumChartLayout.compact,
                showDiff: showDiff,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.widget<LineChart>(find.byType(LineChart)).data;
      }

      final plain = await drawn(showDiff: false);
      final marked = await drawn(showDiff: true);

      expect(plain.maxY, 10);
      expect(marked.maxY, 15);
      expect(marked.minY, plain.minY);
    });

    testWidgets('a short chart over values below zero gives up date rows so '
        'the percent clears the line on a symmetric axis', (tester) async {
      for (final scale in [1.0, 2.0]) {
        for (final values in [
          [-10, 10],
          [10, -10],
        ]) {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: themedHost(
                SizedBox(
                  width: 400,
                  child: StratumLineChart(
                    series: [_series(values)],
                    from: _from,
                    to: _to,
                    layout: StratumChartLayout.compact,
                    customHeight: 100,
                    showDiff: true,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final reason = '$values scale $scale';
          final data = tester.widget<LineChart>(find.byType(LineChart)).data;
          final text = tester.getRect(_textFinder());
          final arrow = tester.getRect(_arrowFinder());

          expect(tester.takeException(), isNull, reason: reason);
          expect(data.minY, -data.maxY, reason: reason);
          await _expectTextClearOfLine(tester, reason: reason);
          _expectMarkerInPlot(tester, reason: reason);
          _expectArrow(
            tester,
            foot: _tipY(tester, values.first),
            tip: _tipY(tester, values.last),
            reason: reason,
          );
          expect(
            values.last > values.first
                ? arrow.top - text.bottom
                : text.top - arrow.bottom,
            greaterThanOrEqualTo(-0.5),
            reason: reason,
          );
        }
      }
    });

    testWidgets('a compact chart whose box of percent fits above the tip '
        'keeps its axis, the percent starting at the tip', (tester) async {
      // A month of revenue that ends on its peak, 8.4 on a 0 to 10 axis.
      const revenue = <int, num>{
        0: 3.3,
        1: 5,
        2: 3.1,
        4: 4.2,
        5: 1.4,
        7: 2.2,
        8: 1.4,
        9: 2.2,
        10: 5.8,
        11: 5.8,
        12: 5.8,
        14: 3,
        15: 3.9,
        16: 2.2,
        17: 5.8,
        19: 3.9,
        20: 4.4,
        22: 4.4,
        23: 4.5,
        24: 2.2,
        26: 5.7,
        28: 3.5,
        30: 8.4,
      };
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 300,
            child: StratumLineChart(
              layout: StratumChartLayout.compact,
              series: [
                StratumLineSeries(
                  points: [
                    for (final MapEntry(key: day, :value) in revenue.entries)
                      StratumLinePoint(
                        date: DateTime(2025, 3, 1 + day),
                        value: value,
                      ),
                  ],
                  color: ColorEnum.blue,
                ),
              ],
              from: DateTime(2025, 3),
              to: DateTime(2025, 3, 31),
              showDiff: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final data = tester.widget<LineChart>(find.byType(LineChart)).data;

      expect((data.minY, data.maxY), (0, 10));
      expect(
        tester.getRect(_textFinder()).bottom,
        closeTo(_tipY(tester, 8.4), 0.5),
      );
      _expectMarkerInPlot(tester);
      await _expectTextClearOfLine(tester);
    });

    testWidgets('with a line across the tip end the percent sits at the foot '
        'end, and the axis takes no room for the tip', (tester) async {
      // A fall whose last line comes up from below, and the same upside down.
      for (final (values, rises) in [
        (<num>[6, -4, 10, -10, 2], false),
        (<num>[-6, 4, -10, 10, -2], true),
      ]) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: 300,
                child: StratumLineChart(
                  layout: StratumChartLayout.compact,
                  series: [_series(values)],
                  from: _from,
                  to: DateTime(2026, 1, 5),
                  showDiff: true,
                ),
              ),
              textDirection: direction,
            ),
          );
          await tester.pumpAndSettle();
          final reason = '$values $direction';
          final data = tester.widget<LineChart>(find.byType(LineChart)).data;
          final text = tester.getRect(_textFinder());
          final foot = _tipY(tester, values.first);

          expect((data.minY, data.maxY), (-10, 10), reason: reason);
          expect(
            rises ? text.top : text.bottom,
            closeTo(foot, 0.5),
            reason: reason,
          );
          _expectArrow(
            tester,
            foot: foot,
            tip: _tipY(tester, values.last),
            reason: reason,
          );
          await _expectTextClearOfLine(tester, reason: reason);
        }
      }
    });

    testWidgets('a rise whose line comes down from above takes the foot end on '
        'a one-sided axis', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([4, 10, 6]),
          ], showDiff: true),
        ),
      );
      await tester.pumpAndSettle();
      final data = tester.widget<LineChart>(find.byType(LineChart)).data;

      expect((data.minY, data.maxY), (0, 10));
      expect(tester.getRect(_textFinder()).top, closeTo(_tipY(tester, 4), 0.5));
      await _expectTextClearOfLine(tester);
    });

    testWidgets('with lines across both ends the percent takes the end it '
        'moves less from', (tester) async {
      StratumLineSeries flat(num value) => StratumLineSeries(
        points: [_point(0, value), _lastDayPoint(value)],
        color: ColorEnum.amber,
      );
      // A rise from 3 to 7: one line close past one end, two past the other.
      for (final (others, atFoot) in [
        ([flat(7.4), flat(2.6), flat(1.8)], false),
        ([flat(2.6), flat(7.4), flat(8.2)], true),
      ]) {
        await tester.pumpWidget(
          themedHost(
            _chart(
              [
                _series([3, 7]),
                ...others,
              ],
              showDiff: true,
              customHeight: 200,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final text = tester.getRect(_textFinder());
        final reason = 'at foot $atFoot';

        expect(
          atFoot ? text.top - _tipY(tester, 3) : _tipY(tester, 7) - text.bottom,
          greaterThan(1),
          reason: reason,
        );
        await _expectTextClearOfLine(tester, reason: reason);
      }
    });

    testWidgets('values too large to leave the percent room keep their range '
        'with no error', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([double.maxFinite / 2, double.maxFinite]),
          ], showDiff: true),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumChartArrowDiff), findsOneWidget);
    });

    testWidgets('room for the percent widens the range without a taller frame '
        'or a mirrored axis', (tester) async {
      Widget chart({required bool showDiff}) => themedHost(
        _chart([
          _series([40, 1]),
        ], showDiff: showDiff),
      );
      await tester.pumpWidget(chart(showDiff: false));
      final height = tester.getSize(find.byType(StratumLineChart)).height;

      await tester.pumpWidget(chart(showDiff: true));
      await tester.pumpAndSettle();
      final data = tester.widget<LineChart>(find.byType(LineChart)).data;

      expect(data.minY, lessThan(0));
      expect(data.minY, greaterThan(-data.maxY));
      expect(tester.getSize(find.byType(StratumLineChart)).height, height);
    });

    testWidgets("percent change sits at the arrow's tip end", (tester) async {
      // Compare, whether an arrow draws, and where the text sits against the
      // tip: above on a rise or no change, below on a fall.
      final cases = <(num, bool, String)>[
        (4, true, 'above'),
        (6, true, 'below'),
        (4.99999, false, 'above'),
      ];
      for (final (compare, hasArrow, place) in cases) {
        await tester.pumpWidget(
          themedHost(
            _chart([
              _series([0, 5, 5]),
            ], compareValue: compare),
          ),
        );
        await tester.pumpAndSettle();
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
          default:
            expect(text.top, greaterThanOrEqualTo(tip - 0.5));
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
          expect(tester.takeException(), isNull, reason: '$height $compare');
          expect(
            tester.getSize(find.byType(StratumLineChart)).height,
            height,
            reason: '$height $compare',
          );
          _expectMarkerInPlot(tester, reason: '$height $compare');
        }
      }
    });

    testWidgets('text scale: a frame shorter than the compare marker draws no '
        'marker and no overflow', (tester) async {
      for (final scale in [1.0, 2.0]) {
        final markerHeight = await _markerHeight(tester, scale: scale);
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
            _expectMarkerInPlot(tester, reason: reason);
          }
        }
      }
    });

    testWidgets('compare marker gives way in a parent that clamps the chart '
        'below the marker height', (tester) async {
      final markerHeight = await _markerHeight(tester);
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

      await pumpAt(8);
      expect(find.byType(StratumChartArrowDiff), findsNothing);

      await pumpAt(200);
      expect(find.byType(StratumChartArrowDiff), findsOneWidget);
      final first = tester.getRect(_arrowFinder());

      await pumpAt(8);
      expect(find.byType(StratumChartArrowDiff), findsNothing);

      await pumpAt(200);
      await tester.pumpAndSettle();
      expect(find.byType(StratumChartArrowDiff), findsOneWidget);
      expect(tester.getRect(_arrowFinder()), first);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a chart with a marker gives up a date row at the same height '
        'as one without', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([4, 10]),
          ], compareValue: 4),
        ),
      );
      final rowCost =
          tester.getSize(find.byType(ChartDateRow).first).height +
          await _dateRowGap(tester);
      // Both rows leave the plot under half the frame, one row does not.
      final height = rowCost * 3;

      for (final showDiff in [false, true]) {
        await tester.pumpWidget(
          themedHost(
            _chart(
              [
                _series([4, 10]),
              ],
              customHeight: height,
              showDiff: showDiff,
            ),
          ),
        );

        expect(tester.takeException(), isNull, reason: '$showDiff');
        expect(find.byType(ChartDateRow), findsOneWidget, reason: '$showDiff');
      }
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
          await tester.pumpAndSettle();

          _expectMarkerInPlot(tester, reason: '$name $direction');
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
        tester.getCenter(_arrowFinder()).dx,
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

    testWidgets('a chart draws no marker unless showDiff is set', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: StratumLineChart(
              series: [
                _series([2, 4, 5]),
              ],
              from: _from,
              to: _to,
              compareValue: 40,
            ),
          ),
        ),
      );

      expect(find.byType(StratumChartArrowDiff), findsNothing);
      expect(
        tester.widget<LineChart>(find.byType(LineChart)).data.maxY,
        lessThan(40),
      );
      expect(
        chartReadingNode(tester),
        matchesSemantics(
          isImage: true,
          label: 'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 5',
        ),
      );
      handle.dispose();
    });

    testWidgets('one point with no compare value, no point, or a start value '
        'of zero or one that is not finite, draws no marker', (tester) async {
      final cases = <(List<StratumLineSeries>, num?)>[
        (
          [
            _series([15]),
          ],
          null,
        ),
        (
          [
            _series([0, 15]),
          ],
          null,
        ),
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
          themedHost(_chart(series, compareValue: compare, showDiff: true)),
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
      expect(chartReadingLabel(tester), builtInLabelsOf(context).noDataLabel);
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
      expect(chartReadingLabel(tester), builtInLabelsOf(context).noDataLabel);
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

    testWidgets('loading chart with a negative value keeps the mirrored '
        'height', (tester) async {
      final series = [
        _series([-4, 2, 6]),
      ];
      await tester.pumpWidget(themedHost(_chart(series, loading: true)));
      expect(tester.getSize(find.byType(StratumLineChart)).height, 474);

      await tester.pumpWidget(themedHost(_chart(series)));
      expect(tester.getSize(find.byType(StratumLineChart)).height, 474);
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
          if (contrastRatio(line, page) < 3 &&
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
      final chart = find.byType(StratumLineChart);
      expect(paintedTextRatios(page, within: chart), hasLength(greaterThan(4)));
      expect(lowContrastText(page, within: chart), isEmpty);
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

    testWidgets('screen reader: with no compare value the summary reads the '
        'change from the first value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_chart([values], showDiff: true)));

      expect(
        chartReadingNode(tester),
        matchesSemantics(
          isImage: true,
          label:
              'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 5, '
              'Up 150.00 percent',
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the summary of one point reads the change '
        'from the compare value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([15]),
          ], compareValue: 10),
        ),
      );

      expect(
        chartReadingNode(tester),
        matchesSemantics(
          isImage: true,
          label:
              'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 15, '
              'Up 50.00 percent',
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the summary reads the change when the compare '
        'marker gives way', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_chart([values], compareValue: 4, customHeight: 8)),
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
        expectListedTextGapRatios(theme);
        expect(
          paintedTextRatios(page, within: find.byType(StratumLineChart)),
          hasLength(greaterThan(4)),
        );
        expect(
          lowContrastText(
            page,
            within: find.byType(StratumLineChart),
            except: listedTextGaps(theme),
          ),
          isEmpty,
        );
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
            matching: find.byWidgetPredicate(
              (box) => box is DecoratedBox && box.decoration is StyleDecoration,
            ),
          )
          .first;
      expect(
        (tester.widget<DecoratedBox>(root).decoration as StyleDecoration).color,
        custom,
      );
      expect(tester.getSize(find.byType(StratumLineChart)), plain);
    });
  });

  group('line in steps', () {
    testWidgets('a line keeps its curve and shows no dots by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: StratumLineChart(
              series: [
                _series([2, 6]),
              ],
              from: _from,
              to: _to,
            ),
          ),
        ),
      );
      final painted = _PaintedPlot(tester)
        ..expectLineAt(_dayX(tester, 0.5), _tipY(tester, 4), within: 3);

      expect(painted.circles, isEmpty);
    });

    testWidgets('a step line holds each value until the next point', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([2, 5, 4], showArea: true),
          ], curve: StratumLineCurve.step),
        ),
      );
      final painted = _PaintedPlot(tester);

      for (final (day, value) in [(0.9, 2), (1.5, 5), (9.0, 4)]) {
        final x = _dayX(tester, day);
        painted.expectLineAt(x, _tipY(tester, value), reason: 'day $day');
        expect(
          painted.fillsAt(Offset(x, _tipY(tester, value - 0.5))),
          isTrue,
          reason: 'filled under the line, day $day',
        );
        expect(
          painted.fillsAt(Offset(x, _tipY(tester, value + 0.5))),
          isFalse,
          reason: 'clear over the line, day $day',
        );
      }
      expect(painted.right, closeTo(_dayX(tester, 11), 0.5));
    });

    testWidgets('a step line stops at the end of a marked today', (
      tester,
    ) async {
      for (final (today, end) in [
        (DateTime(2026, 1, 6), 6.0),
        (DateTime(2026, 2, 6), 11.0),
      ]) {
        await tester.pumpWidget(
          themedHost(
            _chart(
              [
                _series([2, 5]),
              ],
              curve: StratumLineCurve.step,
              today: today,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          _PaintedPlot(tester).right,
          closeTo(_dayX(tester, end), 0.5),
          reason: '$today',
        );
      }
    });

    testWidgets('one point draws a flat line in steps', (tester) async {
      Widget chart({DateTime? today}) => themedHost(
        _chart(
          [
            StratumLineSeries(points: [_point(4, 15)], color: ColorEnum.brand),
          ],
          curve: StratumLineCurve.step,
          showDots: true,
          today: today,
        ),
      );
      await tester.pumpWidget(chart());
      final painted = _PaintedPlot(tester)
        ..expectLineAt(_dayX(tester, 8), _tipY(tester, 15));

      expect(painted.left, closeTo(_dayX(tester, 4), 0.5));
      expect(painted.right, closeTo(_dayX(tester, 11), 0.5));
      expect(painted.circles, isEmpty);

      await tester.pumpWidget(chart(today: DateTime(2026, 1, 2)));
      await tester.pumpAndSettle();
      expect(
        _PaintedPlot(tester).circles,
        isNotEmpty,
        reason: 'a point after today has no line to show it',
      );
    });

    testWidgets('the change marker of a step line stands at the end of the '
        'drawn line', (tester) async {
      for (final direction in TextDirection.values) {
        for (final (today, end) in [
          (null, 11.0),
          (DateTime(2026, 1, 11), 11.0),
          (DateTime(2026, 1, 6), 6.0),
        ]) {
          for (final values in [
            [24, 24, 24, 24, 40, 36],
            [40, 40, 40, 40, 8, 30],
          ]) {
            await tester.pumpWidget(
              themedHost(
                _chart(
                  [_series(values)],
                  curve: StratumLineCurve.step,
                  showDiff: true,
                  today: today,
                ),
                textDirection: direction,
              ),
            );
            await tester.pumpAndSettle();
            final reason = '$values, today $today, $direction';
            final plot = tester.getRect(find.byType(LineChart));

            expect(
              tester.getCenter(_arrowFinder()).dx,
              closeTo(
                _dayX(tester, end).clamp(plot.left + 3, plot.right - 3),
                0.5,
              ),
              reason: reason,
            );
            _expectArrow(
              tester,
              foot: _tipY(tester, values.first),
              tip: _tipY(tester, values.last),
              reason: reason,
            );
            final digits = (await _paintedDigits(tester)).inflate(1.4);
            expect(
              _PaintedPlot(tester).line.where(digits.contains),
              isEmpty,
              reason: reason,
            );
          }
        }
      }
    });

    testWidgets('right to left mirrors the steps', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([2, 5]),
          ], curve: StratumLineCurve.step),
          textDirection: TextDirection.rtl,
        ),
      );
      final plot = tester.getRect(find.byType(LineChart));

      _PaintedPlot(tester)
        ..expectLineAt(plot.right - plot.width * 0.9 / 11, _tipY(tester, 2))
        ..expectLineAt(plot.left + 1, _tipY(tester, 5));
    });

    testWidgets('dots stand at the changes in the color of the line', (
      tester,
    ) async {
      const values = [3, 3, 5, 5, 4];
      for (final (curve, days) in [
        (StratumLineCurve.step, [2, 4]),
        (StratumLineCurve.linear, [1, 2, 3, 4]),
      ]) {
        await tester.pumpWidget(
          themedHost(_chart([_series(values)], curve: curve, showDots: true)),
        );
        await tester.pumpAndSettle();
        final circles = _PaintedPlot(tester).circles;
        final context = tester.element(find.byType(LineChart));
        final theme = StratumTheme.of(context);
        final dots = [
          for (final circle in circles)
            if (circle.paint.style == PaintingStyle.fill) circle,
        ];
        final rings = [
          for (final circle in circles)
            if (circle.paint.style == PaintingStyle.stroke) circle,
        ];

        expect(dots, hasLength(days.length), reason: '$curve');
        expect(rings, hasLength(days.length), reason: '$curve');
        for (final (index, day) in days.indexed) {
          final place = Offset(
            _dayX(tester, day.toDouble()),
            _tipY(tester, values[day]),
          );
          expect((dots[index].center - place).distance, lessThan(0.1));
          expect(dots[index].radius, 3);
          expect(
            dots[index].paint.color.toARGB32(),
            chartColorOf(context, ColorEnum.brand).toARGB32(),
          );
          expect(
            rings[index].paint.color.toARGB32(),
            theme.color.background.defaults.normal.toARGB32(),
          );
          expect(rings[index].paint.strokeWidth, theme.border.lg);
        }
      }
    });

    testWidgets('the percent keeps off the dot of the last point', (
      tester,
    ) async {
      for (final values in [
        [10, 12, 15],
        [15, 12, 10],
      ]) {
        await tester.pumpWidget(
          themedHost(_chart([_series(values)], showDots: true, showDiff: true)),
        );
        await tester.pumpAndSettle();
        final dot = Rect.fromCircle(
          center: Offset(_dayX(tester, 2), _tipY(tester, values.last)),
          radius: _dotRadius,
        );

        expect(
          (await _paintedDigits(tester)).overlaps(dot),
          isFalse,
          reason: '$values',
        );
      }
    });

    testWidgets('a loading chart draws no dots', (tester) async {
      Widget chart({required bool loading}) => themedHost(
        _chart(
          [
            _series([1, 2, 3]),
          ],
          curve: StratumLineCurve.step,
          showDots: true,
          loading: loading,
        ),
      );
      await tester.pumpWidget(chart(loading: false));
      expect(_PaintedPlot(tester).circles, isNotEmpty);

      await tester.pumpWidget(chart(loading: true));
      expect(find.byType(LineChart), findsNothing);
      expect(find.byType(ChartLoadingLine), findsOneWidget);
    });

    testWidgets('a change from linear to steps under a running animation '
        'throws nothing', (tester) async {
      Widget chart(List<num> values, StratumLineCurve curve) => themedHost(
        _chart([_series(values)], curve: curve, showDots: true, showDiff: true),
        theme: motionTheme(normal: const Duration(milliseconds: 400)),
      );
      await tester.pumpWidget(chart([1, 2, 3], StratumLineCurve.linear));
      await tester.pumpWidget(chart([4, 9, 6, 2], StratumLineCurve.linear));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(chart([4, 9, 6], StratumLineCurve.step));
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }

      _PaintedPlot(tester).expectLineAt(_dayX(tester, 1.5), _tipY(tester, 9));
    });

    testWidgets('a rebuild with the same dots does not restart a running '
        'data change', (tester) async {
      Widget chart(List<num> values) => themedHost(
        _chart([_series(values)], showDots: true),
        theme: motionTheme(normal: const Duration(milliseconds: 400)),
      );
      await tester.pumpWidget(chart([1, 2, 3]));
      await tester.pumpWidget(chart([1, 2, 9]));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(chart([1, 2, 9]));
      await tester.pump(const Duration(milliseconds: 201));

      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('a threshold', () {
    Future<List<String?>> numbersWith(
      WidgetTester tester,
      StratumChartThreshold threshold,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _series([0, 8]),
          ], threshold: threshold),
        ),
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
        tester.getSize(find.byType(StratumLineChart)).height,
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
        themedHost(
          _chart([
            _series([0, 8]),
          ], threshold: threshold),
        ),
      );
      expect(find.byType(ChartThresholdLine), findsOneWidget);

      for (final (chart, reading) in [
        (
          _chart(
            [
              _series([0, 8]),
            ],
            threshold: const StratumChartThreshold(
              value: double.infinity,
              label: 'Limit',
            ),
          ),
          'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 8',
        ),
        (_chart(const [], threshold: threshold), 'No data'),
        (
          _chart(
            [
              _series([0, 8]),
            ],
            threshold: threshold,
            loading: true,
          ),
          'Loading',
        ),
      ]) {
        await tester.pumpWidget(themedHost(chart));
        expect(find.byType(ChartThresholdLine), findsNothing);
        expect(chartReadingLabel(tester), reading);
      }
      handle.dispose();
    });

    for (final (language, summary, word) in [
      ('en', 'Line chart, Jan 1, 2026 to Jan 11, 2026, Latest 8', 'Threshold'),
      ('th', 'แผนภูมิเส้น, 1 ม.ค. 2569 ถึง 11 ม.ค. 2569, ล่าสุด 8', 'เกณฑ์'),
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
          await reading(
            _chart([
              _series([0, 8]),
            ], threshold: bare),
          ),
          '$summary, $word 250',
        );
        expect(
          await reading(
            _chart(
              [
                _series([0, 8]),
              ],
              threshold: bare,
              thresholdLabel: 'Limit',
            ),
          ),
          '$summary, Limit 250',
        );
        expect(
          await reading(
            _chart(
              [
                _series([0, 8]),
              ],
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
              [
                _series([0, 8]),
              ],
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
        () => _chart([
          _series([0, 8]),
        ], thresholdLabel: ''),
        throwsAssertionError,
      );
    });
  });

  group('a threshold beside the change marker', () {
    testWidgets('the marker stands on its values once the threshold moves the '
        'axis', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart(
            [
              _series([2, 5, 8]),
            ],
            showDiff: true,
            threshold: const StratumChartThreshold(value: 32),
          ),
        ),
      );

      final data = tester.widget<LineChart>(find.byType(LineChart)).data;
      expect(data.maxY, greaterThanOrEqualTo(32));
      _expectArrow(tester, foot: _tipY(tester, 2), tip: _tipY(tester, 8));
    });

    testWidgets('the percent takes the other end of the arrow when its own '
        'lies on the label of the threshold', (tester) async {
      Future<Rect> percentWith(String? label, TextDirection direction) async {
        await tester.pumpWidget(
          themedHost(
            _chart(
              [
                _series([2, 8]),
              ],
              showDiff: true,
              threshold: StratumChartThreshold(value: 8, label: label),
            ),
            textDirection: direction,
          ),
        );
        return tester.getRect(_textFinder());
      }

      for (final direction in TextDirection.values) {
        final alone = await percentWith(null, direction);
        expect(alone.bottom, lessThanOrEqualTo(_tipY(tester, 8) + 0.5));

        final beside = await percentWith('Limit', direction);
        final label = tester.getRect(
          find.descendant(
            of: find.byType(ChartThresholdLine),
            matching: find.byType(RichText),
          ),
        );
        expect(alone.overlaps(label), isTrue, reason: 'the case is real');
        expect(beside.overlaps(label), isFalse);
        expect(beside.top, greaterThanOrEqualTo(_tipY(tester, 2) - 0.5));
      }
    });
  });

  group('a pinned label', () {
    const topUp = StratumChartPointLabel(
      text: _pinnedWords,
      color: StratumTrendColor.positive,
    );

    final colors = fakeTheme.color;
    for (final (color, text, fill, stroke, dot) in [
      (
        StratumTrendColor.positive,
        colors.text.color.positive,
        colors.background.subtle.positive,
        colors.border.subtle.positive,
        colors.border.color.positive,
      ),
      (
        StratumTrendColor.negative,
        colors.text.color.negative,
        colors.background.subtle.negative,
        colors.border.subtle.negative,
        colors.border.color.negative,
      ),
      (
        StratumTrendColor.neutral,
        colors.text.defaults.primary,
        colors.background.subtle.gray,
        colors.border.subtle.gray,
        colors.border.color.gray,
      ),
    ]) {
      testWidgets('a pinned label shows with no pointer: ${color.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _chart([
              _pinnedSeries(
                [1, 2, 3, 4, 5, 4, 8],
                pinned: 5,
                label: StratumChartPointLabel(text: _pinnedWords, color: color),
              ),
            ]),
          ),
        );

        final point = _pointAt(tester, 5, 4);
        final words = tester.getRect(find.byType(ChartPointWords));
        expect(words.center.dx, closeTo(point.dx, 0.5));
        expect(words.bottom, closeTo(point.dy - 9, 0.01));
        expect(
          tester
              .widget<RichText>(
                find.descendant(
                  of: find.byType(ChartPointWords),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!
              .color,
          text,
        );
        final decorations = [
          for (final box in tester.widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(ChartPointWords),
              matching: find.byType(DecoratedBox),
            ),
          ))
            box.decoration,
        ];
        expect(decorations.whereType<StyleDecoration>().single.color, fill);
        expect(
          decorations.whereType<BoxDecoration>().single.border!.top.color,
          stroke,
        );
        final painted = _pinnedDots();
        expect(
          tester.getCenter(painted),
          offsetMoreOrLessEquals(point, epsilon: 0.01),
        );
        expect(
          tester.renderObject(painted),
          paints
            ..circle(radius: 6.5, color: colors.background.defaults.normal)
            ..circle(radius: 5, color: dot),
        );
      });
    }

    testWidgets('a loading chart shows none', (tester) async {
      Widget chart({required bool loading}) => themedHost(
        _chart([
          _pinnedSeries([1, 2, 3], pinned: 1),
        ], loading: loading),
      );
      await tester.pumpWidget(chart(loading: false));
      expect(find.byType(ChartPointLabels), findsOneWidget);

      await tester.pumpWidget(chart(loading: true));
      expect(find.byType(ChartPointLabels), findsNothing);
      expect(find.text(_pinnedWords), findsNothing);
    });

    for (final (language, reading) in [
      ('en', r'Mar 21, 2026, $1,220, +$1,000 auto top-up'),
      ('th', r'21 มี.ค. 2569, $1,220, +$1,000 auto top-up'),
    ]) {
      testWidgets('a reader hears the words after the value in $language', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            chartInLocale(
              language,
              _chart(
                [
                  StratumLineSeries(
                    points: [
                      StratumLinePoint(
                        date: DateTime(2026, 3, 21),
                        value: 1220,
                        pinnedLabel: topUp,
                      ),
                      StratumLinePoint(date: DateTime(2026, 3, 25), value: 900),
                    ],
                    color: ColorEnum.brand,
                  ),
                ],
                from: DateTime(2026, 3, 1),
                to: DateTime(2026, 3, 31),
                formatValue: (value) => value == 1220 ? r'$1,220' : '$value',
              ),
            ),
          ),
        );
        await tester.pump();

        expect(chartReadingPoints(tester).first, reading);
        expect(chartReadingPoints(tester).last, isNot(contains('top-up')));
        handle.dispose();
      });
    }

    testWidgets('a run of days reads every pinned label in it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _chart(
            [
              StratumLineSeries(
                points: [
                  for (var day = 0; day < 320; day++)
                    _point(day, day).copyWith(
                      pinnedLabel: switch (day) {
                        2 => const StratumChartPointLabel(text: 'Refund'),
                        4 => topUp,
                        _ => null,
                      },
                    ),
                ],
                color: ColorEnum.brand,
              ),
            ],
            from: _from,
            to: DateTime(2026, 1, 320),
          ),
        ),
      );

      final runs = chartReadingPoints(tester);
      expect(runs, hasLength(32));
      expect(runs.first, endsWith(', Refund, $_pinnedWords'));
      expect(runs[1], isNot(contains('Refund')));
      handle.dispose();
    });

    testWidgets('right to left keeps the words by their dot', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _pinnedSeries([1, 2, 3, 4, 5, 4, 8], pinned: 5),
          ]),
          textDirection: TextDirection.rtl,
        ),
      );

      final point = _pointAt(tester, 5, 4);
      expect(
        tester.getCenter(_pinnedDots()),
        offsetMoreOrLessEquals(point, epsilon: 0.01),
      );
      final words = tester.getRect(find.byType(ChartPointWords));
      expect(words.center.dx, closeTo(point.dx, 0.5));
      expect(words.bottom, closeTo(point.dy - 9, 0.01));
    });

    test('an empty text stops a debug build', () {
      expect(
        () => StratumChartPointLabel(text: ''.trim()),
        throwsAssertionError,
      );
    });

    testWidgets('words that would lie on the change marker or the today card '
        'hide, and the dot and the reading stay', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (name, series, showDiff, today) in [
        ('change marker', _pinnedSeries([1, 4, 8], pinned: 2), true, null),
        (
          'today card',
          _pinnedSeries([5, 8, 5, 2, 0], pinned: 4),
          false,
          DateTime(2026, 1, 3),
        ),
      ]) {
        for (final direction in TextDirection.values) {
          Future<void> pump({required bool marked}) => tester.pumpWidget(
            themedHost(
              _chart(
                [series],
                showDiff: marked && showDiff,
                today: marked ? today : null,
              ),
              textDirection: direction,
            ),
          );
          final reason = '$name $direction';
          await pump(marked: false);
          expect(find.text(_pinnedWords), findsOneWidget, reason: reason);

          await pump(marked: true);
          expect(find.text(_pinnedWords), findsNothing, reason: reason);
          expect(_pinnedDots(), findsOneWidget, reason: reason);
          expect(
            chartReadingPoints(tester).last,
            endsWith(_pinnedWords),
            reason: reason,
          );
        }
      }
      handle.dispose();
    });

    testWidgets('words beside a long arrow show when they touch neither it nor '
        'its percent', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _pinnedSeries(
              [10, 20, 30, 40, 50, 60, 100],
              pinned: 5,
              label: const StratumChartPointLabel(text: 'Up'),
            ),
          ], showDiff: true),
        ),
      );

      final words = tester.getRect(find.byType(ChartPointWords));
      final percent = tester.getRect(_textFinder());
      expect(words.right, greaterThan(percent.left), reason: 'a real case');
      expect(words.overlaps(tester.getRect(_arrowFinder())), isFalse);
      expect(words.overlaps(percent), isFalse);
    });

    testWidgets('words on the label of a threshold go below their dot', (
      tester,
    ) async {
      Future<Rect> wordsWith(StratumChartThreshold? threshold) async {
        await tester.pumpWidget(
          themedHost(
            _chart([
              _pinnedSeries([2, 5, 8], pinned: 1),
            ], threshold: threshold),
          ),
        );
        return tester.getRect(find.byType(ChartPointWords));
      }

      final plain = await wordsWith(null);
      expect(plain.bottom, lessThan(_tipY(tester, 5)));

      final moved = await wordsWith(
        const StratumChartThreshold(value: 5, label: 'Limit'),
      );
      expect(moved.top, closeTo(_tipY(tester, 5) + 9, 0.01));
    });

    testWidgets('the percent keeps off the pinned dot of the last point', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _chart([
            _pinnedSeries([10, 12, 15], pinned: 2),
          ], showDiff: true),
        ),
      );

      final dot = Rect.fromCircle(center: _pointAt(tester, 2, 15), radius: 5);
      expect((await _paintedDigits(tester)).overlaps(dot), isFalse);
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      Future<Rect> wordsAt(double scale) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: themedHost(
              _chart([
                _pinnedSeries(
                  [1, 2, 3, 4, 5, 4, 8],
                  pinned: 5,
                  label: const StratumChartPointLabel(
                    text: 'Refund for the last three months of the plan',
                  ),
                ),
              ]),
            ),
          ),
        );
        return tester.getRect(find.byType(ChartPointWords));
      }

      final plain = await wordsAt(1);
      final scaled = await wordsAt(2);
      final plot = tester.getRect(find.byType(LineChart));

      expect(tester.takeException(), isNull);
      expect(scaled.height, greaterThan(plain.height));
      for (final words in [plain, scaled]) {
        expect(words.left, greaterThanOrEqualTo(plot.left - 0.01));
        expect(words.right, lessThanOrEqualTo(plot.right + 0.01));
      }
      expect(
        tester
            .renderObject<RenderParagraph>(
              find.descendant(
                of: find.byType(ChartPointWords),
                matching: find.byType(RichText),
              ),
            )
            .didExceedMaxLines,
        isTrue,
        reason: 'cut on one line',
      );
    });

    group('a data change', () {
      Widget host(List<num> values, {bool reduced = false}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: themedHost(
          _chart([_pinnedSeries(values, pinned: 1)]),
          theme: motionTheme(normal: const Duration(milliseconds: 400)),
        ),
      );

      testWidgets('keeps the dot on its line all the way, and a rebuild does '
          'not restart it', (tester) async {
        await tester.pumpWidget(host([0, 5, 10]));
        final from = tester.widget<LineChart>(find.byType(LineChart)).data;
        await tester.pumpWidget(host([0, 60, 80]));
        final to = tester.widget<LineChart>(find.byType(LineChart)).data;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final plot = tester.getRect(find.byType(LineChart));
        final maxY = (from.maxY + to.maxY) / 2;
        final halfway = plot.top + (maxY - (5 + 60) / 2) / maxY * plot.height;
        expect(tester.getCenter(_pinnedDots()).dy, closeTo(halfway, 0.1));

        await tester.pumpWidget(host([0, 60, 80]));
        await tester.pump(const Duration(milliseconds: 201));
        expect(tester.hasRunningAnimations, isFalse);
        expect(
          tester.getCenter(_pinnedDots()).dy,
          closeTo(_tipY(tester, 60), 0.01),
        );
      });

      final short = _pinnedSeries([0, 5, 10], pinned: 1);
      final long = StratumLineSeries(
        points: [
          ...short.points,
          _point(3, 60).copyWith(pinnedLabel: topUp),
        ],
        color: ColorEnum.brand,
      );
      final other = _pinnedSeries([20, 60], pinned: 1);
      for (final (name, before, after, dots) in [
        ('an added point', [short], [long], [(1.0, 5), (3.0, 60)]),
        ('a removed point', [long], [short], [(1.0, 5)]),
        ('an added series', [short], [short, other], [(1.0, 5), (1.0, 60)]),
        ('a removed series', [short, other], [short], [(1.0, 5)]),
      ]) {
        testWidgets('takes $name with a label', (tester) async {
          Widget chart(List<StratumLineSeries> series) => themedHost(
            _chart(series),
            theme: motionTheme(normal: const Duration(milliseconds: 400)),
          );
          await tester.pumpWidget(chart(before));
          await tester.pumpWidget(chart(after));
          expect(tester.takeException(), isNull);
          expect(_pinnedDots(), findsNWidgets(dots.length));

          await tester.pumpAndSettle();
          for (final (index, (day, value)) in dots.indexed) {
            expect(
              tester.getCenter(_pinnedDots().at(index)),
              offsetMoreOrLessEquals(
                _pointAt(tester, day, value),
                epsilon: 0.01,
              ),
            );
          }
        });
      }

      testWidgets('reduced motion: the label takes its new place at once', (
        tester,
      ) async {
        await tester.pumpWidget(host([0, 5, 10], reduced: true));
        await tester.pumpWidget(host([0, 60, 80], reduced: true));

        expect(
          tester.getCenter(_pinnedDots()).dy,
          closeTo(_tipY(tester, 60), 0.01),
        );
        expect(tester.hasRunningAnimations, isFalse);
      });
    });

    test('contrast in every theme: the words meet 4.5:1 on their box and the '
        'dot 3:1 on the page', () {
      final misses = <String, String>{};
      for (final (name, theme) in [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('high contrast light', defaultThemeSet.highContrastLight!),
        ('high contrast dark', defaultThemeSet.highContrastDark!),
      ]) {
        final StratumThemeData(:color) = theme;
        final page = color.background.defaults.normal;
        void check(String pair, Color front, Color back, double floor) {
          final ground = Color.alphaBlend(back, page);
          final ratio = contrastRatio(Color.alphaBlend(front, ground), ground);
          if (ratio < floor) misses['$name $pair'] = ratio.toStringAsFixed(2);
        }

        final fill = color.background.subtle;
        final dot = color.border.color;
        check('positive words', color.text.color.positive, fill.positive, 4.5);
        check('negative words', color.text.color.negative, fill.negative, 4.5);
        check('neutral words', color.text.defaults.primary, fill.gray, 4.5);
        check('positive dot', dot.positive, page, 3);
        check('negative dot', dot.negative, page, 3);
        check('neutral dot', dot.gray, page, 3);
      }

      expect(misses, const <String, String>{});
    });
  });

  testWidgets('points of one moment draw in the order given, so the value read '
      'is the last one drawn there', (tester) async {
    final heard = <StratumChartHit?>[];
    await tester.pumpWidget(
      themedHost(
        SizedBox(
          width: 400,
          child: StratumLineChart(
            series: [
              StratumLineSeries(
                points: [for (var i = 0; i < 60; i++) _point(i * 7 % 3, i)],
                color: ColorEnum.brand,
              ),
            ],
            from: _from,
            to: _to,
            onHighlightChanged: heard.add,
          ),
        ),
      ),
    );

    final spots = tester
        .widget<LineChart>(find.byType(LineChart))
        .data
        .lineBarsData
        .single
        .spots;
    for (var day = 0; day < 3; day++) {
      final drawn = [for (final spot in spots.skip(day * 20).take(20)) spot.y];
      expect(drawn, [...drawn]..sort(), reason: 'day $day');
      final plot = tester.getRect(find.byType(LineChart));
      await tester.tapAt(plot.centerLeft + Offset(plot.width * day / 11, 0));
      expect(heard.last!.values.single.value, drawn.last);
    }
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
            showDiff: compare != null,
            today: today,
          ),
        ),
        theme: theme,
      ),
    );

    double compareY(WidgetTester tester) {
      final compare = tester
          .widget<ChartCompareMarker>(find.byType(ChartCompareMarker))
          .compare;
      return (compare.maxY - compare.value) / (compare.maxY - compare.minY);
    }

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

    testWidgets('the foot and the tip stay on their values halfway through a '
        'data change', (tester) async {
      await tester.pumpWidget(host([0, 10, 5], compare: 2));
      final from = tester.widget<LineChart>(find.byType(LineChart)).data;
      await tester.pumpWidget(host([0, 80, 75], compare: 40));
      final to = tester.widget<LineChart>(find.byType(LineChart)).data;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final plot = tester.getRect(find.byType(LineChart));
      final maxY = (from.maxY + to.maxY) / 2;
      final minY = (from.minY + to.minY) / 2;
      double level(double value) =>
          plot.top + (maxY - value) / (maxY - minY) * plot.height;
      _expectArrow(tester, foot: level((2 + 40) / 2), tip: level((5 + 75) / 2));
    });

    testWidgets('through a change from a rise to a fall the head follows the '
        'values and the percent keeps its side', (tester) async {
      await tester.pumpWidget(host([2, 5, 9], compare: 2));
      await tester.pumpWidget(host([9, 5, 2], compare: 9));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final moved = tester
          .widget<ChartCompareMarker>(find.byType(ChartCompareMarker))
          .compare;
      expect(moved.value, greaterThan(moved.start), reason: 'still rising');
      final arrow = tester.getRect(_arrowFinder());
      // The flat foot sits at the bottom, under a head that points up.
      expect(
        tester.renderObject(_arrowFinder()),
        paints..something((method, arguments) {
          if (method != #drawRect) return false;
          return ((arguments[0] as Rect).top - (arrow.height - 1)).abs() < 0.01;
        }),
      );
      // The ends cross on the way, where the arrow is too short to draw.
      for (var frame = 0; frame < 4; frame++) {
        final compare = tester
            .widget<ChartCompareMarker>(find.byType(ChartCompareMarker))
            .compare;
        final plot = tester.getRect(find.byType(LineChart));
        final value =
            plot.top +
            (compare.maxY - compare.value) /
                (compare.maxY - compare.minY) *
                plot.height;

        expect(
          tester.getRect(_textFinder()).top,
          greaterThanOrEqualTo(value - 5),
          reason: 'frame $frame, under the value as a fall rests',
        );
        if (_arrowFinder().evaluate().isNotEmpty) {
          expect(
            tester.getRect(_textFinder()).top,
            greaterThanOrEqualTo(tester.getRect(_arrowFinder()).bottom - 0.5),
            reason: 'frame $frame, off the arrow',
          );
        }
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    });

    testWidgets('the arrow takes its new length at once under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(host([0, 10, 5], reduced: true, compare: 2));
      await tester.pumpWidget(host([0, 80, 75], reduced: true, compare: 40));

      _expectArrow(tester, foot: _tipY(tester, 40), tip: _tipY(tester, 75));
      expect(tester.hasRunningAnimations, isFalse);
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
