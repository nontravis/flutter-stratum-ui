import 'dart:async' show Completer;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_flick.dart'
    show mediaViewerFlingSpeed;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Page physics that take no drag and no wheel, since the viewer's one swipe
/// moves the pager, and settle a scroll that anything else left between two
/// pages.
///
/// It settles on the next or previous page once the scroll went past a third
/// of the viewport's width, or flings above 650 logical px per second, and on
/// the page it started from otherwise, on [settleSpring], or at once when
/// [isInstant].
class MediaViewerPagePhysics extends PageScrollPhysics {
  const new({
    required this.startPage,
    required this.dragFrom,
    required this.settleSpring,
    this.isInstant = false,
    this.isHeld,
    this.onSettle,
    super.parent,
  });

  /// The share of the viewport's width a drag must pass to page.
  static const double dragFraction = 1 / 3;

  /// The fling speed, in logical px per second, above which a fling pages.
  static const double flingVelocity = mediaViewerFlingSpeed;

  /// The page the scroll started from.
  final ValueGetter<int> startPage;

  /// The fractional page the scroll began at, from which its travel counts.
  final ValueGetter<double> dragFrom;

  /// Whether the swipe or a page move holds the pager, which then settles by
  /// itself.
  final ValueGetter<bool>? isHeld;

  /// Called with the page each settle heads to, as it starts.
  final ValueChanged<int>? onSettle;

  /// The spring a release settles on.
  final SpringDescription settleSpring;

  /// Whether a release lands on its page on the first frame, with no travel.
  final bool isInstant;

  /// The page to settle on, from the [start] page, the fractional page [from]
  /// the drag began at, the fractional [page] now shown, and the release
  /// [velocity] along the scroll, in `0..lastPage`. A fling against the
  /// drag's own way settles on [start].
  static int targetPage({
    required int start,
    required double from,
    required double page,
    required double velocity,
    required int lastPage,
  }) {
    final drag = page - from;
    final isReverse = drag.abs() > _restTolerance && drag.sign != velocity.sign;
    final shift = velocity.abs() > flingVelocity
        ? (isReverse ? 0 : velocity.sign.toInt())
        : (drag.abs() > dragFraction ? drag.sign.toInt() : 0);
    return (start + shift).clamp(0, lastPage);
  }

  @override
  bool get allowUserScrolling => false;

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
        dragFrom: dragFrom,
        settleSpring: settleSpring,
        isInstant: isInstant,
        isHeld: isHeld,
        onSettle: onSettle,
        parent: buildParent(ancestor),
      );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (isHeld?.call() ?? false) return null;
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
    final targetIndex = targetPage(
      start: startPage(),
      from: dragFrom(),
      page: page,
      velocity: velocity,
      lastPage: lastPage,
    );
    onSettle?.call(targetIndex);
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

/// The pager's controller: it moves the pages by a swipe, an animation, or a
/// jump, and counts every move from the page it heads to.
class MediaViewerPagerController extends PageController {
  new({super.initialPage}) : _aimedPage = initialPage;

  /// The page the pager rests on or heads to, from which the next move counts;
  /// a drag changes it as it lifts.
  int get aimedPage => _aimedPage;
  int _aimedPage;

  /// The fractional page the drag in progress began at.
  double _dragFrom = 0;

  /// The way, 1 or -1 along the scroll, of the drag's first move; 0 before it
  /// moves.
  double _dragWay = 0;

  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;
  late SpringDescription _settleSpring;
  Completer<void>? _settling;
  bool _isDragging = false;
  bool _isHolding = false;
  bool _isDisposed = false;
  int _epoch = 0;
  int? _movingTo;

  /// Whether a drag or a page move runs; the viewer keeps its item in view
  /// until the latest of them ends.
  bool get isHoldingPage => _isHolding;

  /// Whether a drag moves the pager; a page move or a jump ends it.
  bool get isDragging => _isDragging;

  /// The travel, in the pager's own px, past which a finger's drag pages.
  double get dragLimit => hasClients
      ? position.viewportDimension * MediaViewerPagePhysics.dragFraction
      : double.infinity;

  /// The page nearest the pager's position.
  int get currentPage => hasClients ? page!.round() : initialPage;

  /// Whether the pager rests on a whole page.
  bool get _isAtRest {
    final page = hasClients ? this.page : null;
    return page != null && (page - page.round()).abs() < _restTolerance;
  }

  /// The page the move or settle in flight lands on; null while none runs.
  int? get movingTo => _movingTo;

  /// Whether a drag holds the pager off its page.
  bool get isDisplaced =>
      _isDragging &&
      hasClients &&
      (position.pixels - _aimedPage * position.viewportDimension).abs() > 0.5;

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
    final target = index.clamp(0, _lastPage);
    await _holdWhile(target, () async {
      if (_duration == Duration.zero || (target - page!).abs() > 1) {
        jumpToPage(target);
      } else {
        await animateToPage(target, duration: _duration, curve: _curve);
      }
    });
  }

  /// Jumps to the page [page], ending a drag in progress where it stands,
  /// since the release of that drag would settle from the page left.
  @override
  void jumpToPage(int page) {
    _aimedPage = page;
    super.jumpToPage(page);
    if (!_isDragging) return;
    _isDragging = false;
    if (_movingTo == null) _setHolding(false);
  }

  /// Settles on the page [index] on the theme's spring, seeded with the
  /// release [velocity] in logical px per second along the scroll.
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

  /// Moves the pager by [dx], a drag's horizontal distance on the screen, and
  /// returns the part of [dx] it did not use.
  ///
  /// The drag starts where the pager stands, from the page it heads to. It
  /// never crosses that page against the way of its first move, nor the pager's
  /// first and last page, nor the page beside it.
  double drag(double dx) {
    if (!hasClients) return dx;
    if (!_isDragging) {
      _isDragging = true;
      _dragFrom = page!;
      _dragWay = 0;
    }
    _epoch++;
    _movingTo = null;
    _setHolding(true);
    final sign = axisDirectionIsReversed(position.axisDirection) ? 1 : -1;
    final move = sign * dx;
    if (_dragWay == 0) _dragWay = move.sign;
    final pixels = position.pixels;
    final width = position.viewportDimension;
    final rest = _aimedPage * width;
    final displacement = pixels - rest;
    final lower = displacement > 0 && _dragWay >= 0
        ? rest
        : math.max(position.minScrollExtent, rest - width);
    final upper = displacement < 0 && _dragWay <= 0
        ? rest
        : math.min(position.maxScrollExtent, rest + width);
    final next = clampDouble(
      pixels + move,
      math.min(lower, pixels),
      math.max(upper, pixels),
    );
    final applied = next - pixels;
    if (applied != 0) position.jumpTo(next);
    return dx - applied * sign;
  }

  /// Settles the drag as it ends at [velocityX] logical px per second on the
  /// screen, by the pager's own travel.
  Future<void> release(double velocityX) => _endDrag((sign) {
    final velocity = sign * velocityX;
    final target = MediaViewerPagePhysics.targetPage(
      start: _aimedPage,
      from: _dragFrom,
      page: page!,
      velocity: velocity,
      lastPage: _lastPage,
    );
    return settleTo(target, velocity);
  });

  /// Settles the drag one page on from the one the pager heads to, [way] being
  /// 1 for the page to the left on the screen, -1 for the one to the right, and
  /// 0 to go back, seeded with [velocityX] logical px per second.
  Future<void> lift(int way, double velocityX) => _endDrag((sign) {
    final target = (_aimedPage + sign * way).clamp(0, _lastPage);
    return settleTo(target, sign * velocityX);
  });

  int get _lastPage => math.max(
    0,
    (position.maxScrollExtent / position.viewportDimension).round(),
  );

  /// Ends the drag, if one runs, by [settle], which gets the way of the scroll
  /// against the screen.
  Future<void> _endDrag(Future<void> Function(int sign) settle) async {
    if (!_isDragging) return;
    _isDragging = false;
    if (!hasClients) {
      _setHolding(false);
      return;
    }
    await settle(axisDirectionIsReversed(position.axisDirection) ? 1 : -1);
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
    _isDragging = false;
    _aimedPage = target;
    _movingTo = target;
    _isHolding = true;
    // A move that takes over another one changes the page headed to while the
    // hold stays, and its first frame moves nothing.
    notifyListeners();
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

  /// Heads to the page a scroll of the pager's own settles on.
  void _onOwnSettle(int page) => _aimedPage = page;

  void _setHolding(bool value) {
    if (_isDisposed || _isHolding == value) return;
    _isHolding = value;
    notifyListeners();
  }
}

/// Draws the items as pages that [controller] moves, with no Tab stop, key,
/// drag, or wheel of its own.
class MediaViewerPager extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.itemCount,
    required this.itemBuilder,
    required this.indexOfPageKey,
    required this.onSettled,
  });

  /// Pages the items.
  final MediaViewerPagerController controller;

  /// How many pages the pager holds.
  final int itemCount;

  /// Builds the page at an index.
  final IndexedWidgetBuilder itemBuilder;

  /// Finds the place of a page by its key, below 0 when it is gone, so a page
  /// keeps its state as pages before it leave.
  final int Function(Key key) indexOfPageKey;

  /// Called with the page the pager rests on each time a scroll of its own ends
  /// on a whole page.
  final ValueChanged<int> onSettled;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        final isOwn = notification.depth == 0 && !controller.isHoldingPage;
        if (isOwn && controller._isAtRest) onSettled(controller.currentPage);
        return false;
      },
      child: PageViewLayout.builder(
        controller: controller,
        physics: MediaViewerPagePhysics(
          startPage: () => controller.aimedPage,
          dragFrom: () => controller.aimedPage.toDouble(),
          isHeld: () => controller.isHoldingPage,
          onSettle: controller._onOwnSettle,
          settleSpring: StratumTheme.of(context).animation.pageSnap,
          isInstant: context.reducesMotion,
        ),
        pageSnapping: false,
        focusable: false,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        findChildIndexCallback: (key) {
          final place = indexOfPageKey(key);
          return place < 0 ? null : place;
        },
      ),
    );
  }
}
