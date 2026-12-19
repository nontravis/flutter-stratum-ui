import 'dart:async' show Completer;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Page physics that settle on the next or previous page after a drag past a
/// third of the viewport's width, or a fling above 650 logical px per second,
/// and on the page the drag started from otherwise, on [settleSpring], or at
/// once when [isInstant].
class MediaViewerPagePhysics extends PageScrollPhysics {
  const new({
    required this.startPage,
    required this.settleSpring,
    this.isInstant = false,
    this.isByDirection = _never,
    super.parent,
  });

  /// The share of the viewport's width a drag must pass to page.
  static const double dragFraction = 1 / 3;

  /// The fling speed, in logical px per second, above which a fling pages.
  static const double flingVelocity = 650;

  /// The page the drag in progress started from.
  final ValueGetter<int> startPage;

  /// The spring a release settles on.
  final SpringDescription settleSpring;

  /// Whether a release lands on its page on the first frame, with no travel.
  final bool isInstant;

  /// Whether the drag in progress pages by its direction alone: it lands on
  /// the page beside its start in the way it went, however short and slow.
  final ValueGetter<bool> isByDirection;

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

  /// The page beside [start] on the side [page] lies, in `0..lastPage`;
  /// [start] while [page] rests there.
  static int _neighborPage({
    required int start,
    required double page,
    required int lastPage,
  }) {
    final drag = page - start;
    final shift = drag.abs() > _restTolerance ? drag.sign.toInt() : 0;
    return (start + shift).clamp(0, lastPage);
  }

  @override
  SpringDescription get spring => settleSpring;

  @override
  bool shouldUpdate(MediaViewerPagePhysics old) =>
      settleSpring.mass != old.settleSpring.mass ||
      settleSpring.stiffness != old.settleSpring.stiffness ||
      settleSpring.damping != old.settleSpring.damping ||
      isInstant != old.isInstant ||
      super.shouldUpdate(old);

  @override
  MediaViewerPagePhysics applyTo(ScrollPhysics? ancestor) =>
      MediaViewerPagePhysics(
        startPage: startPage,
        settleSpring: settleSpring,
        isInstant: isInstant,
        isByDirection: isByDirection,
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
    final lastPage = (position.maxScrollExtent / width).round();
    final targetIndex = isByDirection()
        ? _neighborPage(start: startPage(), page: page, lastPage: lastPage)
        : targetPage(
            start: startPage(),
            page: page,
            velocity: velocity,
            lastPage: lastPage,
          );
    final target = targetIndex * width;
    if (target == position.pixels) return null;
    if (isInstant) return _InstantSimulation(target);
    return _settleSimulation(
      spring,
      start: position.pixels,
      end: target,
      velocity: velocity,
      tolerance: toleranceFor(position),
    );
  }
}

/// How near a whole page the pager's position counts as resting on it.
const double _restTolerance = 1e-6;

bool _never() => false;

/// The speed toward its end, in px per second for each px left, up to which a
/// critically or over damped [spring] never crosses its end.
double _crossingRate(SpringDescription spring) {
  final discriminant =
      spring.damping * spring.damping - 4 * spring.mass * spring.stiffness;
  if (discriminant < 0) return math.sqrt(spring.stiffness / spring.mass);
  return (spring.damping + math.sqrt(discriminant)) / (2 * spring.mass);
}

/// A settle from [start] to [end] on [spring], seeded with [velocity] held to
/// the speed at which the spring still stops on [end] without crossing it.
ScrollSpringSimulation _settleSimulation(
  SpringDescription spring, {
  required double start,
  required double end,
  required double velocity,
  required Tolerance tolerance,
}) {
  final distance = end - start;
  final limit = _crossingRate(spring) * distance.abs();
  final isTooFast = distance == 0 || velocity * distance.sign > limit;
  return ScrollSpringSimulation(
    spring,
    start,
    end,
    isTooFast ? distance.sign * limit : velocity,
    tolerance: tolerance,
  );
}

/// A settle that stands on its end from the first frame.
class _InstantSimulation extends Simulation {
  new(this.end);

  final double end;

  @override
  double x(double time) => end;

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => true;
}

/// The spring settle of a hand-off release, which a new drag may interrupt
/// and which restarts toward its page when the viewport resizes.
///
/// [done] completes when the settle ends or another activity replaces it, but
/// not when it restarts itself, so it outlives a swap of the scroll position.
class _SettleActivity extends BallisticScrollActivity {
  new({
    required ScrollPosition position,
    required this.index,
    required this.spring,
    required double velocity,
    required this.done,
  }) : super(
         position as ScrollActivityDelegate,
         _settleSimulation(
           spring,
           start: position.pixels,
           end: index * position.viewportDimension,
           velocity: velocity,
           tolerance: position.physics.toleranceFor(position),
         ),
         position.context.vsync,
         false,
       );

  final int index;
  final SpringDescription spring;
  final Completer<void> done;
  bool _isRestarting = false;

  @override
  void applyNewDimensions() => _restart();

  @override
  void resetActivity() => _restart();

  void _restart() {
    final position = delegate as ScrollPosition;
    _isRestarting = true;
    position.beginActivity(
      _SettleActivity(
        position: position,
        index: index,
        spring: spring,
        velocity: velocity,
        done: done,
      ),
    );
  }

  @override
  void dispose() {
    if (!_isRestarting && !done.isCompleted) done.complete();
    super.dispose();
  }
}

/// The pager's controller: it pages by an animation or a jump, and takes the
/// drag a zoomed item cannot use at a pan bound.
class MediaViewerPagerController extends PageController
    implements MediaViewerHandOff {
  new({super.initialPage});

  /// The page the drag in progress started from.
  int startPage = 0;

  /// Whether the drag in progress is a trackpad pan.
  bool isTrackpadDrag = false;

  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;
  late SpringDescription _settleSpring;
  Completer<void>? _settling;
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

  /// Whether the pager rests on a whole page.
  bool get _isAtRest {
    final page = hasClients ? this.page : null;
    return page != null && (page - page.round()).abs() < _restTolerance;
  }

  /// The page the page move in flight lands on; null while none runs.
  int? get movingTo => _movingTo;

  @override
  bool get isDisplaced =>
      _isDragging &&
      hasClients &&
      (position.pixels - startPage * position.viewportDimension).abs() > 0.5;

  /// Sets how the next page move runs: a [duration] and [curve] for a move by
  /// a button, key, or thumbnail, [settleSpring] for the settle of a release.
  /// A zero [duration] jumps.
  void useMotion({
    required Duration duration,
    required Curve curve,
    required SpringDescription settleSpring,
  }) {
    _duration = duration;
    _curve = curve;
    _settleSpring = settleSpring;
  }

  /// Moves to the page [index], held inside the pages, by the theme's motion.
  ///
  /// A move past the next page jumps, so no page between builds or loads.
  Future<void> moveTo(int index) async {
    if (!hasClients) return;
    final last = (position.maxScrollExtent / position.viewportDimension)
        .round();
    final target = index.clamp(0, last);
    await _holdWhile(target, () async {
      if (_duration == Duration.zero || (target - page!).abs() > 1) {
        jumpToPage(target);
      } else {
        await animateToPage(target, duration: _duration, curve: _curve);
      }
    });
  }

  /// Jumps to the page [page], ending a hand-off drag in progress where it
  /// stands, since the release of that drag would settle from the page left.
  @override
  void jumpToPage(int page) {
    super.jumpToPage(page);
    if (!_isDragging) return;
    _isDragging = false;
    if (_movingTo == null) _setHolding(false);
  }

  /// Settles on the page [index] on the theme's spring, seeded with the
  /// release [velocity] in logical px per second along the scroll.
  ///
  /// It drives the position whatever the pager's physics, so a hand-off
  /// release settles while the pager stays locked.
  Future<void> settleTo(int index, double velocity) async {
    if (!hasClients) return;
    await _holdWhile(index, () async {
      if (_duration == Duration.zero) {
        jumpToPage(index);
      } else {
        await _springTo(index, velocity);
      }
    });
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
    await settleTo(
      MediaViewerPagePhysics.targetPage(
        start: startPage,
        page: page!,
        velocity: sign * velocityX,
        lastPage: math.max(
          0,
          (position.maxScrollExtent / position.viewportDimension).round(),
        ),
      ),
      sign * velocityX,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    final settling = _settling;
    if (settling != null && !settling.isCompleted) settling.complete();
    super.dispose();
  }

  /// Holds the page from the start of [move] to its end, unless a newer move
  /// or drag took over.
  Future<void> _holdWhile(int target, Future<void> Function() move) async {
    final epoch = ++_epoch;
    _movingTo = target;
    _setHolding(true);
    try {
      await move();
    } finally {
      if (epoch == _epoch) {
        _movingTo = null;
        _setHolding(false);
      }
    }
  }

  /// Runs a spring activity on the position to the page [index] and completes
  /// once the activity ends, whichever position it ends on.
  Future<void> _springTo(int index, double velocity) async {
    final settling = _settling = Completer<void>();
    position.beginActivity(
      _SettleActivity(
        position: position,
        index: index,
        spring: _settleSpring,
        velocity: velocity,
        done: settling,
      ),
    );
    await settling.future;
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

  /// Called with the page the pager rests on each time its scroll ends on a
  /// whole page, so a swipe changes the item in view once, as it settles.
  final ValueChanged<int> onSettled;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth != 0) return false;
        switch (notification) {
          case ScrollStartNotification(dragDetails: final drag?):
            controller
              ..startPage = controller.currentPage
              ..isTrackpadDrag = drag.kind == PointerDeviceKind.trackpad;
          case ScrollEndNotification() when controller._isAtRest:
            onSettled(controller.currentPage);
          default:
        }
        return false;
      },
      child: PageViewLayout.builder(
        controller: controller,
        physics: isLocked
            ? const NeverScrollableScrollPhysics()
            : MediaViewerPagePhysics(
                startPage: () => controller.startPage,
                settleSpring: StratumTheme.of(context).animation.pageSnap,
                isInstant: context.reducesMotion,
                isByDirection: () => controller.isTrackpadDrag,
              ),
        pageSnapping: false,
        focusable: false,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}
