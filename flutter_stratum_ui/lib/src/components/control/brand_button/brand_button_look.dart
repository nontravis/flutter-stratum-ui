import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_hover_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The look [style] draws in [theme] for a brand button.
///
/// [filledBackground] and [filledForeground] are the brand's own colors of the
/// filled style, each null for the theme's filled button color.
/// [filledHoverTone] picks the hover and press tier laid over a brand fill.
StratumButtonLook brandButtonLookOf(
  StratumBrandButtonStyle style,
  Color? filledBackground,
  Color? filledForeground,
  StratumBrandHoverTone filledHoverTone,
  StratumTheme theme,
) => switch (style) {
  StratumBrandButtonStyle.outline => buttonLookOf(
    StratumButtonStyle.outline,
    theme,
  ),
  StratumBrandButtonStyle.shaded => _shadedLook(theme),
  StratumBrandButtonStyle.filled => _filledLook(
    filledBackground,
    filledForeground,
    filledHoverTone,
    theme,
  ),
};

/// The label color [style] draws in [theme]: [filledForeground] on the filled
/// style, else the theme's filled label color, and the theme's primary label
/// color on the outline and shaded ones.
Color brandButtonLabelColorOf(
  StratumBrandButtonStyle style,
  Color? filledForeground,
  StratumTheme theme,
) {
  final text = theme.color.text.defaults;
  return switch (style) {
    StratumBrandButtonStyle.filled => filledForeground ?? text.primaryInverse,
    StratumBrandButtonStyle.outline ||
    StratumBrandButtonStyle.shaded => text.primary,
  };
}

StratumButtonLook _filledLook(
  Color? background,
  Color? foreground,
  StratumBrandHoverTone tone,
  StratumTheme theme,
) {
  final themed = buttonLookOf(StratumButtonStyle.filled, theme);
  if (background == null) {
    return _withForeground(themed, foreground ?? themed.foreground);
  }
  final state = theme.color.state;
  final (hover, press) = switch (tone) {
    StratumBrandHoverTone.plain => (state.hover, state.press),
    StratumBrandHoverTone.light => (state.hoverLight, state.pressLight),
    StratumBrandHoverTone.reverse => (state.hoverReverse, state.pressReverse),
  };
  return (
    fill: background,
    border: themed.border,
    foreground: foreground ?? themed.foreground,
    hoverFill: Color.alphaBlend(hover, background),
    pressFill: Color.alphaBlend(press, background),
    hoverBevel: themed.hoverBevel,
    busyFill: themed.busyFill,
  );
}

StratumButtonLook _withForeground(StratumButtonLook look, Color foreground) => (
  fill: look.fill,
  border: look.border,
  foreground: foreground,
  hoverFill: look.hoverFill,
  pressFill: look.pressFill,
  hoverBevel: look.hoverBevel,
  busyFill: look.busyFill,
);

/// The shaded look, which keeps its own fill while busy, as its Figma frame
/// draws it.
StratumButtonLook _shadedLook(StratumTheme theme) {
  final look = buttonLookOf(StratumButtonStyle.shaded, theme);
  return (
    fill: look.fill,
    border: look.border,
    foreground: look.foreground,
    hoverFill: look.hoverFill,
    pressFill: look.pressFill,
    hoverBevel: look.hoverBevel,
    busyFill: look.fill,
  );
}
