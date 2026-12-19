import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_emotion.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Paints one rating face, angry to grinning, in a square box, with the Figma
/// look of its picked or unpicked state.
///
/// The disc is a circle inset in the box Figma draws it in at the step of
/// [metrics], and the features are the Figma vector paths of the large step
/// scaled with the disc, then scaled by the side over the step's side, so one
/// drawing serves every size. Internal: no barrel exports this file.
class RatingFacePainter extends CustomPainter {
  const new({
    required this.emotion,
    required this.metrics,
    required this.fill,
    required this.stroke,
    required this.parts,
    required this.teeth,
  });

  /// Which face to draw.
  final StratumRatingEmotion emotion;

  /// The lengths of the Figma step whose box the face fits.
  final StratumRatingMetrics metrics;

  /// The color of the disc.
  final Color fill;

  /// The color of the 1 px line around the disc.
  final Color stroke;

  /// The color of the eyes, brows, and mouth.
  final Color parts;

  /// The color of the teeth; only the grinning face draws them.
  final Color teeth;

  static const double _strokeWidth = 1;

  /// The side of the disc in the large step's 40 px box, which the feature
  /// paths are drawn against.
  static const double _largeDisc = 36;

  static final Path _angry = _angryPath();
  static final Path _frowning = _frowningPath();
  static final Path _neutral = _neutralPath();
  static final Path _smiling = _smilingPath();
  static final Path _grinning = _grinningPath();
  static final Path _grinningTeeth = _teethPath();

  static Path _featuresOf(StratumRatingEmotion emotion) => switch (emotion) {
    StratumRatingEmotion.angry => _angry,
    StratumRatingEmotion.frowning => _frowning,
    StratumRatingEmotion.neutral => _neutral,
    StratumRatingEmotion.smiling => _smiling,
    StratumRatingEmotion.grinning => _grinning,
  };

  /// The angry face features: the mouth and two brows with eyes, 24 by 16.5
  /// px at (8, 16) of the 40 px box.
  static Path _angryPath() => Path()
    ..moveTo(27.484, 31.879)
    ..cubicTo(27.439, 31.7, 26.316, 27.5, 19.999, 27.5)
    ..cubicTo(13.681, 27.5, 12.559, 31.7, 12.514, 31.879)
    ..cubicTo(12.459, 32.096, 12.557, 32.321, 12.751, 32.433)
    ..cubicTo(12.946, 32.542, 13.19, 32.512, 13.351, 32.356)
    ..cubicTo(13.37, 32.337, 15.305, 30.5, 19.999, 30.5)
    ..cubicTo(24.693, 30.5, 26.629, 32.337, 26.647, 32.355)
    ..cubicTo(26.743, 32.45, 26.871, 32.5, 26.999, 32.5)
    ..cubicTo(27.083, 32.5, 27.168, 32.479, 27.245, 32.436)
    ..cubicTo(27.441, 32.324, 27.539, 32.097, 27.484, 31.879)
    ..close()
    ..moveTo(17.706, 19.293)
    ..cubicTo(14.451, 16.038, 9.22, 16, 8.999, 16)
    ..cubicTo(8.447, 16, 8, 16.447, 8, 16.998)
    ..cubicTo(7.999, 17.55, 8.446, 17.998, 8.998, 18)
    ..cubicTo(9.027, 18, 10.923, 18.022, 12.981, 18.737)
    ..cubicTo(12.388, 19.377, 11.999, 20.371, 11.999, 21.5)
    ..cubicTo(11.999, 23.434, 13.118, 25, 14.499, 25)
    ..cubicTo(15.88, 25, 16.999, 23.434, 16.999, 21.5)
    ..cubicTo(16.999, 21.326, 16.98, 21.16, 16.962, 20.993)
    ..cubicTo(16.975, 20.993, 16.987, 21, 16.999, 21)
    ..cubicTo(17.255, 21, 17.511, 20.902, 17.706, 20.707)
    ..cubicTo(18.097, 20.316, 18.097, 19.684, 17.706, 19.293)
    ..close()
    ..moveTo(30.999, 16)
    ..cubicTo(30.778, 16, 25.548, 16.038, 22.292, 19.293)
    ..cubicTo(21.901, 19.684, 21.901, 20.316, 22.292, 20.707)
    ..cubicTo(22.487, 20.902, 22.743, 21, 22.999, 21)
    ..cubicTo(23.012, 21, 23.023, 20.993, 23.035, 20.993)
    ..cubicTo(23.019, 21.16, 22.999, 21.326, 22.999, 21.5)
    ..cubicTo(22.999, 23.434, 24.118, 25, 25.499, 25)
    ..cubicTo(26.88, 25, 27.999, 23.434, 27.999, 21.5)
    ..cubicTo(27.999, 20.371, 27.61, 19.377, 27.017, 18.737)
    ..cubicTo(29.075, 18.022, 30.971, 18, 31.001, 18)
    ..cubicTo(31.552, 17.998, 31.999, 17.55, 31.998, 16.998)
    ..cubicTo(31.997, 16.447, 31.551, 16, 30.999, 16)
    ..close();

  /// The frowning face features: two eyes and the mouth, 17 by 18 px at
  /// (11.5, 12) of the 40 px box.
  static Path _frowningPath() => Path()
    ..moveTo(14, 19)
    ..cubicTo(15.3807, 19, 16.5, 17.433, 16.5, 15.5)
    ..cubicTo(16.5, 13.567, 15.3807, 12, 14, 12)
    ..cubicTo(12.6193, 12, 11.5, 13.567, 11.5, 15.5)
    ..cubicTo(11.5, 17.433, 12.6193, 19, 14, 19)
    ..close()
    ..moveTo(28.5, 15.5)
    ..cubicTo(28.5, 17.433, 27.3807, 19, 26, 19)
    ..cubicTo(24.6193, 19, 23.5, 17.433, 23.5, 15.5)
    ..cubicTo(23.5, 13.567, 24.6193, 12, 26, 12)
    ..cubicTo(27.3807, 12, 28.5, 13.567, 28.5, 15.5)
    ..close()
    ..moveTo(27.4851, 29.379)
    ..cubicTo(27.4401, 29.2, 26.3171, 25, 20.0001, 25)
    ..cubicTo(13.6821, 25, 12.5601, 29.2, 12.5151, 29.379)
    ..cubicTo(12.4601, 29.596, 12.5581, 29.821, 12.7521, 29.933)
    ..cubicTo(12.9471, 30.044, 13.1911, 30.011, 13.3521, 29.856)
    ..cubicTo(13.3711, 29.837, 15.3061, 28, 20.0001, 28)
    ..cubicTo(24.6941, 28, 26.6301, 29.837, 26.6481, 29.855)
    ..cubicTo(26.7441, 29.95, 26.8721, 30, 27.0001, 30)
    ..cubicTo(27.0841, 30, 27.1691, 29.979, 27.2461, 29.936)
    ..cubicTo(27.4421, 29.824, 27.5401, 29.597, 27.4851, 29.379)
    ..close();

  /// The neutral face features: two eyes and a straight mouth, 18 by 13 px at
  /// (11, 15) of the 40 px box.
  static Path _neutralPath() => Path()
    ..moveTo(13.5, 22)
    ..cubicTo(14.8807, 22, 16, 20.433, 16, 18.5)
    ..cubicTo(16, 16.567, 14.8807, 15, 13.5, 15)
    ..cubicTo(12.1193, 15, 11, 16.567, 11, 18.5)
    ..cubicTo(11, 20.433, 12.1193, 22, 13.5, 22)
    ..close()
    ..moveTo(26.5, 22)
    ..cubicTo(27.8807, 22, 29, 20.433, 29, 18.5)
    ..cubicTo(29, 16.567, 27.8807, 15, 26.5, 15)
    ..cubicTo(25.1193, 15, 24, 16.567, 24, 18.5)
    ..cubicTo(24, 20.433, 25.1193, 22, 26.5, 22)
    ..close()
    ..moveTo(13, 28)
    ..lineTo(27, 28)
    ..cubicTo(27.553, 28, 28, 27.553, 28, 27)
    ..cubicTo(28, 26.447, 27.553, 26, 27, 26)
    ..lineTo(13, 26)
    ..cubicTo(12.448, 26, 12, 26.447, 12, 27)
    ..cubicTo(12, 27.553, 12.448, 28, 13, 28)
    ..close();

  /// The smiling face features: two eyes and the mouth, 17 by 18 px at (11.5,
  /// 12) of the 40 px box.
  static Path _smilingPath() => Path()
    ..moveTo(14, 19)
    ..cubicTo(15.3807, 19, 16.5, 17.433, 16.5, 15.5)
    ..cubicTo(16.5, 13.567, 15.3807, 12, 14, 12)
    ..cubicTo(12.6193, 12, 11.5, 13.567, 11.5, 15.5)
    ..cubicTo(11.5, 17.433, 12.6193, 19, 14, 19)
    ..close()
    ..moveTo(12.515, 25.621)
    ..cubicTo(12.56, 25.8, 13.683, 30, 20, 30)
    ..cubicTo(26.318, 30, 27.44, 25.8, 27.485, 25.621)
    ..cubicTo(27.54, 25.404, 27.442, 25.179, 27.248, 25.067)
    ..cubicTo(27.053, 24.956, 26.809, 24.989, 26.648, 25.144)
    ..cubicTo(26.629, 25.163, 24.694, 27, 20, 27)
    ..cubicTo(15.306, 27, 13.37, 25.163, 13.352, 25.145)
    ..cubicTo(13.256, 25.05, 13.128, 25, 13, 25)
    ..cubicTo(12.916, 25, 12.831, 25.021, 12.754, 25.064)
    ..cubicTo(12.558, 25.176, 12.46, 25.403, 12.515, 25.621)
    ..close()
    ..moveTo(28.5, 15.5)
    ..cubicTo(28.5, 17.433, 27.3807, 19, 26, 19)
    ..cubicTo(24.6193, 19, 23.5, 17.433, 23.5, 15.5)
    ..cubicTo(23.5, 13.567, 24.6193, 12, 26, 12)
    ..cubicTo(27.3807, 12, 28.5, 13.567, 28.5, 15.5)
    ..close();

  /// The grinning face features: two eyes and the open mouth, 22 by 21 px at
  /// (9, 12) of the 40 px box.
  static Path _grinningPath() => Path()
    ..moveTo(14, 19)
    ..cubicTo(15.3807, 19, 16.5, 17.433, 16.5, 15.5)
    ..cubicTo(16.5, 13.567, 15.3807, 12, 14, 12)
    ..cubicTo(12.6193, 12, 11.5, 13.567, 11.5, 15.5)
    ..cubicTo(11.5, 17.433, 12.6193, 19, 14, 19)
    ..close()
    ..moveTo(20, 23)
    ..cubicTo(16.377, 23, 13.973, 22.578, 11, 22)
    ..cubicTo(10.321, 21.869, 9, 22, 9, 24)
    ..cubicTo(9, 28, 13.595, 33, 20, 33)
    ..cubicTo(26.404, 33, 31, 28, 31, 24)
    ..cubicTo(31, 22, 29.679, 21.868, 29, 22)
    ..cubicTo(26.027, 22.578, 23.623, 23, 20, 23)
    ..close()
    ..moveTo(28.5, 15.5)
    ..cubicTo(28.5, 17.433, 27.3807, 19, 26, 19)
    ..cubicTo(24.6193, 19, 23.5, 17.433, 23.5, 15.5)
    ..cubicTo(23.5, 13.567, 24.6193, 12, 26, 12)
    ..cubicTo(27.3807, 12, 28.5, 13.567, 28.5, 15.5)
    ..close();

  /// The teeth of the grinning face, 18 by 4 px at (11, 24) of the 40 px box.
  static Path _teethPath() => Path()
    ..moveTo(11, 24)
    ..cubicTo(11, 24, 14, 25, 20, 25)
    ..cubicTo(26, 25, 29, 24, 29, 24)
    ..cubicTo(29, 24, 27, 28, 20, 28)
    ..cubicTo(13, 28, 11, 24, 11, 24)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / metrics.stepSide;
    final inset = metrics.faceInset;
    final discScale = metrics.faceDisc / _largeDisc;
    final discPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = fill;
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = stroke;
    final center = size.center(Offset.zero);
    final radius = scale * metrics.faceDisc / 2;
    canvas
      ..drawCircle(center, radius, discPaint)
      ..drawCircle(center, radius, linePaint);
    final matrix = Matrix4.diagonal3Values(scale, scale, 1)
      ..translateByDouble(inset, inset, 0, 1)
      ..scaleByDouble(discScale, discScale, 1, 1)
      ..translateByDouble(-inset, -inset, 0, 1);
    canvas.drawPath(
      _featuresOf(emotion).transform(matrix.storage),
      Paint()
        ..style = PaintingStyle.fill
        ..color = parts,
    );
    if (emotion == StratumRatingEmotion.grinning) {
      canvas.drawPath(
        _grinningTeeth.transform(matrix.storage),
        Paint()
          ..style = PaintingStyle.fill
          ..color = teeth,
      );
    }
  }

  @override
  bool shouldRepaint(RatingFacePainter oldDelegate) =>
      emotion != oldDelegate.emotion ||
      metrics != oldDelegate.metrics ||
      fill != oldDelegate.fill ||
      stroke != oldDelegate.stroke ||
      parts != oldDelegate.parts ||
      teeth != oldDelegate.teeth;
}
