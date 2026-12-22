import 'package:flutter/painting.dart';
import 'package:flutter_stratum_ui/src/themes/inner_shadow.dart';

/// The layers of [shadows] that paint outside the box.
///
/// Returns [shadows] itself when no layer is a [StratumInnerShadow], so the
/// common level costs no copy on each paint or build.
List<BoxShadow> outsideLayers(List<BoxShadow>? shadows) {
  if (shadows == null) return const [];
  if (!shadows.any((shadow) => shadow is StratumInnerShadow)) return shadows;
  return [
    for (final shadow in shadows)
      if (shadow is! StratumInnerShadow) shadow,
  ];
}

/// The [StratumInnerShadow] layers of [shadows], which paint inside the box.
List<BoxShadow> insideLayers(List<BoxShadow>? shadows) {
  if (shadows == null || !shadows.any((s) => s is StratumInnerShadow)) {
    return const [];
  }
  return [
    for (final shadow in shadows)
      if (shadow is StratumInnerShadow) shadow,
  ];
}
