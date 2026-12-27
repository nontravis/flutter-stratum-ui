import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The donut behind `piePlot`, which documents its parameters.
///
/// The chart engine is not used here: it rounds a slice and only then cuts
/// half the gap off each side, which shaves the rounded corners away. This
/// plot builds each slice's edges half a gap inside its share and rounds the
/// corners between those edges.
class DonutPlot extends ImplicitlyAnimatedWidget {
  const new({
    super.key,
    required this.values,
    required this.colors,
    required this.centerRadius,
    required this.ringWidth,
    required this.gap,
    required this.cornerRadius,
    required super.duration,
    super.curve,
  });

  final List<double> values;
  final List<Color> colors;
  final double centerRadius;
  final double ringWidth;
  final double gap;
  final double cornerRadius;

  // MARK: - State

  @override
  AnimatedWidgetBaseState<DonutPlot> createState() => _DonutPlotState();
}

class _DonutPlotState extends AnimatedWidgetBaseState<DonutPlot> {
  final _paths = _SlicePaths();
  _RingTween? _ring;

  // MARK: - Lifecycle

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _ring = visitor(
      _ring,
      _Ring(
        values: widget.values,
        colors: widget.colors,
        centerRadius: widget.centerRadius,
        ringWidth: widget.ringWidth,
        gap: _restingGap(
          widget.values,
          widget.centerRadius + widget.ringWidth,
          widget.gap,
        ),
        cornerRadius: widget.cornerRadius,
      ),
      (value) => _RingTween(begin: value as _Ring),
    ) as _RingTween?;
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _DonutPainter(ring: _ring!.evaluate(animation), paths: _paths),
  );
}

/// The angle each of [values] takes, in radians, 0 for one not above zero.
List<double> _sweeps(List<double> values) {
  final total = values.fold(0.0, (sum, v) => sum + math.max(v, 0));
  // The share divides first, so a lone value sweeps exactly a full turn.
  return [
    for (final value in values)
      if (value > 0) 2 * math.pi * (value / total) else 0.0,
  ];
}

/// The gap the slices of [values] share at rest: [gap], less where it would be
/// wider than what the thinnest slice draws beside it at the [outer] edge.
///
/// Taken from a ring at rest, never from a frame of a run, where a slice on
/// its way in or out is thinner than any that stays.
double _restingGap(List<double> values, double outer, double gap) {
  final thinnest = _sweeps(values)
      .where((sweep) => sweep > 0)
      .fold(math.pi, math.min);
  return math.min(math.max(gap, 0), outer * math.sin(thinnest / 2));
}

/// What one frame of the donut draws.
@immutable
class _Ring {
  const new({
    required this.values,
    required this.colors,
    required this.centerRadius,
    required this.ringWidth,
    required this.gap,
    required this.cornerRadius,
  });

  final List<double> values;
  final List<Color> colors;
  final double centerRadius;
  final double ringWidth;
  final double gap;
  final double cornerRadius;

  /// The ring [t] of the way from [a] to [b]; a slice [a] lacks starts at its
  /// value in [b].
  static _Ring lerp(_Ring a, _Ring b, double t) => _Ring(
    values: [
      for (final (index, value) in b.values.indexed)
        lerpDouble(a.values.elementAtOrNull(index) ?? value, value, t)!,
    ],
    colors: [
      for (final (index, color) in b.colors.indexed)
        Color.lerp(a.colors.elementAtOrNull(index) ?? color, color, t)!,
    ],
    centerRadius: lerpDouble(a.centerRadius, b.centerRadius, t)!,
    ringWidth: lerpDouble(a.ringWidth, b.ringWidth, t)!,
    gap: lerpDouble(a.gap, b.gap, t)!,
    cornerRadius: lerpDouble(a.cornerRadius, b.cornerRadius, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is _Ring &&
      listEquals(values, other.values) &&
      listEquals(colors, other.colors) &&
      centerRadius == other.centerRadius &&
      ringWidth == other.ringWidth &&
      gap == other.gap &&
      cornerRadius == other.cornerRadius;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(values),
    Object.hashAll(colors),
    centerRadius,
    ringWidth,
    gap,
    cornerRadius,
  );
}

class _RingTween extends Tween<_Ring> {
  new({super.begin});

  @override
  _Ring lerp(double t) => _Ring.lerp(begin!, end!, t);
}

/// The slice paths of one ring at one size, built once and kept until either
/// changes.
class _SlicePaths {
  _Ring? _ring;
  Size? _size;
  List<Path?> _paths = const [];

  /// One entry for each value of [ring], null where the slice draws nothing.
  List<Path?> of(_Ring ring, Size size) {
    if (ring != _ring || size != _size) {
      _ring = ring;
      _size = size;
      _paths = _build(ring, size.center(Offset.zero));
    }
    return _paths;
  }

  List<Path?> _build(_Ring ring, Offset center) {
    final paths = <Path?>[];
    var start = 0.0;
    for (final sweep in _sweeps(ring.values)) {
      paths.add(sweep > 0 ? _slice(ring, center, start, sweep) : null);
      start += sweep;
    }
    return paths;
  }

  /// The path of the slice from [start] over [sweep], both in radians, or
  /// null when the gap leaves nothing of it.
  Path? _slice(_Ring ring, Offset center, double start, double sweep) {
    final inner = ring.centerRadius;
    final outer = inner + ring.ringWidth;
    final outerRect = Rect.fromCircle(center: center, radius: outer);
    final innerRect = Rect.fromCircle(center: center, radius: inner);
    if (sweep >= 2 * math.pi) {
      return Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(outerRect)
        ..addOval(innerRect);
    }

    final halfGap = ring.gap / 2;
    // The sine of half the sweep: how fast the two edges part, per px out.
    final spread = math.sin(math.min(sweep, math.pi) / 2);
    if (outer * spread <= halfGap) return null;
    // The largest circles that touch both edges and their own arc.
    final outerCorner = _corner(
      ring,
      (outer * spread - halfGap) / (1 + spread),
    );
    final innerCorner = _corner(
      ring,
      spread < 1 ? (inner * spread - halfGap) / (1 - spread) : double.infinity,
    );
    final pointed = inner * spread <= halfGap;

    final end = start + sweep;
    final startEdge = _Edge(center, start, halfGap, turn: 1);
    final endEdge = _Edge(center, end, halfGap, turn: -1);
    final outerTurn = math.asin(
      (halfGap + outerCorner) / (outer - outerCorner),
    );
    final innerTurn = pointed
        ? 0.0
        : math.asin((halfGap + innerCorner) / (inner + innerCorner));
    final outerAlong = (outer - outerCorner) * math.cos(outerTurn);
    final innerAlong = (inner + innerCorner) * math.cos(innerTurn);
    final apex =
        center + Offset.fromDirection(start + sweep / 2, halfGap / spread);
    final first = pointed ? apex : startEdge.at(innerAlong);

    final path = Path()
      ..moveTo(first.dx, first.dy)
      .._lineTo(startEdge.at(outerAlong))
      .._roundTo(
        center + Offset.fromDirection(start + outerTurn, outer),
        outerCorner,
      )
      ..arcTo(
        outerRect,
        start + outerTurn,
        math.max(sweep - 2 * outerTurn, 0.0),
        false,
      )
      .._roundTo(endEdge.at(outerAlong), outerCorner);
    if (pointed) return path..close();
    return path
      .._lineTo(endEdge.at(innerAlong))
      .._roundTo(
        center + Offset.fromDirection(end - innerTurn, inner),
        innerCorner,
      )
      ..arcTo(
        innerRect,
        end - innerTurn,
        -math.max(sweep - 2 * innerTurn, 0.0),
        false,
      )
      .._roundTo(first, innerCorner)
      ..close();
  }

  /// The corner radius of [ring] that fits its width and [limit].
  double _corner(_Ring ring, double limit) => math.max(
    0,
    math.min(ring.cornerRadius, math.min(ring.ringWidth / 2, limit)),
  );
}

/// The straight side of a slice: the radius at one angle, moved into the
/// slice by an inset, clockwise for a turn of 1 and back for -1.
class _Edge {
  new(Offset center, double angle, double inset, {required double turn})
    : _along = Offset.fromDirection(angle),
      _origin =
          center + Offset.fromDirection(angle + turn * math.pi / 2, inset);

  final Offset _origin;
  final Offset _along;

  Offset at(double distance) => _origin + _along * distance;
}

extension on Path {
  void _lineTo(Offset point) => lineTo(point.dx, point.dy);

  /// Turns less than half way round, clockwise, onto [point].
  void _roundTo(Offset point, double radius) =>
      arcToPoint(point, radius: Radius.circular(radius));
}

class _DonutPainter extends CustomPainter {
  const new({required this.ring, required this.paths});

  final _Ring ring;
  final _SlicePaths paths;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final (index, path) in paths.of(ring, size).indexed) {
      if (path != null) {
        canvas.drawPath(path, paint..color = ring.colors[index]);
      }
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) => ring != oldDelegate.ring;
}
