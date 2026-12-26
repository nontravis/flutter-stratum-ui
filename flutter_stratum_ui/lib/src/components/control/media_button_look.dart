import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';

/// The ground's look for a button that draws [look] at rest; null off a
/// ground and for an opaque rest fill, unless [isShaded], which takes the look
/// whatever its fill. [theme] is the button's own theme data.
MediaGroundLook? mediaButtonLookOf(
  BuildContext context,
  StratumButtonLook look,
  StratumThemeData theme, {
  required bool isShaded,
}) {
  if (!isShaded && (look.fill?.a ?? 0) >= 1) return null;
  final tone = mediaToneOf(context);
  if (tone == null) return null;
  return mediaLookOf(tone, plateOpacity: theme.opacity.mediaPlate);
}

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
  const new({super.key, required this.color, required this.builder});

  /// The color to fade to.
  final Color color;

  /// Draws the glyph or the label in the color of the moment.
  final Widget Function(BuildContext context, Color color) builder;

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
