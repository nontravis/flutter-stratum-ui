import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/painting.dart';

/// A [BoxShadow] that paints inside the box, not outside it.
///
/// A theme shadow level stays a `List<BoxShadow>`; a layer of this type
/// draws as an inner shadow wherever the level is used as a drop shadow.
final class StratumInnerShadow extends BoxShadow {
  const new({
    super.color,
    super.offset,
    super.blurRadius,
    super.spreadRadius,
    super.blurStyle,
  });

  /// Blends [a] and [b] like `BoxShadow.lerp`; when either side is inner, the
  /// result is inner and its blur radius never goes below 0 when a curve
  /// overshoots.
  static BoxShadow? lerp(BoxShadow? a, BoxShadow? b, double t) {
    if (a is! StratumInnerShadow && b is! StratumInnerShadow) {
      return BoxShadow.lerp(a, b, t);
    }
    final from = a ?? b!.scale(0);
    final to = b ?? a!.scale(0);
    return StratumInnerShadow(
      color: Color.lerp(from.color, to.color, t)!,
      offset: Offset.lerp(from.offset, to.offset, t)!,
      blurRadius: math.max(0, lerpDouble(from.blurRadius, to.blurRadius, t)!),
      spreadRadius: lerpDouble(from.spreadRadius, to.spreadRadius, t)!,
      blurStyle: t < 0.5 ? from.blurStyle : to.blurStyle,
    );
  }

  @override
  StratumInnerShadow scale(double factor) => StratumInnerShadow(
    color: color,
    offset: offset * factor,
    blurRadius: blurRadius * factor,
    spreadRadius: spreadRadius * factor,
    blurStyle: blurStyle,
  );

  @override
  StratumInnerShadow copyWith({
    Color? color,
    Offset? offset,
    double? blurRadius,
    double? spreadRadius,
    BlurStyle? blurStyle,
  }) => StratumInnerShadow(
    color: color ?? this.color,
    offset: offset ?? this.offset,
    blurRadius: blurRadius ?? this.blurRadius,
    spreadRadius: spreadRadius ?? this.spreadRadius,
    blurStyle: blurStyle ?? this.blurStyle,
  );

  @override
  String toString() =>
      'StratumInnerShadow($color, $offset, $blurRadius, $spreadRadius, '
      '$blurStyle)';
}
