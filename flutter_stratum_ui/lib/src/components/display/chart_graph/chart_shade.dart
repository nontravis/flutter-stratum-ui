import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The color of [shade] steps lighter than [color]; it starts again after the
/// last.
///
/// A category, on [level] 0, takes the chart color itself. Its parts take
/// three shades, and the parts of those one more. A shade the theme gives the
/// same color as an earlier one is skipped, so two steps never look alike.
@internal
Color chartShadeOf(
  BuildContext context,
  ColorEnum color,
  int shade, {
  required int level,
}) {
  if (level == 0) return chartColorOf(context, color);
  final distinct = _shadesOf(StratumTheme.of(context).color, color).toSet();
  final shades = level == 1 ? distinct.take(chartPartShades) : distinct;
  return shades.elementAt(shade % shades.length);
}

/// The tokens the design draws the parts of a [color] category in, from the
/// strongest.
List<Color> _shadesOf(StratumColorTokens tokens, ColorEnum color) {
  final full = tokens.background.color;
  final muted = tokens.border.muted;
  final subtle = tokens.border.subtle;
  final pale = tokens.background.muted;
  return switch (color) {
    // The other three hold two colors in the light theme, too few to tell
    // neighbors apart.
    ColorEnum.gray => [
      tokens.icon.color.gray,
      muted.gray,
      subtle.gray,
      pale.gray,
    ],
    ColorEnum.brand => [full.brand, muted.brand, subtle.brand, pale.brand],
    ColorEnum.blue => [full.blue, muted.blue, subtle.blue, pale.blue],
    ColorEnum.red => [
      full.negative,
      muted.negative,
      subtle.negative,
      pale.negative,
    ],
    ColorEnum.green => [
      full.positive,
      muted.positive,
      subtle.positive,
      pale.positive,
    ],
    ColorEnum.amber => [
      full.warning,
      muted.warning,
      subtle.warning,
      pale.warning,
    ],
    ColorEnum.violet => [full.violet, muted.violet, subtle.violet, pale.violet],
    ColorEnum.teal => [full.teal, muted.teal, subtle.teal, pale.teal],
    ColorEnum.orange => [full.orange, muted.orange, subtle.orange, pale.orange],
    ColorEnum.yellow => [full.yellow, muted.yellow, subtle.yellow, pale.yellow],
    ColorEnum.lime => [full.lime, muted.lime, subtle.lime, pale.lime],
    ColorEnum.emerald => [
      full.emerald,
      muted.emerald,
      subtle.emerald,
      pale.emerald,
    ],
    ColorEnum.cyan => [full.cyan, muted.cyan, subtle.cyan, pale.cyan],
    ColorEnum.sky => [full.sky, muted.sky, subtle.sky, pale.sky],
    ColorEnum.indigo => [full.indigo, muted.indigo, subtle.indigo, pale.indigo],
    ColorEnum.purple => [full.purple, muted.purple, subtle.purple, pale.purple],
    ColorEnum.fuchsia => [
      full.fuchsia,
      muted.fuchsia,
      subtle.fuchsia,
      pale.fuchsia,
    ],
    ColorEnum.pink => [full.pink, muted.pink, subtle.pink, pale.pink],
    ColorEnum.rose => [full.rose, muted.rose, subtle.rose, pale.rose],
  };
}
