import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ink_tween.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';

/// The ground's look, or the nearest plate's, for a button that draws [look]
/// at rest; null off a ground and for an opaque rest fill, unless [isShaded],
/// which takes the look whatever its fill. An opaque [ownFill], the background
/// of the button's own style, gives none to any button. [theme] is the button's
/// own theme data.
MediaGroundLook? mediaButtonLookOf(
  BuildContext context,
  StratumButtonLook look,
  StratumThemeData theme, {
  required bool isShaded,
  required Color? ownFill,
}) {
  if (isOpaqueFill(ownFill)) return null;
  if (!isShaded && isOpaqueFill(look.fill)) return null;
  final plate = mediaPlateLookOf(context);
  if (plate != null) return onPlate(plate);
  final tone = mediaToneOf(context);
  if (tone == null) return null;
  return mediaLookOf(tone, plateOpacity: theme.opacity.mediaPlate);
}

/// Whether no picture shows through [fill]; false with none.
bool isOpaqueFill(Color? fill) => fill != null && fill.a >= 1;

/// [plate]'s look for a button inside the plate: no fill at rest; on hover and
/// press, the black that brings the plate's own fill to the look's.
MediaGroundLook onPlate(MediaGroundLook plate) => plate.copyWith(
  fill: plate.fill.withValues(alpha: 0),
  hoverFill: _darkening(plate.fill, to: plate.hoverFill),
  pressFill: _darkening(plate.fill, to: plate.pressFill),
);

/// The black that, laid over [fill], gives [to]: two layers of black at `r`
/// and `a` hold `1 - (1 - r) * (1 - a)`.
Color _darkening(Color fill, {required Color to}) =>
    to.withValues(alpha: fill.a >= 1 ? 0 : (to.a - fill.a) / (1 - fill.a));

/// [look] with the ground's rest, hover, press, and busy fills and its
/// content color; the border and the hover bevel stay, and wait for the first
/// look as the rest does.
StratumButtonLook onMedia(StratumButtonLook look, MediaGroundLook? media) {
  if (media == null) return look;
  final isUnread = isUnreadLook(media);
  return (
    fill: media.fill,
    border: isUnread ? look.border?.withValues(alpha: 0) : look.border,
    foreground: media.content,
    hoverFill: media.hoverFill,
    pressFill: media.pressFill,
    hoverBevel: isUnread ? const [] : look.hoverBevel,
    busyFill: media.fill,
  );
}

/// The fill a button drawing [look] paints in this state; [custom], the fill of
/// its own style, wins.
Color? buttonFillOf(
  StratumButtonLook look, {
  required Color? custom,
  required bool loading,
  required bool hovered,
  required bool pressed,
}) =>
    custom ??
    (pressed ? look.pressFill : (hovered ? look.hoverFill : null)) ??
    (loading ? look.busyFill : look.fill);

/// Whether a button that takes [media] changes its fill at once. Off a ground
/// it reads no ticker mode, whose change would rebuild it and fade its box
/// between two equal fills.
bool skipsButtonFade(BuildContext context, MediaGroundLook? media) =>
    media == null ? context.reducesMotion : skipsLookFade(context);

/// The style that gives a button's badge the look's content color on a ground.
/// Null off a ground, and where the app set a label color or a fill on every
/// badge.
StratumChipStyle? mediaBadgeStyleOf(
  BuildContext context, {
  required bool? isContentLight,
}) {
  if (isContentLight == null) return null;
  final appWide = StratumComponentDefaults.partsOf<StratumChipStyle>(
    context,
    StratumBadge,
  );
  if (appWide?.labelColor != null || appWide?.box?.backgroundColor != null) {
    return null;
  }
  return StratumChipStyle(
    labelColor: isContentLight
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF000000),
  );
}

/// The color of a line on the ground's fill, such as a divider or a bar's
/// track: [content] at the alpha of the theme's on-color border, or at its own
/// while that is lower, as it is while [content] fades in.
Color mediaLineColorOf(Color content, StratumThemeData theme) =>
    content.withValues(
      alpha: math.min(content.a, theme.color.border.defaults.onColor.a),
    );

/// [part], which draws colors of its own, unseen until [media] is the first
/// look and faded in with it; [part] alone off a ground.
Widget seenWithLook(MediaGroundLook? media, Widget part) => media == null
    ? part
    : _MediaPartFade(isUnread: isUnreadLook(media), child: part);

class _MediaPartFade extends StatelessWidget {
  const new({required this.isUnread, required this.child});

  final bool isUnread;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaLookFade<double>(
    tween: Tween(end: isUnread ? 0 : 1),
    duration: _fadeDurationOf(context),
    builder: (_, opacity, child) =>
        Opacity(opacity: opacity, alwaysIncludeSemantics: true, child: child),
    // Starts anew with the first look, so it fades between no two of its own.
    child: KeyedSubtree(key: ValueKey(isUnread), child: child),
  );
}

Duration _fadeDurationOf(BuildContext context) => skipsLookFade(context)
    ? Duration.zero
    : StratumTheme.of(context).animation.fast.duration ?? Duration.zero;

/// [builder] with no color off a ground, else with [color] as it fades.
Widget fadedOnMedia(
  Color? color,
  Widget Function(BuildContext context, Color? color) builder,
) => color == null
    ? Builder(builder: (context) => builder(context, null))
    : MediaInkFade(color: color, builder: builder);

/// Fades [color] on the `fast` level with Curves.easeInOutSine, and jumps
/// when motion is reduced or tickers are off.
class MediaInkFade extends StatelessWidget {
  const new({super.key, required this.builder, required this.color});

  /// Draws the glyph or the label in the color of the moment.
  final Widget Function(BuildContext context, Color color) builder;

  /// The color to fade to.
  final Color color;

  @override
  Widget build(BuildContext context) => MediaLookFade<Color?>(
    tween: MediaInkTween(end: color),
    duration: _fadeDurationOf(context),
    builder: (context, faded, _) => builder(context, faded ?? color),
  );
}
