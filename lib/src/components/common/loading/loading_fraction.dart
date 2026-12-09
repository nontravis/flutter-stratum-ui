import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The fraction a loading component fills to: [value] clamped to 0.0 to 1.0,
/// or null, the indeterminate look, for no value or for NaN, such as the
/// `0 / 0` of work with nothing to do yet.
///
/// Private to the loading components, imported by path, never through the
/// barrel.
double? loadingFraction(double? value) =>
    value == null || value.isNaN ? null : value.clamp(0.0, 1.0);

/// The rounded percent a screen reader reads for [fraction] of a loading
/// component, such as `50%`; null for the indeterminate look.
String? loadingPercent(double? fraction) =>
    fraction == null ? null : '${(fraction * 100).round()}%';

/// How long a loading fill takes to reach a new value: the theme's normal
/// motion, none while `context.reducesMotion` is true or the level holds no
/// duration.
Duration loadingFillDuration(
  BuildContext context,
  StratumAnimation animation,
) => context.reducesMotion
    ? Duration.zero
    : animation.normal.duration ?? Duration.zero;
