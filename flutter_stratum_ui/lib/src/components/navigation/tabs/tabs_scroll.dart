import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolls a tab bar, and keeps its selected tab in the middle where the bar
/// itself moves under it: on the first frame, and after a change of size while
/// the bar still rests where it last put that tab.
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

  /// The offset this bar last put the selected tab at.
  double _placed = 0;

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
    _placed = other._placed;
  }

  /// Scrolls to [offset], where the selected tab is due.
  void place(
    double offset, {
    required Duration duration,
    required Curve curve,
  }) {
    _placed = offset;
    moveTo(offset, duration: duration, curve: curve);
  }

  /// Whether the bar still rests where it last put the selected tab, or is on
  /// its way there, within a range from [min] to [max].
  bool _isResting(double min, double max) =>
      activity is DrivenScrollActivity ||
      activity is IdleScrollActivity &&
          nearEqual(pixels, clampDouble(_placed, min, max), 0.5);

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
        _placed = clampDouble(middle, minScrollExtent, maxScrollExtent);
        correctPixels(_placed);
      }
    } else if (!_isOpening &&
        isResized &&
        _isResting(minScrollExtent, maxScrollExtent)) {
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
    } else if (newActivity is IdleScrollActivity && _isScrollHeld) {
      _isScrollHeld = false;
      owner.onRevealDue();
    }
  }
}
