import 'package:material_ui/material_ui.dart' hide Badge;

/// Fits the arrow diff below it to a plot: the arrow draws [length] tall
/// with its percent [textOffset] away from the arrow box's top center, and
/// the diff takes no more room than the arrow.
///
/// Internal: no barrel exports this file.
class ChartArrowFit extends InheritedWidget {
  const new({
    super.key,
    required this.length,
    required this.textOffset,
    required super.child,
  });

  /// The arrow from its tip to its foot; 0 draws none.
  final double length;

  /// From the top center of the arrow box to the top center of the percent.
  final Offset textOffset;

  static ChartArrowFit? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChartArrowFit>();

  @override
  bool updateShouldNotify(ChartArrowFit oldWidget) =>
      length != oldWidget.length || textOffset != oldWidget.textOffset;
}
