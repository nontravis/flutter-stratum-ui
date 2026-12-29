import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_test/flutter_test.dart';

const double _dashLength = 4.01;
const double _haloRadius = 9;

/// The one plot on screen, or those under [chart].
Finder chartPlots({Finder? chart}) {
  final plots = find.byWidgetPredicate(
    (widget) => widget is LineChart || widget is BarChart,
  );
  return chart == null ? plots : find.descendant(of: chart, matching: plots);
}

/// The box of the plot on screen, or of the one under [chart].
Rect chartPlotRect(WidgetTester tester, {Finder? chart}) =>
    tester.getRect(chartPlots(chart: chart));

/// One dash or dot a chart paints for the date it reads, on screen.
class PaintedDash {
  const new(this.start, this.end, this.paint);

  final Offset start;
  final Offset end;
  final Paint paint;
}

class PaintedDot {
  const new(this.center, this.radius, this.color);

  final Offset center;
  final double radius;
  final Color color;
}

/// What a line chart paints for the date it reads and the one selected: nothing
/// when there is neither.
class PaintedPointMarks {
  const new(this.dashes, this.solids, this.circles, this.halos);

  final List<PaintedDash> dashes;

  /// The lines longer than a dash: that of the selected date.
  final List<PaintedDash> solids;

  /// Every circle in paint order but the [halos]: for each dot its ring, then
  /// the dot.
  final List<PaintedDot> circles;

  /// The rings in a line's color around the dots of the selected date.
  final List<PaintedDot> halos;

  List<PaintedDot> get rings => [
    for (final (index, circle) in circles.indexed)
      if (index.isEven) circle,
  ];

  List<PaintedDot> get dots => [
    for (final (index, circle) in circles.indexed)
      if (index.isOdd) circle,
  ];
}

PaintedPointMarks paintedPointMarks(WidgetTester tester, {Finder? chart}) {
  final dashes = <PaintedDash>[];
  final solids = <PaintedDash>[];
  final circles = <PaintedDot>[];
  final halos = <PaintedDot>[];
  final (box, calls) = _paint(tester, ChartPointMarks, chart);
  for (final call in calls) {
    final arguments = call.positionalArguments;
    if (call.memberName == #drawLine) {
      final line = PaintedDash(
        box.localToGlobal(arguments[0] as Offset),
        box.localToGlobal(arguments[1] as Offset),
        arguments[2] as Paint,
      );
      final isDash = (line.end - line.start).distance <= _dashLength;
      (isDash ? dashes : solids).add(line);
    }
    if (call.memberName == #drawCircle) {
      final circle = PaintedDot(
        box.localToGlobal(arguments[0] as Offset),
        arguments[1] as double,
        (arguments[2] as Paint).color,
      );
      (circle.radius == _haloRadius ? halos : circles).add(circle);
    }
  }
  return PaintedPointMarks(dashes, solids, circles, halos);
}

/// The band a bar chart paints behind the bar it reads, on screen.
class PaintedBand {
  const new(this.shape, this.color);

  final RRect shape;
  final Color color;

  Rect get box => shape.outerRect;
}

/// The first band painted, or null when the chart marks no bar.
PaintedBand? paintedBand(WidgetTester tester, {Finder? chart}) =>
    paintedBands(tester, chart: chart).firstOrNull;

/// The bands of the bar read and of the selected one, in paint order.
List<PaintedBand> paintedBands(WidgetTester tester, {Finder? chart}) {
  final (box, calls) = _paint(tester, ChartHoverBand, chart);
  return [
    for (final call in calls)
      if (call.memberName == #drawRRect)
        PaintedBand(
          (call.positionalArguments[0] as RRect).shift(
            box.localToGlobal(Offset.zero),
          ),
          (call.positionalArguments[1] as Paint).color,
        ),
  ];
}

/// The x on screen of the date or bar a chart marks, or null for none.
double? markedX(WidgetTester tester, {Finder? chart}) {
  final marks = find.byType(ChartPointMarks);
  final isLine =
      (chart == null ? marks : find.descendant(of: chart, matching: marks))
          .evaluate()
          .isNotEmpty;
  return isLine
      ? paintedPointMarks(tester, chart: chart).dashes.firstOrNull?.start.dx
      : paintedBand(tester, chart: chart)?.box.center.dx;
}

(RenderBox, List<Invocation>) _paint(
  WidgetTester tester,
  Type marks,
  Finder? chart,
) {
  var finder = find.byType(marks);
  if (chart != null) finder = find.descendant(of: chart, matching: finder);
  final box = tester.renderObject<RenderBox>(
    find.descendant(of: finder, matching: find.byType(CustomPaint)),
  );
  final canvas = TestRecordingCanvas();
  box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  return (box, [for (final call in canvas.invocations) call.invocation]);
}
