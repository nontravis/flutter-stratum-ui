import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_roles_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_color.dart';
import 'package:flutter_stratum_ui/src/themes/config/shadow_layer.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography_parser.dart';

/// Stage 5's result: the data of
/// `StratumThemeConfig` with each color a [PlainColor], each per-window-size
/// value keyed by window size name, and each type's weight a number, so
/// stages 1 to 5 run in the Dart VM. `convertThemeConfig` builds the public
/// type from it. Internal: not exported.
final class PlainThemeConfig {
  const new({
    required this.name,
    required this.assets,
    required this.space,
    required this.radius,
    required this.layouts,
    required this.palette,
    required this.color,
    required this.typography,
    required this.animation,
    required this.opacity,
    required this.border,
    required this.shadow,
    required this.blur,
    required this.system,
    required this.focus,
    required this.illustrationFiles,
    required this.illustrationRoles,
    required this.defaultWidgetSize,
    required this.disabledGrayscale,
    required this.componentDurations,
    required this.componentFractions,
    required this.extensions,
  });

  final String name;

  /// Each slot that names an asset.
  final Map<String, StratumThemeAssetSlot> assets;
  final Map<String, PlainByWindowSize<StratumDimension>> space;
  final Map<String, PlainByWindowSize<StratumDimension>> radius;
  final Map<String, PlainByWindowSize<StratumDimension>> layouts;

  /// Every shade by its path under `palette`.
  final Map<String, PlainColor> palette;
  final PlainColorSets color;
  final PlainTypography typography;
  final StratumAnimationConfig animation;

  /// The four `opacity` sets by set name, each key to a number from 0 to 1,
  /// `media-plate` from 0.54.
  final Map<String, Map<String, double>> opacity;

  /// The `border` group, key to a width of 0 or more.
  final Map<String, double> border;

  /// The `shadow` group, level to its layers in file order.
  final Map<String, List<StratumShadowLayer>> shadow;

  /// The `blur` group, level to a Figma blur radius of 0 or more.
  final Map<String, double> blur;

  /// The four `system` sets by set name, each key to its plain value: an
  /// icons name, a boolean, or a [PlainColor].
  final Map<String, Map<String, Object>> system;

  /// The four `focus` sets by set name, each key of `focusKeys` to its plain
  /// value: a [PlainColor] or a width or gap in logical pixels; a
  /// key whose value failed is missing.
  final Map<String, Map<String, Object>> focus;

  /// Each `illustrations.files` entry by its name; empty when no layer sets
  /// the group.
  final Map<String, StratumIllustrationFile> illustrationFiles;

  /// The `illustrations.roles` colors, each a fixed color or a reference to
  /// a token that each color set resolves on its own.
  final StratumIllustrationRolesConfig illustrationRoles;

  /// The `component.default-size` value: the widget size every window size
  /// reads.
  final PlainByWindowSize<WidgetSize> defaultWidgetSize;

  /// The `component.disabled-grayscale` flag: whether a disabled component
  /// whose own grayscale is null draws in grayscale.
  final bool disabledGrayscale;

  /// Each scalar `component.<component>.<property>` duration by its
  /// `<component>.<property>` key, such as `skeleton.shimmer-duration`;
  /// unmodifiable.
  final Map<String, Duration> componentDurations;

  /// Each scalar `component.<component>.<property>` percent as a fraction
  /// from 0.0 to 1.0 by its `<component>.<property>` key, such as
  /// `skeleton.shimmer-band`; unmodifiable.
  final Map<String, double> componentFractions;

  /// The merged `extensions` group as plain, unmodifiable Dart values.
  final Map<String, Object?> extensions;
}

/// The four color sets of a theme as stage 5 reads them, each color a
/// [PlainColor]. Internal: not exported.
final class PlainColorSets {
  const new({
    required this.light,
    required this.dark,
    required this.highContrastLight,
    required this.highContrastDark,
  });

  final Map<String, PlainColor> light;
  final Map<String, PlainColor> dark;
  final Map<String, PlainColor> highContrastLight;
  final Map<String, PlainColor> highContrastDark;
}
