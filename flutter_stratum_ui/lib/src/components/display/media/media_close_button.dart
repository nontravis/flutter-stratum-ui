import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_button_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const double _glyphSide = 16;
const double _padding = 4;

/// The shaded close button that Image and Video draw at their top-end corner.
///
/// It is the real [StratumIconButton] at the small step with a custom size:
/// drawn [side] square with a full radius, its tap target grown to the
/// platform minimum by the button itself. On a media ground its fill and glyph
/// take the look of the picture under it; off one it is an on-color glyph on
/// the shaded fill. It shows [label] as its tooltip.
class MediaCloseButton extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    this.tapTargetSize,
    this.themeMode,
    required this.onRemove,
    this.customStyle,
  });

  /// The drawn width and height in logical px.
  static const double side = 24;

  /// Runs on a tap, Enter, or Space.
  final VoidCallback onRemove;

  /// The button's name, read by a screen reader.
  final String label;

  /// How the button grows its tap target; null grows it to the platform
  /// minimum.
  final TapTargetSize? tapTargetSize;

  /// The button's own look; each null field keeps the ground's, or the
  /// default off a ground and on an opaque background set here. A color set
  /// here answers for its own contrast.
  final StratumIconButtonCustomStyle? customStyle;

  /// The theme mode of the button; null follows the app's.
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final own = customStyle;
    final takesLook =
        MediaGround.maybeOf(context) != null && !isOpaqueFill(own?.background);
    return StratumIconButton(
      icon: PhosphorIconsRegular.x,
      semanticLabel: label,
      style: StratumButtonStyle.shaded,
      size: WidgetSize.small,
      themeMode: themeMode,
      tapTargetSize: tapTargetSize,
      onPressed: onRemove,
      customStyle: StratumIconButtonCustomStyle(
        side: own?.side ?? side,
        glyphSide: own?.glyphSide ?? _glyphSide,
        padding: own?.padding ?? const EdgeInsets.all(_padding),
        borderRadius:
            own?.borderRadius ?? BorderRadius.circular(theme.radius.full),
        background: own?.background,
        // A color passed on would win over the ground's look.
        foreground:
            own?.foreground ??
            (takesLook ? null : theme.color.icon.defaults.primaryOnColor),
        borderColor: own?.borderColor,
      ),
    );
  }
}
