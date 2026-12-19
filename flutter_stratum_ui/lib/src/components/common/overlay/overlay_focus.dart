import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The first focusable node below [trigger] that sits outside [overlay], where
/// focus returns when the overlay closes; null when the trigger has none.
@internal
FocusNode? firstFocusableOutside(FocusNode trigger, FocusNode overlay) {
  for (final node in trigger.traversalDescendants) {
    if (!node.ancestors.contains(overlay)) return node;
  }
  return null;
}

/// Moves focus on from [node] to the element after it, or the one before it
/// when not [isForward], once the frame that closes the overlay has run, so
/// the closed overlay's stops no longer count.
@internal
void moveFocusAfterFrame(FocusNode node, {required bool isForward}) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (node.context == null) return;
    isForward ? node.nextFocus() : node.previousFocus();
  });
}

/// Whether [node] is [scope] or sits below it in the focus tree.
@internal
bool isFocusWithin(FocusNode? node, FocusNode scope) =>
    node != null && (identical(node, scope) || node.ancestors.contains(scope));

/// Moves focus to the first focusable node of [scope] once the frame that lays
/// it out has run, while [isActive] still holds; does nothing when [scope] has
/// no node in the tree by then.
@internal
void focusFirstInAfterFrame(
  FocusScopeNode scope, {
  required bool Function() isActive,
}) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final scopeContext = scope.context;
    if (!isActive() || scopeContext == null) return;
    FocusTraversalGroup.of(scopeContext)
        .findFirstFocus(scope, ignoreCurrentFocus: true)
        ?.requestFocus();
  });
}
