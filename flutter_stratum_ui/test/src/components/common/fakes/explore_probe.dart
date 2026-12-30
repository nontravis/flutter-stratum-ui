import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The node a finger that explores by touch meets at [point] of the screen, in
/// logical px, as Android's accessibility bridge finds it: from the root, a
/// node and all under it lose a point outside its own rect.
SemanticsNode? exploreAt(WidgetTester tester, Offset point) {
  SemanticsNode? hit(SemanticsNode node, Offset at) {
    if (!node.rect.contains(at)) return null;
    final children = node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.inverseHitTest,
    );
    for (final child in children.reversed) {
      // A node merged into its parent never reaches the platform.
      if (child.isMergedIntoParent ||
          child.getSemanticsData().flagsCollection.isHidden) {
        continue;
      }
      final transform = child.transform;
      final found = hit(
        child,
        transform == null
            ? at
            : MatrixUtils.transformPoint(Matrix4.inverted(transform), at),
      );
      if (found != null) return found;
    }
    return _isFocusable(node) ? node : null;
  }

  final root = tester
      .binding
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  return hit(root, point * tester.view.devicePixelRatio);
}

/// The actions that scroll, which alone make no node focusable.
final int _scrollActions =
    SemanticsAction.scrollLeft.index |
    SemanticsAction.scrollRight.index |
    SemanticsAction.scrollUp.index |
    SemanticsAction.scrollDown.index;

/// Whether the bridge lets a finger land on [node] itself.
bool _isFocusable(SemanticsNode node) {
  final data = node.getSemanticsData();
  final flags = data.flagsCollection;
  if (flags.scopesRoute) return false;
  if (flags.isFocused != Tristate.none) return true;
  if (flags.isAccessibilityFocusBlocked) return false;
  return data.actions & ~_scrollActions != 0 ||
      flags.isChecked != CheckedState.none ||
      flags.isSelected == Tristate.isTrue ||
      flags.isEnabled != Tristate.none ||
      flags.isToggled != Tristate.none ||
      flags.isInMutuallyExclusiveGroup ||
      flags.isTextField ||
      flags.isSlider ||
      data.label.isNotEmpty ||
      data.value.isNotEmpty ||
      data.hint.isNotEmpty;
}

/// The rect of [node] on the screen, in logical px.
Rect screenRectOf(WidgetTester tester, SemanticsNode node) {
  var rect = node.rect;
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    if (at.transform case final transform?) {
      rect = MatrixUtils.transformRect(transform, rect);
    }
  }
  // The root transforms to the view's own pixels.
  final ratio = tester.view.devicePixelRatio;
  return Rect.fromLTRB(
    rect.left / ratio,
    rect.top / ratio,
    rect.right / ratio,
    rect.bottom / ratio,
  );
}

/// The middle of [rect] and a point just inside each of its edges.
Map<String, Offset> probePoints(Rect rect) => {
  'center': rect.center,
  'left': rect.centerLeft + const Offset(0.5, 0),
  'right': rect.centerRight - const Offset(0.5, 0),
  'top': rect.topCenter + const Offset(0, 0.5),
  'bottom': rect.bottomCenter - const Offset(0, 0.5),
};

/// Expects a finger to meet [node] over the whole of its rect. A point that a
/// node of [neighbours] also holds may be that one's, which is over it.
void expectFingerMeets(
  WidgetTester tester,
  SemanticsNode node, {
  Iterable<SemanticsNode> neighbours = const [],
  String reason = '',
}) {
  final rect = screenRectOf(tester, node);
  for (final MapEntry(key: at, value: point) in probePoints(rect).entries) {
    final over = {
      node.id,
      for (final other in neighbours)
        if (screenRectOf(tester, other).contains(point)) other.id,
    };
    final met = exploreAt(tester, point);
    expect(
      over,
      contains(met?.id),
      reason:
          '$reason: $at of ${node.label} $rect meets ${met?.label} '
          '${met == null ? null : screenRectOf(tester, met)}',
    );
  }
}

/// Every node of the screen that reads as a button.
List<SemanticsNode> buttonNodesOf(WidgetTester tester) {
  final buttons = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent &&
        node.getSemanticsData().flagsCollection.isButton) {
      buttons.add(node);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return buttons;
}
