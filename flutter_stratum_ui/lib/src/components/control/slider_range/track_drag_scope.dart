import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Gives each track below it the drags across its axis too, so a drag that
/// starts on one is never taken by what lies around it, such as a viewer that a
/// drag down closes. The track still reads the way along its axis alone, and
/// one that takes no input keeps the drags and reads nothing.
///
/// Without one a drag across a track goes to the page, which scrolls by it.
///
/// Internal: no barrel exports this file.
@internal
class TrackDragScope extends InheritedWidget {
  const new({super.key, required super.child});

  /// Whether a track at [context] takes the drags across its axis.
  static bool isAround(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TrackDragScope>() != null;

  @override
  bool updateShouldNotify(TrackDragScope oldWidget) => false;
}
