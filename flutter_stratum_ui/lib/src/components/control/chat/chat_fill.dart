import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The outgoing bubble fill: the brand blue Figma draws, and under high
/// contrast the stronger of the two blues the theme holds against the white
/// text, so the pair reaches 4.5:1 in both modes.
///
/// The send flight draws its bubble with the same fill, so the bubble that
/// flies is the one that lands. Internal to the chat: the package does not
/// export it.
Color outgoingChatFill(BuildContext context, StratumTheme theme) {
  final blue = theme.color.background.color.blue;
  if (!StratumThemeApplication.isHighContrast(context)) return blue;
  final text = theme.color.text.defaults.primaryOnColor;
  final stronger = theme.color.text.color.blue;
  return contrastRatio(text, stronger) > contrastRatio(text, blue)
      ? stronger
      : blue;
}
