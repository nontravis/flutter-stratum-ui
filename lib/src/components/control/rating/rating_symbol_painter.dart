import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Paints one rating symbol, a star, a heart, or a dot, centered in its box,
/// with the Figma look of its selected or unselected state.
///
/// The box is square for a star and a heart, and three quarters as wide as
/// it is high for a dot.
///
/// The star and heart are the Figma vector paths fitted into the box Figma
/// draws them in at the step of [metrics], then scaled by the side over the
/// step's side; the dot is a circle of half the box height. Internal: no barrel
/// exports this file.
class RatingSymbolPainter extends CustomPainter {
  const new({
    required this.style,
    required this.metrics,
    required this.fill,
    required this.stroke,
  });

  /// Which symbol to draw.
  final StratumRatingStyle style;

  /// The lengths of the Figma step whose box the symbol fits.
  final StratumRatingMetrics metrics;

  /// The color of the symbol's fill.
  final Color fill;

  /// The color of the 1 px line around the symbol.
  final Color stroke;

  static const double _strokeWidth = 1;

  /// The box the large step's star path fills, in its 40 px box.
  static const Rect _starSource = Rect.fromLTWH(
    10 / 3,
    10 / 3,
    100 / 3,
    95 / 3,
  );

  /// The box the large step's heart path fills, in its 40 px box.
  static const Rect _heartSource = Rect.fromLTWH(5, 8.33, 30, 24.2014);

  /// The share of the box height the dot's diameter covers.
  static const double _dotShare = 0.5;

  static final Path _star = _starPath();
  static final Path _heart = _heartPath();
  static final Path _smallStar = _smallStarPath();
  static final Path _smallHeart = _smallHeartPath();

  /// The small step's own Figma star, a squatter one, 12 by 12 px at (2, 2) of
  /// the 16 px box.
  static Path _smallStarPath() => Path()
    ..moveTo(8, 2)
    ..lineTo(9.7799, 6.0575)
    ..lineTo(14, 6.5836)
    ..lineTo(10.88, 9.6174)
    ..lineTo(11.7082, 14)
    ..lineTo(8, 11.8175)
    ..lineTo(4.2918, 14)
    ..lineTo(5.12, 9.6174)
    ..lineTo(2, 6.5836)
    ..lineTo(6.2201, 6.0575)
    ..close();

  /// The small step's own Figma heart, a rounder one, 12 by 10.24 px at (2, 3)
  /// of the 16 px box, filled even-odd.
  static Path _smallHeartPath() => Path()
    ..fillType = PathFillType.evenOdd
    ..moveTo(2.8787, 3.8787)
    ..cubicTo(4.0503, 2.7071, 5.9497, 2.7071, 7.1213, 3.8787)
    ..lineTo(8, 4.7574)
    ..lineTo(8.8787, 3.8787)
    ..cubicTo(10.0503, 2.7071, 11.9497, 2.7071, 13.1213, 3.8787)
    ..cubicTo(14.2929, 5.0503, 14.2929, 6.9497, 13.1213, 8.1213)
    ..lineTo(8, 13.2426)
    ..lineTo(2.8787, 8.1213)
    ..cubicTo(1.7071, 6.9497, 1.7071, 5.0503, 2.8787, 3.8787)
    ..close();

  /// The Figma star, 33.333 by 31.667 px at (3.333, 3.333) of the 40 px box.
  static Path _starPath() => Path()
    ..moveTo(20, 28.7833)
    ..lineTo(30.3, 35)
    ..lineTo(27.5667, 23.2833)
    ..lineTo(36.6667, 15.4)
    ..lineTo(24.6833, 14.3667)
    ..lineTo(20, 3.3333)
    ..lineTo(15.3167, 14.3667)
    ..lineTo(3.3333, 15.4)
    ..lineTo(12.4167, 23.2833)
    ..lineTo(9.7, 35)
    ..close();

  /// The Figma heart, 30 by 24.201 px at (5, 8.33) of the 40 px box, filled
  /// even-odd.
  static Path _heartPath() => Path()
    ..fillType = PathFillType.evenOdd
    ..moveTo(6.8945, 10.8474)
    ..cubicTo(9.6464, 7.7515, 14.3869, 7.4726, 17.4828, 10.2245)
    ..lineTo(20.0001, 12.4621)
    ..lineTo(22.5174, 10.2245)
    ..cubicTo(25.6132, 7.4726, 30.3538, 7.7515, 33.1056, 10.8474)
    ..cubicTo(35.8575, 13.9432, 35.5787, 18.6838, 32.4828, 21.4357)
    ..lineTo(20.0001, 32.5314)
    ..lineTo(7.5174, 21.4357)
    ..cubicTo(4.4215, 18.6838, 4.1426, 13.9432, 6.8945, 10.8474)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = fill;
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = stroke;
    switch (style) {
      case StratumRatingStyle.dot:
        final center = size.center(Offset.zero);
        final radius = size.height * _dotShare / 2;
        canvas
          ..drawCircle(center, radius, fillPaint)
          ..drawCircle(center, radius, linePaint);
      case StratumRatingStyle.star:
        _draw(
          canvas,
          size,
          metrics.hasOwnShapes ? _smallStar : _star,
          metrics.hasOwnShapes ? metrics.starBox : _starSource,
          metrics.starBox,
          fillPaint,
          linePaint,
        );
      case StratumRatingStyle.heart:
        _draw(
          canvas,
          size,
          metrics.hasOwnShapes ? _smallHeart : _heart,
          metrics.hasOwnShapes ? metrics.heartBox : _heartSource,
          metrics.heartBox,
          fillPaint,
          linePaint,
        );
    }
  }

  void _draw(
    Canvas canvas,
    Size size,
    Path figma,
    Rect source,
    Rect target,
    Paint fillPaint,
    Paint linePaint,
  ) {
    final scale = size.shortestSide / metrics.stepSide;
    final matrix = Matrix4.diagonal3Values(scale, scale, 1)
      ..translateByDouble(target.left, target.top, 0, 1)
      ..scaleByDouble(
        target.width / source.width,
        target.height / source.height,
        1,
        1,
      )
      ..translateByDouble(-source.left, -source.top, 0, 1);
    final path = figma.transform(matrix.storage);
    canvas
      ..drawPath(path, fillPaint)
      ..drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(RatingSymbolPainter oldDelegate) =>
      style != oldDelegate.style ||
      metrics != oldDelegate.metrics ||
      fill != oldDelegate.fill ||
      stroke != oldDelegate.stroke;
}
