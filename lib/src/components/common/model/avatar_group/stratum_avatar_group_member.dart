import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_avatar_group_member.freezed.dart';

/// One person of an avatar group, drawn as a circle avatar.
///
/// Each field is the circle avatar's parameter of the same name.
@valueModel
class StratumAvatarGroupMember with _$StratumAvatarGroupMember {
  const new({
    this.name,
    this.initials,
    this.image,
    this.style = StratumAvatarStyle.image,
    this.color,
    this.onPressed,
  });

  /// The person's full name, such as "Jane Cooper"; the initials come from it.
  final String? name;

  /// The letters to show in place of the ones taken from [name]; null derives
  /// them.
  final String? initials;

  /// The picture; null, or the [style] `subtle` or `filled`, shows the
  /// initials.
  final ImageProvider? image;

  /// The picture, or the initials on a tint or on a solid fill.
  final StratumAvatarStyle style;

  /// The hue, black, or white of the initials' look; null gives brand.
  final StratumBadgeColor? color;

  /// Runs on a tap of this member.
  final VoidCallback? onPressed;
}
