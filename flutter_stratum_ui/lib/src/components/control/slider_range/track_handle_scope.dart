import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// How the handles of the tracks below it move, where a control needs another
/// way than a slider's own.
///
/// Internal: no barrel exports this file.
@internal
class TrackHandleScope extends InheritedWidget {
  const new({
    super.key,
    this.glides = true,
    this.keepsGrip = false,
    required super.child,
  });

  /// Whether a handle glides to a new value; false puts it there at once.
  final bool glides;

  /// Whether a press on a handle holds it where it was pressed: the press
  /// alone moves nothing, and a drag moves the handle by as much as the
  /// pointer. False brings the middle of the handle under the pointer.
  final bool keepsGrip;

  /// The scope around a track at [context]; null outside one.
  static TrackHandleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TrackHandleScope>();

  @override
  bool updateShouldNotify(TrackHandleScope oldWidget) =>
      glides != oldWidget.glides || keepsGrip != oldWidget.keepsGrip;
}
