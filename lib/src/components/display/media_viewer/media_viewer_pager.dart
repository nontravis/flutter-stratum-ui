import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Page physics that settle on the next or previous page after a drag past a
/// third of the viewport's width, or a fling above 650 logical px per second,
/// and on the page the drag started from otherwise.
class MediaViewerPagePhysics extends PageScrollPhysics {
  const new({required this.startPage, super.parent});

  /// The share of the viewport's width a drag must pass to page.
  static const double dragFraction = 1 / 3;

  /// The fling speed, in logical px per second, above which a fling pages.
  static const double flingVelocity = 650;

  /// The page the drag in progress started from.
  final ValueGetter<int> startPage;

  /// The page to settle on, from the [start] page, the fractional [page] now
  /// shown, and the release [velocity] along the scroll, in `0..lastPage`.
  /// A fling against the drag's own way settles on [start].
  static int targetPage({
    required int start,
    required double page,
    required double velocity,
    required int lastPage,
  }) {
    final drag = page - start;
    final isReverse = drag.abs() > _restTolerance && drag.sign != velocity.sign;
    final shift = velocity.abs() > flingVelocity
        ? (isReverse ? 0.0 : velocity.sign)
        : (drag.abs() > dragFraction ? drag.sign : 0.0);
    return (start + shift.toInt()).clamp(0, lastPage);
  }

  @override
  MediaViewerPagePhysics applyTo(ScrollPhysics? ancestor) =>
      MediaViewerPagePhysics(
        startPage: startPage,
        parent: buildParent(ancestor),
      );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final isOutOfRange =
        (velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent);
    if (isOutOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final width = position.viewportDimension;
    final page = position.pixels / width;
    // A page move that ended on a page leaves nothing to settle.
    final isRested = (page - page.roundToDouble()).abs() < _restTolerance;
    if (isRested && velocity.abs() <= flingVelocity) return null;
    final target =
        targetPage(
          start: startPage(),
          page: page,
          velocity: velocity,
          lastPage: (position.maxScrollExtent / width).round(),
        ) *
        width;
    if (target == position.pixels) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: toleranceFor(position),
    );
  }
}

/// How near a whole page the pager's position counts as resting on it.
const double _restTolerance = 1e-6;

/// The pager's controller: it pages by an animation or a jump, and takes the
/// drag a zoomed item cannot use at a pan bound.
class MediaViewerPagerController extends PageController
    implements MediaViewerHandOff {
  new({super.initialPage});

  /// The page the drag in progress started from.
  int startPage = 0;

  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;
  bool _isDragging = false;
  bool _isHolding = false;
  bool _isDisposed = false;
  int _epoch = 0;
  int? _movingTo;

  /// Whether a hand-off drag or a page move runs; the pager stays locked and
  /// the viewer keeps its item until the latest of them ends.
  bool get isHoldingPage => _isHolding;

  /// The page nearest the pager's position.
  int get currentPage => hasClients ? page!.round() : initialPage;

  /// The page the page move in flight lands on; null while none runs.
  int? get movingTo => _movingTo;

  @override
  bool get isDisplaced =>
      _isDragging &&
      hasClients &&
      (position.pixels - startPage * position.viewportDimension).abs() > 0.5;

  /// Sets how the next page move runs; a zero [duration] jumps.
  void useMotion({required Duration duration, required Curve curve}) {
    _duration = duration;
    _curve = curve;
  }

  /// Moves to the page [index], held inside the pages, by the theme's motion.
  ///
  /// A move past the next page jumps, so no page between builds or loads.
  Future<void> moveTo(int index) async {
    if (!hasClients) return;
    final last = (position.maxScrollExtent / position.viewportDimension)
        .round();
    final target = index.clamp(0, last);
    final epoch = ++_epoch;
    _movingTo = target;
    _setHolding(true);
    try {
      if (_duration == Duration.zero || (target - page!).abs() > 1) {
        jumpToPage(target);
      } else {
        await animateToPage(target, duration: _duration, curve: _curve);
      }
    } finally {
      if (epoch == _epoch) {
        _movingTo = null;
        _setHolding(false);
      }
    }
  }

  @override
  double drag(double dx) {
    if (!hasClients) return dx;
    _epoch++;
    _movingTo = null;
    if (!_isDragging) {
      startPage = currentPage;
      _isDragging = true;
    }
    _setHolding(true);
    final sign = axisDirectionIsReversed(position.axisDirection) ? 1 : -1;
    final rest = startPage * position.viewportDimension;
    final displacement = position.pixels - rest;
    final next = clampDouble(
      position.pixels + sign * dx,
      displacement > 0 ? rest : position.minScrollExtent,
      displacement < 0 ? rest : position.maxScrollExtent,
    );
    final applied = next - position.pixels;
    if (applied != 0) position.jumpTo(next);
    return dx - applied * sign;
  }

  @override
  Future<void> release(double velocityX) async {
    if (!_isDragging) return;
    _isDragging = false;
    if (!hasClients) {
      _setHolding(false);
      return;
    }
    final sign = axisDirectionIsReversed(position.axisDirection) ? 1 : -1;
    await moveTo(
      MediaViewerPagePhysics.targetPage(
        start: startPage,
        page: page!,
        velocity: sign * velocityX,
        lastPage: math.max(
          0,
          (position.maxScrollExtent / position.viewportDimension).round(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _setHolding(bool value) {
    if (_isDisposed || _isHolding == value) return;
    _isHolding = value;
    notifyListeners();
  }
}

/// Draws the items as pages the EndUser swipes between, with [controller]
/// paging them and no Tab stop or key of its own.
///
/// While [isLocked], a zoomed item or a hand-off drag, the EndUser's own drag
/// cannot move the pager.
class MediaViewerPager extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.itemCount,
    required this.isLocked,
    required this.itemBuilder,
    required this.onSettled,
  });

  /// Pages the items and holds the page a drag started from.
  final MediaViewerPagerController controller;

  /// How many pages the pager holds.
  final int itemCount;

  /// Whether the pager ignores the EndUser's own drag.
  final bool isLocked;

  /// Builds the page at an index.
  final IndexedWidgetBuilder itemBuilder;

  /// Called with the page the pager rests on each time its scroll ends, so a
  /// swipe changes the item in view once, as it settles.
  final ValueChanged<int> onSettled;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth != 0) return false;
        switch (notification) {
          case ScrollStartNotification(dragDetails: _?):
            controller.startPage = controller.currentPage;
          case ScrollEndNotification():
            onSettled(controller.currentPage);
          default:
        }
        return false;
      },
      child: PageViewLayout.builder(
        controller: controller,
        physics: isLocked
            ? const NeverScrollableScrollPhysics()
            : MediaViewerPagePhysics(startPage: () => controller.startPage),
        pageSnapping: false,
        focusable: false,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}
