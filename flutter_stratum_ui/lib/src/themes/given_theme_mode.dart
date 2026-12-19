import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The theme mode a component gives its whole subtree.
///
/// A plain [InheritedWidget], not an `InheritedTheme`: a dialog, sheet, or
/// route opened from the subtree never captures it, so its reads take the
/// app's mode. A null [mode] ends a given mode above, as a theme application
/// does for its body.
@internal
class GivenThemeMode extends InheritedWidget {
  const new({super.key, required this.mode, required super.child});

  final ThemeMode? mode;

  /// The mode of the nearest scope above [context], null when none holds one.
  static ThemeMode? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GivenThemeMode>()?.mode;

  @override
  bool updateShouldNotify(GivenThemeMode oldWidget) => mode != oldWidget.mode;
}
