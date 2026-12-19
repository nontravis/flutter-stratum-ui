import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A move a reorder control asks of the item it sits in.
@internal
enum ReorderMove { toStart, previous, next, toEnd }

/// What the reorderable list tells the item below it: the moves the item
/// can take and the two calls a reorder control makes, so the control needs
/// no index and never goes stale after a move.
///
/// Package-internal. A leaving item keeps its scope widget, so its State
/// stays, but [maybeOf] reads no scope there.
@internal
class ReorderItemScope extends InheritedWidget {
  const new({
    super.key,
    required super.child,
    required this.index,
    required this.count,
    required this.axisDirection,
    required this.moves,
    this.active = true,
    required this.onMove,
    required this.onStartDrag,
  });

  /// The item's index in the list build that made this scope; [onMove] and
  /// [onStartDrag] act on the item there.
  final int index;

  /// The item count of the list's data.
  final int count;

  /// The direction the list's items run in on screen.
  final AxisDirection axisDirection;

  /// The moves the item can take; a first item has no `previous`.
  final Set<ReorderMove> moves;

  /// Whether [maybeOf] hands this scope out; false for a leaving item.
  final bool active;

  /// Moves the item as a screen reader's move action does, and reports it
  /// through `onReorderItem`.
  final ValueChanged<ReorderMove> onMove;

  /// Lifts the item once the event's pointer drags past the touch slop along
  /// the list axis, whatever its kind, then calls `onLift`.
  final void Function(PointerDownEvent event, {VoidCallback? onLift})
  onStartDrag;

  /// Whether the list holds two items or more, so a move exists.
  bool get canMove => count >= 2;

  /// The scope of the item above [context], or null with none.
  static ReorderItemScope? maybeOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<ReorderItemScope>();
    return scope != null && scope.active ? scope : null;
  }

  // The callbacks hold only [index] and the list, so a build with the same
  // values acts the same; a drag frame changes none of them.
  @override
  bool updateShouldNotify(ReorderItemScope oldWidget) =>
      index != oldWidget.index ||
      count != oldWidget.count ||
      axisDirection != oldWidget.axisDirection ||
      active != oldWidget.active ||
      !setEquals(moves, oldWidget.moves);
}
