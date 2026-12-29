import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The color of a category, a part, or a part of a part, each [shade] and
/// [step] nearer the page; it starts again after the last.
///
/// - [shade]: the shade of the part on [level] 1, which its own parts share
/// - [step]: the order among the parts of a part, on [level] 2; 0 above it
@internal
Color chartShadeOf(
  BuildContext context,
  ColorEnum color,
  int shade, {
  required int level,
  required int step,
}) {
  if (level == 0) return chartColorOf(context, color);
  final shades = _shadesOf(StratumTheme.of(context).color, color);
  final own = shade % math.min<int>(shades.length, chartPartShades);
  if (level == 1 || step == 0) return shades[own];
  // The next part starts one shade on, so skip that one while another is left.
  final skipped = own + 2 < shades.length ? 1 : 0;
  return shades[(own + skipped + step) % shades.length];
}

/// The color [item] draws in, a shade of its category's.
@internal
Color chartItemColorOf(BuildContext context, ChartLevelItem item) =>
    chartShadeOf(
      context,
      item.color,
      item.shade,
      level: item.level,
      step: item.step,
    );

/// The tokens of [color] that step toward the page, each nearer than the one
/// before; one that is not, or that is the page's own color, is left out.
List<Color> _shadesOf(StratumColorTokens tokens, ColorEnum color) {
  final page = tokens.background.defaults.normal.computeLuminance();
  final shades = <Color>[];
  var nearest = double.infinity;
  for (final token in _tokensOf(tokens, color)) {
    final distance = (token.computeLuminance() - page).abs();
    final isNearer = distance > 0 && distance < nearest;
    if (shades.isNotEmpty && !isNearer) continue;
    shades.add(token);
    nearest = distance;
  }
  return shades;
}

/// The tokens the design draws the parts of a [color] category in, from the
/// strongest.
List<Color> _tokensOf(StratumColorTokens tokens, ColorEnum color) {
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
