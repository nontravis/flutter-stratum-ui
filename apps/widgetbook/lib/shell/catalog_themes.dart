import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// One entry of the toolbar's theme list: a theme set shown in one mode.
typedef CatalogTheme = ({String id, ThemeMode mode, StratumThemeSet themes});

/// Publishes the toolbar's whole theme list to a story, so a scenario can
/// show the component in every bundled theme and mode.
class CatalogThemesScope extends InheritedWidget {
  const CatalogThemesScope({
    super.key,
    required this.themes,
    required super.child,
  });

  /// The list [catalogThemes] built, keyed by its toolbar label.
  final Map<String, CatalogTheme> themes;

  /// The theme list above [context], or null when none is.
  static Map<String, CatalogTheme>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CatalogThemesScope>()?.themes;

  @override
  bool updateShouldNotify(CatalogThemesScope oldWidget) =>
      themes != oldWidget.themes;
}

/// The toolbar's theme list: each theme of [setsById] as `'<id> · Light'`
/// then `'<id> · Dark'`, in the order [setsById] iterates.
Map<String, CatalogTheme> catalogThemes(Map<String, StratumThemeSet> setsById) {
  return {
    for (final MapEntry(:key, :value) in setsById.entries) ...{
      '$key · Light': (id: key, mode: ThemeMode.light, themes: value),
      '$key · Dark': (id: key, mode: ThemeMode.dark, themes: value),
    },
  };
}

/// Loads every bundled theme of the app, `default` first, keyed by id.
///
/// Reads [bundle], or the root bundle when null.
Future<Map<String, StratumThemeSet>> loadCatalogThemes({
  AssetBundle? bundle,
}) async {
  final controller = await StratumThemeController.preload(bundle: bundle);
  final sets = <String, StratumThemeSet>{};
  for (final id in controller.themeIds) {
    await controller.switchTo(id);
    sets[id] = controller.themes;
  }
  return sets;
}
