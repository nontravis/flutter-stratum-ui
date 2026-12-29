import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// How the handles of the tracks below it move, where a control needs another
/// way than a slider's own.
///
/// Internal: no barrel exports this file.
@internal
class TrackHandleScope extends InheritedWidget {
  const new({super.key, this.glides = true, required super.child});

  /// Whether a handle glides to a new value; false puts it there at once.
  final bool glides;

  /// The scope around a track at [context]; null outside one.
  static TrackHandleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TrackHandleScope>();

  @override
  bool updateShouldNotify(TrackHandleScope oldWidget) =>
      glides != oldWidget.glides;
}
