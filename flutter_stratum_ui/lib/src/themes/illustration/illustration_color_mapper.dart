import 'dart:ui' show Color;

import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_svg/flutter_svg.dart' show ColorMapper;
import 'package:meta/meta.dart';

const _rgbMask = 0x00FFFFFF;
const _inkKeyRgb = 0x000000;
const _accentKeyRgb = 0xFF00FF;
const _fillKeyRgb = 0x00FFFF;

/// Paints an illustration's three key colors in the theme's role colors.
///
/// A color is a key by its red, green, and blue values alone; its alpha
/// multiplies the role color's alpha. Any other color passes through.
@immutable
final class IllustrationColorMapper extends ColorMapper {
  const new(this.roles);

  final StratumIllustrationRoles roles;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    final role = switch (color.toARGB32() & _rgbMask) {
      _inkKeyRgb => roles.ink,
      _accentKeyRgb => roles.accent,
      _fillKeyRgb => roles.fill,
      _ => null,
    };
    if (role == null) return color;
    return role.withValues(alpha: role.a * color.a);
  }

  @override
  bool operator ==(Object other) =>
      other is IllustrationColorMapper && other.roles == roles;

  @override
  int get hashCode => roles.hashCode;
}
