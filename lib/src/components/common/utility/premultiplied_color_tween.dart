import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart' show internal;

/// Blends two colors with their alpha weighting each channel, so a fade to or
/// from a translucent color never passes through a darker or lighter color
/// than both ends.
///
/// A plain `Color.lerp` blends straight channels: a fade from translucent
/// black `0f000000` to amber runs through near-black at rising alpha, and the
/// frames dip below both ends. A null end counts as the other end at alpha 0.
///
/// Internal: for components in this package, not for apps.
@internal
class PremultipliedColorTween extends Tween<Color?> {
  new({super.begin, super.end});

  @override
  Color? lerp(double t) {
    final a = begin;
    final b = end;
    if (a == null && b == null) return null;
    final from = a ?? b!.withValues(alpha: 0);
    final to = b ?? a!.withValues(alpha: 0);
    final alpha = _mix(from.a, to.a, t);
    if (alpha <= 0) return const Color(0x00000000);
    return Color.from(
      alpha: alpha,
      red: _channel(from.r * from.a, to.r * to.a, t, alpha),
      green: _channel(from.g * from.a, to.g * to.a, t, alpha),
      blue: _channel(from.b * from.a, to.b * to.a, t, alpha),
    );
  }

  static double _mix(double a, double b, double t) => a + (b - a) * t;

  static double _channel(double a, double b, double t, double alpha) =>
      (_mix(a, b, t) / alpha).clamp(0, 1);
}
