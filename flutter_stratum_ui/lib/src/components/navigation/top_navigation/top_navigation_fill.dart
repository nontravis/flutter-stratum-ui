import 'package:flutter/widgets.dart';

/// The fill every top navigation bar below draws in place of the page fill,
/// so a bar on a sheet takes the sheet's own color.
///
/// Internal: no barrel exports this file.
class TopNavigationFill extends InheritedWidget {
  const new({super.key, required super.child, required this.color});

  final Color color;

  /// The fill of the nearest scope above [context], else null.
  static Color? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TopNavigationFill>()?.color;

  @override
  bool updateShouldNotify(TopNavigationFill oldWidget) =>
      color != oldWidget.color;
}
