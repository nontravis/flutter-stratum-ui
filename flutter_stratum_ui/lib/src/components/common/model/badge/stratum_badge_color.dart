import 'dart:convert';

import 'package:flutter_stratum_ui/src/themes/constant/color.dart';

/// The color of a `StratumBadge` or `StratumCounter`: one of the 19 hues,
/// [black], or [white].
enum StratumBadgeColor {
  gray(ColorEnum.gray),
  brand(ColorEnum.brand),
  blue(ColorEnum.blue),
  red(ColorEnum.red),
  green(ColorEnum.green),
  amber(ColorEnum.amber),
  violet(ColorEnum.violet),
  teal(ColorEnum.teal),
  orange(ColorEnum.orange),
  yellow(ColorEnum.yellow),
  lime(ColorEnum.lime),
  emerald(ColorEnum.emerald),
  cyan(ColorEnum.cyan),
  sky(ColorEnum.sky),
  indigo(ColorEnum.indigo),
  purple(ColorEnum.purple),
  fuchsia(ColorEnum.fuchsia),
  pink(ColorEnum.pink),
  rose(ColorEnum.rose),

  /// The black look: a dark fill with light text in the light theme, and a
  /// light fill with dark text in the dark theme.
  black(null),

  /// The opposite of [black] when filled: a light fill with dark text in the
  /// light theme, and a dark fill with light text in the dark theme. In the
  /// other looks it is white for a dark or colored surface, in both themes.
  white(null);

  new(this.hue);

  /// The theme hue this color reads; null for [black] and [white], which
  /// read none.
  final ColorEnum? hue;

  static const _fnvOffsetBasis = 0x811C9DC5;
  static const List<StratumBadgeColor> _hues = [
    brand,
    blue,
    red,
    green,
    amber,
    violet,
    teal,
    orange,
    yellow,
    lime,
    emerald,
    cyan,
    sky,
    indigo,
    purple,
    fuchsia,
    pink,
    rose,
  ];

  /// Returns the same hue for the same [seed] on every run and platform.
  ///
  /// Picks among the hues only, never [gray], [black], or [white]. Pass an id
  /// over a name, since names repeat; the hash reads `seed.toString()`.
  static StratumBadgeColor fromSeed(Object seed) {
    var hash = _fnvOffsetBasis;
    for (final byte in utf8.encode(seed.toString())) {
      hash = _mul32(hash ^ byte);
    }
    return _hues[hash % _hues.length];
  }

  // Multiplies by the FNV prime 0x01000193 in 32 bits. Split into 16-bit
  // halves so every partial product stays under 2^53, which keeps the web
  // compiler exact; one wide multiply loses low bits there.
  static int _mul32(int hash) =>
      ((hash * 0x0193) + (((hash * 0x0100) & 0xFFFF) << 16)) & 0xFFFFFFFF;
}
