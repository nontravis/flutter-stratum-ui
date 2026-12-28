import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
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
/// content color; the border and the hover bevel stay.
StratumButtonLook onMedia(StratumButtonLook look, MediaGroundLook? media) =>
    media == null
    ? look
    : (
        fill: media.fill,
        border: look.border,
        foreground: media.content,
        hoverFill: media.hoverFill,
        pressFill: media.pressFill,
        hoverBevel: look.hoverBevel,
        busyFill: media.fill,
      );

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
/// track: [content] at the alpha of the theme's on-color border.
Color mediaLineColorOf(Color content, StratumThemeData theme) =>
    content.withValues(alpha: theme.color.border.defaults.onColor.a);

/// [builder] with no color off a ground, else with [color] as it fades.
Widget fadedOnMedia(
  Color? color,
  Widget Function(BuildContext context, Color? color) builder,
) => color == null
    ? Builder(builder: (context) => builder(context, null))
    : MediaInkFade(color: color, builder: builder);

/// Fades [color] on the `fast` level with Curves.easeInOutSine, and jumps
/// when motion is reduced.
class MediaInkFade extends StatelessWidget {
  const new({super.key, required this.builder, required this.color});

  /// Draws the glyph or the label in the color of the moment.
  final Widget Function(BuildContext context, Color color) builder;

  /// The color to fade to.
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: color),
    duration: context.reducesMotion
        ? Duration.zero
        : StratumTheme.of(context).animation.fast.duration ?? Duration.zero,
    curve: Curves.easeInOutSine,
    builder: (context, faded, _) => builder(context, faded ?? color),
  );
}
