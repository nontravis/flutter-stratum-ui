import 'package:flutter/physics.dart' show Tolerance, nearZero;
import 'package:flutter/widgets.dart'
    show
        ScrollContext,
        ScrollController,
        ScrollPhysics,
        ScrollPosition,
        ScrollPositionWithSingleContext;

/// A scroll controller that keeps what the reader looks at in place while the
/// list lays out.
class ChatScrollController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _ChatScrollPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );

  /// Keeps the content [moved] measures in place through the next layout: once
  /// the list is laid out, the offset follows that content in the same frame,
  /// and the list lays out again before it paints. A drag keeps following the
  /// finger, and a fling goes on from the new offset at its own speed.
  ///
  /// [moved] returns how far, in scroll offset, that content moved since the
  /// call, or null when it can no longer tell; null moves nothing.
  void keepPlaceOnLayout(double? Function() moved) {
    if (!hasClients) return;
    final position = this.position;
    if (position is _ChatScrollPosition) position.keepPlaceOnLayout(moved);
  }
}

class _ChatScrollPosition extends ScrollPositionWithSingleContext {
  new({required super.physics, required super.context, super.oldPosition});

  double? Function()? _moved;

  /// What the viewport moved the offset by through its own layout corrections
  /// since [keepPlaceOnLayout]; those keep the content in place already.
  double _corrected = 0;

  void keepPlaceOnLayout(double? Function() moved) {
    _moved = moved;
    _corrected = 0;
  }

  @override
  void correctBy(double correction) {
    _corrected += correction;
    super.correctBy(correction);
  }

  /// Moves the offset by how far the marked content moved in this layout,
  /// less what the viewport corrected already, and asks for one more layout
  /// pass. The correction counts as one, so a fling relaunches from the new
  /// offset when the dimensions apply.
  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    final moved = _moved?.call();
    _moved = null;
    if (moved != null) {
      final shift = moved - _corrected;
      if (!nearZero(shift, Tolerance.defaultTolerance.distance)) {
        correctBy(shift);
        return false;
      }
    }
    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }
}
