import 'package:flutter/widgets.dart';

/// Tells a popover whether its title already names the region around it.
///
/// A container publishes `true` around the popover it shows, and the popover
/// publishes `false` around its content slot, so a popover nested in that slot
/// reads its own title.
class PopoverRegionName extends InheritedWidget {
  const new({super.key, required this.isNamingRegion, required super.child});

  /// Whether the popover below is the one whose title names the region.
  final bool isNamingRegion;

  /// Whether the popover built at [context] has its title read as the region
  /// name rather than as text.
  static bool isNamed(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<PopoverRegionName>()
          ?.isNamingRegion ??
      false;

  @override
  bool updateShouldNotify(PopoverRegionName oldWidget) =>
      isNamingRegion != oldWidget.isNamingRegion;
}
