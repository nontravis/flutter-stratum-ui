import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The size a `StratumButton` below it takes when it sets none of its own;
/// null leaves such a button to the theme's default size.
///
/// Package-internal: a bar that holds buttons it did not build, such as the
/// bottom actions, sets the size of all of them at once. An overlay opened
/// from below it resets it, so the overlay's buttons keep the theme's size.
class ButtonSizeScope extends InheritedWidget {
  const new({super.key, required super.child, required this.size});

  /// The size of a button that sets none.
  final WidgetSize? size;

  /// The size of the nearest scope above [context], or null when none stands.
  static WidgetSize? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ButtonSizeScope>()?.size;

  @override
  bool updateShouldNotify(ButtonSizeScope oldWidget) => size != oldWidget.size;
}
