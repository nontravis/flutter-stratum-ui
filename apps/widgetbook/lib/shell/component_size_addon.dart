import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'catalog_themes.dart';

/// The toolbar's component size setting: the theme's default widget size
/// for the open story.
///
/// A component that sets no `size` itself draws at it. A link naming no
/// listed size opens at [WidgetSize.medium].
class ComponentSizeAddon extends Addon<WidgetSize> with SingleFieldOnly {
  ComponentSizeAddon()
    : super(name: 'Component size', initialValue: WidgetSize.medium);

  @override
  Field<WidgetSize> get field => ObjectDropdownField<WidgetSize>(
    name: 'size',
    values: WidgetSize.values,
    initialValue: initialValue,
    labelBuilder: (size) => size.name,
  );

  /// Publishes the theme list and the theme application above [context]
  /// again with [setting] as every data's default widget size, so the Every
  /// theme stages, which build their own application from them, carry it.
  @override
  Widget apply(BuildContext context, Widget child, WidgetSize setting) {
    final outer = context
        .dependOnInheritedWidgetOfExactType<StratumThemeApplication>();
    final themes = CatalogThemesScope.maybeOf(context);
    final resized = outer == null
        ? child
        : StratumThemeApplication(
            themes: withDefaultSize(outer.themes, setting),
            themeMode: outer.themeMode,
            highContrast: outer.highContrast,
            componentDefaults: outer.componentDefaults,
            componentPartDefaults: outer.componentPartDefaults,
            systemStyle: outer.systemStyle,
            child: child,
          );
    if (themes == null) return resized;
    return CatalogThemesScope(
      themes: {
        for (final MapEntry(:key, :value) in themes.entries)
          key: (
            id: value.id,
            mode: value.mode,
            themes: withDefaultSize(value.themes, setting),
          ),
      },
      child: resized,
    );
  }
}

/// [themes] with every data's default widget size set to [size] on every
/// window size.
StratumThemeSet withDefaultSize(StratumThemeSet themes, WidgetSize size) {
  final uniform = StratumByWindowSize<WidgetSize>.all(size);
  StratumThemeData? resize(StratumThemeData? data) =>
      data?.copyWith(defaultWidgetSize: uniform);
  return themes.copyWith(
    light: themes.light.copyWith(defaultWidgetSize: uniform),
    dark: resize(themes.dark),
    highContrastLight: resize(themes.highContrastLight),
    highContrastDark: resize(themes.highContrastDark),
  );
}
