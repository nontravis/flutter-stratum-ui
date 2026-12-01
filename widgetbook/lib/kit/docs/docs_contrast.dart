import 'dart:math' as math;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The lowest contrast ratio the docs pane allows for text.
const docsMinContrast = 4.5;

/// The WCAG contrast ratio of two opaque colors, from 1 to 21.
double contrastRatio(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

/// The luminance at which black and white read equally well; a surface above
/// it takes darker text, a surface at or below it lighter text.
const _equalContrastLuminance = 0.1791;

const _searchSteps = 24;

/// [color] on [surface], moved along its own hue to the nearest lightness that
/// reaches [docsMinContrast]: darker on a light surface, lighter on a dark one.
///
/// Returns [color] itself when it already reads well.
Color readableOn(Color color, Color surface) {
  if (contrastRatio(color, surface) >= docsMinContrast) return color;
  final hsl = HSLColor.fromColor(color);
  var passing = surface.computeLuminance() > _equalContrastLuminance
      ? 0.0
      : 1.0;
  var failing = hsl.lightness;
  for (var step = 0; step < _searchSteps; step++) {
    final middle = (passing + failing) / 2;
    final candidate = hsl.withLightness(middle).toColor();
    if (contrastRatio(candidate, surface) >= docsMinContrast) {
      passing = middle;
    } else {
      failing = middle;
    }
  }
  return hsl.withLightness(passing).toColor();
}
