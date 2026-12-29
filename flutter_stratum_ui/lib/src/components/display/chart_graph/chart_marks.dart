import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_pins.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_width.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_value_rows.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/fl_chart_adapter.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_read_map.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How far the band reaches past the bar on each side.
const double _bandReach = 4;

/// The radius of a dot, its ring not counted.
const double _dotRadius = 5;

/// The radius of the ring in the line's color around the dot of a selected
/// date.
const double _haloRadius = 9;

/// The opacity of what is not picked while another part of the chart is.
///
/// Internal: no barrel exports this file.
@internal
const double chartFadedOpacity = 0.4;

/// [color] of a part of a chart, faded when [isFaded].
///
/// Internal: no barrel exports this file.
@internal
Color chartFadedColor(Color color, {required bool isFaded}) =>
    isFaded ? color.withValues(alpha: color.a * chartFadedOpacity) : color;

/// How a chart fades its parts at a pick: on the theme's fast level, at once
/// while `context.reducesMotion` is true.
///
/// Internal: no barrel exports this file.
@internal
ChartMotion chartFadeMotion(BuildContext context, StratumAnimation animation) =>
    ChartMotion(
      duration: context.reducesMotion
          ? Duration.zero
          : animation.fast.duration ?? Duration.zero,
      curve: animation.fast.curve ?? Curves.easeInOutSine,
    );

/// The items whose hover mark [view] shows, which its selected one covers.
Set<int> _hoveredOf(ChartReadView view) => {
  for (final index in [?view.read, ?view.cursor])
    if (index != view.selected) index,
};

/// The length of each dash and of each gap between dashes.
const double _dashLength = 4;

/// The band behind the bar at [index] on a plot of [size], from the plot's
/// start side.
///
/// Internal: no barrel exports this file.
@internal
Rect chartBandRect(
  BarReadMap map,
  int index,
  Size size, {
  required double maxBarWidth,
}) {
  final place = map.anchorOf(index, size);
  final width = chartBarWidth(place.width, maxWidth: maxBarWidth);
  return Rect.fromCenter(
    center: place.center,
    width: width + _bandReach * 2,
    height: place.height,
  );
}

/// The bands behind the bar [reader] reads and the one selected, as tall as the
/// plot it fills.
///
/// Internal: no barrel exports this file.
@internal
class ChartHoverBand extends StatelessWidget {
  const new({
    super.key,
    required this.reader,
    required this.map,
    required this.maxBarWidth,
    this.themeMode,
  });

  final ChartReader reader;
  final BarReadMap map;
  final double maxBarWidth;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _BandPainter(
          reader: reader,
          map: map,
          maxBarWidth: maxBarWidth,
          color: theme.color.state.hover,
          selectedColor: theme.color.state.press,
          radius: Radius.circular(theme.radius.xs),
          textDirection: Directionality.of(context),
        ),
      ),
    );
  }
}

class _BandPainter extends CustomPainter {
  new({
    required this.reader,
    required this.map,
    required this.maxBarWidth,
    required this.color,
    required this.selectedColor,
    required this.radius,
    required this.textDirection,
  }) : super(repaint: reader);

  final ChartReader reader;
  final BarReadMap map;
  final double maxBarWidth;
  final Color color;
  final Color selectedColor;
  final Radius radius;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final view = reader.value;
    for (final index in _hoveredOf(view)) {
      _paintBand(canvas, size, index, color);
    }
    if (view.selected case final index?) {
      _paintBand(canvas, size, index, selectedColor);
    }
  }

  void _paintBand(Canvas canvas, Size size, int index, Color color) {
    final fromStart = chartBandRect(map, index, size, maxBarWidth: maxBarWidth);
    final center = fromStart.center.dx;
    final band = fromStart.translate(
      _mirrored(center, size, textDirection) - center,
      0,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(band, topLeft: radius, topRight: radius),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BandPainter oldDelegate) =>
      oldDelegate.reader != reader ||
      oldDelegate.map != map ||
      oldDelegate.maxBarWidth != maxBarWidth ||
      oldDelegate.color != color ||
      oldDelegate.selectedColor != selectedColor ||
      oldDelegate.radius != radius ||
      oldDelegate.textDirection != textDirection;
}

/// The marks of the date [reader] reads over the plot it fills: a dashed line
/// down the plot, and a dot on each line of [series] that has a value there.
/// The line of the selected date is solid and its dots stand in a ring each.
///
/// They jump from date to date. When the data changes the dots stay on their
/// lines while the plot engine moves those, over the same [duration] and
/// [curve]; the first build places them at once.
///
/// Internal: no barrel exports this file.
@internal
class ChartPointMarks extends ImplicitlyAnimatedWidget {
  const new({
    super.key,
    required this.reader,
    required this.map,
    required this.series,
    required this.grid,
    required super.duration,
    super.curve,
  });

  final ChartReader reader;
  final LineReadMap map;

  /// The lines the engine draws, one for each series of [map].
  final List<LinePlotSeries> series;
  final ChartGrid grid;

  @override
  AnimatedWidgetBaseState<ChartPointMarks> createState() =>
      _ChartPointMarksState();
}

class _ChartPointMarksState extends AnimatedWidgetBaseState<ChartPointMarks> {
  _LinesTween? _lines;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _lines = visitor(
      _lines,
      ChartPins(
        pins: const [],
        lines: [
          // The engine draws no line for a series with no point.
          for (final line in widget.series)
            if (line.points.isNotEmpty) line.points,
        ],
        minY: widget.grid.minY,
        maxY: widget.grid.maxY,
      ),
      (value) => _LinesTween(begin: value as ChartPins),
    ) as _LinesTween?;
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.grid.themeMode);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _PointMarksPainter(
          reader: widget.reader,
          map: widget.map,
          series: widget.series,
          grid: widget.grid,
          lines: _lines!.evaluate(animation),
          lineColor: theme.color.border.muted.gray,
          lineWidth: theme.border.md,
          ring: BorderSide(
            color: theme.color.background.defaults.normal,
            width: theme.border.lg,
          ),
          textDirection: Directionality.of(context),
        ),
      ),
    );
  }
}

/// Moves the drawn lines between two states of the data.
class _LinesTween extends Tween<ChartPins> {
  new({super.begin});

  @override
  ChartPins lerp(double t) => ChartPins.lerp(begin!, end ?? begin!, t);

  /// Holds the lines of [end] at 0 too, where a plain tween returns [begin],
  /// which can lack a line that has a dot.
  @override
  ChartPins transform(double t) => lerp(t);
}

class _PointMarksPainter extends CustomPainter {
  new({
    required this.reader,
    required this.map,
    required this.series,
    required this.grid,
    required this.lines,
    required this.lineColor,
    required this.lineWidth,
    required this.ring,
    required this.textDirection,
  }) : super(repaint: reader);

  final ChartReader reader;
  final LineReadMap map;
  final List<LinePlotSeries> series;
  final ChartGrid grid;

  /// The lines of [series] that have points, where the engine draws them now.
  final ChartPins lines;
  final Color lineColor;
  final double lineWidth;
  final BorderSide ring;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final view = reader.value;
    for (final index in _hoveredOf(view)) {
      _paintDate(canvas, size, index, isSelected: false);
    }
    if (view.selected case final index?) {
      _paintDate(canvas, size, index, isSelected: true);
    }
  }

  void _paintDate(
    Canvas canvas,
    Size size,
    int index, {
    required bool isSelected,
  }) {
    final x = _mirrored(map.anchorOf(index, size).left, size, textDirection);
    _paintLine(canvas, x, size.height, isSolid: isSelected);
    final dots = map.dotsOf(index, grid);
    var drawn = 0;
    for (final (place, line) in series.indexed) {
      if (line.points.isEmpty) continue;
      final points = lines.lines[drawn++];
      final dot = dots[place];
      if (dot == null) continue;
      final value = _valueAt(points, dot.dx, isStep: line.isStep);
      final level = (lines.maxY - value) / (lines.maxY - lines.minY);
      final center = Offset(x, level * size.height);
      if (isSelected) {
        canvas.drawCircle(center, _haloRadius, Paint()..color = line.color);
      }
      _paintDot(canvas, center, line.color);
    }
  }

  void _paintLine(
    Canvas canvas,
    double x,
    double height, {
    required bool isSolid,
  }) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = lineWidth;
    if (isSolid) return canvas.drawLine(Offset(x, 0), Offset(x, height), paint);
    for (var y = 0.0; y < height; y += _dashLength * 2) {
      final end = math.min(y + _dashLength, height);
      canvas.drawLine(Offset(x, y), Offset(x, end), paint);
    }
  }

  void _paintDot(Canvas canvas, Offset center, Color color) => canvas
    ..drawCircle(center, _dotRadius + ring.width, Paint()..color = ring.color)
    ..drawCircle(center, _dotRadius, Paint()..color = color);

  @override
  bool shouldRepaint(_PointMarksPainter oldDelegate) =>
      oldDelegate.reader != reader ||
      oldDelegate.map != map ||
      oldDelegate.series != series ||
      oldDelegate.grid != grid ||
      oldDelegate.lines != lines ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.lineWidth != lineWidth ||
      oldDelegate.ring != ring ||
      oldDelegate.textDirection != textDirection;
}

/// [x] from the left side of a plot of [size], given from its start side.
double _mirrored(double x, Size size, TextDirection textDirection) =>
    textDirection == TextDirection.rtl ? size.width - x : x;

/// The value the line through [points] has at [x]; of two points there, the
/// later one's.
double _valueAt(List<Offset> points, double x, {required bool isStep}) {
  final before = points.lastIndexWhere((point) => point.dx <= x);
  if (before < 0) return points.first.dy;
  final from = points[before];
  if (isStep || before == points.length - 1) return from.dy;
  final to = points[before + 1];
  return lerpDouble(from.dy, to.dy, (x - from.dx) / (to.dx - from.dx))!;
}
