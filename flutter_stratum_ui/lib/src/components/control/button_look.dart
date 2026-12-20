import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The colors and hover bevel of one [StratumButtonStyle] in a theme.
///
/// `hoverFill` and `pressFill` are the fills the button paints itself while
/// hovered and pressed, the Figma tier laid over `fill`; null where its tap
/// surface's own overlay already draws that tier. `hoverBevel` is the theme
/// shadow level of the Figma hovered frame, empty where that frame binds
/// none. `busyFill` is the fill while loading.
typedef StratumButtonLook = ({
  Color? fill,
  Color? border,
  Color foreground,
  Color? hoverFill,
  Color? pressFill,
  List<BoxShadow> hoverBevel,
  Color? busyFill,
});

/// The look [style] draws in [theme], read from the Figma frames of the
/// button's six styles.
StratumButtonLook buttonLookOf(StratumButtonStyle style, StratumTheme theme) {
  final color = theme.color;
  final state = color.state;
  final shadow = theme.shadow;
  final subtleGray = color.background.subtle.gray;
  return switch (style) {
    StratumButtonStyle.filledBrand => (
      fill: color.button.primary.normal,
      border: color.border.control.solid,
      foreground: color.icon.defaults.primaryOnColor,
      hoverFill: null,
      pressFill: null,
      hoverBevel: shadow.hover,
      busyFill: subtleGray,
    ),
    StratumButtonStyle.outline => _tiered(
      fill: color.background.control.input,
      border: color.border.defaults.normal,
      foreground: color.icon.defaults.primary,
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: shadow.hoverLight,
      busyFill: color.background.control.input,
    ),
    StratumButtonStyle.ghost => _tiered(
      fill: null,
      border: null,
      foreground: color.icon.defaults.primary,
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: const [],
      busyFill: null,
    ),
    StratumButtonStyle.shaded => _tiered(
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
      foreground: color.icon.defaults.primary,
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: shadow.hoverLight,
      busyFill: subtleGray,
    ),
    StratumButtonStyle.filled => _tiered(
      fill: color.button.filled.normal,
      border: color.border.control.solid,
      foreground: color.icon.defaults.primaryInverse,
      hover: state.hoverReverse,
      press: state.pressReverse,
      bevel: shadow.hover,
      busyFill: subtleGray,
    ),
    StratumButtonStyle.destructive => _tiered(
      fill: color.button.destructive.normal,
      border: color.border.control.destructive,
      foreground: color.icon.color.negativeOnColor,
      hover: state.hoverDestructive,
      press: state.pressDestructive,
      bevel: shadow.hoverDestructive,
      busyFill: color.background.subtle.negative,
    ),
  };
}

/// The glyph colors of a small button's own Figma frames in [theme]: the
/// pale `rest` color, and the darker `active` one while hovered or pressed.
///
/// Both are the icon tokens as they are; each token carries its own alpha.
///
/// The destructive style keeps one negative color for both.
({Color rest, Color active}) smallGlyphOf(
  StratumButtonStyle style,
  StratumTheme theme,
) {
  final icon = theme.color.icon;
  if (style == StratumButtonStyle.destructive) {
    return (rest: icon.color.negative, active: icon.color.negative);
  }
  return (rest: icon.defaults.secondary, active: icon.defaults.primary);
}

/// Whether a ghost blurs what sits behind it while it paints [background].
///
/// Figma blurs a backdrop only behind a fill with some opacity, so an idle
/// ghost, which paints none, blurs nothing.
bool ghostBlursBehind(Color? background) =>
    background != null && background.a > 0;

/// The backdrop blur every ghost button draws behind its fill.
ImageBlurFilter ghostBlur(StratumBlurTokens blur) => blur.level2;

/// A look whose hover and press tiers lie over [fill], or alone over none.
StratumButtonLook _tiered({
  required Color? fill,
  required Color? border,
  required Color foreground,
  required Color hover,
  required Color press,
  required List<BoxShadow> bevel,
  required Color? busyFill,
}) => (
  fill: fill,
  border: border,
  foreground: foreground,
  hoverFill: _laid(hover, fill),
  pressFill: _laid(press, fill),
  hoverBevel: bevel,
  busyFill: busyFill,
);

Color _laid(Color tier, Color? fill) =>
    fill == null ? tier : Color.alphaBlend(tier, fill);
