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
