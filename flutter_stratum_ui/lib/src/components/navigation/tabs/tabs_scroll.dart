import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolls a tab bar, and keeps its selected tab in the middle where the bar
/// itself moves under it: on the first frame and after a change of size.
///
/// Library-internal: the barrel never exports it.
class TabsScrollController extends ScrollController {
  new({required this.middleOf, required this.onRevealDue});

  /// The offset that puts the selected tab in the middle of [ScrollPosition],
  /// past the ends of the range where the tab is near one; null with no tab.
  /// Read during layout.
  final double? Function(ScrollPosition position) middleOf;

  /// Called when the selected tab is due in the middle again.
  final VoidCallback onRevealDue;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => TabsScrollPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
    owner: this,
  );
}

/// The position of a [TabsScrollController].
class TabsScrollPosition extends ScrollPositionWithSingleContext {
  new({
    required super.physics,
    required super.context,
    required super.oldPosition,
    required this.owner,
  });

  final TabsScrollController owner;

  bool _isOpening = true;
  double? _viewport;
  double? _end;

  /// Whether a change of size waits for the person to let go of the bar.
  bool _isResizeDue = false;

  /// Whether a touch holds a scroll that this bar started.
  bool _isScrollHeld = false;

  // A position the scroll view builds again is not a new bar.
  @override
  void absorb(ScrollPosition other) {
    super.absorb(other);
    if (other is! TabsScrollPosition) return;
    _isOpening = other._isOpening;
    _viewport = other._viewport;
    _end = other._end;
  }

  /// Whether the person holds or drags the bar; a reveal asked for now then
  /// waits until they let go.
  bool deferReveal() {
    final isInHand =
        activity is HoldScrollActivity || activity is DragScrollActivity;
    if (isInHand) _isResizeDue = true;
    return isInHand;
  }

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    final isResized = viewportDimension != _viewport || maxScrollExtent != _end;
    _viewport = viewportDimension;
    _end = maxScrollExtent;
    if (_isOpening && viewportDimension > 0) {
      final middle = owner.middleOf(this);
      if (middle != null) {
        _isOpening = false;
        // Before the first paint, so no frame shows another offset.
        correctPixels(clampDouble(middle, minScrollExtent, maxScrollExtent));
      }
    } else if (!_isOpening && isResized) {
      owner.onRevealDue();
    }
    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }

  @override
  void beginActivity(ScrollActivity? newActivity) {
    final previous = activity;
    super.beginActivity(newActivity);
    if (newActivity is HoldScrollActivity && previous is DrivenScrollActivity) {
      _isScrollHeld = true;
    } else if (newActivity is DragScrollActivity) {
      // The person takes the bar elsewhere.
      _isScrollHeld = false;
    } else if (newActivity is IdleScrollActivity &&
        (_isScrollHeld || _isResizeDue)) {
      _isScrollHeld = false;
      _isResizeDue = false;
      owner.onRevealDue();
    }
  }
}
