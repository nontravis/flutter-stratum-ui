import 'package:flutter_stratum_ui/src/themes/config/plain_color.dart';

/// The percent steps of the built-in alias targets, the opacity steps of the
/// `transparent/black` and `transparent/white` variables in the Base Colors
/// collection of Figma file `wjRe9eL7863nMRfFats8jZ`.
const _steps = [
  0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, //
  25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100,
];

/// The built-in alias targets `transparent.black.<step>` and
/// `transparent.white.<step>`: black and white at each of the 32 steps, as
/// Figma stores them, alpha exactly `step / 100`. No formula computes them; a
/// theme cannot override them.
final transparentColors = <String, Map<String, PlainColor>>{
  'black': _ramp(0x000000),
  'white': _ramp(0xFFFFFF),
};

Map<String, PlainColor> _ramp(int rgb) => {
  for (final step in _steps) '$step': PlainColor.rgbAlpha(rgb, step / 100),
};
