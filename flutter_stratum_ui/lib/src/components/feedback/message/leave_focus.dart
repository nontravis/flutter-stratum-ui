import 'package:material_ui/material_ui.dart' hide Badge;

/// Moves focus to the node after the widget's group, else to the one before it.
///
/// [group] sits directly under the widget's [FocusTraversalGroup], and [button]
/// under a [Focus] of its own around the close button, the last in tab order.
/// The walk starts at that button: a bare `nextFocus()` can wrap to the first
/// control of the screen, and `previousFocus()` can land on the widget's own.
void leaveGroupFocus(BuildContext group, BuildContext button) {
  final own = Focus.of(
    group,
    createDependency: false,
  ).traversalDescendants.toSet();
  final exit = Focus.of(
    button,
    createDependency: false,
  ).traversalDescendants.lastOrNull;
  if (exit != null) _leave(FocusTraversalGroup.of(group), own, exit);
  FocusManager.instance.applyFocusChangesIfNeeded();
}

/// [own] is the group's focusable nodes; [exit] is the close button's node.
void _leave(FocusTraversalPolicy policy, Set<FocusNode> own, FocusNode exit) {
  exit.requestFocus();
  if (!own.contains(policy.findLastFocus(exit, ignoreCurrentFocus: true))) {
    policy.next(exit);
    return;
  }
  final scope = exit.nearestScope;
  FocusNode? landed = exit;
  for (var step = 0; step < own.length && own.contains(landed); step++) {
    policy.previous(exit);
    landed = scope?.focusedChild;
  }
  if (own.contains(landed)) landed?.unfocus();
}
