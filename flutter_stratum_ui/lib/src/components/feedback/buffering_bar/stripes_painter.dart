import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart' hide Badge;

/// The share of one stripe period a stripe covers, the rest being the gap:
/// the Figma stripes and their gaps are equally wide.
const double _stripeShare = 0.5;

/// The width in logical pixels over which a stripe's edge fades, so a slanted
/// edge draws anti-aliased where a hard gradient stop would stair-step.
const double _edgeFade = 1;

/// Paints diagonal stripes over the first [extent] of the box's width, from
/// the start side of [textDirection].
///
/// One stripe and one gap together span the box's height, and each stripe
/// slants at 45 degrees. One repeating gradient shader draws them, so a
/// frame costs the same at any width or thickness. [offset] moves the
/// pattern along by up to one period, and repaints the box on each of its
/// changes with no rebuild. Internal: no barrel exports this file.
class StripesPainter extends CustomPainter {
  new(
    this.offset,
    this.extent,
    this.color, {
    this.textDirection = TextDirection.ltr,
    StripesShaderCache? cache,
  }) : _cache = cache ?? StripesShaderCache(),
       super(repaint: offset);

  /// How far through one period the pattern has moved, from 0.0 to 1.0.
  final Animation<double> offset;

  /// The covered share of the box's width, from 0.0 to 1.0.
  final double extent;

  final Color color;

  final TextDirection textDirection;

  /// The shader and paint a frame reuses; [offset] only moves the canvas.
  final StripesShaderCache _cache;

  /// The cache this painter draws with.
  @visibleForTesting
  StripesShaderCache get cache => _cache;

  @override
  void paint(Canvas canvas, Size size) {
    final reach = size.width * extent.clamp(0.0, 1.0);
    final period = size.height;
    if (reach <= 0 || period <= 0) return;
    final rtl = textDirection == TextDirection.rtl;
    final covered = Rect.fromPoints(
      Offset(rtl ? size.width - reach : 0, 0),
      Offset(rtl ? size.width : reach, size.height),
    );
    // Shifting the pattern by [shift] equals drawing the rect `shift` back
    // under a canvas moved `shift` along, with the shader's shear fixed.
    final shift = (rtl ? -1 : 1) * offset.value * period;
    final paint = _cache.paintFor(period, size.width, color, rtl: rtl);
    canvas
      ..save()
      ..clipRect(covered)
      ..translate(shift, 0)
      ..drawRect(covered.shift(Offset(-shift, 0)), paint)
      ..restore();
  }

  @override
  bool shouldRepaint(StripesPainter oldDelegate) =>
      oldDelegate.offset != offset ||
      oldDelegate.extent != extent ||
      oldDelegate.color != color ||
      oldDelegate.textDirection != textDirection;
}

/// The shader and paint of [StripesPainter], kept apart from the painter so
/// a rebuilt painter that a bar's State hands the same cache reuses them.
///
/// Builds the shader again only when the period, width, color, or direction
/// changes. Internal: no barrel exports this file.
class StripesShaderCache {
  ui.Shader? _shader;
  ({double period, double width, Color color, bool rtl})? _key;

  final Paint _paint = Paint();

  /// The paint holding the shader for these values.
  Paint paintFor(
    double period,
    double width,
    Color color, {
    required bool rtl,
  }) {
    final key = (period: period, width: width, color: color, rtl: rtl);
    if (_shader == null || _key != key) {
      _shader = _build(period, width, color, rtl: rtl);
      _key = key;
    }
    return _paint..shader = _shader;
  }

  /// A gradient along the pattern axis, one period long, repeating, sheared
  /// so its bands slant at 45 degrees; mirrored for right-to-left.
  static ui.Shader _build(
    double period,
    double width,
    Color color, {
    required bool rtl,
  }) {
    final fade = math.min(_edgeFade / period, _stripeShare / 2);
    final clear = color.withValues(alpha: 0);
    final matrix = Matrix4.identity();
    if (rtl) {
      matrix
        ..setEntry(0, 0, -1)
        ..setEntry(0, 1, -1)
        ..setEntry(0, 3, width);
    } else {
      matrix.setEntry(0, 1, 1);
    }
    return ui.Gradient.linear(
      Offset.zero,
      Offset(period, 0),
      [clear, color, color, clear, clear],
      [0, fade, _stripeShare, _stripeShare + fade, 1],
      TileMode.repeated,
      matrix.storage,
    );
  }
}
