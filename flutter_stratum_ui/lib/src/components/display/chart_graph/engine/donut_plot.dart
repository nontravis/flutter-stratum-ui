import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What reading and picking change on a donut at rest, and nothing of its
/// values: the places that stay [lit], null for all of them, and the one that
/// is [grown], null for none.
///
/// Places are counted through the rings, the outer one first, with the empty
/// ones.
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

/// One ring of a donut: the value and the color of each place along it, and
/// its edges.
@internal
@immutable
class DonutRing {
  const new({
    required this.values,
    required this.colors,
    required this.centerRadius,
    required this.ringWidth,
  });

  final List<double> values;

  /// A null color leaves its place empty.
  final List<Color?> colors;
  final double centerRadius;
  final double ringWidth;

  /// The ring [t] of the way from [a] to [b]; a slice [a] lacks starts at its
  /// value in [b].
  static DonutRing lerp(DonutRing a, DonutRing b, double t) => DonutRing(
    values: [
      for (final (index, value) in b.values.indexed)
        lerpDouble(a.values.elementAtOrNull(index) ?? value, value, t)!,
    ],
    colors: [
      for (final (index, color) in b.colors.indexed)
        Color.lerp(a.colors.elementAtOrNull(index) ?? color, color, t),
    ],
    centerRadius: lerpDouble(a.centerRadius, b.centerRadius, t)!,
    ringWidth: lerpDouble(a.ringWidth, b.ringWidth, t)!,
  );

  /// This ring with [growth] more of its width toward the center.
  DonutRing grownBy(double growth) => DonutRing(
    values: values,
    colors: colors,
    centerRadius: centerRadius - growth,
    ringWidth: ringWidth + growth,
  );

  /// Whether the slices of [other] have the same paths, whatever their colors.
  bool hasShapeOf(DonutRing other) =>
      listEquals(values, other.values) &&
      centerRadius == other.centerRadius &&
      ringWidth == other.ringWidth;

  @override
  bool operator ==(Object other) =>
      other is DonutRing &&
      hasShapeOf(other) &&
      listEquals(colors, other.colors);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(values),
    Object.hashAll(colors),
    centerRadius,
    ringWidth,
  );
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
    required this.rings,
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

  final List<DonutRing> rings;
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
  _DonutTween? _donut;

  // MARK: - Lifecycle

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _donut = visitor(
      _donut,
      _Donut(
        rings: widget.rings,
        gap: _restingGap(widget.rings, widget.gap),
        cornerRadius: widget.cornerRadius,
      ),
      (value) => _DonutTween(begin: value as _Donut),
    ) as _DonutTween?;
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) => _LitDonut(
    donut: _donut!.evaluate(animation),
    paths: _paths,
    look: widget.look,
    growth: widget.growth,
    fadedOpacity: widget.fadedOpacity,
    fadeDuration: widget.fadeDuration,
    fadeCurve: widget.fadeCurve,
  );
}

/// Draws [donut] in its [look], and fades its slices to a new one by paint
/// alone.
class _LitDonut extends StatefulWidget {
  const new({
    required this.donut,
    required this.paths,
    required this.look,
    required this.growth,
    required this.fadedOpacity,
    required this.fadeDuration,
    required this.fadeCurve,
  });

  final _Donut donut;
  final _SlicePaths paths;
  final ValueListenable<DonutLook> look;
  final double growth;
  final double fadedOpacity;
  final Duration fadeDuration;
  final Curve fadeCurve;

  @override
  State<_LitDonut> createState() => _LitDonutState();
}

class _LitDonutState extends State<_LitDonut>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  );
  late DonutLook _look = widget.look.value;

  /// The opacity of each place where the fade starts and where it ends.
  late List<double> _opacities = _opacitiesOf(_look);
  late List<double> _fadeStart = _opacities;

  @override
  void initState() {
    super.initState();
    widget.look.addListener(_handleLook);
  }

  @override
  void didUpdateWidget(_LitDonut oldWidget) {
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
    for (var index = 0; index < widget.donut.placeCount; index++)
      if (look.lit?.contains(index) ?? true) 1 else widget.fadedOpacity,
  ];

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _DonutPainter(
      donut: widget.donut,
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

/// The gap the slices of all [rings] share at rest: [gap], less where it would
/// be wider than what the thinnest slice of a ring draws beside it at its outer
/// edge.
///
/// Taken from a donut at rest, never from a frame of a run, where a slice on
/// its way in or out is thinner than any that stays.
double _restingGap(List<DonutRing> rings, double gap) =>
    rings.map(_widestGapIn).fold(math.max(gap, 0), math.min);

double _widestGapIn(DonutRing ring) {
  var thinnest = math.pi;
  for (final (index, sweep) in _sweeps(ring.values).indexed) {
    if (sweep > 0 && ring.colors[index] != null) {
      thinnest = math.min(thinnest, sweep);
    }
  }
  return (ring.centerRadius + ring.ringWidth) * math.sin(thinnest / 2);
}

/// What one frame of the donut draws.
@immutable
class _Donut {
  const new({
    required this.rings,
    required this.gap,
    required this.cornerRadius,
  });

  final List<DonutRing> rings;
  final double gap;
  final double cornerRadius;

  /// The donut [t] of the way from [a] to [b]; a ring [a] lacks shows at once.
  static _Donut lerp(_Donut a, _Donut b, double t) => _Donut(
    rings: [
      for (final (index, ring) in b.rings.indexed)
        DonutRing.lerp(a.rings.elementAtOrNull(index) ?? ring, ring, t),
    ],
    gap: lerpDouble(a.gap, b.gap, t)!,
    cornerRadius: lerpDouble(a.cornerRadius, b.cornerRadius, t)!,
  );

  /// How many places all rings hold, the empty ones counted.
  int get placeCount => rings.fold(0, (sum, ring) => sum + ring.values.length);

  /// The color of each place, null for an empty one.
  Iterable<Color?> get colors => rings.expand((ring) => ring.colors);

  /// Whether the slices of [other] have the same paths, whatever their colors.
  bool hasShapeOf(_Donut other) {
    if (rings.length != other.rings.length) return false;
    for (final (index, ring) in rings.indexed) {
      if (!ring.hasShapeOf(other.rings[index])) return false;
    }
    return gap == other.gap && cornerRadius == other.cornerRadius;
  }

  @override
  bool operator ==(Object other) =>
      other is _Donut &&
      listEquals(rings, other.rings) &&
      gap == other.gap &&
      cornerRadius == other.cornerRadius;

  @override
  int get hashCode => Object.hash(Object.hashAll(rings), gap, cornerRadius);
}

class _DonutTween extends Tween<_Donut> {
  new({super.begin});

  @override
  _Donut lerp(double t) => _Donut.lerp(begin!, end!, t);
}

/// Where one place stands: its [ring], and its angle in radians.
class _Stretch {
  const new({required this.ring, required this.start, required this.sweep});

  final DonutRing ring;
  final double start;
  final double sweep;
}

/// The slice paths of one donut at one size, built once and kept until its
/// shape or the size changes.
class _SlicePaths {
  _Donut? _donut;
  Size? _size;
  List<_Stretch> _stretches = const [];
  List<Path?> _paths = const [];

  /// The path of the slice at [_grown], larger by [_growth].
  Path? _grownPath;
  int? _grown;
  double _growth = 0;

  /// One entry for each place of [donut], null where the slice draws nothing.
  List<Path?> of(_Donut donut, Size size) {
    final kept = _donut;
    if (kept == null || !donut.hasShapeOf(kept) || size != _size) {
      final center = size.center(Offset.zero);
      _donut = donut;
      _size = size;
      _stretches = [for (final ring in donut.rings) ..._stretchesOf(ring)];
      _paths = [
        for (final _Stretch(:ring, :start, :sweep) in _stretches)
          if (sweep > 0) _slice(donut, ring, center, start, sweep) else null,
      ];
      _grown = null;
    }
    return _paths;
  }

  /// The path of the slice at [index] of [donut], larger by [growth] toward the
  /// center; null where it draws nothing.
  Path? grownOf(int index, _Donut donut, Size size, double growth) {
    of(donut, size);
    if (index != _grown || growth != _growth) {
      _grown = index;
      _growth = growth;
      final _Stretch(:ring, :start, :sweep) = _stretches[index];
      _grownPath = sweep > 0
          ? _slice(
              donut,
              ring.grownBy(growth),
              size.center(Offset.zero),
              start,
              sweep,
            )
          : null;
    }
    return _grownPath;
  }

  List<_Stretch> _stretchesOf(DonutRing ring) {
    final stretches = <_Stretch>[];
    var start = 0.0;
    for (final sweep in _sweeps(ring.values)) {
      stretches.add(_Stretch(ring: ring, start: start, sweep: sweep));
      start += sweep;
    }
    return stretches;
  }

  /// The path of the slice from [start] over [sweep], both in radians, or
  /// null when the gap leaves nothing of it.
  Path? _slice(
    _Donut donut,
    DonutRing ring,
    Offset center,
    double start,
    double sweep,
  ) {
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

    final halfGap = donut.gap / 2;
    // The sine of half the sweep: how fast the two edges part, per px out.
    final spread = math.sin(math.min(sweep, math.pi) / 2);
    if (outer * spread <= halfGap) return null;
    // The largest circles that touch both edges and their own arc.
    final outerCorner = _corner(
      donut,
      ring,
      (outer * spread - halfGap) / (1 + spread),
    );
    final innerCorner = _corner(
      donut,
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

  /// The corner radius of [donut] that fits the width of [ring] and [limit].
  double _corner(_Donut donut, DonutRing ring, double limit) => math.max(
    0,
    math.min(donut.cornerRadius, math.min(ring.ringWidth / 2, limit)),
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
    required this.donut,
    required this.paths,
    required this.grown,
    required this.growth,
    required this.fadeStart,
    required this.opacities,
    required this.fade,
    required this.fadeCurve,
  }) : super(repaint: fade);

  final _Donut donut;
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
    final atRest = paths.of(donut, size);
    for (final (index, color) in donut.colors.indexed) {
      final path = index == grown
          ? paths.grownOf(index, donut, size, growth)
          : atRest[index];
      if (path == null || color == null) continue;
      final opacity = lerpDouble(fadeStart[index], opacities[index], progress)!;
      paint.color = color.withValues(alpha: color.a * opacity);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      donut != oldDelegate.donut ||
      grown != oldDelegate.grown ||
      growth != oldDelegate.growth ||
      fadeStart != oldDelegate.fadeStart ||
      opacities != oldDelegate.opacities ||
      fadeCurve != oldDelegate.fadeCurve;
}
