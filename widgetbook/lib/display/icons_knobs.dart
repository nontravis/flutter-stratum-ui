import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import 'icons_catalog_entry.dart';

/// The icon color tokens of the theme, as the keys of its color map.
///
/// A knob is built before any theme is in scope, so the keys are listed here;
/// a test keeps the list equal to the theme's `icon.` keys.
const iconColorKeys = [
  'icon.color.blue',
  'icon.color.brand',
  'icon.color.negative',
  'icon.color.negative-on-color',
  'icon.color.positive',
  'icon.color.teal',
  'icon.color.violet',
  'icon.color.warning',
  'icon.default.primary',
  'icon.default.primary-inverse',
  'icon.default.primary-on-color',
  'icon.default.secondary',
  'icon.default.tertiary',
  'icon.default.tertiary-hover',
  'icon.default.tertiary-pressed',
];

/// The sizes the size knob offers, in px.
const _sizes = [16.0, 20.0, 24.0, 32.0, 40.0, 48.0, 64.0];

/// `None`, which leaves the theme's icon size in charge, then each of [_sizes].
final iconSizePresets = <Preset<double>>[
  const Preset.none(),
  for (final size in _sizes) Preset('${size.round()}', (context) => size),
];

/// `None`, which leaves the theme's icon color in charge, then one preset per
/// key of [iconColorKeys].
final iconColorPresets = <Preset<Color>>[
  const Preset.none(),
  for (final key in iconColorKeys)
    Preset(key, (context) => context.theme.color.byName[key]),
];

/// One field per knob of the Icons page, the `argsType` of its story.
class IconsKnobs {
  const IconsKnobs({
    this.weight = IconWeight.regular,
    required this.size,
    required this.color,
  });

  final IconWeight weight;
  final Preset<double> size;
  final Preset<Color> color;
}
