import 'dart:collection';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';

import '../kit/preset.dart';
import 'icons_catalog_entry.dart';

/// The icon color tokens of the theme, as the keys of its color map.
///
/// A knob is built before any theme is in scope, so the keys come from a set
/// whose every token reads one placeholder color; its key list is the
/// package's own, with no copy to keep in step with the theme file.
final iconColorKeys = [
  for (final key in StratumColorTokens.fromMap(_EveryKey()).byName.keys)
    if (key.startsWith('icon.')) key,
];

/// A color map that holds every key, so a token set reads out all its keys.
class _EveryKey extends MapBase<String, Color> {
  @override
  Color? operator [](Object? key) => const Color(0x00000000);

  @override
  void operator []=(String key, Color value) {}

  @override
  void clear() {}

  @override
  Iterable<String> get keys => const [];

  @override
  Color? remove(Object? key) => null;
}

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
