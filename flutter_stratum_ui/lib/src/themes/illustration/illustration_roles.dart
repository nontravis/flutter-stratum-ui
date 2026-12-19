import 'dart:ui' show Color;

import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/illustration_roles.freezed.dart';

/// The colors an illustration paints in for one color set, each resolved
/// from the theme's `illustrations.roles`.
@immutable
@valueModel
class StratumIllustrationRoles with _$StratumIllustrationRoles {
  const new({required this.ink, required this.accent, required this.fill});

  /// The color of an illustration's strokes and text.
  final Color ink;

  /// The color of an illustration's highlight shapes.
  final Color accent;

  /// The color of an illustration's large filled shapes.
  final Color fill;

  /// Opaque roles, which draw an illustration's shape alone, so a tint over it
  /// keeps the tint's own alpha.
  static const opaque = StratumIllustrationRoles(
    ink: Color(0xFF000000),
    accent: Color(0xFF000000),
    fill: Color(0xFF000000),
  );

  /// Fully transparent roles, for theme data built with none.
  static const none = StratumIllustrationRoles(
    ink: Color(0x00000000),
    accent: Color(0x00000000),
    fill: Color(0x00000000),
  );
}
