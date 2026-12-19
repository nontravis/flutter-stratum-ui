import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'catalog_themes.dart';

/// The toolbar's theme setting: publishes the picked theme set and mode to
/// the story through a [StratumThemeApplication].
///
/// Below the application, paints the picked data's
/// `color.background.defaults.normal` behind the story and styles a plain
/// `Text` from the Stratum Material theme's `bodyMedium`, so a dark pick
/// draws on the dark canvas and every story's dark-mode contrast is judged
/// against the background a dark app shows.
ThemeAddon<CatalogTheme> stratumThemeAddon(Map<String, CatalogTheme> themes) {
  return ThemeAddon<CatalogTheme>(
    themes,
    (context, theme, child) => CatalogThemesScope(
      themes: themes,
      child: StratumThemeApplication(
        themes: theme.themes,
        themeMode: theme.mode,
        child: Builder(
          builder: (context) {
            final data = StratumThemeApplication.of(context);
            return ContainerLayout(
              style: WidgetStyle(
                backgroundColor: data.color.background.defaults.normal,
              ),
              child: DefaultTextStyle(
                style: Theme.of(context).textTheme.bodyMedium!,
                child: child,
              ),
            );
          },
        ),
      ),
    ),
  );
}
