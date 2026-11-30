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
}
