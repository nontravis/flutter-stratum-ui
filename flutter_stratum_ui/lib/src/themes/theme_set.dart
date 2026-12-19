import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_convert.dart';
import 'package:flutter_stratum_ui/src/themes/focus_tokens.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

part 'generated/theme_set.freezed.dart';

/// Whether the application shows a theme's high-contrast data.
enum StratumHighContrastMode {
  /// The platform setting, `MediaQuery.maybeHighContrastOf`; off when no
  /// media query is above. The default.
  system,

  /// Always the high-contrast data.
  on,

  /// Never the high-contrast data.
  off,
}

/// The four theme data of one theme, one per color set.
@valueModel
abstract class StratumThemeSet with _$StratumThemeSet {
  const factory({
    required StratumThemeData light,

    /// Null shows [light] in dark mode.
    StratumThemeData? dark,

    /// Null shows [light] when high contrast is on.
    StratumThemeData? highContrastLight,

    /// Null shows the dark pick when high contrast is on.
    StratumThemeData? highContrastDark,
  }) = _StratumThemeSet;

  const new _();

  /// One data per color set of [config]; every other group is shared by
  /// the four, but `assets`, whose slot each data reads the file of its own
  /// light or dark mode from, `shadow` and `illustrations.roles`, whose colors
  /// each data takes from its own set, and `system`, `focus`, and `opacity`,
  /// whose set of the same name each data takes, and fields no yaml group
  /// fills take the package defaults. Throws an [ArgumentError] that names the
  /// first token path the generated classes read and [config] lacks, a shadow
  /// layer's color path or an illustration role's path its set lacks, or a
  /// `system`, `focus`, or `opacity` set [config] lacks.
  factory fromConfig(StratumThemeConfig config) {
    final colors = config.color;
    final lightColor = StratumColorTokens.fromMap(colors.light);
    final darkColor = StratumColorTokens.fromMap(colors.dark);
    final contrastLightColor = StratumColorTokens.fromMap(
      colors.highContrastLight,
    );
    final contrastDarkColor = StratumColorTokens.fromMap(
      colors.highContrastDark,
    );
    final palette = StratumPaletteTokens.fromMap(config.palette);
    final appPalettes = _appPalettes(config.palette);
    StratumAssetTokens assetsOf({required bool dark}) =>
        StratumAssetTokens.fromMap({
          for (final MapEntry(:key, :value) in config.assets.entries)
            key: value.forMode(dark: dark),
        });
    final lightAssets = assetsOf(dark: false);
    final darkAssets = assetsOf(dark: true);
    final animation = StratumAnimation.fromConfig(config.animation);
    final border = StratumBorderTokens.fromMap(config.border);
    final blur = StratumBlurTokens.fromMap({
      for (final MapEntry(:key, :value) in config.blur.entries)
        key: convertBlur(value),
    });
    StratumOpacityTokens opacity(String set) => StratumOpacityTokens.fromMap(
      config.opacity[set] ??
          (throw ArgumentError.value(
            'opacity.$set',
            'path',
            'no opacity set at this path in the theme config',
          )),
    );
    SystemStyle system(String set) =>
        config.system[set] ??
        (throw ArgumentError.value(
          'system.$set',
          'path',
          'no system set at this path in the theme config',
        ));
    StratumFocusTokens focus(String set) =>
        config.focus[set] ??
        (throw ArgumentError.value(
          'focus.$set',
          'path',
          'no focus set at this path in the theme config',
        ));
    StratumThemeData data(
      StratumColorTokens color,
      Map<String, Color> setColors,
      StratumOpacityTokens opacityTokens,
      SystemStyle systemStyle,
      StratumFocusTokens focusTokens, {
      required bool dark,
    }) => StratumThemeData(
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      color: color,
      palette: palette,
      space: config.space,
      radius: config.radius,
      layouts: config.layouts,
      componentDurations: config.componentDurations,
      componentFractions: config.componentFractions,
      defaultWidgetSize: config.defaultWidgetSize,
      disabledGrayscale: config.disabledGrayscale,
      appColors: _appColors(setColors),
      appPalettes: appPalettes,
      assets: dark ? darkAssets : lightAssets,
      extensions: config.extensions,
      typography: config.typography,
      animation: animation,
      opacity: opacityTokens,
      border: border,
      shadow: StratumShadowTokens.fromMap({
        for (final MapEntry(key: level, value: layers) in config.shadow.entries)
          level: List<BoxShadow>.unmodifiable([
            for (final layer in layers) convertShadowLayer(layer, setColors),
          ]),
      }),
      blur: blur,
      systemStyle: systemStyle,
      focus: focusTokens,
      illustrationRoles: convertIllustrationRoles(
        config.illustrationRoles,
        setColors,
      ),
      illustrationFiles: config.illustrationFiles,
    );
    return StratumThemeSet(
      light: data(
        lightColor,
        colors.light,
        opacity('light'),
        system('light'),
        focus('light'),
        dark: false,
      ),
      dark: data(
        darkColor,
        colors.dark,
        opacity('dark'),
        system('dark'),
        focus('dark'),
        dark: true,
      ),
      highContrastLight: data(
        contrastLightColor,
        colors.highContrastLight,
        opacity('highContrastLight'),
        system('highContrastLight'),
        focus('highContrastLight'),
        dark: false,
      ),
      highContrastDark: data(
        contrastDarkColor,
        colors.highContrastDark,
        opacity('highContrastDark'),
        system('highContrastDark'),
        focus('highContrastDark'),
        dark: true,
      ),
    );
  }

  /// Light, normal: [light]. Dark, normal: [dark], else [light].
  /// Light, high contrast: [highContrastLight], else [light].
  /// Dark, high contrast: [highContrastDark], else [dark], else [light].
  StratumThemeData pick({required bool dark, required bool highContrast}) {
    final normal = dark ? this.dark ?? light : light;
    if (!highContrast) return normal;
    return (dark ? highContrastDark : highContrastLight) ?? normal;
  }

  /// The `app.<name>` colors of one color set, by name.
  static Map<String, Color> _appColors(Map<String, Color> colors) =>
      Map.unmodifiable({
        for (final MapEntry(:key, :value) in colors.entries)
          if (key.startsWith('app.')) key.substring(4): value,
      });

  /// The `app.<ramp>.<shade>` entries of the palette, by ramp, then shade.
  static Map<String, Map<String, Color>> _appPalettes(
    Map<String, Color> palette,
  ) {
    final ramps = <String, Map<String, Color>>{};
    for (final MapEntry(:key, :value) in palette.entries) {
      if (key.split('.') case ['app', final ramp, final shade]) {
        (ramps[ramp] ??= {})[shade] = value;
      }
    }
    return Map.unmodifiable({
      for (final MapEntry(:key, :value) in ramps.entries)
        key: Map<String, Color>.unmodifiable(value),
    });
  }
}
