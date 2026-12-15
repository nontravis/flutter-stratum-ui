import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The size a `StratumTextDropdown` below it takes when it sets none of its
/// own; null leaves such a dropdown to the theme's default size.
///
/// Package-internal: a text field that holds a dropdown it did not build sets
/// the field's step for it.
class TextDropdownSizeScope extends InheritedWidget {
  const new({super.key, required super.child, required this.size});

  /// The size of a text dropdown that sets none.
  final WidgetSize? size;

  /// The size of the nearest scope above [context], or null when none stands.
  static WidgetSize? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TextDropdownSizeScope>()?.size;

  @override
  bool updateShouldNotify(TextDropdownSizeScope oldWidget) =>
      size != oldWidget.size;
}
