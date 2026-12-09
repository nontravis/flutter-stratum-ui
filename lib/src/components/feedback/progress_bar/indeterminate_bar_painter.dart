import 'package:material_ui/material_ui.dart' hide Badge;

/// Paints the two segments of Material's indeterminate linear indicator over
/// the track, at a point in one cycle.
///
/// Each segment's head and tail follow Material's own curves, laid out as
/// shares of one cycle, so one cycle of any length moves the way Material's
/// 1800 ms one does. [cycle] runs from 0.0 to 1.0 at constant speed and
/// repaints the box on each change with no rebuild. Internal: no barrel
/// exports this file.
class IndeterminateBarPainter extends CustomPainter {
  new({
    required this.cycle,
    required this.trackColor,
    required this.fillColor,
    required this.textDirection,
  }) : super(repaint: cycle);

  /// How far through one cycle the segments have moved, from 0.0 to 1.0.
  final Animation<double> cycle;

  final Color trackColor;

  final Color fillColor;

  final TextDirection textDirection;

  /// The time of one Material cycle, which the four curves' intervals share
  /// out, in milliseconds.
  static const double _materialCycle = 1800;

  static const Curve _firstHead = Interval(
    0 / _materialCycle,
    750 / _materialCycle,
    curve: Cubic(0.2, 0, 0.8, 1),
  );
  static const Curve _firstTail = Interval(
    333 / _materialCycle,
    (333 + 750) / _materialCycle,
    curve: Cubic(0.4, 0, 1, 1),
  );
  static const Curve _secondHead = Interval(
    1000 / _materialCycle,
    (1000 + 567) / _materialCycle,
    curve: Cubic(0, 0, 0.65, 1),
  );
  static const Curve _secondTail = Interval(
    1267 / _materialCycle,
    (1267 + 533) / _materialCycle,
    curve: Cubic(0.1, 0, 0.45, 1),
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = trackColor);
    final paint = Paint()..color = fillColor;
    final value = cycle.value;
    _segment(
      canvas,
      size,
      paint,
      _firstTail.transform(value),
      _firstHead.transform(value),
    );
    _segment(
      canvas,
      size,
      paint,
      _secondTail.transform(value),
      _secondHead.transform(value),
    );
  }

  /// Draws the segment from [tail] to [head], as shares of the width from the
  /// start side of [textDirection]; nothing while it has no length.
  void _segment(
    Canvas canvas,
    Size size,
    Paint paint,
    double tail,
    double head,
  ) {
    if (head - tail <= 0) return;
    final rtl = textDirection == TextDirection.rtl;
    final left = (rtl ? 1 - head : tail) * size.width;
    final right = (rtl ? 1 - tail : head) * size.width;
    canvas.drawRect(Rect.fromLTRB(left, 0, right, size.height), paint);
  }

  @override
  bool shouldRepaint(IndeterminateBarPainter oldDelegate) =>
      oldDelegate.cycle != cycle ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.textDirection != textDirection;
}
