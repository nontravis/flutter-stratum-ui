import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The fill of a chart part drawn in [color]: the theme's `icon.color` token of
/// that hue, where `red`, `green`, and `amber` read the negative, positive,
/// and warning tokens as the badge and the status dot draw them.
///
/// Every chart part reads its color here, so a bar, a line, a slice, and a
/// legend dot of one color never drift apart.
///
/// Internal: no barrel exports this file.
///
/// - [themeMode]: a chart's own mode, for a [context] above what it builds
Color chartColorOf(
  BuildContext context,
  ColorEnum color, {
  ThemeMode? themeMode,
}) => StratumTheme.of(context, themeMode: themeMode).color.icon.color[color]!;
