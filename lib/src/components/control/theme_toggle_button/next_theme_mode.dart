import 'package:material_ui/material_ui.dart' show ThemeMode;

/// The mode a press asks for after [mode]: light, then dark, then system,
/// then light again.
///
/// Internal: no barrel exports this file.
ThemeMode nextThemeMode(ThemeMode mode) => switch (mode) {
  ThemeMode.light => ThemeMode.dark,
  ThemeMode.dark => ThemeMode.system,
  ThemeMode.system => ThemeMode.light,
};
