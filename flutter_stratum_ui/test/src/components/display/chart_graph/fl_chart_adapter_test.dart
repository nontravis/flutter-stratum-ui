import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/donut_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/fl_chart_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chart_drawn_rods.dart';

List<String> _exportLines(String path) =>
    File(path)
        .readAsLinesSync()
        .where((line) => line.startsWith('export '))
        .toList();

const _red = Color(0xFFFF0000);
const _green = Color(0xFF00FF00);
const _blue = Color(0xFF0000FF);
const _clear = Color(0x00000000);

/// A donut 250 across, its ring from 100 to 125, with a 7.5 gap.
const double _side = 250;
const double _inner = 100;
const double _outer = 125;
const double _halfGap = 3.75;

Widget _donut(
  List<double> values,
  List<Color> colors, {
  Duration duration = Duration.zero,
  ValueListenable<DonutLook> look = const AlwaysStoppedAnimation(DonutLook()),
  Duration fadeDuration = Duration.zero,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: RepaintBoundary(
      child: SizedBox.square(
        dimension: _side,
        child: piePlot(
          rings: [
            DonutRing(
              values: values,
              colors: colors,
              centerRadius: _inner,
              ringWidth: _outer - _inner,
            ),
          ],
          gap: _halfGap * 2,
          cornerRadius: 6,
          look: look,
          growth: 3,
          fadedOpacity: 0.4,
          fadeDuration: fadeDuration,
          fadeCurve: Curves.linear,
          duration: duration,
          curve: Curves.linear,
        ),
      ),
    ),
  ),
);

/// The painted pixels of the donut, read at logical points.
class _Pixels {
  const new(this.data, this.width);

  static const double ratio = 4;

  final ByteData data;
  final int width;

  Color at(Offset point) {
    final x = (point.dx * ratio).floor();
    final y = (point.dy * ratio).floor();
    final rgba = data.getUint32((y * width + x) * 4);
    return Color((rgba >>> 8) | ((rgba & 0xFF) << 24));
  }

  bool holds(Color color) {
    for (var offset = 0; offset < data.lengthInBytes; offset += 4) {
      if (data.getUint32(offset) >>> 8 == color.toARGB32() & 0xFFFFFF &&
          data.getUint8(offset + 3) > 0) {
        return true;
      }
    }
    return false;
  }
}

Future<_Pixels> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).last,
  );
  final pixels = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _Pixels.ratio);
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    return _Pixels(data!, image.width);
  });
  return pixels!;
}

/// The point [along] the edge of a slice at [degrees] from three o'clock and
/// [across] into the slice, to the side [turn] of the edge: 1 clockwise.
Offset _fromEdge(
  double degrees, {
  required double along,
  required double across,
  required int turn,
}) {
  final angle = degrees * math.pi / 180;
  final edge = Offset(math.cos(angle), math.sin(angle));
  final normal = Offset(-edge.dy, edge.dx) * turn.toDouble();
  return const Offset(_side / 2, _side / 2) + edge * along + normal * across;
}

/// The point at [degrees] clockwise from three o'clock, [radius] out.
Offset _polar(double degrees, double radius) =>
    _fromEdge(degrees, along: radius, across: 0, turn: 1);

/// The clear length along the middle of the ring between the first red slice
/// clockwise from three o'clock and the green one after it.
double _redGreenGap(_Pixels pixels) {
  const step = 0.1;
  var seenRed = false;
  var clear = 0;
  for (var tenth = 0; tenth < 3600; tenth++) {
    final color = pixels.at(_polar(tenth * step, 112));
    final painted = color.a > 0.5;
    if (painted && color.r > 0.5) seenRed = true;
    if (painted && color.g > 0.5 && seenRed) break;
    if (!painted && seenRed) clear++;
  }
  return clear * step * math.pi / 180 * 112;
}

List<Path> _drawnPaths(WidgetTester tester) => [
  for (final (path, _) in _drawnSlices(tester)) path,
];

List<double> _drawnAlphas(WidgetTester tester) => [
  for (final (_, color) in _drawnSlices(tester)) color.a,
];

/// The path and the color of each slice the donut draws now.
List<(Path, Color)> _drawnSlices(WidgetTester tester) {
  final slices = <(Path, Color)>[];
  expect(
    find.byType(CustomPaint).last,
    paints..everything((method, arguments) {
      if (method == #drawPath) {
        slices.add((arguments[0] as Path, (arguments[1] as Paint).color));
      }
      return true;
    }),
  );
  return slices;
}

void main() {
  test('chart barrel exports no engine file', () {
    final lines = [
      ..._exportLines(
        'lib/src/components/display/chart_graph/chart_graph.dart',
      ),
      ..._exportLines('lib/src/components/display/display.dart'),
    ];

    expect(lines, isNotEmpty);
    expect(lines.where((line) => line.contains('engine/')), isEmpty);
    expect(lines.where((line) => line.contains('fl_chart')), isEmpty);
  });

  testWidgets('adapter builds an empty line plot', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: linePlot(
            series: const [],
            minY: 0,
            maxY: 1,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('adapter turns touch off', (tester) async {
    const color = Color(0xFF2196F3);
    final plots = <Widget>[
      linePlot(
        series: const [
          LinePlotSeries(points: [Offset(0, 1), Offset(1, 2)], color: color),
        ],
        minY: 0,
        maxY: 3,
        duration: Duration.zero,
        curve: Curves.easeInOutSine,
      ),
      barPlot(
        bars: const [
          BarPlotBar(value: 1, color: color),
          BarPlotBar(value: 2, color: color),
        ],
        rodWidth: 12,
        radius: 4,
        minY: 0,
        maxY: 3,
        duration: Duration.zero,
        curve: Curves.easeInOutSine,
      ),
      piePlot(
        rings: const [
          DonutRing(
            values: [1, 2],
            colors: [color, Color(0xFFE91E63)],
            centerRadius: 40,
            ringWidth: 20,
          ),
        ],
        gap: 4,
        cornerRadius: 4,
        duration: Duration.zero,
        curve: Curves.easeInOutSine,
      ),
    ];

    for (final plot in plots) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: SizedBox(width: 200, height: 200, child: plot)),
        ),
      );

      switch (plot) {
        case LineChart(:final data):
          expect(data.lineTouchData.enabled, isFalse);
          expect(data.lineTouchData.handleBuiltInTouches, isFalse);
        case ClipRect(child: BarChart(:final data)):
          expect(data.barTouchData.enabled, isFalse);
          expect(data.barTouchData.handleBuiltInTouches, isFalse);
        case DonutPlot():
          break;
        default:
          fail('unexpected plot');
      }

      final center = tester.getCenter(find.byWidget(plot));
      await tester.tapAt(center);
      await tester.pump();
      await tester.dragFrom(center, const Offset(40, 0));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('adapter draws bars from the zero row, centered in equal '
      'slots', (tester) async {
    const color = Color(0xFF2196F3);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            height: 100,
            child: barPlot(
              bars: const [
                BarPlotBar(value: 6, color: color),
                BarPlotBar(value: -4, color: color),
              ],
              rodWidth: 12,
              radius: 4,
              minY: -10,
              maxY: 10,
              duration: Duration.zero,
              curve: Curves.easeInOutSine,
            ),
          ),
        ),
      ),
    );

    final plot = tester.getRect(find.byType(BarChart));
    final zeroRow = plot.top + plot.height / 2;
    final rods = drawnRods(tester);
    expect(rods, hasLength(2));
    expect(rods[0].bottom, closeTo(zeroRow, 0.01));
    expect(rods[0].top, closeTo(plot.top + plot.height * 0.2, 0.01));
    expect(rods[1].top, closeTo(zeroRow, 0.01));
    expect(rods[1].bottom, closeTo(plot.top + plot.height * 0.7, 0.01));
    for (var i = 0; i < rods.length; i++) {
      expect(
        rods[i].center.dx,
        closeTo(plot.left + plot.width * (i + 0.5) / 2, 0.01),
        reason: 'rod $i',
      );
    }
  });

  testWidgets('adapter keeps equal slots when only some bars have a down '
      'value', (tester) async {
    const color = Color(0xFF2196F3);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: barPlot(
            bars: const [
              BarPlotBar(value: 6, color: color, down: 4, downColor: color),
              BarPlotBar(value: 6, color: color),
            ],
            rodWidth: 12,
            radius: 4,
            minY: -10,
            maxY: 10,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    final plot = tester.getRect(find.byType(BarChart));
    expect(
      [
        for (final rod in drawnRods(tester))
          (rod.center.dx - plot.left) / plot.width,
      ],
      [closeTo(0.25, 0.001), closeTo(0.25, 0.001), closeTo(0.75, 0.001)],
    );
  });

  testWidgets('adapter fills a line area down to zero', (tester) async {
    const color = Color(0xFF2196F3);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: linePlot(
            series: const [
              LinePlotSeries(
                points: [Offset(0, -4), Offset(1, 6)],
                color: color,
                showArea: true,
              ),
            ],
            minY: -10,
            maxY: 10,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    final area = tester
        .widget<LineChart>(find.byType(LineChart))
        .data
        .lineBarsData
        .single
        .belowBarData;
    expect(area.applyCutOffY, isTrue);
    expect(area.cutOffY, 0);
  });

  testWidgets('adapter draws a dot only at the given points', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 200,
            height: 100,
            child: linePlot(
              series: const [
                LinePlotSeries(
                  points: [Offset(0, 5), Offset(0.5, 5), Offset(0.5, 5)],
                  color: _red,
                  isStep: true,
                  dots: {2},
                ),
              ],
              minY: 0,
              maxY: 10,
              duration: Duration.zero,
              curve: Curves.linear,
              dotRing: const BorderSide(color: _blue, width: 1.5),
            ),
          ),
        ),
      ),
    );

    expect(paintedShapes(tester).where((shape) => shape.contains('Circle')), [
      'Symbol("drawCircle") Offset(100.0, 50.0) 3.75 $_blue',
      'Symbol("drawCircle") Offset(100.0, 50.0) 3.0 $_red',
    ]);
  });

  testWidgets('a bar that turns to the other side paints nothing outside its '
      'plot', (tester) async {
    Widget host({required double down, required double minY}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          child: SizedBox(
            width: 100,
            height: 140,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 100,
                child: barPlot(
                  bars: [
                    BarPlotBar(
                      value: 10,
                      color: _green,
                      down: down,
                      downColor: _red,
                    ),
                  ],
                  rodWidth: 40,
                  radius: 6,
                  minY: minY,
                  maxY: 10,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.linear,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(host(down: 0, minY: 0));
    await tester.pumpWidget(host(down: 5, minY: -10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 8));
    final pixels = await _pixels(tester);

    expect(pixels.at(const Offset(50, 90)).a, 1, reason: 'the bar shows');
    expect(pixels.at(const Offset(50, 102)).a, 0);
  });

  testWidgets('adapter builds an empty bar plot', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: barPlot(
            bars: const [],
            rodWidth: 12,
            radius: 4,
            minY: 0,
            maxY: 1,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<BarChart>(find.byType(BarChart)).data.barGroups,
      isEmpty,
    );
  });

  testWidgets('adapter builds an empty pie plot', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: piePlot(
            rings: const [
              DonutRing(
                values: [],
                colors: [],
                centerRadius: 40,
                ringWidth: 20,
              ),
            ],
            gap: 4,
            cornerRadius: 4,
            duration: Duration.zero,
            curve: Curves.easeInOutSine,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<DonutPlot>(find.byType(DonutPlot)).rings.single.values,
      isEmpty,
    );
  });

  testWidgets('a donut slice rounds its four corners and keeps the gap', (
    tester,
  ) async {
    await tester.pumpWidget(_donut([1, 1, 1], [_red, _green, _blue]));
    final pixels = await _pixels(tester);

    for (final (index, color) in [_red, _green, _blue].indexed) {
      for (final (degrees, turn) in [
        (index * 120.0, 1),
        ((index + 1) * 120.0, -1),
      ]) {
        Color at(double along, double across) => pixels.at(
          _fromEdge(degrees, along: along, across: across, turn: turn),
        );
        final edge = 'slice $index at $degrees';

        expect(at(123.9, _halfGap + 1), _clear, reason: 'outer, $edge');
        expect(at(100.9, _halfGap + 1), _clear, reason: 'inner, $edge');
        expect(at(118.6, 9.75), color, reason: 'outer fillet, $edge');
        expect(at(105.6, 9.75), color, reason: 'inner fillet, $edge');
        expect(at(112, _halfGap + 1), color, reason: 'side, $edge');
        expect(at(112, _halfGap - 1), _clear, reason: 'gap, $edge');
      }
    }
  });

  testWidgets('a donut slice too thin for its corners stays inside its gap', (
    tester,
  ) async {
    await tester.pumpWidget(_donut([2, 98], [_red, _clear]));
    final pixels = await _pixels(tester);

    expect(pixels.at(_polar(3.6, 122.5)), _red);
    expect(
      pixels.at(_fromEdge(0, along: 122.5, across: _halfGap - 1, turn: 1)),
      _clear,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a donut narrows its gap to what the thinnest slice draws', (
    tester,
  ) async {
    // 4 of 360 degrees: the gap narrows to 4.36, 2.18 to each side.
    await tester.pumpWidget(_donut([1, 89], [_red, _green]));
    final pixels = await _pixels(tester);

    for (final (degrees, turn, color) in [
      (0.0, 1, _red),
      (4.0, -1, _red),
      (4.0, 1, _green),
      (360.0, -1, _green),
    ]) {
      Color at(double across) =>
          pixels.at(_fromEdge(degrees, along: 112, across: across, turn: turn));

      expect(at(1.2), _clear, reason: 'gap at $degrees, side $turn');
      expect(at(3.1), color, reason: 'slice at $degrees, side $turn');
    }
  });

  testWidgets('a donut draws every one of 105 slices with a gap between', (
    tester,
  ) async {
    const colors = [_red, _green, _blue];
    await tester.pumpWidget(
      _donut(List.filled(105, 1), [
        for (var index = 0; index < 105; index++) colors[index % 3],
      ]),
    );
    final pixels = await _pixels(tester);

    for (var index = 0; index < 105; index++) {
      const step = 360 / 105;
      expect(
        pixels.at(_polar((index + 0.5) * step, 122.5)),
        colors[index % 3],
        reason: 'slice $index',
      );
      expect(
        pixels.at(_polar(index * step, 122.5)),
        _clear,
        reason: 'gap before slice $index',
      );
    }
  });

  testWidgets('a donut with one value above zero draws a whole ring', (
    tester,
  ) async {
    await tester.pumpWidget(_donut([5, 0], [_red, _green]));
    final pixels = await _pixels(tester);

    for (final degrees in [0.0, 90.0, 180.0, 270.0]) {
      expect(pixels.at(_polar(degrees, 112.5)), _red, reason: '$degrees');
      expect(pixels.at(_polar(degrees, 99)), _clear, reason: '$degrees');
    }
    expect(pixels.holds(_green), isFalse);
  });

  testWidgets('a donut moves its slices to new values over its duration', (
    tester,
  ) async {
    const duration = Duration(milliseconds: 400);
    await tester.pumpWidget(_donut([1, 1], [_red, _green], duration: duration));
    await tester.pumpWidget(_donut([3, 1], [_red, _green], duration: duration));

    await tester.pump(const Duration(milliseconds: 200));
    final midway = await _pixels(tester);
    expect(midway.at(_polar(220, 112.5)), _red);
    expect(midway.at(_polar(260, 112.5)), _green);

    await tester.pumpAndSettle();
    expect((await _pixels(tester)).at(_polar(260, 112.5)), _red);
  });

  testWidgets('a donut animates an added slice and a changed color', (
    tester,
  ) async {
    const duration = Duration(milliseconds: 400);
    await tester.pumpWidget(_donut([1, 1], [_red, _green], duration: duration));
    await tester.pumpWidget(
      _donut([3, 1, 4], [_blue, _green, _red], duration: duration),
    );

    // Midway the values are 2, 1, and 4, the new slice at its own.
    await tester.pump(const Duration(milliseconds: 200));
    final midway = await _pixels(tester);
    final first = midway.at(_polar(51, 112.5));
    expect(first.r, closeTo(0.5, 0.01));
    expect(first.g, 0);
    expect(first.b, closeTo(0.5, 0.01));
    expect(midway.at(_polar(128, 112.5)), _green);
    expect(midway.at(_polar(257, 112.5)), _red);

    await tester.pumpAndSettle();
    expect((await _pixels(tester)).at(_polar(128, 112.5)), _blue);
  });

  testWidgets('a donut keeps its gap while slices come, go, and rescale', (
    tester,
  ) async {
    const duration = Duration(milliseconds: 400);
    for (final (from, to) in <(List<double>, List<double>)>[
      ([1, 1], [1, 1, 1]),
      ([1, 1, 1], [1, 1]),
      ([1, 1, 0], [1, 1, 1]),
      ([1, 1, 1], [1, 1, 0]),
      ([1, 1], [100, 100, 100]),
    ]) {
      Widget host(List<double> values) => _donut(
        values,
        [_red, _green, _blue].sublist(0, values.length),
        duration: duration,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(host(from));
      await tester.pumpWidget(host(to));
      for (final elapsed in [1, 40, 160, 190]) {
        await tester.pump(Duration(milliseconds: elapsed));
        expect(
          _redGreenGap(await _pixels(tester)),
          closeTo(_halfGap * 2, 0.4),
          reason: '$from to $to, after $elapsed ms more',
        );
      }
    }
  });

  testWidgets('a donut moves a narrowed gap to the full one over a run', (
    tester,
  ) async {
    const duration = Duration(milliseconds: 400);
    Widget host(List<double> values) =>
        _donut(values, [_red, _green], duration: duration);
    await tester.pumpWidget(host([1, 89]));
    await tester.pumpWidget(host([45, 45]));

    // Halfway from the 4.36 that [1, 89] rests at to 7.5.
    await tester.pump(const Duration(milliseconds: 200));
    expect(_redGreenGap(await _pixels(tester)), closeTo(5.93, 0.4));
  });

  testWidgets('a donut builds no path again on an unchanged frame', (
    tester,
  ) async {
    await tester.pumpWidget(_donut([1, 2], [_red, _green]));
    final first = _drawnPaths(tester);

    await tester.pumpWidget(_donut([1, 2], [_red, _green]));
    final second = _drawnPaths(tester);

    expect(first, hasLength(2));
    for (var index = 0; index < first.length; index++) {
      expect(second[index], same(first[index]));
    }
  });

  testWidgets('a fade builds no path again, and one that turns starts where it '
      'is', (tester) async {
    final look = ValueNotifier(const DonutLook());
    addTearDown(look.dispose);
    await tester.pumpWidget(
      _donut(
        [1, 2],
        [_red, _green],
        look: look,
        fadeDuration: const Duration(milliseconds: 400),
      ),
    );
    final atRest = _drawnPaths(tester);

    look.value = const DonutLook(lit: {0});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_drawnAlphas(tester), [1, closeTo(0.7, 0.001)]);

    look.value = const DonutLook(lit: {1});
    await tester.pump();
    expect(_drawnAlphas(tester), [1, closeTo(0.7, 0.001)]);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_drawnAlphas(tester), [closeTo(0.7, 0.001), closeTo(0.85, 0.001)]);

    await tester.pumpAndSettle();
    expect(_drawnAlphas(tester), [closeTo(0.4, 0.001), 1]);
    for (final (index, path) in _drawnPaths(tester).indexed) {
      expect(path, same(atRest[index]));
    }
  });

  testWidgets('the grown slice builds one path, which a fade keeps', (
    tester,
  ) async {
    final look = ValueNotifier(const DonutLook());
    addTearDown(look.dispose);
    await tester.pumpWidget(_donut([1, 2], [_red, _green], look: look));
    final atRest = _drawnPaths(tester);

    look.value = const DonutLook(lit: {1}, grown: 1);
    await tester.pump();
    final grown = _drawnPaths(tester);
    expect(grown.first, same(atRest.first));
    expect(grown.last, isNot(same(atRest.last)));

    look.value = const DonutLook(lit: {0}, grown: 1);
    await tester.pump();
    expect(_drawnPaths(tester).last, same(grown.last));

    look.value = const DonutLook();
    await tester.pump();
    expect(_drawnPaths(tester).last, same(atRest.last));
  });
}
