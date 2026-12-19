import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_avatar_group_style.freezed.dart';

/// The look of one avatar group, passed as its `customStyle`. Each field set
/// here wins over the theme's value; a field left null keeps it.
///
/// Also the escape hatch of a contrast exception: set [overflowTextColor] to
/// a color that passes where the theme's secondary text color does not.
@valueModel
abstract class StratumAvatarGroupStyle with _$StratumAvatarGroupStyle {
  const factory({
    /// The text color of the overflow button's count.
    Color? overflowTextColor,
  }) = _StratumAvatarGroupStyle;

  const new _();

  /// These fields with [other]'s laid over them, field by field: a field
  /// [other] leaves null keeps this one's.
  StratumAvatarGroupStyle merge(StratumAvatarGroupStyle? other) {
    if (other == null) return this;
    return StratumAvatarGroupStyle(
      overflowTextColor: other.overflowTextColor ?? overflowTextColor,
    );
  }
}
