/// @docImport 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/image/image.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_body.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_style_of.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows an organization, workspace, team, bot, or integration as a logo or
/// initials in a rounded square.
///
/// The square means not a person, so people and entities stay apart when both
/// appear together. The box keeps the side [customSize] or [size] gives
/// whatever its parent, and its corner radius follows the step of that side.
/// While [image] loads, and when it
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
/// - Reads the name, status words, and count as one node; with no name it
///   reads the built-in "Avatar"
/// - [StratumSquaredAvatar.decorative] adds no node, for a name already
///   beside the avatar
/// - The initials keep their size at any system text size; the box is fixed
/// - Never shows a spinner or an error icon: the initials stand in for the
///   picture
class StratumSquaredAvatar extends StratumStatelessWidget {
  const new({
    super.key,
    this.name,
    this.initials,
    this.image,
    this.statusRingColor,
    this.statusDotColor,
    this.statusLabel,
    this.badgeCount,
    this.badgeLabel,
    this.style = StratumAvatarStyle.image,
    StratumBadgeColor? color,
    super.size,
    this.customSize,
    super.state,
    super.disabled,
    this.onPressed,
    this.customStyle,
    this.metrics,
    this.counterMetrics,
    this.imageMetrics,
  }) : badgeColor = color ?? StratumBadgeColor.brand,
       _isDecorative = false,
       assert(
         name != '',
         'StratumSquaredAvatar.name must not be empty; pass null for no name.',
       ),
       assert(
         initials != '',
         'StratumSquaredAvatar.initials must not be empty;'
         ' pass null to derive them from name.',
       ),
       assert(
         statusLabel != '',
         'StratumSquaredAvatar.statusLabel must not be empty;'
         ' pass null for no status words.',
       ),
       assert(
         badgeLabel != '',
         'StratumSquaredAvatar.badgeLabel must not be empty;'
         ' pass null for the built-in count phrase.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// Places an avatar that adds nothing a screen reader needs, such as one
  /// beside its name; screen readers skip it, status ring, dot, and count
  /// included. It takes no press action, so a pressable skipped avatar cannot
  /// be written: put the press on the control beside the name.
  const new decorative({
    super.key,
    this.name,
    this.initials,
    this.image,
    this.statusRingColor,
    this.statusDotColor,
    this.statusLabel,
    this.badgeCount,
    this.badgeLabel,
    this.style = StratumAvatarStyle.image,
    StratumBadgeColor? color,
    super.size,
    this.customSize,
    super.state,
    super.disabled,
    this.customStyle,
    this.metrics,
    this.counterMetrics,
    this.imageMetrics,
  }) : badgeColor = color ?? StratumBadgeColor.brand,
       onPressed = null,
       _isDecorative = true,
       assert(
         name != '',
         'StratumSquaredAvatar.decorative name must not be empty;'
         ' pass null for no name.',
       ),
       assert(
         initials != '',
         'StratumSquaredAvatar.decorative initials must not be empty;'
         ' pass null to derive them from name.',
       ),
       assert(
         statusLabel != '',
         'StratumSquaredAvatar.decorative statusLabel must not be empty;'
         ' pass null for no status words.',
       ),
       assert(
         badgeLabel != '',
         'StratumSquaredAvatar.decorative badgeLabel must not be empty;'
         ' pass null for the built-in count phrase.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The entity's name, such as "Acme workspace"; the initials come from it.
  ///
  /// Null or blank draws no initials and reads the built-in "Avatar" as the
  /// label; an empty string stops a debug build.
  final String? name;

  /// The letters to show in place of the ones taken from [name]; null derives
  /// them, and an empty string stops a debug build.
  final String? initials;

  /// The logo or picture; null, or the [style] `subtle` or `filled`, shows the
  /// initials.
  final ImageProvider? image;

  /// The picture, or the initials on a tint or on a solid fill.
  final StratumAvatarStyle style;

  /// The side in logical px of both axes; null draws the step.
  final double? customSize;

  /// The hue, black, or white of the initials' look; the constructor takes it
  /// as `color`, and null gives brand. A shown picture ignores it.
  final StratumBadgeColor badgeColor;

  @override
  ColorEnum? get color => badgeColor.hue;

  /// False for a decorative avatar, so a disabled one forms no node either.
  @override
  bool get contributesSemantics => !_isDecorative;

  /// The color of the ring around the box; null draws none.
  final StratumBadgeColor? statusRingColor;

  /// The color of the status dot at the bottom end; null draws none.
  final ColorEnum? statusDotColor;

  /// The ring's or dot's status in words, such as "online"; required, with a
  /// non-blank character, with either, except on `.decorative`. An empty string
  /// stops a debug build.
  final String? statusLabel;

  /// The count of the badge at the top end; null or zero draws none.
  final int? badgeCount;

  /// The words read for [badgeCount] in place of the built-in "N new"; an
  /// empty string stops a debug build.
  final String? badgeLabel;

  /// True for the decorative form, which adds no semantics node.
  final bool _isDecorative;

  /// Runs on a tap; null takes no tap, hover, press, or focus. Always null for
  /// a decorative avatar.
  final VoidCallback? onPressed;

  /// The avatar's own look over the theme's, after the app-wide default: `box`
  /// for the box, `labelColor` for the initials, `iconColor` for the person
  /// icon.
  final StratumChipStyle? customStyle;

  /// This avatar's own box side, glyph, status ring, dot, and count insets
  /// over the step's; null draws the step. A [customSize] sets the box over
  /// it, and a [customStyle] value wins over both.
  final StratumAvatarMetrics? metrics;

  /// The lengths of the corner counter an avatar draws from `large` up with a
  /// [badgeCount]; null draws the counter's own step. Below `large` the count
  /// is a dot and this draws nothing.
  final StratumCounterMetrics? counterMetrics;

  /// The lengths the avatar passes to its picture, whose placeholder is
  /// always drawn, so the avatar's own face stands in for every value the
  /// model holds; null draws the image's own step.
  final StratumMediaMetrics? imageMetrics;

  /// The steps [StratumAvatarMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.tiny,
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
    WidgetSize.extraHuge,
  ];

  @override
  Widget build(BuildContext context) {
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumAvatarMetrics.of(step).side,
      steps: _steps,
      bounds: customStyle?.box,
      square: true,
    );
    final step = metrics ?? StratumAvatarMetrics.of(fit.step);
    return AvatarBody(
      shape: AvatarShape.squared,
      step: fit.step,
      side: fit.height ?? step.side,
      metrics: step,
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
      isDecorative: _isDecorative,
      state: state,
      onPressed: onPressed,
      counterMetrics: counterMetrics,
      imageMetrics: imageMetrics,
      customStyle: chipStyleOf(
        context,
        this,
        StratumSquaredAvatar,
        customStyle,
      ),
    );
  }
}
