import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Lets the vertical `StratumScrollbar` below take a press across its whole
/// box, for a bar laid over content that has gestures of its own.
///
/// A track press scrolls once the pointer lifts, so one that turns into a long
/// press, a drag, or a pinch scrolls nothing.
@internal
class ScrollbarPressScope extends InheritedWidget {
  const new({super.key, required this.pageExtent, required super.child});

  /// How far a track press scrolls, in the scroll view's own px; read at the
  /// press.
  final ValueGetter<double> pageExtent;

  static ScrollbarPressScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ScrollbarPressScope>();

  @override
  bool updateShouldNotify(ScrollbarPressScope oldWidget) =>
      pageExtent != oldWidget.pageExtent;
}
