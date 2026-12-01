import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_body.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_style_of.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// Shows an organization, workspace, team, bot, or integration as a logo or
/// initials in a rounded square.
///
/// The square means not a person, so people and entities stay apart when both
/// appear together. The box keeps the side [size] gives whatever its parent,
/// and its corner radius follows [size]. While [image] loads, and when it
/// fails, the initials of [name] show on the tint of [color]; with no picture
/// and no name, a person icon.
///
/// A filled avatar of a hue draws its `primary-on-color` initials over the
/// theme's text shadow. That is a look, not a pass: on most hues the filled
/// initials fall under 4.5:1 against their fill, as do the gray initials of
/// the subtle look. Set [customStyle]'s `labelColor` to a color that passes.
///
/// ## Use when
///
/// - Listing organizations, teams, or projects in a picker, header, or
///   switcher
/// - A bot or integration appears beside people, such as in an activity feed
///
/// ## Don't use when
///
/// - The entity is a single person; use [StratumCircleAvatar] instead
/// - The picture is content, such as a photo in a card or message; use
///   [StratumImage] instead
///
/// ## Accessibility
///
/// - The initials keep their size at any system text size; the box is fixed
/// - Never shows a spinner or an error icon: the initials stand in for the
///   picture
class StratumSquaredAvatar extends StratumStatelessWidget {
  const new({
    super.key,
    this.name,
    this.initials,
    this.image,
    this.style = StratumAvatarStyle.image,
    StratumBadgeColor? color,
    super.size,
    this.statusRingColor,
    this.statusDotColor,
    this.statusLabel,
    this.badgeCount,
    this.badgeLabel,
    this.excludeSemantics = false,
    super.state,
    super.disabled,
    this.onPressed,
    this.customStyle,
  }) : badgeColor = color ?? StratumBadgeColor.brand;

  /// The entity's name, such as "Acme workspace"; the initials come from it.
  final String? name;

  /// The letters to show in place of the ones taken from [name].
  final String? initials;

  /// The logo or picture; null, or the [style] `subtle` or `filled`, shows the
  /// initials.
  final ImageProvider? image;

  /// The picture, or the initials on a tint or on a solid fill.
  final StratumAvatarStyle style;

  /// The hue, black, or white of the initials' look; the constructor takes it
  /// as `color`, and null gives brand. A shown picture ignores it.
  final StratumBadgeColor badgeColor;

  @override
  ColorEnum? get color => badgeColor.hue;

  /// False with [excludeSemantics], so a disabled avatar forms no node either.
  @override
  bool get contributesSemantics => !excludeSemantics;

  /// The color of the ring around the box; null draws none.
  final StratumBadgeColor? statusRingColor;

  /// The color of the status dot at the bottom end; null draws none.
  final ColorEnum? statusDotColor;

  /// The ring's or dot's status in words, such as "online"; required, with a
  /// non-blank character, with either.
  final String? statusLabel;

  /// The count of the badge at the top end; null or zero draws none.
  final int? badgeCount;

  /// The words read for [badgeCount] in place of the built-in "N new".
  final String? badgeLabel;

  /// Whether a screen reader skips the avatar, for a name already beside it.
  ///
  /// A debug build asserts when [onPressed] is also set: put the press on the
  /// control beside the name.
  final bool excludeSemantics;

  /// Runs on a tap; null takes no tap, hover, press, or focus. Needs no
  /// [excludeSemantics]. With no [name], the screen reader reads the built-in
  /// label "Avatar" in its place.
  final VoidCallback? onPressed;

  /// The avatar's own look over the theme's, after the app-wide default: `box`
  /// for the box, `labelColor` for the initials, `iconColor` for the person
  /// icon.
  final StratumChipStyle? customStyle;

  @override
  Widget build(BuildContext context) => AvatarBody(
    shape: AvatarShape.squared,
    size: resolveDefaultSize(context),
    name: name,
    initials: initials,
    image: image,
    style: style,
    badgeColor: badgeColor,
    statusRingColor: statusRingColor,
    statusDotColor: statusDotColor,
    statusLabel: statusLabel,
    badgeCount: badgeCount,
    badgeLabel: badgeLabel,
    excludeSemantics: excludeSemantics,
    state: state,
    onPressed: onPressed,
    customStyle: chipStyleOf(context, StratumSquaredAvatar, customStyle),
  );
}
