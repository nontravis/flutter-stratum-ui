import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Badge;

/// Paints an outline ring and, inside it, a pie sector that covers
/// [fraction] of the segment circle, clockwise from the top.
///
/// The ring shows at every fraction, 0.0 included. Internal: no barrel
/// exports this file.
class PieFillPainter extends CustomPainter {
  const new(
    this.fraction,
    this.color, {
    required this.outerDiameter,
    required this.outlineWidth,
    required this.segmentDiameter,
  });

  /// The covered part of the segment circle, from 0.0 to 1.0.
  final double fraction;

  final Color color;

  /// The outline ring's outer diameter; its stroke lies inside it.
  final double outerDiameter;

  final double outlineWidth;

  /// The sector's diameter, centered in the box.
  final double segmentDiameter;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      (outerDiameter - outlineWidth) / 2,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = outlineWidth,
    );
    if (fraction <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: segmentDiameter / 2),
      -math.pi / 2,
      2 * math.pi * fraction,
      true,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(PieFillPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.color != color ||
      oldDelegate.outerDiameter != outerDiameter ||
      oldDelegate.outlineWidth != outlineWidth ||
      oldDelegate.segmentDiameter != segmentDiameter;
}
