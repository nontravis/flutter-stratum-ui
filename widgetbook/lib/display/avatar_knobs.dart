import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// Which of the page's two avatars the Playground draws.
enum AvatarShapeKnob {
  /// `StratumCircleAvatar`, for a person.
  circle,

  /// `StratumSquaredAvatar`, for an organization, team, or bot.
  squared,
}

/// One field per constructor param the two avatars share, the `argsType` of
/// the Avatar page's stories.
///
/// `shape` is the catalog's own knob: it picks the circle or the squared
/// avatar, which take the same params.
class AvatarKnobs {
  const AvatarKnobs({
    this.shape = AvatarShapeKnob.circle,
    required this.name,
    required this.initials,
    required this.image,
    this.style = StratumAvatarStyle.image,
    this.color,
    this.size,
    this.statusRingColor,
    this.statusDotColor,
    required this.statusLabel,
    this.badgeCount,
    required this.badgeLabel,
    this.excludeSemantics = false,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    required this.onPressed,
    required this.customStyle,
  });

  final AvatarShapeKnob shape;
  final Preset<String> name;
  final Preset<String> initials;
  final Preset<ImageProvider> image;
  final StratumAvatarStyle style;
  final StratumBadgeColor? color;
  final WidgetSize? size;
  final StratumBadgeColor? statusRingColor;
  final ColorEnum? statusDotColor;
  final Preset<String> statusLabel;
  final int? badgeCount;
  final Preset<String> badgeLabel;
  final bool excludeSemantics;

  /// The forced look of Figma's variants; hovered and pressed draw only with
  /// `onPressed`.
  final FullWidgetState state;
  final bool disabled;
  final Preset<VoidCallback> onPressed;
  final Preset<StratumChipStyle> customStyle;
}
