/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
library;

import 'package:material_ui/material_ui.dart' hide Badge;

/// The icon colors a button below it draws, in place of the colors its style
/// binds.
///
/// Package-internal: [StratumButton] reads the nearest scope for its leading
/// and trailing icons, [rest] while idle and [active] while hovered or
/// pressed, so a button built on it can bind a small button's pale glyph
/// without a public icon color. A `customStyle.foreground` still wins over
/// both.
class ButtonGlyphColors extends InheritedWidget {
  const new({
    super.key,
    required this.rest,
    required this.active,
    required super.child,
  });

  /// The icon color while the button is idle.
  final Color rest;

  /// The icon color while the button is hovered or pressed.
  final Color active;

  /// The nearest scope above [context], or null when none stands.
  static ButtonGlyphColors? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ButtonGlyphColors>();

  @override
  bool updateShouldNotify(ButtonGlyphColors oldWidget) =>
      rest != oldWidget.rest || active != oldWidget.active;
}
