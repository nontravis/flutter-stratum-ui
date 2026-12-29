import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What reading and picking change on a ring at rest, and nothing of its
/// values: the slices that stay [lit], null for all of them, and the one that
/// is [grown], null for none.
@internal
@immutable
class DonutLook {
  const new({this.lit, this.grown});

  final Set<int>? lit;
  final int? grown;

  @override
  bool operator ==(Object other) =>
      other is DonutLook && setEquals(lit, other.lit) && grown == other.grown;

  @override
  int get hashCode =>
      Object.hash(lit == null ? null : Object.hashAllUnordered(lit!), grown);
}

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
    required this.look,
    required this.growth,
    required this.fadedOpacity,
    required this.fadeDuration,
    required this.fadeCurve,
    required super.duration,
    super.curve,
  });

  final List<double> values;
  final List<Color> colors;
  final double centerRadius;
  final double ringWidth;
  final double gap;
  final double cornerRadius;
  final ValueListenable<DonutLook> look;
  final double growth;
  final double fadedOpacity;
  final Duration fadeDuration;
  final Curve fadeCurve;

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
  Widget build(BuildContext context) => _LitRing(
    ring: _ring!.evaluate(animation),
    paths: _paths,
    look: widget.look,
    growth: widget.growth,
    fadedOpacity: widget.fadedOpacity,
    fadeDuration: widget.fadeDuration,
    fadeCurve: widget.fadeCurve,
  );
}

/// Draws [ring] in its [look], and fades its slices to a new one by paint
/// alone.
class _LitRing extends StatefulWidget {
  const new({
    required this.ring,
    required this.paths,
    required this.look,
    required this.growth,
    required this.fadedOpacity,
    required this.fadeDuration,
    required this.fadeCurve,
  });

  final _Ring ring;
  final _SlicePaths paths;
  final ValueListenable<DonutLook> look;
  final double growth;
  final double fadedOpacity;
  final Duration fadeDuration;
  final Curve fadeCurve;

  @override
  State<_LitRing> createState() => _LitRingState();
}

class _LitRingState extends State<_LitRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  );
  late DonutLook _look = widget.look.value;

  /// The opacity of each slice where the fade starts and where it ends.
  late List<double> _opacities = _opacitiesOf(_look);
  late List<double> _fadeStart = _opacities;

  @override
  void initState() {
    super.initState();
    widget.look.addListener(_handleLook);
  }

  @override
  void didUpdateWidget(_LitRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.look != widget.look) {
      oldWidget.look.removeListener(_handleLook);
      widget.look.addListener(_handleLook);
    }
    _moveTo(widget.look.value);
  }

  @override
  void dispose() {
    widget.look.removeListener(_handleLook);
    _fade.dispose();
    super.dispose();
  }

  void _handleLook() {
    final look = widget.look.value;
    if (look != _look) setState(() => _moveTo(look));
  }

  void _moveTo(DonutLook look) {
    _look = look;
    final opacities = _opacitiesOf(look);
    if (listEquals(opacities, _opacities)) return;
    final progress = widget.fadeCurve.transform(_fade.value);
    _fadeStart = [
      for (final (index, opacity) in opacities.indexed)
        if (index < _opacities.length)
          lerpDouble(_fadeStart[index], _opacities[index], progress)!
        else
          opacity,
    ];
    _opacities = opacities;
    _fade
      ..duration = widget.fadeDuration
      ..forward(from: 0);
  }

  List<double> _opacitiesOf(DonutLook look) => [
    for (var index = 0; index < widget.ring.values.length; index++)
      if (look.lit?.contains(index) ?? true) 1 else widget.fadedOpacity,
  ];

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _DonutPainter(
      ring: widget.ring,
      paths: widget.paths,
      grown: _look.grown,
      growth: widget.growth,
      fadeStart: _fadeStart,
      opacities: _opacities,
      fade: _fade,
      fadeCurve: widget.fadeCurve,
    ),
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

  /// This ring with [growth] more of its width toward the center.
  _Ring grownBy(double growth) => _Ring(
    values: values,
    colors: colors,
    centerRadius: centerRadius - growth,
    ringWidth: ringWidth + growth,
    gap: gap,
    cornerRadius: cornerRadius,
  );

  /// Whether the slices of [other] have the same paths, whatever their colors.
  bool hasShapeOf(_Ring other) =>
      listEquals(values, other.values) &&
      centerRadius == other.centerRadius &&
      ringWidth == other.ringWidth &&
      gap == other.gap &&
      cornerRadius == other.cornerRadius;

  @override
  bool operator ==(Object other) =>
      other is _Ring && hasShapeOf(other) && listEquals(colors, other.colors);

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

/// The slice paths of one ring at one size, built once and kept until its
/// shape or the size changes.
class _SlicePaths {
  _Ring? _ring;
  Size? _size;
  List<Path?> _paths = const [];

  /// The path of the slice at [_grown], larger by [_growth].
  Path? _grownPath;
  int? _grown;
  double _growth = 0;

  /// One entry for each value of [ring], null where the slice draws nothing.
  List<Path?> of(_Ring ring, Size size) {
    final kept = _ring;
    if (kept == null || !ring.hasShapeOf(kept) || size != _size) {
      _ring = ring;
      _size = size;
      _paths = _build(ring, size.center(Offset.zero));
      _grown = null;
    }
    return _paths;
  }

  /// The path of the slice at [index] of [ring], larger by [growth] toward the
  /// center; null where it draws nothing.
  Path? grownOf(int index, _Ring ring, Size size, double growth) {
    of(ring, size);
    if (index != _grown || growth != _growth) {
      _grown = index;
      _growth = growth;
      final sweeps = _sweeps(ring.values);
      _grownPath = sweeps[index] <= 0
          ? null
          : _slice(
              ring.grownBy(growth),
              size.center(Offset.zero),
              sweeps.take(index).fold(0, (sum, sweep) => sum + sweep),
              sweeps[index],
            );
    }
    return _grownPath;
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
  const new({
    required this.ring,
    required this.paths,
    required this.grown,
    required this.growth,
    required this.fadeStart,
    required this.opacities,
    required this.fade,
    required this.fadeCurve,
  }) : super(repaint: fade);

  final _Ring ring;
  final _SlicePaths paths;
  final int? grown;
  final double growth;
  final List<double> fadeStart;
  final List<double> opacities;
  final Animation<double> fade;
  final Curve fadeCurve;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final progress = fadeCurve.transform(fade.value);
    for (final (index, atRest) in paths.of(ring, size).indexed) {
      final path = index == grown
          ? paths.grownOf(index, ring, size, growth)
          : atRest;
      if (path == null) continue;
      final color = ring.colors[index];
      final opacity = lerpDouble(fadeStart[index], opacities[index], progress)!;
      paint.color = color.withValues(alpha: color.a * opacity);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      ring != oldDelegate.ring ||
      grown != oldDelegate.grown ||
      growth != oldDelegate.growth ||
      fadeStart != oldDelegate.fadeStart ||
      opacities != oldDelegate.opacities ||
      fadeCurve != oldDelegate.fadeCurve;
}
