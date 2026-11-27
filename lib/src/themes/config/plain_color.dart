import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

/// An sRGB color as stages 1 to 5 hold it, with no Flutter type: 8-bit red,
/// green, and blue, and an alpha as a fraction from 0 to 1.
///
/// A hex color has alpha `AA / 255`; a built-in transparent step has the
/// alpha Figma stores, `N / 100`, which no 8-bit alpha holds. Internal: not
/// exported.
@immutable
final class PlainColor {
  /// The color of [value], read as `0xAARRGGBB`.
  const new argb(int value)
    : rgb = value & 0xFFFFFF,
      alpha = ((value >> 24) & 0xFF) / 255;

  /// The color of [rgb], read as `0xRRGGBB`, at [alpha].
  const new rgbAlpha(this.rgb, this.alpha);

  final int rgb;

  /// The opacity from 0, clear, to 1, opaque.
  final double alpha;

  int get red => rgb >> 16;

  int get green => (rgb >> 8) & 0xFF;

  int get blue => rgb & 0xFF;

  /// The color as `0xAARRGGBB`, its alpha rounded to 8 bits.
  int get argb => _alphaByte << 24 | rgb;

  /// The color as `#RRGGBBAA`, its alpha rounded to 8 bits.
  String get hex {
    final digits = (rgb * 0x100 + _alphaByte).toRadixString(16);
    return '#${digits.padLeft(8, '0').toUpperCase()}';
  }

  /// The alpha rounded to 8 bits from its 32-bit float, the way Figma
  /// exports it: 70 / 100 gives 178, not 179.
  int get _alphaByte => (Float32List.fromList([alpha])[0] * 255).round();

  @override
  bool operator ==(Object other) =>
      other is PlainColor && other.rgb == rgb && other.alpha == alpha;

  @override
  int get hashCode => Object.hash(rgb, alpha);
}
