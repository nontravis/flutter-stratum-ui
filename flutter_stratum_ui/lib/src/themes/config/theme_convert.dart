import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/focus_names.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_roles_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_color.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/reader.dart';
import 'package:flutter_stratum_ui/src/themes/config/shadow_layer.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/window_size_yaml_name.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/focus_tokens.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/inner_shadow.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography_parser.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

// The convert: turns the plain values of stages 1 to 5 into
// the public theme types. It cannot fail, because the stages passed every
// value it reads: each weight is 100 to 900 in steps of 100, and each
// window size name is one of `windowSizeNames`. Internal: not exported.

/// [plain] as `StratumByWindowSize`.
StratumByWindowSize<T> convertByWindowSize<T>(PlainByWindowSize<T> plain) {
  final sizes = plain.sizes;
  return sizes == null
      ? StratumByWindowSize.all(plain.all as T)
      : StratumByWindowSize(_bySize(sizes));
}

/// [plain] as `StratumTypography`, each weight a [FontWeight].
StratumTypography convertTypography(PlainTypography plain) => StratumTypography(
  fonts: plain.fonts,
  families: plain.families,
  scaleByWindowSize: switch (plain.scaleByWindowSize) {
    final scale? => convertByWindowSize(scale),
    null => null,
  },
  types: frozenMap({
    for (final MapEntry(key: type, value: style) in plain.types.entries)
      type: StratumTypeStyle(
        weight: FontWeight.values[style.weight ~/ 100 - 1],
        sizes: style.sizes,
        scaleByWindowSize: switch (style.scaleByWindowSize) {
          final scale? => _bySize(scale),
          null => null,
        },
      ),
  }),
);

Map<WindowSize, T> _bySize<T>(Map<String, T> byName) => frozenMap({
  for (final MapEntry(:key, :value) in byName.entries)
    windowSizeOfYamlName(key): value,
});

/// [plain] as `StratumThemeConfig`, each color a [Color].
StratumThemeConfig convertThemeConfig(PlainThemeConfig plain) =>
    StratumThemeConfig(
      name: plain.name,
      assets: plain.assets,
      space: _tokens(plain.space),
      radius: _tokens(plain.radius),
      layouts: _tokens(plain.layouts),
      palette: _colors(plain.palette),
      color: StratumColorSets(
        light: _colors(plain.color.light),
        dark: _colors(plain.color.dark),
        highContrastLight: _colors(plain.color.highContrastLight),
        highContrastDark: _colors(plain.color.highContrastDark),
      ),
      typography: convertTypography(plain.typography),
      animation: plain.animation,
      opacity: plain.opacity,
      border: plain.border,
      shadow: plain.shadow,
      blur: plain.blur,
      system: frozenMap({
        for (final MapEntry(:key, :value) in plain.system.entries)
          key: convertSystemLook(value),
      }),
      focus: frozenMap({
        for (final MapEntry(:key, :value) in plain.focus.entries)
          key: ?convertFocusLook(value),
      }),
      illustrationFiles: plain.illustrationFiles,
      illustrationRoles: plain.illustrationRoles,
      defaultWidgetSize: convertByWindowSize(plain.defaultWidgetSize),
      disabledGrayscale: plain.disabledGrayscale,
      componentDurations: plain.componentDurations,
      componentFractions: plain.componentFractions,
      extensions: plain.extensions,
    );

Map<String, StratumByWindowSize<StratumDimension>> _tokens(
  Map<String, PlainByWindowSize<StratumDimension>> tokens,
) => frozenMap({
  for (final MapEntry(:key, :value) in tokens.entries)
    key: convertByWindowSize(value),
});

/// [plain], one `system` set as stage 5 reads it, as the [SystemStyle] of
/// its eight look fields.
SystemStyle convertSystemLook(Map<String, Object> plain) => SystemStyle(
  statusBarIcons: _icons(plain['statusBarIcons']),
  statusBarColor: _color(plain['statusBarColor']),
  statusBarContrast: plain['statusBarContrast'] as bool?,
  navigationBarIcons: _icons(plain['navigationBarIcons']),
  navigationBarColor: _color(plain['navigationBarColor']),
  navigationBarDividerColor: _color(plain['navigationBarDividerColor']),
  navigationBarContrast: plain['navigationBarContrast'] as bool?,
  appSwitcherColor: _color(plain['appSwitcherColor']),
);

/// [plain], one `focus` set as stage 5 reads it, as the
/// [StratumFocusTokens] of its six values; null
/// when a value failed, so the set is not whole and the parse throws.
StratumFocusTokens? convertFocusLook(Map<String, Object> plain) {
  if (!focusKeys.every(plain.containsKey)) return null;
  return StratumFocusTokens(
    outsideColor: convertColor(plain['outside.color']! as PlainColor),
    outsideWidth: plain['outside.width']! as double,
    outsideGap: plain['outside.gap']! as double,
    insideColor: convertColor(plain['inside.color']! as PlainColor),
    insideHoveredWidth: plain['inside.width.hovered']! as double,
    insideFocusedWidth: plain['inside.width.focused']! as double,
  );
}

SystemBarIcons? _icons(Object? name) =>
    name == null ? null : SystemBarIcons.values.byName(name as String);

Color? _color(Object? plain) =>
    plain == null ? null : convertColor(plain as PlainColor);

Map<String, Color> _colors(Map<String, PlainColor> plain) => frozenMap({
  for (final MapEntry(:key, :value) in plain.entries) key: convertColor(value),
});

/// [plain] as an sRGB [Color] at its exact alpha: a hex color reads as
/// `Color(0xAARRGGBB)` does, and a built-in transparent step holds
/// its alpha as `N / 100`.
Color convertColor(PlainColor plain) => Color.from(
  alpha: plain.alpha,
  red: plain.red / 255,
  green: plain.green / 255,
  blue: plain.blue / 255,
);

/// The `BoxShadow` of one shadow [layer]
/// (`StratumShadowTokens`): a [StratumInnerShadow] when the layer is inset,
/// else a plain `BoxShadow`. Its offset and spread are as written, its blur
/// by [shadowBlurRadius], and its color fixed by the layer or, for a
/// [StratumSetLayerColor], taken from [setColors], one color set's colors
/// by their path inside the set. Throws an [ArgumentError] naming a set
/// path [setColors] lacks.
BoxShadow convertShadowLayer(
  StratumShadowLayer layer,
  Map<String, Color> setColors,
) {
  final offset = Offset(layer.x, layer.y);
  final blurRadius = shadowBlurRadius(layer.blur);
  final color = convertLayerColor(layer.color, setColors);
  return layer.inset
      ? StratumInnerShadow(
          offset: offset,
          blurRadius: blurRadius,
          spreadRadius: layer.spread,
          color: color,
        )
      : BoxShadow(
          offset: offset,
          blurRadius: blurRadius,
          spreadRadius: layer.spread,
          color: color,
        );
}

/// The color of [color]: fixed by the yaml or, for a [StratumSetLayerColor],
/// taken from [setColors], one color set's colors by their path inside the
/// set. Throws an [ArgumentError] naming a set path [setColors] lacks.
Color convertLayerColor(
  StratumLayerColor color,
  Map<String, Color> setColors,
) => switch (color) {
  StratumFixedLayerColor(:final argb) => Color(argb),
  StratumSetLayerColor(:final path) =>
    setColors[path] ??
        (throw ArgumentError.value(
          path,
          'path',
          'no color at this path in the theme config',
        )),
};

/// The illustration roles of one color set: each role of [config] resolved
/// by [convertLayerColor] against [setColors].
StratumIllustrationRoles convertIllustrationRoles(
  StratumIllustrationRolesConfig config,
  Map<String, Color> setColors,
) => StratumIllustrationRoles(
  ink: convertLayerColor(config.ink, setColors),
  accent: convertLayerColor(config.accent, setColors),
  fill: convertLayerColor(config.fill, setColors),
);

/// The `blurRadius` that paints a Figma shadow blur [blur] at the Figma
/// and CSS strength, sigma `blur / 2` (`StratumShadowTokens`).
/// Flutter paints a radius above 0 at sigma `0.57735 * radius + 0.5`
/// (`Shadow.convertRadiusToSigma`), so a blur above 1 takes
/// `(blur / 2 - 0.5) / 0.57735`; a blur above 0 up to 1 takes the
/// smallest positive radius, sigma 0.5, Flutter's floor, which equals
/// `blur / 2` at 1; and 0 stays 0, no blur. Setting the radius, never a
/// sigma, keeps `BoxShadow.lerp` correct.
double shadowBlurRadius(double blur) {
  if (blur <= 0) return 0;
  if (blur <= 1) return double.minPositive;
  return (blur / 2 - 0.5) / 0.57735;
}

/// The background blur of a Figma blur [radius]
/// (`StratumBlurTokens`): sigma `radius / 2` on both axes, since a Figma
/// radius is twice the CSS and Flutter standard deviation.
ImageBlurFilter convertBlur(double radius) =>
    ImageBlurFilter(sigmaX: radius / 2, sigmaY: radius / 2);
