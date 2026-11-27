import 'package:flutter_stratum_ui/src/themes/config/shadow_layer.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/illustration_roles_config.freezed.dart';

/// The three colors of `illustrations.roles`, with no Flutter type, so stage 5
/// builds it in the Dart VM. The theme layer turns it into a
/// `StratumIllustrationRoles` for each color set.
@immutable
@valueModel
class StratumIllustrationRolesConfig with _$StratumIllustrationRolesConfig {
  const new({required this.ink, required this.accent, required this.fill});

  /// The color of an illustration's strokes and text.
  final StratumLayerColor ink;

  /// The color of an illustration's highlight shapes.
  final StratumLayerColor accent;

  /// The color of an illustration's large filled shapes.
  final StratumLayerColor fill;
}
