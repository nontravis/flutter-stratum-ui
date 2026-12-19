import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Marks the forms inside a comments block, which leave the announcement of a
/// saved post to the block.
@internal
class CommentsBlockScope extends InheritedWidget {
  const new({super.key, required super.child});

  /// Whether a comments block sits above [context].
  static bool existsAbove(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CommentsBlockScope>() != null;

  @override
  bool updateShouldNotify(CommentsBlockScope oldWidget) => false;
}
